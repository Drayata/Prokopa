import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'stroke_icon.dart';

/// Baris 76 dengan ikon dalam lingkaran, judul, dan keterangan.
class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.icon,
    required this.title,
    required this.note,
    required this.onTap,
    this.iconColor = AppColors.habitIcon,
    this.circleColor = AppColors.habitCircle,
    this.showChevron = false,
  });

  final String icon;
  final Color iconColor;
  final Color circleColor;
  final String title;
  final String note;
  final bool showChevron;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.fromLTRB(14, 8, 16, 8),
          child: Row(
            spacing: 12,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: circleColor,
                ),
                child: StrokeIcon(icon, color: iconColor, size: 21),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(title, style: text.titleMedium),
                    Text(
                      note,
                      style: text.bodyMedium!.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (showChevron)
                const StrokeIcon(
                  AppIcons.chevronRight,
                  color: AppColors.textMuted,
                  size: 18,
                  strokeWidth: 2,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
