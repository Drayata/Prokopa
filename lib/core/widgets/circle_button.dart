import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'stroke_icon.dart';

class CircleButton extends StatelessWidget {
  const CircleButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.strokeWidth = 1.8,
  });

  static const size = 48.0;

  final String icon;
  final String label;
  final double strokeWidth;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(size),
        backgroundColor: AppColors.circleButton,
        side: const BorderSide(color: AppColors.buttonBorder),
      ),
      icon: StrokeIcon(
        icon,
        color: AppColors.text,
        size: 22,
        strokeWidth: strokeWidth,
      ),
    );
  }
}
