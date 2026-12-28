// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class Habits extends Table with TableInfo<Habits, Habit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Habits(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (length(trim(name)) BETWEEN 1 AND 40)',
  );
  late final GeneratedColumnWithTypeConverter<HabitCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<HabitCategory>(Habits.$convertercategory);
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _reminderMinutesMeta = const VerificationMeta(
    'reminderMinutes',
  );
  late final GeneratedColumn<int> reminderMinutes = GeneratedColumn<int>(
    'reminder_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'CHECK (reminder_minutes BETWEEN 0 AND 1439)',
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  late final GeneratedColumnWithTypeConverter<CalendarDate, String> createdOn =
      GeneratedColumn<String>(
        'created_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<CalendarDate>(Habits.$convertercreatedOn);
  late final GeneratedColumnWithTypeConverter<CalendarDate?, String>
  archivedOn = GeneratedColumn<String>(
    'archived_on',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  ).withConverter<CalendarDate?>(Habits.$converterarchivedOnn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    category,
    target,
    reminderMinutes,
    sortOrder,
    createdOn,
    archivedOn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Habit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    }
    if (data.containsKey('reminder_minutes')) {
      context.handle(
        _reminderMinutesMeta,
        reminderMinutes.isAcceptableOrUnknown(
          data['reminder_minutes']!,
          _reminderMinutesMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Habit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Habit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: Habits.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      ),
      reminderMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minutes'],
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      createdOn: Habits.$convertercreatedOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_on'],
        )!,
      ),
      archivedOn: Habits.$converterarchivedOnn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}archived_on'],
        ),
      ),
    );
  }

  @override
  Habits createAlias(String alias) {
    return Habits(attachedDatabase, alias);
  }

  static JsonTypeConverter2<HabitCategory, String, String> $convertercategory =
      const EnumNameConverter<HabitCategory>(HabitCategory.values);
  static TypeConverter<CalendarDate, String> $convertercreatedOn =
      const CalendarDateConverter();
  static TypeConverter<CalendarDate, String> $converterarchivedOn =
      const CalendarDateConverter();
  static TypeConverter<CalendarDate?, String?> $converterarchivedOnn =
      NullAwareTypeConverter.wrap($converterarchivedOn);
  @override
  bool get dontWriteConstraints => true;
}

class Habit extends DataClass implements Insertable<Habit> {
  final int id;
  final String name;
  final HabitCategory category;
  final String? target;
  final int? reminderMinutes;
  final int sortOrder;
  final CalendarDate createdOn;
  final CalendarDate? archivedOn;
  const Habit({
    required this.id,
    required this.name,
    required this.category,
    this.target,
    this.reminderMinutes,
    required this.sortOrder,
    required this.createdOn,
    this.archivedOn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['category'] = Variable<String>(
        Habits.$convertercategory.toSql(category),
      );
    }
    if (!nullToAbsent || target != null) {
      map['target'] = Variable<String>(target);
    }
    if (!nullToAbsent || reminderMinutes != null) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes);
    }
    map['sort_order'] = Variable<int>(sortOrder);
    {
      map['created_on'] = Variable<String>(
        Habits.$convertercreatedOn.toSql(createdOn),
      );
    }
    if (!nullToAbsent || archivedOn != null) {
      map['archived_on'] = Variable<String>(
        Habits.$converterarchivedOnn.toSql(archivedOn),
      );
    }
    return map;
  }

  HabitsCompanion toCompanion(bool nullToAbsent) {
    return HabitsCompanion(
      id: Value(id),
      name: Value(name),
      category: Value(category),
      target: target == null && nullToAbsent
          ? const Value.absent()
          : Value(target),
      reminderMinutes: reminderMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(reminderMinutes),
      sortOrder: Value(sortOrder),
      createdOn: Value(createdOn),
      archivedOn: archivedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedOn),
    );
  }

  factory Habit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Habit(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      category: Habits.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      target: serializer.fromJson<String?>(json['target']),
      reminderMinutes: serializer.fromJson<int?>(json['reminder_minutes']),
      sortOrder: serializer.fromJson<int>(json['sort_order']),
      createdOn: serializer.fromJson<CalendarDate>(json['created_on']),
      archivedOn: serializer.fromJson<CalendarDate?>(json['archived_on']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(
        Habits.$convertercategory.toJson(category),
      ),
      'target': serializer.toJson<String?>(target),
      'reminder_minutes': serializer.toJson<int?>(reminderMinutes),
      'sort_order': serializer.toJson<int>(sortOrder),
      'created_on': serializer.toJson<CalendarDate>(createdOn),
      'archived_on': serializer.toJson<CalendarDate?>(archivedOn),
    };
  }

  Habit copyWith({
    int? id,
    String? name,
    HabitCategory? category,
    Value<String?> target = const Value.absent(),
    Value<int?> reminderMinutes = const Value.absent(),
    int? sortOrder,
    CalendarDate? createdOn,
    Value<CalendarDate?> archivedOn = const Value.absent(),
  }) => Habit(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    target: target.present ? target.value : this.target,
    reminderMinutes: reminderMinutes.present
        ? reminderMinutes.value
        : this.reminderMinutes,
    sortOrder: sortOrder ?? this.sortOrder,
    createdOn: createdOn ?? this.createdOn,
    archivedOn: archivedOn.present ? archivedOn.value : this.archivedOn,
  );
  Habit copyWithCompanion(HabitsCompanion data) {
    return Habit(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      target: data.target.present ? data.target.value : this.target,
      reminderMinutes: data.reminderMinutes.present
          ? data.reminderMinutes.value
          : this.reminderMinutes,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      createdOn: data.createdOn.present ? data.createdOn.value : this.createdOn,
      archivedOn: data.archivedOn.present
          ? data.archivedOn.value
          : this.archivedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Habit(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('target: $target, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdOn: $createdOn, ')
          ..write('archivedOn: $archivedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    target,
    reminderMinutes,
    sortOrder,
    createdOn,
    archivedOn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Habit &&
          other.id == this.id &&
          other.name == this.name &&
          other.category == this.category &&
          other.target == this.target &&
          other.reminderMinutes == this.reminderMinutes &&
          other.sortOrder == this.sortOrder &&
          other.createdOn == this.createdOn &&
          other.archivedOn == this.archivedOn);
}

class HabitsCompanion extends UpdateCompanion<Habit> {
  final Value<int> id;
  final Value<String> name;
  final Value<HabitCategory> category;
  final Value<String?> target;
  final Value<int?> reminderMinutes;
  final Value<int> sortOrder;
  final Value<CalendarDate> createdOn;
  final Value<CalendarDate?> archivedOn;
  const HabitsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.target = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.createdOn = const Value.absent(),
    this.archivedOn = const Value.absent(),
  });
  HabitsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required HabitCategory category,
    this.target = const Value.absent(),
    this.reminderMinutes = const Value.absent(),
    required int sortOrder,
    required CalendarDate createdOn,
    this.archivedOn = const Value.absent(),
  }) : name = Value(name),
       category = Value(category),
       sortOrder = Value(sortOrder),
       createdOn = Value(createdOn);
  static Insertable<Habit> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? target,
    Expression<int>? reminderMinutes,
    Expression<int>? sortOrder,
    Expression<String>? createdOn,
    Expression<String>? archivedOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (target != null) 'target': target,
      if (reminderMinutes != null) 'reminder_minutes': reminderMinutes,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (createdOn != null) 'created_on': createdOn,
      if (archivedOn != null) 'archived_on': archivedOn,
    });
  }

  HabitsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<HabitCategory>? category,
    Value<String?>? target,
    Value<int?>? reminderMinutes,
    Value<int>? sortOrder,
    Value<CalendarDate>? createdOn,
    Value<CalendarDate?>? archivedOn,
  }) {
    return HabitsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      target: target ?? this.target,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      sortOrder: sortOrder ?? this.sortOrder,
      createdOn: createdOn ?? this.createdOn,
      archivedOn: archivedOn ?? this.archivedOn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        Habits.$convertercategory.toSql(category.value),
      );
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (reminderMinutes.present) {
      map['reminder_minutes'] = Variable<int>(reminderMinutes.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (createdOn.present) {
      map['created_on'] = Variable<String>(
        Habits.$convertercreatedOn.toSql(createdOn.value),
      );
    }
    if (archivedOn.present) {
      map['archived_on'] = Variable<String>(
        Habits.$converterarchivedOnn.toSql(archivedOn.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('target: $target, ')
          ..write('reminderMinutes: $reminderMinutes, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('createdOn: $createdOn, ')
          ..write('archivedOn: $archivedOn')
          ..write(')'))
        .toString();
  }
}

class HabitSchedules extends Table
    with TableInfo<HabitSchedules, HabitSchedule> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  HabitSchedules(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  late final GeneratedColumn<int> habitId = GeneratedColumn<int>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES habits(id) ON DELETE CASCADE',
  );
  late final GeneratedColumnWithTypeConverter<CalendarDate, String>
  effectiveFrom = GeneratedColumn<String>(
    'effective_from',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  ).withConverter<CalendarDate>(HabitSchedules.$convertereffectiveFrom);
  static const VerificationMeta _weekdaysMeta = const VerificationMeta(
    'weekdays',
  );
  late final GeneratedColumn<int> weekdays = GeneratedColumn<int>(
    'weekdays',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (weekdays BETWEEN 0 AND 127)',
  );
  @override
  List<GeneratedColumn> get $columns => [habitId, effectiveFrom, weekdays];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_schedules';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitSchedule> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('weekdays')) {
      context.handle(
        _weekdaysMeta,
        weekdays.isAcceptableOrUnknown(data['weekdays']!, _weekdaysMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdaysMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {habitId, effectiveFrom};
  @override
  HabitSchedule map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitSchedule(
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}habit_id'],
      )!,
      effectiveFrom: HabitSchedules.$convertereffectiveFrom.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}effective_from'],
        )!,
      ),
      weekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays'],
      )!,
    );
  }

  @override
  HabitSchedules createAlias(String alias) {
    return HabitSchedules(attachedDatabase, alias);
  }

  static TypeConverter<CalendarDate, String> $convertereffectiveFrom =
      const CalendarDateConverter();
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY (habit_id, effective_from)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class HabitSchedule extends DataClass implements Insertable<HabitSchedule> {
  final int habitId;
  final CalendarDate effectiveFrom;
  final int weekdays;
  const HabitSchedule({
    required this.habitId,
    required this.effectiveFrom,
    required this.weekdays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['habit_id'] = Variable<int>(habitId);
    {
      map['effective_from'] = Variable<String>(
        HabitSchedules.$convertereffectiveFrom.toSql(effectiveFrom),
      );
    }
    map['weekdays'] = Variable<int>(weekdays);
    return map;
  }

  HabitSchedulesCompanion toCompanion(bool nullToAbsent) {
    return HabitSchedulesCompanion(
      habitId: Value(habitId),
      effectiveFrom: Value(effectiveFrom),
      weekdays: Value(weekdays),
    );
  }

  factory HabitSchedule.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitSchedule(
      habitId: serializer.fromJson<int>(json['habit_id']),
      effectiveFrom: serializer.fromJson<CalendarDate>(json['effective_from']),
      weekdays: serializer.fromJson<int>(json['weekdays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'habit_id': serializer.toJson<int>(habitId),
      'effective_from': serializer.toJson<CalendarDate>(effectiveFrom),
      'weekdays': serializer.toJson<int>(weekdays),
    };
  }

  HabitSchedule copyWith({
    int? habitId,
    CalendarDate? effectiveFrom,
    int? weekdays,
  }) => HabitSchedule(
    habitId: habitId ?? this.habitId,
    effectiveFrom: effectiveFrom ?? this.effectiveFrom,
    weekdays: weekdays ?? this.weekdays,
  );
  HabitSchedule copyWithCompanion(HabitSchedulesCompanion data) {
    return HabitSchedule(
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitSchedule(')
          ..write('habitId: $habitId, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('weekdays: $weekdays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(habitId, effectiveFrom, weekdays);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitSchedule &&
          other.habitId == this.habitId &&
          other.effectiveFrom == this.effectiveFrom &&
          other.weekdays == this.weekdays);
}

class HabitSchedulesCompanion extends UpdateCompanion<HabitSchedule> {
  final Value<int> habitId;
  final Value<CalendarDate> effectiveFrom;
  final Value<int> weekdays;
  final Value<int> rowid;
  const HabitSchedulesCompanion({
    this.habitId = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitSchedulesCompanion.insert({
    required int habitId,
    required CalendarDate effectiveFrom,
    required int weekdays,
    this.rowid = const Value.absent(),
  }) : habitId = Value(habitId),
       effectiveFrom = Value(effectiveFrom),
       weekdays = Value(weekdays);
  static Insertable<HabitSchedule> custom({
    Expression<int>? habitId,
    Expression<String>? effectiveFrom,
    Expression<int>? weekdays,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (habitId != null) 'habit_id': habitId,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (weekdays != null) 'weekdays': weekdays,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitSchedulesCompanion copyWith({
    Value<int>? habitId,
    Value<CalendarDate>? effectiveFrom,
    Value<int>? weekdays,
    Value<int>? rowid,
  }) {
    return HabitSchedulesCompanion(
      habitId: habitId ?? this.habitId,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      weekdays: weekdays ?? this.weekdays,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (habitId.present) {
      map['habit_id'] = Variable<int>(habitId.value);
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<String>(
        HabitSchedules.$convertereffectiveFrom.toSql(effectiveFrom.value),
      );
    }
    if (weekdays.present) {
      map['weekdays'] = Variable<int>(weekdays.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitSchedulesCompanion(')
          ..write('habitId: $habitId, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('weekdays: $weekdays, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class HabitEntries extends Table with TableInfo<HabitEntries, HabitEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  HabitEntries(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _habitIdMeta = const VerificationMeta(
    'habitId',
  );
  late final GeneratedColumn<int> habitId = GeneratedColumn<int>(
    'habit_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL REFERENCES habits(id) ON DELETE CASCADE',
  );
  late final GeneratedColumnWithTypeConverter<CalendarDate, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<CalendarDate>(HabitEntries.$converterdate);
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  late final GeneratedColumn<int> loggedAt = GeneratedColumn<int>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [habitId, date, loggedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habit_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabitEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('habit_id')) {
      context.handle(
        _habitIdMeta,
        habitId.isAcceptableOrUnknown(data['habit_id']!, _habitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_habitIdMeta);
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_loggedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {habitId, date};
  @override
  HabitEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabitEntry(
      habitId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}habit_id'],
      )!,
      date: HabitEntries.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}logged_at'],
      )!,
    );
  }

  @override
  HabitEntries createAlias(String alias) {
    return HabitEntries(attachedDatabase, alias);
  }

  static TypeConverter<CalendarDate, String> $converterdate =
      const CalendarDateConverter();
  @override
  List<String> get customConstraints => const ['PRIMARY KEY (habit_id, date)'];
  @override
  bool get dontWriteConstraints => true;
}

class HabitEntry extends DataClass implements Insertable<HabitEntry> {
  final int habitId;
  final CalendarDate date;
  final int loggedAt;
  const HabitEntry({
    required this.habitId,
    required this.date,
    required this.loggedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['habit_id'] = Variable<int>(habitId);
    {
      map['date'] = Variable<String>(HabitEntries.$converterdate.toSql(date));
    }
    map['logged_at'] = Variable<int>(loggedAt);
    return map;
  }

  HabitEntriesCompanion toCompanion(bool nullToAbsent) {
    return HabitEntriesCompanion(
      habitId: Value(habitId),
      date: Value(date),
      loggedAt: Value(loggedAt),
    );
  }

  factory HabitEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabitEntry(
      habitId: serializer.fromJson<int>(json['habit_id']),
      date: serializer.fromJson<CalendarDate>(json['date']),
      loggedAt: serializer.fromJson<int>(json['logged_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'habit_id': serializer.toJson<int>(habitId),
      'date': serializer.toJson<CalendarDate>(date),
      'logged_at': serializer.toJson<int>(loggedAt),
    };
  }

  HabitEntry copyWith({int? habitId, CalendarDate? date, int? loggedAt}) =>
      HabitEntry(
        habitId: habitId ?? this.habitId,
        date: date ?? this.date,
        loggedAt: loggedAt ?? this.loggedAt,
      );
  HabitEntry copyWithCompanion(HabitEntriesCompanion data) {
    return HabitEntry(
      habitId: data.habitId.present ? data.habitId.value : this.habitId,
      date: data.date.present ? data.date.value : this.date,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabitEntry(')
          ..write('habitId: $habitId, ')
          ..write('date: $date, ')
          ..write('loggedAt: $loggedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(habitId, date, loggedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabitEntry &&
          other.habitId == this.habitId &&
          other.date == this.date &&
          other.loggedAt == this.loggedAt);
}

class HabitEntriesCompanion extends UpdateCompanion<HabitEntry> {
  final Value<int> habitId;
  final Value<CalendarDate> date;
  final Value<int> loggedAt;
  final Value<int> rowid;
  const HabitEntriesCompanion({
    this.habitId = const Value.absent(),
    this.date = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabitEntriesCompanion.insert({
    required int habitId,
    required CalendarDate date,
    required int loggedAt,
    this.rowid = const Value.absent(),
  }) : habitId = Value(habitId),
       date = Value(date),
       loggedAt = Value(loggedAt);
  static Insertable<HabitEntry> custom({
    Expression<int>? habitId,
    Expression<String>? date,
    Expression<int>? loggedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (habitId != null) 'habit_id': habitId,
      if (date != null) 'date': date,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabitEntriesCompanion copyWith({
    Value<int>? habitId,
    Value<CalendarDate>? date,
    Value<int>? loggedAt,
    Value<int>? rowid,
  }) {
    return HabitEntriesCompanion(
      habitId: habitId ?? this.habitId,
      date: date ?? this.date,
      loggedAt: loggedAt ?? this.loggedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (habitId.present) {
      map['habit_id'] = Variable<int>(habitId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(
        HabitEntries.$converterdate.toSql(date.value),
      );
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<int>(loggedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabitEntriesCompanion(')
          ..write('habitId: $habitId, ')
          ..write('date: $date, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Journals extends Table with TableInfo<Journals, Journal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Journals(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<CalendarDate, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL PRIMARY KEY',
      ).withConverter<CalendarDate>(Journals.$converterdate);
  late final GeneratedColumnWithTypeConverter<Mood?, int> mood =
      GeneratedColumn<int>(
        'mood',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        $customConstraints: 'CHECK (mood BETWEEN 0 AND 4)',
      ).withConverter<Mood?>(Journals.$convertermoodn);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT \'\'',
    defaultValue: const CustomExpression('\'\''),
  );
  late final GeneratedColumnWithTypeConverter<CalendarDate, String> createdOn =
      GeneratedColumn<String>(
        'created_on',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL',
      ).withConverter<CalendarDate>(Journals.$convertercreatedOn);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    mood,
    title,
    body,
    createdOn,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Journal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  Journal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Journal(
      date: Journals.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      mood: Journals.$convertermoodn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}mood'],
        ),
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      createdOn: Journals.$convertercreatedOn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}created_on'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  Journals createAlias(String alias) {
    return Journals(attachedDatabase, alias);
  }

  static TypeConverter<CalendarDate, String> $converterdate =
      const CalendarDateConverter();
  static JsonTypeConverter2<Mood, int, int> $convertermood =
      const EnumIndexConverter<Mood>(Mood.values);
  static JsonTypeConverter2<Mood?, int?, int?> $convertermoodn =
      JsonTypeConverter2.asNullable($convertermood);
  static TypeConverter<CalendarDate, String> $convertercreatedOn =
      const CalendarDateConverter();
  @override
  bool get dontWriteConstraints => true;
}

class Journal extends DataClass implements Insertable<Journal> {
  final CalendarDate date;
  final Mood? mood;
  final String title;
  final String body;
  final CalendarDate createdOn;
  final int createdAt;
  final int updatedAt;
  const Journal({
    required this.date,
    this.mood,
    required this.title,
    required this.body,
    required this.createdOn,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['date'] = Variable<String>(Journals.$converterdate.toSql(date));
    }
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<int>(Journals.$convertermoodn.toSql(mood));
    }
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    {
      map['created_on'] = Variable<String>(
        Journals.$convertercreatedOn.toSql(createdOn),
      );
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  JournalsCompanion toCompanion(bool nullToAbsent) {
    return JournalsCompanion(
      date: Value(date),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      title: Value(title),
      body: Value(body),
      createdOn: Value(createdOn),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Journal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Journal(
      date: serializer.fromJson<CalendarDate>(json['date']),
      mood: Journals.$convertermoodn.fromJson(
        serializer.fromJson<int?>(json['mood']),
      ),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      createdOn: serializer.fromJson<CalendarDate>(json['created_on']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<CalendarDate>(date),
      'mood': serializer.toJson<int?>(Journals.$convertermoodn.toJson(mood)),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'created_on': serializer.toJson<CalendarDate>(createdOn),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  Journal copyWith({
    CalendarDate? date,
    Value<Mood?> mood = const Value.absent(),
    String? title,
    String? body,
    CalendarDate? createdOn,
    int? createdAt,
    int? updatedAt,
  }) => Journal(
    date: date ?? this.date,
    mood: mood.present ? mood.value : this.mood,
    title: title ?? this.title,
    body: body ?? this.body,
    createdOn: createdOn ?? this.createdOn,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Journal copyWithCompanion(JournalsCompanion data) {
    return Journal(
      date: data.date.present ? data.date.value : this.date,
      mood: data.mood.present ? data.mood.value : this.mood,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      createdOn: data.createdOn.present ? data.createdOn.value : this.createdOn,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Journal(')
          ..write('date: $date, ')
          ..write('mood: $mood, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('createdOn: $createdOn, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(date, mood, title, body, createdOn, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Journal &&
          other.date == this.date &&
          other.mood == this.mood &&
          other.title == this.title &&
          other.body == this.body &&
          other.createdOn == this.createdOn &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class JournalsCompanion extends UpdateCompanion<Journal> {
  final Value<CalendarDate> date;
  final Value<Mood?> mood;
  final Value<String> title;
  final Value<String> body;
  final Value<CalendarDate> createdOn;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const JournalsCompanion({
    this.date = const Value.absent(),
    this.mood = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.createdOn = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalsCompanion.insert({
    required CalendarDate date,
    this.mood = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    required CalendarDate createdOn,
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       createdOn = Value(createdOn),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Journal> custom({
    Expression<String>? date,
    Expression<int>? mood,
    Expression<String>? title,
    Expression<String>? body,
    Expression<String>? createdOn,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (mood != null) 'mood': mood,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (createdOn != null) 'created_on': createdOn,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalsCompanion copyWith({
    Value<CalendarDate>? date,
    Value<Mood?>? mood,
    Value<String>? title,
    Value<String>? body,
    Value<CalendarDate>? createdOn,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return JournalsCompanion(
      date: date ?? this.date,
      mood: mood ?? this.mood,
      title: title ?? this.title,
      body: body ?? this.body,
      createdOn: createdOn ?? this.createdOn,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(Journals.$converterdate.toSql(date.value));
    }
    if (mood.present) {
      map['mood'] = Variable<int>(Journals.$convertermoodn.toSql(mood.value));
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (createdOn.present) {
      map['created_on'] = Variable<String>(
        Journals.$convertercreatedOn.toSql(createdOn.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalsCompanion(')
          ..write('date: $date, ')
          ..write('mood: $mood, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('createdOn: $createdOn, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class JournalDrafts extends Table with TableInfo<JournalDrafts, JournalDraft> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  JournalDrafts(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<CalendarDate, String> date =
      GeneratedColumn<String>(
        'date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL PRIMARY KEY',
      ).withConverter<CalendarDate>(JournalDrafts.$converterdate);
  late final GeneratedColumnWithTypeConverter<Mood?, int> mood =
      GeneratedColumn<int>(
        'mood',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        $customConstraints: 'CHECK (mood BETWEEN 0 AND 4)',
      ).withConverter<Mood?>(JournalDrafts.$convertermoodn);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [date, mood, title, body];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<JournalDraft> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  JournalDraft map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalDraft(
      date: JournalDrafts.$converterdate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}date'],
        )!,
      ),
      mood: JournalDrafts.$convertermoodn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}mood'],
        ),
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
    );
  }

  @override
  JournalDrafts createAlias(String alias) {
    return JournalDrafts(attachedDatabase, alias);
  }

  static TypeConverter<CalendarDate, String> $converterdate =
      const CalendarDateConverter();
  static JsonTypeConverter2<Mood, int, int> $convertermood =
      const EnumIndexConverter<Mood>(Mood.values);
  static JsonTypeConverter2<Mood?, int?, int?> $convertermoodn =
      JsonTypeConverter2.asNullable($convertermood);
  @override
  bool get dontWriteConstraints => true;
}

class JournalDraft extends DataClass implements Insertable<JournalDraft> {
  final CalendarDate date;
  final Mood? mood;
  final String title;
  final String body;
  const JournalDraft({
    required this.date,
    this.mood,
    required this.title,
    required this.body,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['date'] = Variable<String>(JournalDrafts.$converterdate.toSql(date));
    }
    if (!nullToAbsent || mood != null) {
      map['mood'] = Variable<int>(JournalDrafts.$convertermoodn.toSql(mood));
    }
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    return map;
  }

  JournalDraftsCompanion toCompanion(bool nullToAbsent) {
    return JournalDraftsCompanion(
      date: Value(date),
      mood: mood == null && nullToAbsent ? const Value.absent() : Value(mood),
      title: Value(title),
      body: Value(body),
    );
  }

  factory JournalDraft.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalDraft(
      date: serializer.fromJson<CalendarDate>(json['date']),
      mood: JournalDrafts.$convertermoodn.fromJson(
        serializer.fromJson<int?>(json['mood']),
      ),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<CalendarDate>(date),
      'mood': serializer.toJson<int?>(
        JournalDrafts.$convertermoodn.toJson(mood),
      ),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
    };
  }

  JournalDraft copyWith({
    CalendarDate? date,
    Value<Mood?> mood = const Value.absent(),
    String? title,
    String? body,
  }) => JournalDraft(
    date: date ?? this.date,
    mood: mood.present ? mood.value : this.mood,
    title: title ?? this.title,
    body: body ?? this.body,
  );
  JournalDraft copyWithCompanion(JournalDraftsCompanion data) {
    return JournalDraft(
      date: data.date.present ? data.date.value : this.date,
      mood: data.mood.present ? data.mood.value : this.mood,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalDraft(')
          ..write('date: $date, ')
          ..write('mood: $mood, ')
          ..write('title: $title, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(date, mood, title, body);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalDraft &&
          other.date == this.date &&
          other.mood == this.mood &&
          other.title == this.title &&
          other.body == this.body);
}

class JournalDraftsCompanion extends UpdateCompanion<JournalDraft> {
  final Value<CalendarDate> date;
  final Value<Mood?> mood;
  final Value<String> title;
  final Value<String> body;
  final Value<int> rowid;
  const JournalDraftsCompanion({
    this.date = const Value.absent(),
    this.mood = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalDraftsCompanion.insert({
    required CalendarDate date,
    this.mood = const Value.absent(),
    required String title,
    required String body,
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       title = Value(title),
       body = Value(body);
  static Insertable<JournalDraft> custom({
    Expression<String>? date,
    Expression<int>? mood,
    Expression<String>? title,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (mood != null) 'mood': mood,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalDraftsCompanion copyWith({
    Value<CalendarDate>? date,
    Value<Mood?>? mood,
    Value<String>? title,
    Value<String>? body,
    Value<int>? rowid,
  }) {
    return JournalDraftsCompanion(
      date: date ?? this.date,
      mood: mood ?? this.mood,
      title: title ?? this.title,
      body: body ?? this.body,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(
        JournalDrafts.$converterdate.toSql(date.value),
      );
    }
    if (mood.present) {
      map['mood'] = Variable<int>(
        JournalDrafts.$convertermoodn.toSql(mood.value),
      );
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalDraftsCompanion(')
          ..write('date: $date, ')
          ..write('mood: $mood, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Sleeps extends Table with TableInfo<Sleeps, Sleep> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Sleeps(this.attachedDatabase, [this._alias]);
  late final GeneratedColumnWithTypeConverter<CalendarDate, String> wakeDate =
      GeneratedColumn<String>(
        'wake_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL PRIMARY KEY',
      ).withConverter<CalendarDate>(Sleeps.$converterwakeDate);
  static const VerificationMeta _bedMinutesMeta = const VerificationMeta(
    'bedMinutes',
  );
  late final GeneratedColumn<int> bedMinutes = GeneratedColumn<int>(
    'bed_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (bed_minutes BETWEEN 0 AND 1439)',
  );
  static const VerificationMeta _wakeMinutesMeta = const VerificationMeta(
    'wakeMinutes',
  );
  late final GeneratedColumn<int> wakeMinutes = GeneratedColumn<int>(
    'wake_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL CHECK (wake_minutes BETWEEN 0 AND 1439)',
  );
  late final GeneratedColumnWithTypeConverter<SleepQuality, int> quality =
      GeneratedColumn<int>(
        'quality',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
        $customConstraints: 'NOT NULL CHECK (quality BETWEEN 0 AND 2)',
      ).withConverter<SleepQuality>(Sleeps.$converterquality);
  @override
  List<GeneratedColumn> get $columns => [
    wakeDate,
    bedMinutes,
    wakeMinutes,
    quality,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sleeps';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sleep> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bed_minutes')) {
      context.handle(
        _bedMinutesMeta,
        bedMinutes.isAcceptableOrUnknown(data['bed_minutes']!, _bedMinutesMeta),
      );
    } else if (isInserting) {
      context.missing(_bedMinutesMeta);
    }
    if (data.containsKey('wake_minutes')) {
      context.handle(
        _wakeMinutesMeta,
        wakeMinutes.isAcceptableOrUnknown(
          data['wake_minutes']!,
          _wakeMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_wakeMinutesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wakeDate};
  @override
  Sleep map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sleep(
      wakeDate: Sleeps.$converterwakeDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}wake_date'],
        )!,
      ),
      bedMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bed_minutes'],
      )!,
      wakeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wake_minutes'],
      )!,
      quality: Sleeps.$converterquality.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}quality'],
        )!,
      ),
    );
  }

  @override
  Sleeps createAlias(String alias) {
    return Sleeps(attachedDatabase, alias);
  }

  static TypeConverter<CalendarDate, String> $converterwakeDate =
      const CalendarDateConverter();
  static JsonTypeConverter2<SleepQuality, int, int> $converterquality =
      const EnumIndexConverter<SleepQuality>(SleepQuality.values);
  @override
  List<String> get customConstraints => const [
    'CHECK (bed_minutes <> wake_minutes)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class Sleep extends DataClass implements Insertable<Sleep> {
  final CalendarDate wakeDate;
  final int bedMinutes;
  final int wakeMinutes;
  final SleepQuality quality;
  const Sleep({
    required this.wakeDate,
    required this.bedMinutes,
    required this.wakeMinutes,
    required this.quality,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['wake_date'] = Variable<String>(
        Sleeps.$converterwakeDate.toSql(wakeDate),
      );
    }
    map['bed_minutes'] = Variable<int>(bedMinutes);
    map['wake_minutes'] = Variable<int>(wakeMinutes);
    {
      map['quality'] = Variable<int>(Sleeps.$converterquality.toSql(quality));
    }
    return map;
  }

  SleepsCompanion toCompanion(bool nullToAbsent) {
    return SleepsCompanion(
      wakeDate: Value(wakeDate),
      bedMinutes: Value(bedMinutes),
      wakeMinutes: Value(wakeMinutes),
      quality: Value(quality),
    );
  }

  factory Sleep.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sleep(
      wakeDate: serializer.fromJson<CalendarDate>(json['wake_date']),
      bedMinutes: serializer.fromJson<int>(json['bed_minutes']),
      wakeMinutes: serializer.fromJson<int>(json['wake_minutes']),
      quality: Sleeps.$converterquality.fromJson(
        serializer.fromJson<int>(json['quality']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wake_date': serializer.toJson<CalendarDate>(wakeDate),
      'bed_minutes': serializer.toJson<int>(bedMinutes),
      'wake_minutes': serializer.toJson<int>(wakeMinutes),
      'quality': serializer.toJson<int>(
        Sleeps.$converterquality.toJson(quality),
      ),
    };
  }

  Sleep copyWith({
    CalendarDate? wakeDate,
    int? bedMinutes,
    int? wakeMinutes,
    SleepQuality? quality,
  }) => Sleep(
    wakeDate: wakeDate ?? this.wakeDate,
    bedMinutes: bedMinutes ?? this.bedMinutes,
    wakeMinutes: wakeMinutes ?? this.wakeMinutes,
    quality: quality ?? this.quality,
  );
  Sleep copyWithCompanion(SleepsCompanion data) {
    return Sleep(
      wakeDate: data.wakeDate.present ? data.wakeDate.value : this.wakeDate,
      bedMinutes: data.bedMinutes.present
          ? data.bedMinutes.value
          : this.bedMinutes,
      wakeMinutes: data.wakeMinutes.present
          ? data.wakeMinutes.value
          : this.wakeMinutes,
      quality: data.quality.present ? data.quality.value : this.quality,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sleep(')
          ..write('wakeDate: $wakeDate, ')
          ..write('bedMinutes: $bedMinutes, ')
          ..write('wakeMinutes: $wakeMinutes, ')
          ..write('quality: $quality')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(wakeDate, bedMinutes, wakeMinutes, quality);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sleep &&
          other.wakeDate == this.wakeDate &&
          other.bedMinutes == this.bedMinutes &&
          other.wakeMinutes == this.wakeMinutes &&
          other.quality == this.quality);
}

class SleepsCompanion extends UpdateCompanion<Sleep> {
  final Value<CalendarDate> wakeDate;
  final Value<int> bedMinutes;
  final Value<int> wakeMinutes;
  final Value<SleepQuality> quality;
  final Value<int> rowid;
  const SleepsCompanion({
    this.wakeDate = const Value.absent(),
    this.bedMinutes = const Value.absent(),
    this.wakeMinutes = const Value.absent(),
    this.quality = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SleepsCompanion.insert({
    required CalendarDate wakeDate,
    required int bedMinutes,
    required int wakeMinutes,
    required SleepQuality quality,
    this.rowid = const Value.absent(),
  }) : wakeDate = Value(wakeDate),
       bedMinutes = Value(bedMinutes),
       wakeMinutes = Value(wakeMinutes),
       quality = Value(quality);
  static Insertable<Sleep> custom({
    Expression<String>? wakeDate,
    Expression<int>? bedMinutes,
    Expression<int>? wakeMinutes,
    Expression<int>? quality,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wakeDate != null) 'wake_date': wakeDate,
      if (bedMinutes != null) 'bed_minutes': bedMinutes,
      if (wakeMinutes != null) 'wake_minutes': wakeMinutes,
      if (quality != null) 'quality': quality,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SleepsCompanion copyWith({
    Value<CalendarDate>? wakeDate,
    Value<int>? bedMinutes,
    Value<int>? wakeMinutes,
    Value<SleepQuality>? quality,
    Value<int>? rowid,
  }) {
    return SleepsCompanion(
      wakeDate: wakeDate ?? this.wakeDate,
      bedMinutes: bedMinutes ?? this.bedMinutes,
      wakeMinutes: wakeMinutes ?? this.wakeMinutes,
      quality: quality ?? this.quality,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wakeDate.present) {
      map['wake_date'] = Variable<String>(
        Sleeps.$converterwakeDate.toSql(wakeDate.value),
      );
    }
    if (bedMinutes.present) {
      map['bed_minutes'] = Variable<int>(bedMinutes.value);
    }
    if (wakeMinutes.present) {
      map['wake_minutes'] = Variable<int>(wakeMinutes.value);
    }
    if (quality.present) {
      map['quality'] = Variable<int>(
        Sleeps.$converterquality.toSql(quality.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SleepsCompanion(')
          ..write('wakeDate: $wakeDate, ')
          ..write('bedMinutes: $bedMinutes, ')
          ..write('wakeMinutes: $wakeMinutes, ')
          ..write('quality: $quality, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Settings extends Table with TableInfo<Settings, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Settings(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  Settings createAlias(String alias) {
    return Settings(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final Habits habits = Habits(this);
  late final HabitSchedules habitSchedules = HabitSchedules(this);
  late final HabitEntries habitEntries = HabitEntries(this);
  late final Journals journals = Journals(this);
  late final JournalDrafts journalDrafts = JournalDrafts(this);
  late final Sleeps sleeps = Sleeps(this);
  late final Settings settings = Settings(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    habits,
    habitSchedules,
    habitEntries,
    journals,
    journalDrafts,
    sleeps,
    settings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'habits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('habit_schedules', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'habits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('habit_entries', kind: UpdateKind.delete)],
    ),
  ]);
}
