import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/calendar_date.dart';
import '../../core/clock.dart';
import '../../core/date_format.dart';
import '../../core/widgets/add_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/bottom_fade.dart';
import '../../core/widgets/choice_tile.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../core/widgets/tab_page.dart';
import '../../data/providers.dart';
import '../../domain/sleep.dart';
import 'sleep_chart.dart';
import 'sleep_data.dart';

class SleepPage extends ConsumerWidget {
  const SleepPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sleeps = ref.watch(sleepsProvider);
    final today = ref.watch(todayProvider);
    if (sleeps.hasError) {
      return Stack(
        children: [
          const TabPage(title: 'Tidur'),
          Center(
            child: Text('Data tidur tidak bisa dibuka.', style: paragraphStyle),
          ),
        ],
      );
    }
    if (!sleeps.hasValue) return const TabPage(title: 'Tidur');

    return Stack(
      children: [
        if (sleeps.requireValue.isEmpty) ...[
          const TabPage(title: 'Tidur'),
          const EmptyState(
            icon: AppIcons.sleep,
            iconColor: AppColors.sleepIcon,
            circleColor: AppColors.sleepCircle,
            title: 'Belum ada catatan tidur',
            message: 'Catat tidur semalam untuk memulai.',
          ),
        ] else
          const _Overview(),
        const BottomFade(),
        AddButton(
          label: 'Catat jam tidur',
          color: AppColors.sleep,
          iconColor: AppColors.onSleep,
          onPressed: () => context.go('/sleep/write/$today'),
        ),
      ],
    );
  }
}

class _Overview extends ConsumerStatefulWidget {
  const _Overview();

  @override
  ConsumerState<_Overview> createState() => _OverviewState();
}

class _OverviewState extends ConsumerState<_Overview> {
  var _days = 7;

  /// Null berarti malam terakhir yang dicatat.
  CalendarDate? _selected;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.viewPaddingOf(context);
    final range = ref.watch(sleepRangeProvider(_days));
    final nights = range.nights;
    final picked = nights.indexWhere((night) => night.wakeDate == _selected);
    final latest = nights.lastIndexWhere((night) => night.times != null);
    final selected = picked >= 0
        ? picked
        : latest >= 0
        ? latest
        : nights.length - 1;

    return ListView(
      padding: EdgeInsets.fromLTRB(20, padding.top, 20, 190 + padding.bottom),
      children: [
        TabHeader(
          title: 'Tidur',
          note: formatDayRange(nights.first.wakeDate, nights.last.wakeDate),
        ),
        const SizedBox(height: 14),
        Row(
          spacing: 8,
          children: [
            for (final days in const [3, 7, 30])
              Expanded(
                child: SleepChip(
                  label: '$days hari',
                  selected: days == _days,
                  onTap: () => setState(() => _days = days),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              _SelectedNight(
                wakeDate: nights[selected].wakeDate,
                times: nights[selected].times,
                isToday: selected == nights.length - 1,
              ),
              SleepChart(
                range: range,
                selected: selected,
                onSelected: (index) =>
                    setState(() => _selected = nights[index].wakeDate),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _AverageCard(range: range),
      ],
    );
  }
}

/// Tombol pil biru, dipakai untuk rentang dan kualitas tidur.
class SleepChip extends StatelessWidget {
  const SleepChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ChoiceTile(
        label: label,
        selected: selected,
        radius: 24,
        selectedColor: AppColors.sleepSelected,
        selectedBorder: AppColors.sleepSelectedBorder,
        onTap: onTap,
        builder: (color) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge!
                  .copyWith(color: color),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectedNight extends StatelessWidget {
  const _SelectedNight({
    required this.wakeDate,
    required this.times,
    required this.isToday,
  });

  final CalendarDate wakeDate;
  final SleepTimes? times;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final times = this.times;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      spacing: 12,
      children: [
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isToday ? 'Tadi malam' : formatWeekday(wakeDate),
                style: text.labelLarge!.copyWith(
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                times == null
                    ? 'Belum dicatat'
                    : formatDuration(
                        sleepDuration(bed: times.bed, wake: times.wake),
                      ),
                style: text.headlineLarge,
              ),
            ],
          ),
        ),
        if (times != null)
          Flexible(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text(
                '${formatClock(times.bed)} – ${formatClock(times.wake)}',
                textAlign: TextAlign.end,
                style: text.labelLarge!.copyWith(color: AppColors.sleepIcon),
              ),
            ),
          ),
      ],
    );
  }
}

class _AverageCard extends StatelessWidget {
  const _AverageCard({required this.range});

  final SleepRange range;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium!.copyWith(color: AppColors.textMuted);
    final average = range.average;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text(
              average == null
                  ? 'Rata-rata'
                  : 'Rata-rata ${range.recorded} malam',
              style: text.titleMedium,
            ),
          ),
          if (average == null)
            Text('Belum ada catatan di rentang ini', style: muted)
          else
            Row(
              spacing: 8,
              children: [
                for (final (value, label) in [
                  (formatDuration(average.duration), 'durasi'),
                  (formatClock(average.bed), 'mulai tidur'),
                  (formatClock(average.wake), 'bangun'),
                ])
                  Expanded(
                    child: MergeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              value,
                              style: text.titleLarge!.copyWith(
                                height: 26 / 20,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(label, style: muted),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
