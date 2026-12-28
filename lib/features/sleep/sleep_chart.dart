import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/date_format.dart';
import '../../domain/sleep.dart';
import 'sleep_data.dart';

const _height = 254.0;
const _plotTop = 8.0;
const _plotHeight = 220.0;

/// Satu batang per malam. Ketuk atau geser untuk memilih malam.
class SleepChart extends StatelessWidget {
  const SleepChart({
    super.key,
    required this.range,
    required this.selected,
    required this.onSelected,
  });

  final SleepRange range;

  /// Indeks di [SleepRange.nights].
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall!
        .copyWith(color: AppColors.textMuted);
    // Lebih besar dari ini labelnya saling menimpa.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4);
    final axisLabel = TextPainter(
      text: TextSpan(text: '00.00', style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final left = max(44.0, axisLabel.width + 8);
    axisLabel.dispose();
    final count = range.nights.length;

    return SizedBox(
      height: _height,
      child: CustomPaint(
        painter: _ChartPainter(
          range: range,
          selected: selected,
          left: left,
          style: style,
          scaler: scaler,
        ),
        child: Padding(
          padding: EdgeInsets.only(left: left),
          child: LayoutBuilder(
            builder: (context, constraints) {
              void select(Offset position) => onSelected(
                (position.dx / constraints.maxWidth * count).floor().clamp(
                  0,
                  count - 1,
                ),
              );
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: (details) => select(details.localPosition),
                onHorizontalDragStart: (details) =>
                    select(details.localPosition),
                onHorizontalDragUpdate: (details) =>
                    select(details.localPosition),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (index, night) in range.nights.indexed)
                      Expanded(
                        child: Semantics(
                          container: true,
                          button: true,
                          selected: index == selected,
                          label: [
                            formatWeekday(night.wakeDate),
                            if (night.times case (:final bed, :final wake)) ...[
                              '${formatClock(bed)} sampai ${formatClock(wake)}',
                              formatDuration(
                                sleepDuration(bed: bed, wake: wake),
                              ),
                            ] else
                              'belum dicatat',
                          ].join(', '),
                          onTap: () => onSelected(index),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.range,
    required this.selected,
    required this.left,
    required this.style,
    required this.scaler,
  });

  final SleepRange range;
  final int selected;
  final double left;
  final TextStyle style;
  final TextScaler scaler;

  TextPainter _text(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final (:start, :end) = range.axis;
    double y(int minutes) =>
        _plotTop + (minutes - start) / (end - start) * _plotHeight;

    // Paling banyak 8 jarak supaya labelnya tidak menumpuk.
    final step = 120 * ((end - start) / 120 / 8).ceil();
    final grid = Paint()..color = AppColors.chartGrid;
    for (var tick = start; tick <= end; tick += step) {
      final label = _text(formatClock(clockFromNoon(tick)), style);
      label.paint(canvas, Offset(0, y(tick) - label.height / 2));
      canvas.drawLine(Offset(left, y(tick)), Offset(size.width, y(tick)), grid);
    }

    final count = range.nights.length;
    final column = (size.width - left) / count;
    final barWidth = switch (count) {
      <= 3 => 32.0,
      <= 7 => 20.0,
      _ => 6.0,
    };
    for (final (index, night) in range.nights.indexed) {
      final center = left + column * (index + 0.5);
      final isSelected = index == selected;
      if (night.times case final times?) {
        final span = sleepSpan(times);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              center - barWidth / 2,
              y(span.start),
              center + barWidth / 2,
              y(span.end),
            ),
            const Radius.circular(10),
          ),
          Paint()
            ..color = isSelected
                ? AppColors.sleepBarSelected
                : AppColors.sleepBar,
        );
      }

      // Pada 30 hari hanya setiap tanggal kelima yang diberi label.
      if (count > 7 && index % 5 != 4) continue;
      final label = _text(
        count > 7
            ? '${night.wakeDate.day}'
            : formatShortWeekday(night.wakeDate),
        style.copyWith(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? AppColors.text : AppColors.textMuted,
        ),
      );
      label.paint(
        canvas,
        Offset(center - label.width / 2, size.height - label.height),
      );
    }
  }

  @override
  bool shouldRepaint(_ChartPainter oldDelegate) =>
      range != oldDelegate.range ||
      selected != oldDelegate.selected ||
      left != oldDelegate.left ||
      style != oldDelegate.style ||
      scaler != oldDelegate.scaler;
}
