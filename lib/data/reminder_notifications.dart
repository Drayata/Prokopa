import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart';
import 'package:timezone/timezone.dart';

import '../domain/reminder.dart';

const reminderPermissionDenied =
    'Izin notifikasi belum diberikan. Nyalakan di setelan HP, bagian '
    'Aplikasi, Prokopa.';

/// Notifikasi milik Android. Diganti saat pengujian.
class ReminderNotifications {
  static const _timeZoneChannel = MethodChannel('prokopa/time_zone');
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'habit_reminders',
      'Pengingat habit',
      channelDescription: 'Pengingat pada jam yang dipilih di tiap habit',
      category: AndroidNotificationCategory.reminder,
    ),
  );

  final _plugin = FlutterLocalNotificationsPlugin();
  late final Future<void> _ready = _initialize();

  Future<void> _initialize() async {
    initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
    );
  }

  /// True kalau notifikasi boleh ditampilkan. Dialog izinnya hanya muncul kalau
  /// belum pernah dijawab.
  Future<bool> requestPermission() async {
    try {
      await _ready;
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Misalnya "Asia/Jakarta".
  Future<String> timeZone() async =>
      (await _timeZoneChannel.invokeMethod<String>('get'))!;

  /// Mengganti semua jadwal. Notifikasi yang sudah tampil dibiarkan.
  Future<void> replaceAll(
    List<Reminder> reminders, {
    required DateTime now,
    required String timeZone,
  }) async {
    await _ready;
    final location = _location(timeZone);
    await _plugin.cancelAllPendingNotifications();
    for (final (id, reminder) in reminders.indexed) {
      await _plugin.zonedSchedule(
        id: id,
        title: 'Waktunya ${reminder.habitName}',
        scheduledDate: TZDateTime.from(
          nextOccurrence(reminder, now: now),
          location,
        ),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  /// Zona yang tidak dikenal, misalnya "GMT+07:00", memakai UTC. Saatnya tetap
  /// tepat selama HP tidak pindah zona atau ganti jam musim panas.
  Location _location(String name) {
    try {
      return getLocation(name);
    } on LocationNotFoundException {
      return UTC;
    }
  }
}
