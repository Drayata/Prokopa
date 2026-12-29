import 'package:material_ui/material_ui.dart';

/// Pemilih waktu sistem. Menit sejak pukul 00.00, null kalau dibatalkan.
Future<int?> pickTime(
  BuildContext context, {
  required String label,
  required int minutes,
  ColorScheme? colors,
}) async {
  final theme = Theme.of(context);
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    helpText: label,
    builder: (context, child) => Theme(
      data: theme.copyWith(colorScheme: colors),
      child: child!,
    ),
  );
  return picked == null ? null : picked.hour * 60 + picked.minute;
}
