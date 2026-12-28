import 'package:drift/drift.dart';

import '../core/calendar_date.dart';
import '../core/clock.dart';
import '../domain/entry_window.dart';
import '../domain/enums.dart';
import 'database.dart';

class SleepRepository {
  SleepRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Terbaru lebih dulu.
  Stream<List<Sleep>> watchAll() => (_db.select(
    _db.sleeps,
  )..orderBy([(s) => OrderingTerm.desc(s.wakeDate)])).watch();

  Future<void> save(
    CalendarDate wakeDate, {
    required int bedMinutes,
    required int wakeMinutes,
    required SleepQuality quality,
  }) async {
    final today = CalendarDate.fromDateTime(_clock());
    if (!EntryWindow.sleep.contains(wakeDate, today: today)) {
      throw ArgumentError.value(
        wakeDate,
        'wakeDate',
        'Di luar batas pengisian',
      );
    }
    if (bedMinutes == wakeMinutes) {
      throw ArgumentError('Jam tidur dan bangun tidak boleh sama');
    }
    await _db
        .into(_db.sleeps)
        .insertOnConflictUpdate(
          SleepsCompanion.insert(
            wakeDate: wakeDate,
            bedMinutes: bedMinutes,
            wakeMinutes: wakeMinutes,
            quality: quality,
          ),
        );
  }
}
