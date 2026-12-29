import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prokopa/data/reminder_notifications.dart';

/// Memeriksa apa yang dikirim ke plugin Android, lewat kanal tiruan.
void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');
  late List<MethodCall> calls;

  setUp(() {
    calls = [];
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return call.method == 'initialize' ? true : null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
  });

  Future<Map<Object?, Object?>> schedule(String timeZone) async {
    await ReminderNotifications().replaceAll(
      [(habitName: 'Meditasi pagi', weekday: 5, minutes: 390)],
      now: DateTime(2026, 12, 24, 9),
      timeZone: timeZone,
    );
    expect(calls.map((call) => call.method), [
      'initialize',
      'cancelAllPendingNotifications',
      'zonedSchedule',
    ]);
    return calls.last.arguments as Map<Object?, Object?>;
  }

  test('jadwal mingguan inexact dengan nama habit saja', () async {
    final sent = await schedule('Asia/Jakarta');
    expect(sent['title'], 'Waktunya Meditasi pagi');
    expect(sent['body'], isNull);
    expect(sent['timeZoneName'], 'Asia/Jakarta');
    expect(
      sent['matchDateTimeComponents'],
      DateTimeComponents.dayOfWeekAndTime.index,
    );
    expect(
      (sent['platformSpecifics']! as Map)['scheduleMode'],
      AndroidScheduleMode.inexactAllowWhileIdle.name,
    );
  });

  test('zona yang tidak dikenal memakai UTC pada saat yang sama', () async {
    final sent = await schedule('GMT+07:00');
    expect(sent['timeZoneName'], 'Etc/UTC');
    final utc = DateTime.parse('${sent['scheduledDateTime']}Z');
    expect(utc.toLocal(), DateTime(2026, 12, 25, 6, 30));
  });
}
