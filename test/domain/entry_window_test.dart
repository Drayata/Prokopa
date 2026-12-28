import 'package:flutter_test/flutter_test.dart';
import 'package:prokopa/core/calendar_date.dart';
import 'package:prokopa/domain/entry_window.dart';

void main() {
  final today = CalendarDate(2026, 12, 24);
  bool Function(int) open(EntryWindow window) =>
      (offset) => window.contains(today.addDays(offset), today: today);

  test('habit dan tidur: hari ini dan kemarin', () {
    for (final window in [EntryWindow.habit, EntryWindow.sleep]) {
      expect([1, 0, -1, -2].map(open(window)), [false, true, true, false]);
    }
  });

  test('jurnal baru: hari ini sampai 7 hari ke belakang', () {
    expect([1, 0, -7, -8].map(open(EntryWindow.newJournal)), [
      false,
      true,
      true,
      false,
    ]);
  });
}
