import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prokopa/core/calendar_date.dart';
import 'package:prokopa/data/database.dart';
import 'package:prokopa/data/habit_repository.dart';
import 'package:prokopa/data/journal_repository.dart';
import 'package:prokopa/data/settings_repository.dart';
import 'package:prokopa/data/sleep_repository.dart';
import 'package:prokopa/domain/enums.dart';
import 'package:prokopa/domain/habit_history.dart';

const _monWedFri = 1 | 4 | 16;

CalendarDate _dec(int day) => CalendarDate(2026, 12, day);

void main() {
  late AppDatabase db;
  late DateTime now;
  late HabitRepository habits;
  late JournalRepository journals;
  late SleepRepository sleeps;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    now = DateTime(2026, 12, 24, 9);
    habits = HabitRepository(db, () => now);
    journals = JournalRepository(db, () => now);
    sleeps = SleepRepository(db, () => now);
  });

  void setDay(int day) => now = DateTime(2026, 12, day, 9);

  Future<HabitWithHistory> only() async =>
      (await habits.watchAll().first).single;

  Future<int> createHabit([String name = 'Meditasi']) =>
      habits.create(name: name, category: HabitCategory.mind);

  Future<void> changeSchedule(int id, int weekdays) => habits.update(
    id,
    name: 'Meditasi',
    category: HabitCategory.mind,
    target: null,
    reminderMinutes: null,
    weekdays: weekdays,
  );

  Future<int> count(String table) async =>
      (await db.customSelect('SELECT count(*) AS n FROM $table').getSingle())
          .read<int>('n');

  group('habit', () {
    test('habit baru berlaku setiap hari mulai hari ini', () async {
      await createHabit('  Meditasi  ');
      await createHabit('Olahraga');
      final all = await habits.watchAll().first;
      expect(all.map((h) => h.habit.name), ['Meditasi', 'Olahraga']);
      expect(all.map((h) => h.habit.sortOrder), [0, 1]);
      final (:habit, :history) = all.first;
      expect(habit.createdOn, _dec(24));
      expect((habit.target, habit.reminderMinutes), (null, null));
      expect(history.weekdaysOn(_dec(23)), isNull);
      expect(history.weekdaysOn(_dec(24)), everyDay);
    });

    test('nama harus 1 sampai 40 huruf', () async {
      await expectLater(createHabit('   '), throwsArgumentError);
      await expectLater(createHabit('a' * 41), throwsArgumentError);
      await createHabit('a' * 40);
      expect(await count('habits'), 1);
    });

    test('centang hanya untuk hari ini dan kemarin', () async {
      setDay(20);
      final id = await createHabit();
      setDay(24);
      for (final day in [22, 25]) {
        for (final done in [true, false]) {
          await expectLater(
            habits.setDone(id, _dec(day), done: done),
            throwsArgumentError,
          );
        }
      }
      await habits.setDone(id, _dec(23), done: true);
      await habits.setDone(id, _dec(24), done: true);
      await habits.setDone(id, _dec(24), done: true);
      expect((await only()).history.doneDates, {_dec(23), _dec(24)});
      await habits.setDone(id, _dec(24), done: false);
      expect((await only()).history.doneDates, {_dec(23)});
    });

    test('tidak bisa mencentang tanggal sebelum habit dibuat', () async {
      final id = await createHabit();
      await expectLater(
        habits.setDone(id, _dec(23), done: true),
        throwsArgumentError,
      );
    });

    test('mengubah jadwal tidak mengubah riwayat', () async {
      setDay(1);
      final id = await createHabit();
      setDay(24);
      await changeSchedule(id, _monWedFri);
      await changeSchedule(id, 8);
      final history = (await only()).history;
      expect(history.weekdaysOn(_dec(23)), everyDay);
      expect(history.weekdaysOn(_dec(24)), 8);
      expect(await count('habit_schedules'), 2);
    });

    test('menyimpan edit tanpa mengubah jadwal tidak menambah baris', () async {
      setDay(1);
      final id = await createHabit();
      setDay(24);
      await habits.update(
        id,
        name: 'Baca',
        category: HabitCategory.study,
        target: '  ',
        reminderMinutes: 450,
        weekdays: everyDay,
      );
      final habit = (await only()).habit;
      expect((habit.name, habit.category), ('Baca', HabitCategory.study));
      expect((habit.target, habit.reminderMinutes), (null, 450));
      expect(await count('habit_schedules'), 1);
    });

    test('jadwal tanpa hari ditolak dan edit lain ikut batal', () async {
      final id = await createHabit();
      await expectLater(changeSchedule(id, 0), throwsRangeError);
      await expectLater(
        habits.update(
          id,
          name: 'Baru',
          category: HabitCategory.other,
          target: null,
          reminderMinutes: 1440,
          weekdays: _monWedFri,
        ),
        throwsA(isA<SqliteException>()),
      );
      expect((await only()).habit.name, 'Meditasi');
    });

    test('arsip lalu pulihkan: streak tidak putus, jadwal kembali', () async {
      setDay(1);
      final id = await createHabit();
      await changeSchedule(id, _monWedFri);
      for (final day in [2, 4, 7, 9]) {
        setDay(day);
        await habits.setDone(id, _dec(day), done: true);
      }
      setDay(11);
      await habits.archive(id);
      var record = await only();
      expect(record.habit.archivedOn, _dec(11));
      expect(record.history.weekdaysOn(_dec(10)), _monWedFri);
      expect(record.history.weekdaysOn(_dec(11)), 0);
      await expectLater(changeSchedule(id, everyDay), throwsStateError);

      setDay(23);
      await habits.restore(id);
      await habits.setDone(id, _dec(23), done: true);
      setDay(24);
      record = await only();
      expect(record.habit.archivedOn, isNull);
      expect(record.history.weekdaysOn(_dec(23)), _monWedFri);
      expect(record.history.weekdaysOn(_dec(22)), 0);
      expect(record.history.streak(reference: _dec(24), today: _dec(24)), 5);
    });

    test('arsip di hari pembuatan pulih menjadi setiap hari', () async {
      final id = await createHabit();
      await habits.archive(id);
      await habits.restore(id);
      expect((await only()).history.weekdaysOn(_dec(24)), everyDay);
    });

    test('hapus permanen membersihkan jadwal dan catatan', () async {
      final id = await createHabit();
      await habits.setDone(id, _dec(24), done: true);
      await habits.delete(id);
      for (final table in ['habits', 'habit_schedules', 'habit_entries']) {
        expect(await count(table), 0);
      }
    });

    test('centang bertahan setelah aplikasi ditutup', () async {
      final folder = Directory.systemTemp.createTempSync('prokopa_test');
      addTearDown(() => folder.deleteSync(recursive: true));
      final file = File('${folder.path}/prokopa.sqlite');

      final first = AppDatabase(NativeDatabase(file));
      final repository = HabitRepository(first, () => now);
      final id = await repository.create(
        name: 'Meditasi',
        category: HabitCategory.mind,
      );
      await repository.setDone(id, _dec(24), done: true);
      await first.close();

      final second = AppDatabase(NativeDatabase(file));
      addTearDown(second.close);
      final all = await HabitRepository(second, () => now).watchAll().first;
      expect(all.single.history.doneDates, {_dec(24)});
    });

    test('daftar ikut berubah setelah dicentang', () async {
      final id = await createHabit();
      final done = habits.watchAll().map(
        (all) => all.single.history.isDone(_dec(24)),
      );
      final expectation = expectLater(done, emitsInOrder([false, true]));
      await pumpEventQueue();
      await habits.setDone(id, _dec(24), done: true);
      await expectation;
    });

    test('urutan baru tidak menggeser habit yang tidak tampil', () async {
      final ids = [
        for (final name in ['A', 'B', 'C', 'D']) await createHabit(name),
      ];
      Future<List<String>> names() async => [
        for (final item in await habits.watchAll().first) item.habit.name,
      ];
      // B tidak tampil. D dipindah ke paling atas.
      await habits.reorder([ids[3], ids[0], ids[2]]);
      expect(await names(), ['D', 'B', 'A', 'C']);
      await createHabit('E');
      expect(await names(), ['D', 'B', 'A', 'C', 'E']);
      await expectLater(habits.reorder([ids[0], ids[0]]), throwsArgumentError);
      await expectLater(habits.reorder([ids[0], 99]), throwsArgumentError);
      expect(await names(), ['D', 'B', 'A', 'C', 'E']);
    });
  });

  group('jurnal', () {
    Future<void> save(
      int day, {
      Mood? mood,
      String title = '',
      String b = '',
    }) => journals.save(_dec(day), (mood: mood, title: title, body: b));

    test('jurnal baru sampai 7 hari ke belakang', () async {
      await save(24, b: 'hari ini');
      await save(17, mood: Mood.heavy);
      for (final day in [16, 25]) {
        await expectLater(save(day, b: 'x'), throwsArgumentError);
      }
      final all = await journals.watchAll().first;
      expect(all.map((j) => j.date), [_dec(24), _dec(17)]);
      expect(all.last.createdOn, _dec(24));
      expect(all.last.mood, Mood.heavy);
    });

    test('jurnal lama tetap bisa diedit tanpa mengubah asalnya', () async {
      setDay(1);
      await save(1, title: 'Lama');
      final before = (await journals.watchAll().first).single;
      setDay(24);
      await save(1, title: 'Baru', mood: Mood.good);
      final after = (await journals.watchAll().first).single;
      expect((after.title, after.mood), ('Baru', Mood.good));
      expect(after.createdOn, before.createdOn);
      expect(after.createdAt, before.createdAt);
      expect(after.updatedAt, greaterThan(before.updatedAt));
    });

    test('jurnal kosong ditolak', () async {
      await expectLater(save(24, title: ' ', b: '\n'), throwsArgumentError);
    });

    test(
      'draf tersimpan per tanggal dan hilang saat jurnal disimpan',
      () async {
        await journals.saveDraft(_dec(24), (mood: null, title: 'a', body: ''));
        await journals.saveDraft(_dec(24), (mood: null, title: 'b', body: ''));
        await journals.saveDraft(_dec(20), (
          mood: Mood.good,
          title: '',
          body: '',
        ));
        await save(24, title: 'b');
        expect(await journals.findDraft(_dec(24)), isNull);
        expect((await journals.findDraft(_dec(20)))?.mood, Mood.good);
        expect(await journals.watchAll().first, hasLength(1));
      },
    );

    test('draf tidak hilang kalau jurnal gagal disimpan', () async {
      await journals.saveDraft(_dec(16), (mood: null, title: 'a', body: ''));
      await expectLater(save(16, title: 'a'), throwsArgumentError);
      expect((await journals.findDraft(_dec(16)))?.title, 'a');
    });

    test('isi jurnal tidak muncul di pesan error', () async {
      await db.customStatement(
        'CREATE TRIGGER fail BEFORE INSERT ON journals '
        "BEGIN SELECT RAISE(ABORT, 'gagal'); END",
      );
      await expectLater(
        save(24, title: 'rahasia', b: 'rahasia'),
        throwsA(
          isA<JournalSaveException>().having(
            (e) => '$e',
            'pesan',
            isNot(contains('rahasia')),
          ),
        ),
      );
    });
  });

  group('tidur', () {
    Future<void> save(int day, {int bed = 1420, int wake = 370}) => sleeps.save(
      _dec(day),
      bedMinutes: bed,
      wakeMinutes: wake,
      quality: SleepQuality.sound,
    );

    test('hanya hari ini dan kemarin, satu catatan per tanggal', () async {
      await save(23);
      await save(24);
      await save(24, wake: 400);
      for (final day in [22, 25]) {
        await expectLater(save(day), throwsArgumentError);
      }
      final all = await sleeps.watchAll().first;
      expect(all.map((s) => (s.wakeDate, s.wakeMinutes)), [
        (_dec(24), 400),
        (_dec(23), 370),
      ]);
      expect(all.first.quality, SleepQuality.sound);
    });

    test('jam tidur dan bangun harus berbeda', () async {
      await expectLater(save(24, bed: 60, wake: 60), throwsArgumentError);
    });
  });

  test('skema versi 1 naik tanpa kehilangan data', () async {
    final folder = Directory.systemTemp.createTempSync('prokopa_test');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/prokopa.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    await HabitRepository(
      old,
      () => now,
    ).create(name: 'Meditasi', category: HabitCategory.mind);
    await JournalRepository(
      old,
      () => now,
    ).save(_dec(24), (mood: null, title: 'Lama', body: ''));
    // Kembalikan ke bentuk versi 1, yang belum punya tabel draf.
    await old.customStatement('DROP TABLE journal_drafts');
    await old.customStatement('PRAGMA user_version = 1');
    await old.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final repository = JournalRepository(upgraded, () => now);
    await repository.saveDraft(_dec(23), (mood: null, title: 'x', body: ''));
    expect((await repository.findDraft(_dec(23)))?.title, 'x');
    expect((await repository.find(_dec(24)))?.title, 'Lama');
    expect(
      await HabitRepository(upgraded, () => now).watchAll().first,
      hasLength(1),
    );
  });

  test('pengaturan disimpan dan ditimpa', () async {
    final settings = SettingsRepository(db);
    expect(await settings.watch(SettingKey.name).first, isNull);
    await settings.set(SettingKey.name, 'Raka');
    await settings.set(SettingKey.name, 'Rara');
    expect(await settings.watch(SettingKey.name).first, 'Rara');
  });

  test('batas nilai dan rujukan juga dijaga database', () async {
    for (final statement in [
      "INSERT INTO habits (name, category, sort_order, created_on) VALUES ('  ', 'mind', 0, '2026-12-24')",
      "INSERT INTO habit_entries VALUES (99, '2026-12-24', 0)",
      "INSERT INTO sleeps VALUES ('2026-12-24', 60, 60, 1)",
      "INSERT INTO sleeps VALUES ('2026-12-24', 60, 400, 3)",
      "INSERT INTO journals VALUES ('2026-12-24', 5, '', '', '2026-12-24', 0, 0)",
    ]) {
      await expectLater(
        db.customStatement(statement),
        throwsA(isA<SqliteException>()),
        reason: statement,
      );
    }
  });
}
