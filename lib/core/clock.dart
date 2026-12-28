import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'calendar_date.dart';

typedef Clock = DateTime Function();

/// Satu-satunya sumber waktu aplikasi, bisa diganti saat pengujian.
final clockProvider = Provider<Clock>((ref) => DateTime.now);

/// Diperbarui pada tengah malam dan setiap aplikasi kembali dibuka.
final todayProvider = Provider<CalendarDate>((ref) {
  final now = ref.watch(clockProvider)();
  _refreshAt(ref, now, DateTime(now.year, now.month, now.day + 1));
  return CalendarDate.fromDateTime(now);
});

/// Jam 0 sampai 23, diperbarui setiap pergantian jam.
final hourProvider = Provider<int>((ref) {
  final now = ref.watch(clockProvider)();
  _refreshAt(ref, now, DateTime(now.year, now.month, now.day, now.hour + 1));
  return now.hour;
});

void _refreshAt(Ref ref, DateTime now, DateTime next) {
  final timer = Timer(next.difference(now), ref.invalidateSelf);
  final lifecycle = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(() {
    timer.cancel();
    lifecycle.dispose();
  });
}
