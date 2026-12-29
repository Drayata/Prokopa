import 'dart:io';

import 'package:drift/drift.dart';

import '../core/calendar_date.dart';
import '../core/clock.dart';
import 'backup_format.dart';
import 'database.dart';
import 'settings_repository.dart';

class BackupRepository {
  BackupRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Tanggal ekspor hari ini sudah ikut tertulis di dalam file, supaya sama
  /// dengan isi HP setelah ekspornya dicatat.
  Future<({String fileName, Uint8List bytes})> export() async {
    final now = _clock();
    final today = CalendarDate.fromDateTime(now);
    final data = await _db.transaction(_read);
    data.settings[SettingKey.lastExportOn] = '$today';
    return (
      fileName: 'prokopa-$today.json',
      bytes: encodeBackup(data, exportedAt: now),
    );
  }

  /// Mengganti semua data dengan isi file. Kalau melempar [BackupException],
  /// data lama tidak berubah. Draf jurnal dibiarkan.
  ///
  /// True kalau isi file punya pengingat yang aktif.
  Future<bool> restore(List<int> bytes) async {
    final data = decodeBackup(bytes);
    try {
      await _db.transaction(() async {
        await _keepCopy();
        for (final table in <TableInfo<Table, dynamic>>[
          _db.habitEntries,
          _db.habitSchedules,
          _db.habits,
          _db.journals,
          _db.sleeps,
          _db.settings,
        ]) {
          await _db.delete(table).go();
        }
        await _db.batch(
          (batch) => batch
            ..insertAll(_db.habits, data.habits)
            ..insertAll(_db.habitSchedules, data.schedules)
            ..insertAll(_db.habitEntries, data.entries)
            ..insertAll(_db.journals, data.journals)
            ..insertAll(_db.sleeps, data.sleeps)
            ..insertAll(_db.settings, [
              for (final MapEntry(:key, :value) in data.settings.entries)
                Setting(key: key.column, value: value),
            ]),
        );
      });
    } on Exception {
      // Pesan SQLite memuat isi jurnal, jadi penyebabnya tidak diteruskan.
      throw BackupException.restoreFailed;
    }
    return data.habits.any(
      (habit) => habit.reminderMinutes != null && habit.archivedOn == null,
    );
  }

  Future<BackupData> _read() async => (
    habits: await _db.select(_db.habits).get(),
    schedules: await _db.select(_db.habitSchedules).get(),
    entries: await _db.select(_db.habitEntries).get(),
    journals: await _db.select(_db.journals).get(),
    sleeps: await _db.select(_db.sleeps).get(),
    settings: {
      for (final row in await _db.select(_db.settings).get())
        SettingKey.byColumn[row.key]!: row.value,
    },
  );

  /// Salinan data lama di folder database, satu file per impor.
  Future<void> _keepCopy() async {
    final now = _clock();
    final database = await _db
        .customSelect(
          "SELECT file FROM pragma_database_list WHERE name = 'main'",
        )
        .getSingle();
    final folder = File(database.read<String>('file')).parent.path;
    File('$folder/prokopa-sebelum-impor-${now.millisecondsSinceEpoch}.json')
        .writeAsBytesSync(
          encodeBackup(await _read(), exportedAt: now),
          flush: true,
        );
  }
}
