import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../core/calendar_date.dart';
import '../domain/enums.dart';
import 'calendar_date_converter.dart';

part 'database.g.dart';

@DriftDatabase(include: {'tables.drift'})
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'prokopa'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
