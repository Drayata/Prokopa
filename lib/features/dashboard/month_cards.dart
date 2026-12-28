import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/calendar_date.dart';
import '../../core/date_format.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../domain/enums.dart';
import '../../domain/habit_history.dart';
import '../journal/mood_view.dart';
import 'month_data.dart';

class DashboardCard extends StatelessWidget {
  const DashboardCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: child,
    );
  }
}

class CalendarCard extends StatelessWidget {
  const CalendarCard({
    super.key,
    required this.month,
    required this.today,
    required this.days,
    required this.showControls,
    required this.onPrevious,
    required this.onNext,
  });

  final CalendarDate month;
  final CalendarDate today;
  final List<Tally> days;

  /// False kalau belum ada data sama sekali: tanpa panah dan keterangan warna.
  final bool showControls;

  /// Null di batas bulan.
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final small = text.labelSmall!.copyWith(color: AppColors.textMuted);
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(formatMonth(month), style: text.headlineSmall),
                  ),
                ),
                if (showControls) ...[
                  _MonthButton(
                    icon: AppIcons.chevronLeft,
                    label: 'Bulan sebelumnya',
                    onPressed: onPrevious,
                  ),
                  _MonthButton(
                    icon: AppIcons.chevronRight,
                    label: 'Bulan berikutnya',
                    onPressed: onNext,
                  ),
                ],
              ],
            ),
          ),
          Column(
            spacing: 5,
            children: [
              ExcludeSemantics(
                child: Row(
                  spacing: 5,
                  children: [
                    for (final day in const [
                      'Sen',
                      'Sel',
                      'Rab',
                      'Kam',
                      'Jum',
                      'Sab',
                      'Min',
                    ])
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(day, style: small),
                        ),
                      ),
                  ],
                ),
              ),
              GridView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 5,
                  crossAxisSpacing: 5,
                  mainAxisExtent: 30,
                ),
                children: [
                  for (var blank = 1; blank < month.weekday; blank++)
                    const SizedBox.shrink(),
                  for (var day = 1; day <= month.daysInMonth; day++)
                    _DayCell(
                      date: month.addDays(day - 1),
                      isToday: month.addDays(day - 1) == today,
                      tally: day <= days.length ? days[day - 1] : null,
                    ),
                ],
              ),
            ],
          ),
          if (showControls)
            ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 5,
                children: [
                  Text('0%', style: small),
                  for (final color in AppColors.calendarLevels)
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  Text('100%', style: small),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MonthButton extends StatelessWidget {
  const _MonthButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final String icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onPressed == null ? 0.35 : 1,
      child: IconButton(
        tooltip: label,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(44),
          backgroundColor: AppColors.smallButton,
          disabledBackgroundColor: AppColors.smallButton,
          side: const BorderSide(color: AppColors.buttonBorder),
        ),
        onPressed: onPressed,
        icon: StrokeIcon(icon, color: AppColors.text, size: 18, strokeWidth: 2),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.isToday,
    required this.tally,
  });

  final CalendarDate date;
  final bool isToday;

  /// Null untuk tanggal yang belum lewat.
  final Tally? tally;

  @override
  Widget build(BuildContext context) {
    final level = tally?.level;
    return Semantics(
      label: [
        formatDay(date),
        if (level != null) '${tally!.done} dari ${tally!.counted} habit',
      ].join(', '),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: level == null ? null : AppColors.calendarLevels[level],
          borderRadius: BorderRadius.circular(AppRadius.dayCell),
          border: isToday
              ? Border.all(color: AppColors.text, width: 1.5)
              : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${date.day}',
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontWeight: FontWeight.w600,
              color: switch (level) {
                null when !isToday => AppColors.placeholder,
                4 || 5 => AppColors.onHabit,
                _ => AppColors.text,
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle({required this.title, required this.note});

  final String title;
  final String note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 12,
      children: [
        Flexible(
          child: Semantics(
            header: true,
            child: Text(title, style: text.titleMedium),
          ),
        ),
        Flexible(
          child: Text(
            note,
            textAlign: TextAlign.end,
            style: text.bodyMedium!.copyWith(color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }
}

class MoodCard extends StatelessWidget {
  const MoodCard({super.key, required this.month, required this.data});

  final CalendarDate month;
  final MonthData data;

  @override
  Widget build(BuildContext context) {
    final average = data.averageMood?.label;
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          _CardTitle(
            title: 'Tingkat kebahagiaan',
            note: average == null ? 'belum ada mood' : 'rata-rata $average',
          ),
          Semantics(
            image: true,
            label: average == null
                ? 'Belum ada mood di ${formatMonth(month)}'
                : 'Tingkat kebahagiaan ${formatMonth(month)}, rata-rata '
                      '$average dari ${data.moods.length} jurnal',
            child: CustomPaint(
              size: const Size.fromHeight(152),
              painter: _MoodPainter(
                moods: data.moods,
                daysInMonth: month.daysInMonth,
                style: Theme.of(context).textTheme.labelSmall!
                    .copyWith(color: AppColors.textMuted),
                // Lebih besar dari ini labelnya saling menimpa.
                scaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodPainter extends CustomPainter {
  _MoodPainter({
    required this.moods,
    required this.daysInMonth,
    required this.style,
    required this.scaler,
  });

  final Map<int, Mood> moods;
  final int daysInMonth;
  final TextStyle style;
  final TextScaler scaler;

  static double _y(Mood mood) => 122.0 - mood.index * 28;

  TextPainter _label(String text) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final labels = {for (final mood in Mood.values) mood: _label(mood.label)};
    final left = max(
      52.0,
      labels.values.map((label) => label.width).reduce(max) + 8,
    );
    final grid = Paint()..color = AppColors.chartGrid;
    for (final MapEntry(key: mood, value: label) in labels.entries) {
      final y = _y(mood);
      label.paint(canvas, Offset(0, y - label.height / 2));
      canvas.drawLine(Offset(left, y), Offset(size.width, y), grid);
    }

    // Selalu 31 kolom supaya posisi tanggal sama di setiap bulan.
    double x(int day) => left + 6 + (day - 1) * (size.width - left - 15) / 30;
    for (var day = 1; day <= daysInMonth; day += 7) {
      final label = _label('$day');
      label.paint(canvas, Offset(x(day) - label.width / 2, 152 - label.height));
    }

    final points = [
      for (final day in moods.keys.toList()..sort())
        Offset(x(day), _y(moods[day]!)),
    ];
    if (points.isEmpty) return;
    canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..color = AppColors.moodLine
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    for (final point in points) {
      canvas.drawCircle(point, 3.5, Paint()..color = AppColors.moodDot);
    }
  }

  @override
  bool shouldRepaint(_MoodPainter oldDelegate) =>
      moods != oldDelegate.moods ||
      daysInMonth != oldDelegate.daysInMonth ||
      style != oldDelegate.style ||
      scaler != oldDelegate.scaler;
}

class PerHabitCard extends StatelessWidget {
  const PerHabitCard({super.key, required this.habits});

  final List<({String name, Tally tally})> habits;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          const _CardTitle(title: 'Per habit', note: 'selesai / terjadwal'),
          if (habits.isEmpty)
            Text(
              'Belum ada habit di bulan ini',
              style: text.bodyMedium!.copyWith(color: AppColors.textMuted),
            ),
          for (final (:name, :tally) in habits)
            Semantics(
              label: '$name, ${tally.done} dari ${tally.counted}',
              excludeSemantics: true,
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    flex: 86,
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge!.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 164,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: Container(
                        height: 10,
                        alignment: Alignment.centerLeft,
                        color: AppColors.cardInner,
                        child: FractionallySizedBox(
                          widthFactor: tally.done / tally.counted,
                          heightFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.habitBar,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 50),
                    child: Text(
                      '${tally.done}/${tally.counted}',
                      textAlign: TextAlign.end,
                      style: text.labelLarge,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
