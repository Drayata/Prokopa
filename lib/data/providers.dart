import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import 'backup_files.dart';
import 'backup_repository.dart';
import 'database.dart';
import 'habit_repository.dart';
import 'journal_repository.dart';
import 'settings_repository.dart';
import 'sleep_repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final habitRepositoryProvider = Provider(
  (ref) =>
      HabitRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final journalRepositoryProvider = Provider(
  (ref) =>
      JournalRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final sleepRepositoryProvider = Provider(
  (ref) =>
      SleepRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final backupRepositoryProvider = Provider(
  (ref) =>
      BackupRepository(ref.watch(databaseProvider), ref.watch(clockProvider)),
);

final backupFilesProvider = Provider((ref) => const BackupFiles());

final habitsProvider = StreamProvider(
  (ref) => ref.watch(habitRepositoryProvider).watchAll(),
);

final journalsProvider = StreamProvider(
  (ref) => ref.watch(journalRepositoryProvider).watchAll(),
);

final journalDraftsProvider = StreamProvider(
  (ref) => ref.watch(journalRepositoryProvider).watchDrafts(),
);

final sleepsProvider = StreamProvider(
  (ref) => ref.watch(sleepRepositoryProvider).watchAll(),
);

final settingProvider = StreamProvider.family<String?, SettingKey>(
  (ref, key) => ref.watch(settingsRepositoryProvider).watch(key),
);
