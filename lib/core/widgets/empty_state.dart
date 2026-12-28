import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'stroke_icon.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.circleColor,
    required this.title,
    required this.message,
  });

  final String icon;
  final Color iconColor;
  final Color circleColor;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: const Alignment(0, -0.2),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: circleColor,
              ),
              child: StrokeIcon(
                icon,
                color: iconColor,
                size: 42,
                strokeWidth: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge!
                  .copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center, style: paragraphStyle),
          ],
        ),
      ),
    );
  }
}
