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

class _DayView extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final isToday = tab == HabitTab.today;
    final padding = MediaQuery.viewPaddingOf(context);

    return ListView(
      padding: EdgeInsets.fromLTRB(20, padding.top, 20, 190 + padding.bottom),
      children: [
        TabHeader(title: 'Habit', note: formatWeekday(day.date)),
        const SizedBox(height: 14),
        _DaySwitch(tab: tab, yesterdayHasGap: yesterdayHasGap, onTab: onTab),
        const SizedBox(height: 14),
        if (day.rows.isEmpty)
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
          Material(
            color: AppColors.card,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.listCard),
              side: const BorderSide(color: AppColors.cardBorder),
            ),
            child: Column(
              children: [
                for (final (index, row) in day.rows.indexed) ...[
                  if (index > 0)
                    const Divider(height: 1, color: AppColors.cardBorder),
                  HabitRow(
                    key: ValueKey(row.habit.id),
                    data: row,
                    tab: tab,
                    onToggle: () => trySave(
                      context,
                      () => ref
                          .read(habitRepositoryProvider)
                          .setDone(row.habit.id, day.date, done: !row.done),
                    ),
                    onEdit: row.habit.archivedOn != null
                        ? null
                        : () => context.go('/habits/${row.habit.id}'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isToday ? 'Tahan untuk edit' : 'Bisa diisi sampai 23.59 malam ini',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium!
                .copyWith(color: AppColors.textMuted),
          ),
        ],
      ],
    );
  }
}

class _DaySwitch extends StatelessWidget {
  const _DaySwitch({
    required this.tab,
    required this.yesterdayHasGap,
    required this.onTab,
  });

  final HabitTab tab;
  final bool yesterdayHasGap;
  final ValueChanged<HabitTab> onTab;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(26);
    return Container(
      height: 52,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.segment,
        borderRadius: radius,
        border: Border.all(color: AppColors.optionBorder),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: tab == HabitTab.yesterday
                ? Alignment.centerLeft
                : Alignment.centerRight,
            duration: motionDuration(context),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.tabSelected,
                  borderRadius: radius,
                ),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _segment(context, HabitTab.yesterday, 'Kemarin'),
              _segment(context, HabitTab.today, 'Hari ini'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _segment(BuildContext context, HabitTab value, String label) {
    final selected = tab == value;
    final hasDot = value == HabitTab.yesterday && yesterdayHasGap;
    return Expanded(
      child: Semantics(
        label: hasDot ? '$label, ada yang belum dicatat' : label,
        button: true,
        selected: selected,
        onTap: () => onTab(value),
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => onTab(value),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 7,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge!.copyWith(
                      color: selected ? AppColors.text : AppColors.navIcon,
                    ),
                  ),
                ),
                if (hasDot)
                  const SizedBox.square(
                    dimension: 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.habitDot,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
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
