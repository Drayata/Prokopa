import 'package:drift/drift.dart';

import '../core/calendar_date.dart';
import '../core/clock.dart';
import '../domain/entry_window.dart';
import '../domain/enums.dart';
import 'database.dart';

/// Sengaja tidak membawa penyebab aslinya: pesan SQLite memuat isi jurnal.
class JournalSaveException implements Exception {
  const JournalSaveException();

  @override
  String toString() => 'Jurnal gagal disimpan';
}

class JournalRepository {
  JournalRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Terbaru lebih dulu.
  Stream<List<Journal>> watchAll() => (_db.select(
    _db.journals,
  )..orderBy([(j) => OrderingTerm.desc(j.date)])).watch();

  /// Membuat jurnal, atau mengubahnya kalau tanggal itu sudah punya jurnal.
  Future<void> save(
    CalendarDate date, {
    required Mood? mood,
    required String title,
    required String body,
  }) async {
    if (mood == null && title.trim().isEmpty && body.trim().isEmpty) {
      throw ArgumentError('Jurnal kosong');
    }
    final now = _clock();
    final today = CalendarDate.fromDateTime(now);
    final changes = JournalsCompanion(
      mood: Value(mood),
      title: Value(title),
      body: Value(body),
      updatedAt: Value(now.millisecondsSinceEpoch),
    );
    try {
      await _db.transaction(() async {
        final updated = await (_db.update(
          _db.journals,
        )..where((j) => j.date.equalsValue(date))).write(changes);
        if (updated > 0) return;
        if (!EntryWindow.newJournal.contains(date, today: today)) {
          throw ArgumentError.value(date, 'date', 'Di luar batas pengisian');
        }
        await _db
            .into(_db.journals)
            .insert(
              changes.copyWith(
                date: Value(date),
                createdOn: Value(today),
                createdAt: Value(now.millisecondsSinceEpoch),
              ),
            );
      });
    } on Exception {
      throw const JournalSaveException();
    }
  }
}
