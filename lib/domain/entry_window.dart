import '../core/calendar_date.dart';

/// Batas pengisian susulan, dihitung mundur dari hari ini.
enum EntryWindow {
  habit(1),
  sleep(1),
  newJournal(7);

  const EntryWindow(this.daysBack);

  final int daysBack;

  bool contains(CalendarDate date, {required CalendarDate today}) =>
      !date.isAfter(today) && !date.isBefore(today.addDays(-daysBack));
}
