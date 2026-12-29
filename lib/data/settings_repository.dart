import 'database.dart';

/// Dihitung per kode Unicode, sama seperti nama habit.
const userNameMaxLength = 20;

enum SettingKey {
  name('name'),
  onboardingDone('onboarding_done'),
  lastExportOn('last_export_on'),
  dismissedYesterdayNote('dismissed_yesterday_note');

  const SettingKey(this.column);

  final String column;

  static final byColumn = {for (final key in values) key.column: key};
}

class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  Stream<String?> watch(SettingKey key) =>
      (_db.select(_db.settings)..where((s) => s.key.equals(key.column)))
          .map((row) => row.value)
          .watchSingleOrNull();

  /// True kalau layar Mulai belum dilewati dan HP ini belum punya data apa pun.
  Future<bool> isFirstRun() => _db
      .customSelect(
        'SELECT NOT EXISTS (SELECT 1 FROM settings) '
        'AND NOT EXISTS (SELECT 1 FROM habits) '
        'AND NOT EXISTS (SELECT 1 FROM journals) '
        'AND NOT EXISTS (SELECT 1 FROM sleeps) AS first_run',
      )
      .map((row) => row.read<bool>('first_run'))
      .getSingle();

  Future<void> set(SettingKey key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(Setting(key: key.column, value: value));
}
