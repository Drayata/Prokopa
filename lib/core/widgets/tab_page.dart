import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Judul saja, dipakai saat data belum siap atau masih kosong.
class TabPage extends StatelessWidget {
  const TabPage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TabHeader(title: title),
        ),
      ),
    );
  }
}

class TabHeader extends StatelessWidget {
  const TabHeader({super.key, required this.title, this.note});

  final String title;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        spacing: 12,
        children: [
          Flexible(
            child: Semantics(
              header: true,
              child: Text(title, style: text.headlineMedium),
            ),
          ),
          if (note case final note?)
            Flexible(
              child: Text(
                note,
                textAlign: TextAlign.end,
                style: text.labelLarge!.copyWith(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
