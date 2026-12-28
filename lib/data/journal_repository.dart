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

/// Isi yang ditulis pengguna, tanpa tanggal dan waktu.
typedef JournalContent = ({Mood? mood, String title, String body});

const emptyJournal = (mood: null, title: '', body: '');

extension JournalContentCheck on JournalContent {
  bool get isEmpty =>
      mood == null && title.trim().isEmpty && body.trim().isEmpty;
}

class JournalRepository {
  JournalRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Terbaru lebih dulu.
  Stream<List<Journal>> watchAll() => (_db.select(
    _db.journals,
  )..orderBy([(j) => OrderingTerm.desc(j.date)])).watch();

  Future<Journal?> find(CalendarDate date) => (_db.select(
    _db.journals,
  )..where((j) => j.date.equalsValue(date))).getSingleOrNull();

  Stream<List<JournalDraft>> watchDrafts() => (_db.select(
    _db.journalDrafts,
  )..orderBy([(d) => OrderingTerm.desc(d.date)])).watch();

  Future<JournalDraft?> findDraft(CalendarDate date) => (_db.select(
    _db.journalDrafts,
  )..where((d) => d.date.equalsValue(date))).getSingleOrNull();

  Future<void> saveDraft(CalendarDate date, JournalContent content) async {
    try {
      await _db
          .into(_db.journalDrafts)
          .insertOnConflictUpdate(
            JournalDraft(
              date: date,
              mood: content.mood,
              title: content.title,
              body: content.body,
            ),
          );
    } on Exception {
      throw const JournalSaveException();
    }
  }

  Future<void> deleteDraft(CalendarDate date) => (_db.delete(
    _db.journalDrafts,
  )..where((d) => d.date.equalsValue(date))).go();

  /// Membuat jurnal, atau mengubahnya kalau tanggal itu sudah punya jurnal.
  /// Draf tanggal itu ikut dihapus.
  Future<void> save(CalendarDate date, JournalContent content) async {
    if (content.isEmpty) {
      throw ArgumentError('Jurnal kosong');
    }
    final now = _clock();
    final today = CalendarDate.fromDateTime(now);
    final changes = JournalsCompanion(
      mood: Value(content.mood),
      title: Value(content.title),
      body: Value(content.body),
      updatedAt: Value(now.millisecondsSinceEpoch),
    );
    try {
      await _db.transaction(() async {
        await deleteDraft(date);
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
