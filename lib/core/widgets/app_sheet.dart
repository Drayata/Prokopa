import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required List<Widget> children,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  barrierColor: AppColors.scrim,
  barrierLabel: 'Tutup',
  builder: (context) => SafeArea(
    child: Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.sheet,
        borderRadius: BorderRadius.circular(AppRadius.sheet),
        border: Border.all(color: AppColors.sheetBorder),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge!
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            ...children,
          ],
        ),
      ),
    ),
  ),
);

/// True hanya kalau pengguna menekan tombol [confirmLabel]. Tombolnya merah
/// kalau [isDestructive].
Future<bool> showConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Batal',
  bool isDestructive = true,
}) async =>
    await showAppSheet<bool>(
      context,
      title: title,
      children: [
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(message, style: paragraphStyle),
        ),
        const SizedBox(height: 20),
        _ConfirmButtons(
          cancelLabel: cancelLabel,
          confirmLabel: confirmLabel,
          isDestructive: isDestructive,
        ),
      ],
    ) ??
    false;

class _ConfirmButtons extends StatelessWidget {
  const _ConfirmButtons({
    required this.cancelLabel,
    required this.confirmLabel,
    required this.isDestructive,
  });

  final String cancelLabel;
  final String confirmLabel;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelLabel, textAlign: TextAlign.center),
          ),
        ),
        Expanded(
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              backgroundColor: isDestructive
                  ? AppColors.danger
                  : AppColors.habit,
              foregroundColor: isDestructive
                  ? AppColors.onDanger
                  : AppColors.onHabit,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel, textAlign: TextAlign.center),
          ),
        ),
      ],
    );
  }
}
