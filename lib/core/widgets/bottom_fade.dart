import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Konten yang bergeser di belakang navbar memudar ke warna latar. Letakkan di
/// dalam [Stack] sesudah konten dan sebelum tombol +.
class BottomFade extends StatelessWidget {
  const BottomFade({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: 130 + MediaQuery.viewPaddingOf(context).bottom,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.background.withValues(alpha: 0),
                AppColors.background.withValues(alpha: 0.9),
                AppColors.background,
              ],
              stops: const [0, 0.55, 0.78],
            ),
          ),
        ),
      ),
    );
  }
}
