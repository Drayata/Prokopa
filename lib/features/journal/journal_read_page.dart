import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/calendar_date.dart';
import '../../core/date_format.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/circle_button.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../habits/habit_day.dart';
import '../sleep/sleep_data.dart';
import 'mood_view.dart';

class JournalReadPage extends ConsumerWidget {
  const JournalReadPage({super.key, required this.date});

  final CalendarDate date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Terbaru lebih dulu.
    final journals = ref.watch(journalsProvider).value ?? const <Journal>[];
    final index = journals.indexWhere((journal) => journal.date == date);
    final older = index >= 0 && index + 1 < journals.length
        ? journals[index + 1].date
        : null;
    final newer = index > 0 ? journals[index - 1].date : null;

    return AppScaffold(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                spacing: 12,
                children: [
                  CircleButton(
                    icon: AppIcons.chevronLeft,
                    label: 'Kembali',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      formatWeekday(date),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleSmall!.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  CircleButton(
                    icon: AppIcons.pencil,
                    label: 'Edit jurnal',
                    strokeWidth: 1.7,
                    onPressed: () => context.go('/journal/$date/edit'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: index < 0
                  ? const SizedBox.shrink()
                  : SingleChildScrollView(
                      // Kembali ke atas saat berpindah jurnal.
                      key: ValueKey(date),
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                      child: _Content(journal: journals[index]),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              child: Row(
                spacing: 12,
                children: [
                  _step(context, 'Sebelumnya', older),
                  _step(context, 'Berikutnya', newer),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _step(BuildContext context, String label, CalendarDate? target) =>
      Expanded(
        child: OutlinedButton(
          onPressed: target == null
              ? null
              : () => context.go('/journal/$target'),
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
        ),
      );
}

class _Content extends ConsumerWidget {
  const _Content({required this.journal});

  final Journal journal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final title = journal.title.trim();
    final body = journal.body.trim();
    final tally = ref.watch(habitTallyProvider(journal.date));
    final sleep = ref.watch(sleepDurationProvider(journal.date));
    final hasHabits = tally != null && tally.counted > 0;
    final writtenAt = [
      'ditulis',
      if (journal.createdOn.isAfter(journal.date))
        formatShortDay(journal.createdOn),
      'pukul',
      formatTime(DateTime.fromMillisecondsSinceEpoch(journal.createdAt)),
    ].join(' ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 22,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              if (title.isNotEmpty)
                Semantics(
                  header: true,
                  child: Text(title, style: text.headlineLarge),
                ),
              Row(
                spacing: 7,
                children: [
                  if (journal.mood case final mood?)
                    MoodFace(mood, color: AppColors.journalAccent, size: 20),
                  Expanded(
                    child: Text(
                      [?journal.mood?.label, writtenAt].join(', '),
                      style: text.labelLarge!.copyWith(
                        height: 20 / 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.journalAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              _Fact(
                icon: AppIcons.check,
                iconColor: AppColors.habitIcon,
                circleColor: AppColors.habitCircle,
                value: hasHabits
                    ? '${tally.done} dari ${tally.counted}'
                    : 'Tidak ada',
                label: hasHabits ? 'habit selesai' : 'jadwal habit',
              ),
              _Fact(
                icon: AppIcons.sleep,
                iconColor: AppColors.sleepIcon,
                circleColor: AppColors.sleepCircle,
                value: sleep == null ? 'Tidak ada' : formatDuration(sleep),
                label: sleep == null ? 'catatan tidur' : 'tidur',
              ),
            ],
          ),
        ),
        if (body.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              body,
              style: text.bodyLarge!.copyWith(color: AppColors.journalText),
            ),
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.icon,
    required this.iconColor,
    required this.circleColor,
    required this.value,
    required this.label,
  });

  final String icon;
  final Color iconColor;
  final Color circleColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: MergeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.listCard),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            spacing: 11,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: circleColor,
                ),
                child: StrokeIcon(icon, color: iconColor, size: 18),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: text.titleMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      label,
                      style: text.bodyMedium!.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
