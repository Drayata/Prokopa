import 'dart:math';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../core/motion.dart';
import '../core/widgets/stroke_icon.dart';
import 'theme.dart';

const _tabs = [
  (label: 'Dashboard', icon: AppIcons.dashboard),
  (label: 'Habit', icon: AppIcons.habit),
  (label: 'Jurnal', icon: AppIcons.journal),
  (label: 'Tidur', icon: AppIcons.sleep),
];

class Navbar extends StatelessWidget {
  const Navbar({
    super.key,
    required this.currentIndex,
    required this.onSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;

  static const _height = 72.0;
  static const _itemHeight = 54.0;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(_height / 2);

    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: _height,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            color: AppColors.navbar,
            borderRadius: radius,
            border: Border.all(color: AppColors.buttonBorder),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Di layar 360 empat tombol selebar 72 tidak muat.
              final itemWidth = min(72.0, constraints.maxWidth / _tabs.length);
              return Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedAlign(
                    alignment: Alignment(
                      -1 + 2 * currentIndex / (_tabs.length - 1),
                      0,
                    ),
                    duration: motionDuration(context),
                    curve: Curves.easeOutCubic,
                    child: Container(
                      width: itemWidth,
                      height: _itemHeight,
                      decoration: BoxDecoration(
                        color: AppColors.tabSelected,
                        borderRadius: BorderRadius.circular(_itemHeight / 2),
                        border: Border.all(color: AppColors.tabSelectedBorder),
                      ),
                    ),
                  ),
                  Material(
                    type: MaterialType.transparency,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final (index, tab) in _tabs.indexed)
                          SizedBox(
                            width: itemWidth,
                            height: _itemHeight,
                            child: _NavbarItem(
                              label: tab.label,
                              icon: tab.icon,
                              selected: index == currentIndex,
                              onTap: () => onSelected(index),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavbarItem extends StatelessWidget {
  const _NavbarItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        label: label,
        button: true,
        selected: selected,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Center(
            child: StrokeIcon(
              icon,
              color: selected ? AppColors.text : AppColors.navIcon,
            ),
          ),
        ),
      ),
    );
  }
}
