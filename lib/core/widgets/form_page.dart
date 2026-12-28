import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'app_scaffold.dart';
import 'circle_button.dart';
import 'stroke_icon.dart';

/// Layar isian: tombol tutup, judul, isi yang bisa digulir, tombol simpan.
class FormPage extends StatelessWidget {
  const FormPage({
    super.key,
    required this.title,
    required this.saveLabel,
    required this.onSave,
    required this.children,
    this.action,
  });

  final String title;
  final String saveLabel;

  /// Null membuat tombol simpan nonaktif.
  final VoidCallback? onSave;
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  CircleButton(
                    icon: AppIcons.close,
                    label: 'Tutup',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  action ?? const SizedBox(width: CircleButton.size),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: children,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              child: FilledButton(onPressed: onSave, child: Text(saveLabel)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Label di atas sebuah isian, dengan keterangan opsional di kanan.
class FormSection extends StatelessWidget {
  const FormSection({
    super.key,
    required this.label,
    required this.child,
    this.note,
  });

  final String label;
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          spacing: 12,
          children: [
            Flexible(child: Text(label, style: text.labelLarge)),
            if (note case final note?)
              Flexible(
                child: Text(
                  note,
                  textAlign: TextAlign.end,
                  style: text.bodyMedium!.copyWith(color: AppColors.textMuted),
                ),
              ),
          ],
        ),
        child,
      ],
    );
  }
}
