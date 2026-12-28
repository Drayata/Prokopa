import 'dart:convert';
import 'dart:typed_data';

import '../core/calendar_date.dart';
import '../domain/enums.dart';
import '../domain/habit_history.dart';
import 'database.dart';
import 'settings_repository.dart';

const _app = 'prokopa';
const _formatVersion = 1;

/// Pesannya aman ditampilkan: tidak pernah memuat isi file.
class BackupException implements Exception {
  const BackupException(this.message);

  static const unknownFile = BackupException(
    'File ini bukan backup Prokopa. Datamu tidak berubah.',
  );
  static const newerVersion = BackupException(
    'Backup ini dibuat oleh Prokopa yang lebih baru. Perbarui aplikasinya '
    'dulu. Datamu tidak berubah.',
  );
  static const damaged = BackupException(
    'Isi file backup ini rusak. Datamu tidak berubah.',
  );
  static const restoreFailed = BackupException(
    'Impor gagal. Datamu tidak berubah.',
  );

  final String message;

  @override
  String toString() => message;
}

typedef BackupData = ({
  List<Habit> habits,
  List<HabitSchedule> schedules,
  List<HabitEntry> entries,
  List<Journal> journals,
  List<Sleep> sleeps,
  Map<SettingKey, String> settings,
});

Uint8List encodeBackup(BackupData data, {required DateTime exportedAt}) =>
    utf8.encode(
      jsonEncode({
        'app': _app,
        'formatVersion': _formatVersion,
        'exportedAt': _formatWithOffset(exportedAt),
        'data': {
          'habits': [
            for (final habit in data.habits)
              {
                'id': habit.id,
                'name': habit.name,
                'category': habit.category.name,
                'target': habit.target,
                'reminderMinutes': habit.reminderMinutes,
                'sortOrder': habit.sortOrder,
                'createdOn': '${habit.createdOn}',
                'archivedOn': habit.archivedOn?.toString(),
              },
          ],
          'habitSchedules': [
            for (final schedule in data.schedules)
              {
                'habitId': schedule.habitId,
                'effectiveFrom': '${schedule.effectiveFrom}',
                'weekdays': schedule.weekdays,
              },
          ],
          'habitEntries': [
            for (final entry in data.entries)
              {
                'habitId': entry.habitId,
                'date': '${entry.date}',
                'loggedAt': entry.loggedAt,
              },
          ],
          'journals': [
            for (final journal in data.journals)
              {
                'date': '${journal.date}',
                'mood': journal.mood?.index,
                'title': journal.title,
                'body': journal.body,
                'createdOn': '${journal.createdOn}',
                'createdAt': journal.createdAt,
                'updatedAt': journal.updatedAt,
              },
          ],
          'sleeps': [
            for (final sleep in data.sleeps)
              {
                'wakeDate': '${sleep.wakeDate}',
                'bedMinutes': sleep.bedMinutes,
                'wakeMinutes': sleep.wakeMinutes,
                'quality': sleep.quality.index,
              },
          ],
          'settings': {
            for (final MapEntry(:key, :value) in data.settings.entries)
              key.column: value,
          },
        },
      }),
    );

/// Memeriksa seluruh isi file. Melempar [BackupException] kalau ada satu saja
/// yang tidak sesuai.
BackupData decodeBackup(List<int> bytes) {
  final Object? root;
  try {
    root = jsonDecode(utf8.decode(bytes));
  } on FormatException {
    // FormatException aslinya membawa isi file, jadi tidak diteruskan.
    throw BackupException.unknownFile;
  }
  if (root is! Map<String, Object?> || root['app'] != _app) {
    throw BackupException.unknownFile;
  }
  final version = root['formatVersion'];
  if (version is int && version > _formatVersion) {
    throw BackupException.newerVersion;
  }
  try {
    _check(version == _formatVersion);
    _check(DateTime.tryParse(_Row(root).get('exportedAt')) != null);
    return _decodeData(_Row(root).get('data'));
  } on FormatException {
    throw BackupException.damaged;
  }
}

BackupData _decodeData(Map<String, Object?> data) {
  final source = _Row(data);
  final habits = [
    for (final row in source.rows('habits'))
      Habit(
        id: row.integer('id', min: 1),
        name: row.text('name', maxLength: habitNameMaxLength),
        category: _checkNotNull(
          HabitCategory.values.asNameMap()[row.get<String>('category')],
        ),
        target: row.get('target'),
        reminderMinutes: row.get<int?>('reminderMinutes') == null
            ? null
            : row.integer('reminderMinutes', max: 1439),
        sortOrder: row.integer('sortOrder'),
        createdOn: row.date('createdOn'),
        archivedOn: row.get<String?>('archivedOn') == null
            ? null
            : row.date('archivedOn'),
      ),
  ];
  final schedules = [
    for (final row in source.rows('habitSchedules'))
      HabitSchedule(
        habitId: row.integer('habitId'),
        effectiveFrom: row.date('effectiveFrom'),
        weekdays: row.integer('weekdays', max: everyDay),
      ),
  ];
  final entries = [
    for (final row in source.rows('habitEntries'))
      HabitEntry(
        habitId: row.integer('habitId'),
        date: row.date('date'),
        loggedAt: row.integer('loggedAt'),
      ),
  ];
  final journals = [
    for (final row in source.rows('journals'))
      Journal(
        date: row.date('date'),
        mood: row.get<int?>('mood') == null
            ? null
            : Mood.values[row.integer('mood', max: Mood.values.length - 1)],
        title: row.get('title'),
        body: row.get('body'),
        createdOn: row.date('createdOn'),
        createdAt: row.integer('createdAt'),
        updatedAt: row.integer('updatedAt'),
      ),
  ];
  final sleeps = [
    for (final row in source.rows('sleeps'))
      Sleep(
        wakeDate: row.date('wakeDate'),
        bedMinutes: row.integer('bedMinutes', max: 1439),
        wakeMinutes: row.integer('wakeMinutes', max: 1439),
        quality:
            SleepQuality.values[row.integer(
              'quality',
              max: SleepQuality.values.length - 1,
            )],
      ),
  ];
  final settings = _Row(source.get('settings'));

  final habitIds = {for (final habit in habits) habit.id};
  _check(habitIds.length == habits.length);
  _check(schedules.every((s) => habitIds.contains(s.habitId)));
  _check(entries.every((e) => habitIds.contains(e.habitId)));
  _checkUnique(schedules.map((s) => (s.habitId, s.effectiveFrom)));
  _checkUnique(entries.map((e) => (e.habitId, e.date)));
  _checkUnique(journals.map((j) => j.date));
  _checkUnique(sleeps.map((s) => s.wakeDate));
  _check(sleeps.every((s) => s.bedMinutes != s.wakeMinutes));

  return (
    habits: habits,
    schedules: schedules,
    entries: entries,
    journals: journals,
    sleeps: sleeps,
    settings: {
      for (final column in settings.fields.keys)
        _checkNotNull(SettingKey.byColumn[column]): _setting(settings, column),
    },
  );
}

String _setting(_Row settings, String column) =>
    switch (SettingKey.byColumn[column]) {
      SettingKey.name => settings.text(column, maxLength: userNameMaxLength),
      SettingKey.lastExportOn ||
      SettingKey.dismissedYesterdayNote => '${settings.date(column)}',
      _ => settings.get(column),
    };

/// Satu objek JSON. Pembacanya melempar [FormatException] tanpa isi file.
extension type _Row(Map<String, Object?> fields) {
  T get<T>(String key) {
    final value = fields[key];
    if (value is T) return value;
    throw FormatException('Tipe $key salah');
  }

  List<_Row> rows(String key) => [
    for (final item in get<List<Object?>>(key))
      if (item is Map<String, Object?>)
        _Row(item)
      else
        throw FormatException('Isi $key salah'),
  ];

  // Batas atas bawaannya bilangan bulat terbesar yang aman di JSON.
  int integer(String key, {int min = 0, int max = 9007199254740991}) {
    final value = get<int>(key);
    _check(value >= min && value <= max);
    return value;
  }

  /// Sudah dirapikan dan tidak kosong, sama seperti yang disimpan aplikasi.
  String text(String key, {required int maxLength}) {
    final value = get<String>(key);
    _check(value.isNotEmpty && value.trim() == value);
    _check(value.runes.length <= maxLength);
    return value;
  }

  CalendarDate date(String key) {
    final value = CalendarDate.parse(get(key));
    // Tanggal yang terlalu tua membuat hitungan streak berjalan sangat lama.
    _check(value.year >= 1970);
    return value;
  }
}

void _check(bool isValid) {
  if (!isValid) throw const FormatException('Nilai tidak sesuai');
}

T _checkNotNull<T extends Object>(T? value) {
  _check(value != null);
  return value!;
}

void _checkUnique(Iterable<Object> keys) =>
    _check(keys.toSet().length == keys.length);

/// ISO 8601 dengan selisih zona waktu, misalnya "2026-12-24T07:30:00+07:00".
String _formatWithOffset(DateTime time) {
  final offset = time.timeZoneOffset;
  String two(int value) => value.toString().padLeft(2, '0');
  return '${time.toIso8601String().substring(0, 19)}'
      '${offset.isNegative ? '-' : '+'}'
      '${two(offset.inHours.abs())}:${two(offset.inMinutes.abs() % 60)}';
}
