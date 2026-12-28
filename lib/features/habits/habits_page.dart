import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/date_format.dart';
import '../../core/motion.dart';
import '../../core/save_guard.dart';
import '../../core/widgets/add_button.dart';
import '../../core/widgets/bottom_fade.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/pair_switch.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../core/widgets/tab_page.dart';
import '../../data/providers.dart';
import 'habit_day.dart';
import 'habit_row.dart';

class HabitsPage extends ConsumerWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yesterday = ref.watch(habitDayProvider(HabitTab.yesterday));
    final today = ref.watch(habitDayProvider(HabitTab.today));
    final habits = ref.watch(habitsProvider);

    if (habits.hasError) {
      return const _Message('Data habit tidak bisa dibuka.');
    }
    if (!habits.hasValue) return const TabPage(title: 'Habit');

    final isEmpty =
        habits.requireValue.every((h) => h.habit.archivedOn != null) &&
        yesterday.requireValue.rows.isEmpty &&
        today.requireValue.rows.isEmpty;
    final tab = isEmpty ? HabitTab.today : ref.watch(habitTabProvider);

    return Stack(
      children: [
        if (isEmpty) ...[
          const TabPage(title: 'Habit'),
          const EmptyState(
            icon: AppIcons.habit,
            iconColor: AppColors.habitIcon,
            circleColor: AppColors.habitCircle,
            title: 'Belum ada habit',
            message: 'Mulai dari satu yang paling mudah.',
          ),
        ] else
          _DayView(
            day: (tab == HabitTab.today ? today : yesterday).requireValue,
            tab: tab,
            yesterdayHasGap: yesterday.requireValue.missing > 0,
            onTab: ref.read(habitTabProvider.notifier).select,
          ),
        const BottomFade(),
        if (tab == HabitTab.today)
          AddButton(
            label: 'Tambah habit',
            color: AppColors.habit,
            iconColor: AppColors.onHabit,
            onPressed: () => context.go('/habits/new'),
          ),
      ],
    );
  }
}

class _DayView extends ConsumerStatefulWidget {
  const _DayView({
    required this.day,
    required this.tab,
    required this.yesterdayHasGap,
    required this.onTab,
  });

  final HabitDay day;
  final HabitTab tab;
  final bool yesterdayHasGap;
  final ValueChanged<HabitTab> onTab;

  @override
  ConsumerState<_DayView> createState() => _DayViewState();
}

class _DayViewState extends ConsumerState<_DayView> {
  /// Urutan setelah digeser, dipakai sampai database mengirim urutan barunya
  /// supaya baris tidak sempat melompat balik.
  List<HabitRowData>? _reordered;

  @override
  void didUpdateWidget(_DayView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.day != widget.day) _reordered = null;
  }

  Future<void> _reorder(int from, int to) async {
    if (from == to) return;
    final rows = [...(_reordered ?? widget.day.rows)];
    rows.insert(to, rows.removeAt(from));
    setState(() => _reordered = rows);
    final saved = await trySave(
      context,
      () => ref.read(habitRepositoryProvider).reorder([
        for (final row in rows) row.habit.id,
      ]),
    );
    if (!saved && mounted) setState(() => _reordered = null);
  }

  @override
  Widget build(BuildContext context) {
    final day = widget.day;
    final isToday = widget.tab == HabitTab.today;
    final padding = MediaQuery.viewPaddingOf(context);
    final rows = _reordered ?? day.rows;
    const radius = Radius.circular(AppRadius.listCard);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20, padding.top, 20, 0),
          sliver: SliverList.list(
            children: [
              TabHeader(title: 'Habit', note: formatWeekday(day.date)),
              const SizedBox(height: 14),
              PairSwitch(
                labels: const ('Kemarin', 'Hari ini'),
                isSecond: isToday,
                firstDotLabel: widget.yesterdayHasGap
                    ? 'ada yang belum dicatat'
                    : null,
                onChanged: (second) =>
                    widget.onTab(second ? HabitTab.today : HabitTab.yesterday),
              ),
              const SizedBox(height: 14),
              if (rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Text(
                    isToday
                        ? 'Tidak ada jadwal hari ini'
                        : 'Tidak ada jadwal kemarin',
                    textAlign: TextAlign.center,
                    style: paragraphStyle,
                  ),
                )
              else ...[
                _Progress(day: day),
                const SizedBox(height: 18),
              ],
            ],
          ),
        ),
        if (rows.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: DecoratedSliver(
              decoration: const BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.all(radius),
              ),
              sliver: DecoratedSliver(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(radius),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                sliver: SliverReorderableList(
                  itemCount: rows.length,
                  onReorderItem: _reorder,
                  proxyDecorator: (child, _, _) => Material(
                    color: AppColors.cardInner,
                    elevation: 8,
                    borderRadius: const BorderRadius.all(radius),
                    clipBehavior: Clip.antiAlias,
                    child: child,
                  ),
                  itemBuilder: (context, index) {
                    final row = rows[index];
                    return ClipRRect(
                      key: ValueKey(row.habit.id),
                      borderRadius: BorderRadius.vertical(
                        top: index == 0 ? radius : Radius.zero,
                        bottom: index == rows.length - 1 ? radius : Radius.zero,
                      ),
                      child: Column(
                        children: [
                          if (index > 0)
                            const Divider(
                              height: 1,
                              color: AppColors.cardBorder,
                            ),
                          HabitRow(
                            data: row,
                            index: index,
                            tab: widget.tab,
                            onToggle: () => trySave(
                              context,
                              () => ref
                                  .read(habitRepositoryProvider)
                                  .setDone(
                                    row.habit.id,
                                    day.date,
                                    done: !row.done,
                                  ),
                            ),
                            onEdit: row.habit.archivedOn != null
                                ? null
                                : () => context.go('/habits/${row.habit.id}'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            sliver: SliverToBoxAdapter(
              child: Text(
                isToday
                    ? 'Tahan untuk edit, geser ikon untuk mengurutkan'
                    : 'Bisa diisi sampai 23.59 malam ini',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium!
                    .copyWith(color: AppColors.textMuted),
              ),
            ),
          ),
        ],
        SliverPadding(padding: EdgeInsets.only(top: 190 + padding.bottom)),
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.day});

  final HabitDay day;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final tally = day.tally;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        spacing: 10,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 12,
            children: [
              Expanded(
                child: Text(
                  '${tally.done} dari ${tally.counted} selesai',
                  style: text.titleMedium,
                ),
              ),
              Text(
                '${tally.percent}%',
                style: text.titleLarge!.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              height: 8,
              alignment: Alignment.centerLeft,
              color: AppColors.cardInner,
              child: AnimatedFractionallySizedBox(
                duration: motionDuration(context),
                curve: Curves.easeOutCubic,
                widthFactor: tally.done / tally.counted,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.habitBar,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const TabPage(title: 'Habit'),
      Center(child: Text(message, style: paragraphStyle)),
    ],
  );
}
