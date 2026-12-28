import 'package:material_ui/material_ui.dart';

import 'stroke_icon.dart';

/// Tombol + melayang di atas navbar. Letakkan langsung di dalam [Stack].
class AddButton extends StatelessWidget {
  const AddButton({
    super.key,
    required this.label,
    required this.color,
    required this.iconColor,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final Color iconColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 28,
      bottom: 112 + MediaQuery.viewPaddingOf(context).bottom,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x73000000),
              offset: Offset(0, 8),
              blurRadius: 20,
            ),
          ],
        ),
        child: IconButton(
          onPressed: onPressed,
          tooltip: label,
          style: IconButton.styleFrom(
            fixedSize: const Size.square(64),
            backgroundColor: color,
          ),
          icon: StrokeIcon(
            AppIcons.plus,
            color: iconColor,
            size: 28,
            strokeWidth: 2.2,
          ),
        ),
      ),
    );
  }
}
