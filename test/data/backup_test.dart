import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prokopa/core/calendar_date.dart';
import 'package:prokopa/data/backup_format.dart';
import 'package:prokopa/data/backup_repository.dart';
import 'package:prokopa/data/database.dart';
import 'package:prokopa/data/habit_repository.dart';
import 'package:prokopa/data/journal_repository.dart';
import 'package:prokopa/data/settings_repository.dart';
import 'package:prokopa/data/sleep_repository.dart';
import 'package:prokopa/domain/enums.dart';

typedef _Json = Map<String, Object?>;

CalendarDate _dec(int day) => CalendarDate(2026, 12, day);

/// File backup sah berisi satu baris di tiap tabel.
_Json _valid() => {
  'app': 'prokopa',
  'formatVersion': 1,
  'exportedAt': '2026-12-24T07:30:00+07:00',
  'data': <String, Object?>{
    'habits': [
      <String, Object?>{
        'id': 7,
        'name': 'Lari',
        'category': 'sport',
        'target': null,
        'reminderMinutes': 390,
        'sortOrder': 0,
        'createdOn': '2026-12-01',
        'archivedOn': null,
      },
    ],
    'habitSchedules': [
      <String, Object?>{
        'habitId': 7,
        'effectiveFrom': '2026-12-01',
        'weekdays': 21,
      },
    ],
    'habitEntries': [
      <String, Object?>{'habitId': 7, 'date': '2026-12-02', 'loggedAt': 1},
    ],
    'journals': [
      <String, Object?>{
        'date': '2026-12-02',
        'mood': 4,
        'title': 'RAHASIA',
        'body': 'RAHASIA',
        'createdOn': '2026-12-03',
        'createdAt': 1,
        'updatedAt': 2,
      },
    ],
    'sleeps': [
      <String, Object?>{
        'wakeDate': '2026-12-02',
        'bedMinutes': 1380,
        'wakeMinutes': 360,
        'quality': 2,
      },
    ],
    'settings': <String, Object?>{'name': 'Raka', 'onboarding_done': 'true'},
  },
};

_Json _data(_Json file) => file['data']! as _Json;
_Json _row(_Json file, String table) =>
    (_data(file)[table]! as List).first as _Json;
List<int> _bytes(Object? json) => utf8.encode(jsonEncode(json));

void main() {
  late Directory folder;
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 12, 24, 7, 30);
    folder = Directory.systemTemp.createTempSync('prokopa_test');
    addTearDown(() => folder.deleteSync(recursive: true));
  });

  AppDatabase open(String name) {
    Directory('${folder.path}/$name').createSync();
    final db = AppDatabase(
      NativeDatabase(File('${folder.path}/$name/prokopa.sqlite')),
    );
    addTearDown(db.close);
    return db;
  }

  BackupRepository backups(AppDatabase db) => BackupRepository(db, () => now);

  /// Isi mentah semua tabel yang diekspor.
  Future<Map<String, List<_Json>>> dump(AppDatabase db) async => {
    for (final table in [
      'habits',
      'habit_schedules',
      'habit_entries',
      'journals',
      'sleeps',
      'settings',
    ])
      table: [
        for (final row
            in await db
                .customSelect('SELECT * FROM $table ORDER BY 1, 2')
                .get())
          row.data,
      ],
  };

  Future<void> fill(AppDatabase db) async {
    final habits = HabitRepository(db, () => now);
    final journals = JournalRepository(db, () => now);
    now = DateTime(2026, 12, 20, 9);
    final run = await habits.create(
      name: 'Lari',
      category: HabitCategory.sport,
    );
    final guitar = await habits.create(
      name: 'Gitar 🎸',
      category: HabitCategory.hobby,
    );
    final gone = await habits.create(name: 'x', category: HabitCategory.other);
    await habits.delete(gone);
    await habits.setDone(run, _dec(20), done: true);
    await habits.setDone(guitar, _dec(20), done: true);
    await journals.save(_dec(19), (
      mood: null,
      title: 'Susulan',
      body: 'Baris satu\n\n"kutip" \\ 👩‍👩‍👧 é',
    ));
    now = DateTime(2026, 12, 24, 7, 30);
    await habits.update(
      run,
      name: 'Lari',
      category: HabitCategory.sport,
      target: '5 km',
      reminderMinutes: 390,
      weekdays: 21,
    );
    await habits.archive(guitar);
    await journals.save(_dec(24), (mood: Mood.heavy, title: '', body: ''));
    await SleepRepository(db, () => now).save(
      _dec(24),
      bedMinutes: 0,
      wakeMinutes: 1439,
      quality: SleepQuality.restless,
    );
    final settings = SettingsRepository(db);
    await settings.set(SettingKey.name, 'Raka');
    await settings.set(SettingKey.dismissedYesterdayNote, '2026-12-23');
  }

  test('ekspor lalu impor menghasilkan data yang sama', () async {
    final source = open('a');
    await fill(source);
    final file = await backups(source).export();
    expect(file.fileName, 'prokopa-2026-12-24.json');
    await SettingsRepository(source).set(SettingKey.lastExportOn, '2026-12-24');

    final target = open('b');
    await fill(target);
    await HabitRepository(
      target,
      () => now,
    ).create(name: 'Hilang', category: HabitCategory.other);
    await backups(target).restore(file.bytes);
    expect(await dump(target), await dump(source));
    expect((await dump(target))['journals'], hasLength(2));

    // Kembali ke HP yang sama juga tidak mengubah apa pun.
    final before = await dump(source);
    await backups(source).restore(file.bytes);
    expect(await dump(source), before);
  });

  test('bentuk file sesuai SPEC', () async {
    final db = open('a');
    final json =
        jsonDecode(utf8.decode((await backups(db).export()).bytes)) as _Json;
    expect(json.keys, ['app', 'formatVersion', 'exportedAt', 'data']);
    expect(
      json['exportedAt'],
      matches(r'^2026-12-24T07:30:00[+-]\d{2}:\d{2}$'),
    );
    expect(_data(json), {
      'habits': isEmpty,
      'habitSchedules': isEmpty,
      'habitEntries': isEmpty,
      'journals': isEmpty,
      'sleeps': isEmpty,
      'settings': {'last_export_on': '2026-12-24'},
    });
  });

  test('salinan data lama disimpan dan bisa diimpor lagi', () async {
    final db = open('a');
    await fill(db);
    final before = await dump(db);
    await backups(db).restore(_bytes(_valid()));
    expect((await dump(db))['habits']!.single['name'], 'Lari');
    final copy = Directory('${folder.path}/a')
        .listSync()
        .whereType<File>()
        .singleWhere((file) => file.path.endsWith('.json'));
    await backups(db).restore(copy.readAsBytesSync());
    expect(await dump(db), before);
  });

  test('draf jurnal tidak ikut diekspor dan tidak terhapus', () async {
    final db = open('a');
    final journals = JournalRepository(db, () => now);
    await journals.saveDraft(_dec(24), (mood: null, title: 'DRAF', body: ''));
    final file = await backups(db).export();
    expect(utf8.decode(file.bytes), isNot(contains('DRAF')));
    await backups(db).restore(file.bytes);
    expect((await journals.findDraft(_dec(24)))?.title, 'DRAF');
  });

  test('gagal di tengah penulisan mengembalikan data lama', () async {
    final db = open('a');
    await fill(db);
    final before = await dump(db);
    await db.customStatement(
      'CREATE TRIGGER gagal BEFORE INSERT ON sleeps '
      "BEGIN SELECT RAISE(ABORT, 'gagal'); END",
    );
    await expectLater(
      backups(db).restore(_bytes(_valid())),
      throwsA(
        isA<BackupException>().having(
          (error) => '$error',
          'pesan',
          isNot(contains('RAHASIA')),
        ),
      ),
    );
    expect(await dump(db), before);
  });

  group('file ditolak', () {
    test('contoh dasarnya sah', () => decodeBackup(_bytes(_valid())));

    void rejects(String name, Object? file, BackupException expected) => test(
      name,
      () => expect(
        () => decodeBackup(file is List<int> ? file : _bytes(file)),
        throwsA(same(expected)),
      ),
    );

    rejects('bukan JSON', utf8.encode('RAHASIA'), BackupException.unknownFile);
    rejects('bukan teks', [0xff, 0xd8, 0], BackupException.unknownFile);
    rejects('kosong', <int>[], BackupException.unknownFile);
    rejects('JSON lain', ['prokopa'], BackupException.unknownFile);
    rejects(
      'aplikasi lain',
      _valid()..['app'] = 'lain',
      BackupException.unknownFile,
    );
    rejects(
      'versi lebih baru',
      _valid()..['formatVersion'] = 2,
      BackupException.newerVersion,
    );

    void damaged(String name, void Function(_Json file) change) {
      final file = _valid();
      change(file);
      rejects(name, file, BackupException.damaged);
    }

    damaged('versi bukan angka', (f) => f['formatVersion'] = '1');
    damaged('versi nol', (f) => f['formatVersion'] = 0);
    damaged('tanpa waktu ekspor', (f) => f.remove('exportedAt'));
    damaged('tanpa data', (f) => f.remove('data'));
    for (final table in _data(_valid()).keys) {
      damaged('tanpa $table', (f) => _data(f).remove(table));
    }
    damaged('baris bukan objek', (f) => _data(f)['sleeps'] = [1]);

    for (final (table, key, value) in <(String, String, Object?)>[
      ('habits', 'id', 0),
      ('habits', 'id', '7'),
      ('habits', 'name', ''),
      ('habits', 'name', '   '),
      ('habits', 'name', 'x' * 41),
      ('habits', 'category', 'lain'),
      ('habits', 'target', 8),
      ('habits', 'reminderMinutes', 1440),
      ('habits', 'sortOrder', 1.5),
      ('habits', 'createdOn', '2026-02-30'),
      ('habits', 'archivedOn', '24-12-2026'),
      ('habitSchedules', 'habitId', 8),
      ('habitSchedules', 'weekdays', 128),
      ('habitEntries', 'habitId', 8),
      ('habitEntries', 'date', '0001-01-01'),
      ('habitEntries', 'loggedAt', null),
      ('journals', 'mood', 5),
      ('journals', 'mood', -1),
      ('journals', 'title', null),
      ('journals', 'date', null),
      ('sleeps', 'bedMinutes', -1),
      ('sleeps', 'bedMinutes', 360),
      ('sleeps', 'quality', 3),
    ]) {
      damaged('$table.$key = $value', (f) => _row(f, table)[key] = value);
    }
    for (final table in [
      'habits',
      'habitSchedules',
      'habitEntries',
      'journals',
      'sleeps',
    ]) {
      damaged('$table ganda', (f) {
        final rows = _data(f)[table]! as List;
        _data(f)[table] = [...rows, ...rows];
      });
    }
    for (final (key, value) in [
      ('asing', 'x'),
      ('name', 'x' * 21),
      ('name', 1),
      ('last_export_on', 'kemarin'),
    ]) {
      damaged('settings.$key = $value', (f) {
        (_data(f)['settings']! as _Json)[key] = value;
      });
    }
  });
}
