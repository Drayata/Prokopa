import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/calendar_date.dart';
import '../../core/date_format.dart';
import '../../domain/entry_window.dart';

/// Delapan hari terakhir. Titik kuning menandai tanggal yang sudah ditulis.
class DraftDatePicker extends StatelessWidget {
  const DraftDatePicker({
    super.key,
    required this.today,
    required this.selected,
    required this.written,
    required this.onSelected,
    required this.onWritten,
  });

  final CalendarDate today;
  final CalendarDate selected;
  final Set<CalendarDate> written;
  final ValueChanged<CalendarDate> onSelected;
  final ValueChanged<CalendarDate> onWritten;

  @override
  Widget build(BuildContext context) {
    final days = [
      for (var back = EntryWindow.newJournal.daysBack; back >= 0; back--)
        today.addDays(-back),
    ];
    // Tepi menyempit supaya kedelapan tanggal tetap selebar 44.
    final free = (MediaQuery.sizeOf(context).width - 2 - days.length * 44) / 2;
    final margin = (free * 0.75).clamp(0.0, 20.0);
    final padding = (free - margin).clamp(0.0, 8.0);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: margin),
      padding: EdgeInsets.symmetric(horizontal: padding, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.sheet,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.sheetBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x80000000),
            offset: Offset(0, 16),
            blurRadius: 36,
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Row(
          children: [
            for (final day in days)
              Expanded(
                child: _Day(
                  date: day,
                  isSelected: day == selected,
                  isWritten: written.contains(day),
                  onTap: () =>
                      written.contains(day) ? onWritten(day) : onSelected(day),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.date,
    required this.isSelected,
    required this.isWritten,
    required this.onTap,
  });

  final CalendarDate date;
  final bool isSelected;
  final bool isWritten;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = isSelected
        ? AppColors.onJournal
        : isWritten
        ? AppColors.textMuted
        : AppColors.text;
    return Semantics(
      label: [formatWeekday(date), if (isWritten) 'sudah ditulis'].join(', '),
      button: true,
      selected: isSelected,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.field),
        onTap: onTap,
        child: Container(
          height: 66,
          margin: const EdgeInsets.symmetric(horizontal: 1),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.journal : null,
            borderRadius: BorderRadius.circular(AppRadius.field),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              spacing: 2,
              children: [
                Text(
                  formatShortWeekday(date),
                  style: text.labelSmall!.copyWith(
                    height: 15 / 12,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
                Text(
                  '${date.day}',
                  style: text.bodyLarge!.copyWith(
                    height: 21 / 17,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                SizedBox.square(
                  dimension: 6,
                  child: isWritten
                      ? const DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.journal,
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
