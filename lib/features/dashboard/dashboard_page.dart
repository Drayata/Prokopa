import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/calendar_date.dart';
import '../../core/clock.dart';
import '../../core/widgets/bottom_fade.dart';
import '../../data/providers.dart';
import '../habits/habit_day.dart';
import 'month_cards.dart';
import 'month_data.dart';
import 'today_cards.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final padding = MediaQuery.viewPaddingOf(context);
    final habits = ref.watch(habitsProvider);
    final journals = ref.watch(journalsProvider);
    final sleeps = ref.watch(sleepsProvider);
    final today = ref.watch(habitDayProvider(HabitTab.today));
    final hasError = habits.hasError || journals.hasError || sleeps.hasError;
    final isReady = habits.hasValue && journals.hasValue && sleeps.hasValue;

    return Stack(
      children: [
        ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            padding.top,
            20,
            124 + padding.bottom,
          ),
          children: [
            const DashboardHeader(),
            const SizedBox(height: 14),
            if (hasError)
              Text('Data tidak bisa dibuka.', style: paragraphStyle)
            else if (isReady) ...[
              const YesterdayNote(),
              MountainCard(
                tally: today.requireValue.tally,
                hasHabits: habits.requireValue.any(
                  (item) => item.habit.archivedOn == null,
                ),
              ),
              const SizedBox(height: 14),
              const IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Expanded(child: SleepCard()),
                    Expanded(child: JournalCard()),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const _MonthSection(),
            ],
          ],
        ),
        const BottomFade(),
      ],
    );
  }
}

class _MonthSection extends ConsumerStatefulWidget {
  const _MonthSection();

  @override
  ConsumerState<_MonthSection> createState() => _MonthSectionState();
}

class _MonthSectionState extends ConsumerState<_MonthSection> {
  /// Null berarti bulan ini, supaya ikut berpindah saat bulan berganti.
  CalendarDate? _selected;

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final first = ref.watch(firstMonthProvider);
    final current = today.firstOfMonth;
    final month = _selected ?? current;
    final data = ref.watch(monthDataProvider(month));

    void show(CalendarDate target) =>
        setState(() => _selected = target == current ? null : target);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        CalendarCard(
          month: month,
          today: today,
          days: data.days,
          showControls: first != null,
          onPrevious: first != null && month.isAfter(first)
              ? () => show(month.addMonths(-1))
              : null,
          onNext: month.isBefore(current)
              ? () => show(month.addMonths(1))
              : null,
        ),
        if (first != null) ...[
          MoodCard(month: month, data: data),
          PerHabitCard(habits: data.habits),
        ],
      ],
    );
  }
}
