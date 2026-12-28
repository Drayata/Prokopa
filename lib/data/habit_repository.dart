import 'package:drift/drift.dart';

import '../core/calendar_date.dart';
import '../core/clock.dart';
import '../domain/entry_window.dart';
import '../domain/enums.dart';
import '../domain/habit_history.dart';
import 'database.dart';

typedef HabitWithHistory = ({Habit habit, HabitHistory history});

class HabitRepository {
  HabitRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  CalendarDate get _today => CalendarDate.fromDateTime(_clock());

  /// Semua habit termasuk yang diarsipkan, sesuai urutan pengguna.
  Stream<List<HabitWithHistory>> watchAll() => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.habits, _db.habitSchedules, _db.habitEntries},
      )
      .watch()
      .asyncMap((_) => _loadAll());

  // shortcut: memuat seluruh riwayat tiap kali ada perubahan, batasi per
  // rentang tanggal kalau daftar mulai terasa lambat.
  Future<List<HabitWithHistory>> _loadAll() => _db.transaction(() async {
    final habits = await _sorted();
    final schedules = <int, Map<CalendarDate, int>>{};
    for (final row in await _db.select(_db.habitSchedules).get()) {
      (schedules[row.habitId] ??= {})[row.effectiveFrom] = row.weekdays;
    }
    final doneDates = <int, Set<CalendarDate>>{};
    for (final row in await _db.select(_db.habitEntries).get()) {
      (doneDates[row.habitId] ??= {}).add(row.date);
    }
    return [
      for (final habit in habits)
        (
          habit: habit,
          history: HabitHistory(
            schedules: schedules[habit.id] ?? {},
            doneDates: doneDates[habit.id] ?? {},
          ),
        ),
    ];
  });

  // `id` menentukan urutan kalau file impor punya `sort_order` yang sama.
  Future<List<Habit>> _sorted() =>
      (_db.select(_db.habits)..orderBy([
            (h) => OrderingTerm.asc(h.sortOrder),
            (h) => OrderingTerm.asc(h.id),
          ]))
          .get();

  /// Mengurutkan ulang habit yang tampil. Habit yang tidak ada di [ids], karena
  /// tidak terjadwal atau diarsipkan, tetap di posisinya.
  Future<void> reorder(List<int> ids) => _db.transaction(() async {
    final moved = ids.toSet();
    final current = [for (final habit in await _sorted()) habit.id];
    if (moved.length != ids.length || !current.toSet().containsAll(moved)) {
      throw ArgumentError.value(ids, 'ids', 'Ganda atau tidak dikenal');
    }
    final next = ids.iterator;
    for (final (index, id) in current.indexed) {
      final placed = moved.contains(id) ? (next..moveNext()).current : id;
      await _write(placed, HabitsCompanion(sortOrder: Value(index)));
    }
  });

  /// Jadwal awal setiap hari mulai hari ini. Mengembalikan id habit.
  Future<int> create({required String name, required HabitCategory category}) =>
      _db.transaction(() async {
        final today = _today;
        final maxOrder = _db.habits.sortOrder.max();
        final lastOrder = await (_db.selectOnly(
          _db.habits,
        )..addColumns([maxOrder])).map((row) => row.read(maxOrder)).getSingle();
        final id = await _db
            .into(_db.habits)
            .insert(
              HabitsCompanion.insert(
                name: _checkName(name),
                category: category,
                sortOrder: (lastOrder ?? -1) + 1,
                createdOn: today,
              ),
            );
        await _setSchedule(id, today, everyDay);
        return id;
      });

  /// Menyimpan seluruh isian edit. Jadwal baru berlaku mulai hari ini.
  Future<void> update(
    int id, {
    required String name,
    required HabitCategory category,
    required String? target,
    required int? reminderMinutes,
    required int weekdays,
  }) => _db.transaction(() async {
    RangeError.checkValueInInterval(weekdays, 1, everyDay, 'weekdays');
    if ((await _get(id)).archivedOn != null) {
      throw StateError('Habit $id sedang diarsipkan');
    }
    final trimmedTarget = target?.trim() ?? '';
    await _write(
      id,
      HabitsCompanion(
        name: Value(_checkName(name)),
        category: Value(category),
        target: Value(trimmedTarget.isEmpty ? null : trimmedTarget),
        reminderMinutes: Value(reminderMinutes),
      ),
    );
    final today = _today;
    if (weekdays != (await _history(id)).weekdaysOn(today)) {
      await _setSchedule(id, today, weekdays);
    }
  });

  Future<void> setDone(int id, CalendarDate date, {required bool done}) =>
      _db.transaction(() async {
        if (!EntryWindow.habit.contains(date, today: _today)) {
          throw ArgumentError.value(date, 'date', 'Di luar batas pengisian');
        }
        if (!done) {
          await (_db.delete(_db.habitEntries)
                ..where((e) => e.habitId.equals(id) & e.date.equalsValue(date)))
              .go();
          return;
        }
        if ((await _history(id)).weekdaysOn(date) == null) {
          throw ArgumentError.value(date, 'date', 'Habit belum ada');
        }
        await _db
            .into(_db.habitEntries)
            .insert(
              HabitEntriesCompanion.insert(
                habitId: id,
                date: date,
                loggedAt: _clock().millisecondsSinceEpoch,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      });

  Future<void> archive(int id) => _db.transaction(() async {
    if ((await _get(id)).archivedOn != null) return;
    final today = _today;
    await _write(id, HabitsCompanion(archivedOn: Value(today)));
    await _setSchedule(id, today, 0);
  });

  /// Jadwal kembali ke nilai terakhir yang bukan 0, atau setiap hari.
  Future<void> restore(int id) => _db.transaction(() async {
    if ((await _get(id)).archivedOn == null) return;
    final lastActive =
        await (_db.select(_db.habitSchedules)
              ..where(
                (s) => s.habitId.equals(id) & s.weekdays.isBiggerThanValue(0),
              )
              ..orderBy([(s) => OrderingTerm.desc(s.effectiveFrom)])
              ..limit(1))
            .getSingleOrNull();
    await _write(id, const HabitsCompanion(archivedOn: Value(null)));
    await _setSchedule(id, _today, lastActive?.weekdays ?? everyDay);
  });

  /// Jadwal dan catatannya ikut terhapus lewat `ON DELETE CASCADE`.
  Future<void> delete(int id) =>
      (_db.delete(_db.habits)..where((h) => h.id.equals(id))).go();

  Future<Habit> _get(int id) =>
      (_db.select(_db.habits)..where((h) => h.id.equals(id))).getSingle();

  Future<void> _write(int id, HabitsCompanion changes) =>
      (_db.update(_db.habits)..where((h) => h.id.equals(id))).write(changes);

  Future<HabitHistory> _history(int id) async {
    final rows = await (_db.select(
      _db.habitSchedules,
    )..where((s) => s.habitId.equals(id))).get();
    return HabitHistory(
      schedules: {for (final row in rows) row.effectiveFrom: row.weekdays},
      doneDates: {},
    );
  }

  Future<void> _setSchedule(int id, CalendarDate from, int weekdays) => _db
      .into(_db.habitSchedules)
      .insertOnConflictUpdate(
        HabitSchedulesCompanion.insert(
          habitId: id,
          effectiveFrom: from,
          weekdays: weekdays,
        ),
      );

  String _checkName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.runes.length > habitNameMaxLength) {
      throw ArgumentError.value(
        name,
        'name',
        'Harus 1 sampai $habitNameMaxLength huruf',
      );
    }
    return trimmed;
  }
}
