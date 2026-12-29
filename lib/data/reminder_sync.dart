import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../domain/reminder.dart';
import 'providers.dart';
import 'reminder_notifications.dart';

final reminderNotificationsProvider = Provider(
  (ref) => ReminderNotifications(),
);

/// Null sebelum data habit terbaca, supaya jadwal lama tidak ikut terhapus.
final _remindersProvider = Provider<List<Reminder>?>((ref) {
  final today = ref.watch(todayProvider);
  final habits = ref.watch(habitsProvider).value;
  return habits == null
      ? null
      : planReminders(
          habits.map(
            (item) => (
              name: item.habit.name,
              minutes: item.habit.reminderMinutes,
              history: item.history,
            ),
          ),
          today: today,
        );
});

/// Menyamakan jadwal notifikasi dengan database setiap kali habit berubah dan
/// setiap kali aplikasi dibuka. Mengedit, mengarsipkan, memulihkan, menghapus,
/// dan mengimpor semuanya lewat sini.
final reminderSyncProvider = Provider<void>((ref) {
  final notifications = ref.watch(reminderNotificationsProvider);
  final clock = ref.watch(clockProvider);
  var last = Future<void>.value();
  (List<Reminder>, String)? applied;

  Future<void> apply(List<Reminder> reminders) async {
    try {
      final timeZone = await notifications.timeZone();
      if (applied case (final before, final zone)
          when zone == timeZone && listEquals(before, reminders)) {
        return;
      }
      applied = null;
      await notifications.replaceAll(
        reminders,
        now: clock(),
        timeZone: timeZone,
      );
      applied = (reminders, timeZone);
    } catch (_) {
      // Dicoba lagi saat habit berubah atau aplikasi dibuka kembali.
    }
  }

  void sync() {
    final reminders = ref.read(_remindersProvider);
    // Berurutan, supaya dua perubahan cepat tidak saling menimpa.
    if (reminders != null) last = last.then((_) => apply(reminders));
  }

  ref.listen(_remindersProvider, (_, _) => sync(), fireImmediately: true);
  final lifecycle = AppLifecycleListener(onResume: sync);
  ref.onDispose(lifecycle.dispose);
});
