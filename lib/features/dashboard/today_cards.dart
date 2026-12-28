import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/clock.dart';
import '../../core/date_format.dart';
import '../../core/motion.dart';
import '../../core/save_guard.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../data/providers.dart';
import '../../data/settings_repository.dart';
import '../../domain/habit_history.dart';
import '../../domain/sleep.dart';
import '../habits/habit_day.dart';
import '../journal/mood_view.dart';
import 'greeting.dart';
import 'mountain_painter.dart';

class DashboardHeader extends ConsumerWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final name = ref.watch(settingProvider(SettingKey.name)).value ?? '';
    final hello = greeting(ref.watch(hourProvider));
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        spacing: 12,
        children: [
          if (name.isNotEmpty)
            ExcludeSemantics(
              child: Container(
                width: 44,
                height: 44,
                padding: const EdgeInsets.all(8),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.journal,
                ),
                child: FittedBox(
                  child: Text(
                    name.characters.first.toUpperCase(),
                    style: text.headlineSmall!.copyWith(
                      color: AppColors.onJournal,
                    ),
                  ),
                ),
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    name.isEmpty ? hello : '$hello, $name',
                    style: text.titleLarge,
                  ),
                ),
                Text(
                  formatWeekday(ref.watch(todayProvider)),
                  style: text.bodyMedium!.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "1 habit kemarin belum dicatat". Hilang kalau tidak ada yang terlewat atau
/// sudah ditutup untuk tanggal itu.
class YesterdayNote extends ConsumerWidget {
  const YesterdayNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yesterday = ref.watch(habitDayProvider(HabitTab.yesterday)).value;
    final dismissed = ref.watch(
      settingProvider(SettingKey.dismissedYesterdayNote),
    );
    if (yesterday == null ||
        yesterday.missing == 0 ||
        !dismissed.hasValue ||
        dismissed.value == yesterday.date.toString()) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: AppColors.card,
        clipBehavior: Clip.antiAlias,
        shape: const StadiumBorder(
          side: BorderSide(color: AppColors.optionBorder),
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () {
                  ref
                      .read(habitTabProvider.notifier)
                      .select(HabitTab.yesterday);
                  context.go('/habits');
                },
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.only(left: 16),
                  child: Row(
                    spacing: 10,
                    children: [
                      const SizedBox.square(
                        dimension: 8,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.habitDot,
                          ),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          '${yesterday.missing} habit kemarin belum dicatat',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      const StrokeIcon(
                        AppIcons.chevronRight,
                        color: AppColors.text,
                        size: 16,
                        strokeWidth: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Abaikan',
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              onPressed: () => trySave(
                context,
                () => ref
                    .read(settingsRepositoryProvider)
                    .set(
                      SettingKey.dismissedYesterdayNote,
                      yesterday.date.toString(),
                    ),
              ),
              icon: const StrokeIcon(
                AppIcons.close,
                color: AppColors.textMuted,
                size: 18,
                strokeWidth: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MountainCard extends StatelessWidget {
  const MountainCard({super.key, required this.tally, required this.hasHabits});

  final Tally tally;
  final bool hasHabits;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final percent = tally.percent;
    final isEmpty = percent == null && !hasHabits;
    final titleStyle = text.headlineSmall!;

    return Container(
      constraints: const BoxConstraints(minHeight: 196),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.sheetBorder),
      ),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned.fill(
            child: TweenAnimationBuilder(
              tween: Tween(
                end: tally.counted == 0 ? 0.0 : tally.done / tally.counted,
              ),
              duration: motionDuration(context),
              curve: Curves.easeOutCubic,
              builder: (context, progress, _) => CustomPaint(
                painter: MountainPainter(
                  progress: progress,
                  showTrail: percent != null,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 12,
              children: [
                Expanded(
                  child: percent == null
                      ? ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            heightFactor: 1,
                            child: Text(
                              isEmpty
                                  ? 'Belum ada habit'
                                  : 'Tidak ada jadwal hari ini',
                              style: titleStyle,
                            ),
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$percent%',
                              style: text.headlineMedium!.copyWith(
                                height: 30 / 26,
                              ),
                            ),
                            Text(
                              '${tally.done}:${tally.counted} habit selesai',
                              style: text.bodyMedium!.copyWith(
                                fontWeight: FontWeight.w500,
                                color: AppColors.onScenery,
                              ),
                            ),
                          ],
                        ),
                ),
                if (isEmpty)
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      textStyle: text.labelLarge!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () => context.go('/habits/new'),
                    child: const Text('Buat habit'),
                  )
                else
                  const _OpenHabits(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OpenHabits extends ConsumerWidget {
  const _OpenHabits();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: 'Buka daftar habit',
      style: IconButton.styleFrom(
        fixedSize: const Size.square(44),
        backgroundColor: AppColors.sceneryButton,
        side: const BorderSide(color: AppColors.tabSelectedBorder),
      ),
      onPressed: () {
        ref.read(habitTabProvider.notifier).select(HabitTab.today);
        context.go('/habits');
      },
      icon: const StrokeIcon(
        AppIcons.arrowUpRight,
        color: AppColors.text,
        size: 20,
        strokeWidth: 1.8,
      ),
    );
  }
}

class SleepCard extends ConsumerWidget {
  const SleepCard({super.key});

  static const _target = 8 * 60;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final today = ref.watch(todayProvider);
    final night = ref
        .watch(sleepsProvider)
        .value
        ?.where((sleep) => sleep.wakeDate == today)
        .firstOrNull;
    final duration = night == null
        ? null
        : sleepDuration(bed: night.bedMinutes, wake: night.wakeMinutes);

    return _SmallCard(
      color: AppColors.card,
      border: AppColors.cardBorder,
      onTap: () => context.go('/sleep'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 8,
            children: [
              Flexible(child: Text('Tidur', style: text.titleMedium)),
              if (duration != null)
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'target 8 jam',
                      style: text.labelSmall!.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 139,
              height: 74,
              child: CustomPaint(
                painter: _SleepArcPainter(
                  duration == null ? 0 : min(1, duration / _target),
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: SizedBox(
                    width: 96,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: duration == null
                          ? Text(
                              'Catat',
                              style: text.labelLarge!.copyWith(
                                color: AppColors.sleepIcon,
                              ),
                            )
                          : Text(
                              formatDuration(duration),
                              style: text.titleLarge!.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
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

class _SleepArcPainter extends CustomPainter {
  _SleepArcPainter(this.fraction);

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Rect.fromCircle(
      center: const Offset(69.5, 68),
      radius: 61.5,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(bounds, pi, pi, false, paint..color = AppColors.sleepTrack);
    if (fraction == 0) return;
    canvas.drawArc(
      bounds,
      pi,
      pi * fraction,
      false,
      paint..color = AppColors.sleep,
    );
  }

  @override
  bool shouldRepaint(_SleepArcPainter oldDelegate) =>
      fraction != oldDelegate.fraction;
}

class JournalCard extends ConsumerWidget {
  const JournalCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final today = ref.watch(todayProvider);
    // Terbaru lebih dulu.
    final latest = ref.watch(journalsProvider).value?.firstOrNull;
    final writtenToday = latest?.date == today;
    final mood = latest?.mood?.label;
    final note = switch (latest) {
      null => 'Satu kalimat pun cukup',
      _ when writtenToday => mood ?? 'Sudah ditulis',
      _ => [
        'Terakhir: ${latest.date == today.addDays(-1) ? 'kemarin' : formatDay(latest.date)}',
        ?mood,
      ].join(', '),
    };

    return _SmallCard(
      color: AppColors.journal,
      onTap: () => context.go('/journal'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          const StrokeIcon(
            AppIcons.pencil,
            color: AppColors.onJournal,
            strokeWidth: 1.8,
          ),
          const Spacer(),
          Text(
            writtenToday ? 'Lihat jurnal hari ini' : 'Tulis jurnal hari ini',
            style: text.bodyLarge!.copyWith(
              height: 21 / 17,
              fontWeight: FontWeight.w700,
              color: AppColors.onJournal,
            ),
          ),
          Text(
            note,
            style: text.bodyMedium!.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.journalNote,
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallCard extends StatelessWidget {
  const _SmallCard({
    required this.color,
    required this.onTap,
    required this.child,
    this.border = Colors.transparent,
  });

  final Color color;
  final Color border;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: color,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.listCard),
            side: BorderSide(color: border),
          ),
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 128),
              padding: const EdgeInsets.all(14),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
