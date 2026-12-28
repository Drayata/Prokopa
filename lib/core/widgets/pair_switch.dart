import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../motion.dart';

/// Dua pilihan bersebelahan dengan latar yang bergeser.
class PairSwitch extends StatelessWidget {
  const PairSwitch({
    super.key,
    required this.labels,
    required this.isSecond,
    required this.onChanged,
    this.firstDotLabel,
  });

  final (String, String) labels;
  final bool isSecond;
  final ValueChanged<bool> onChanged;

  /// Kalau diisi, pilihan pertama diberi titik hijau dengan arti ini.
  final String? firstDotLabel;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(26);
    return Container(
      height: 52,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.segment,
        borderRadius: radius,
        border: Border.all(color: AppColors.optionBorder),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            alignment: isSecond ? Alignment.centerRight : Alignment.centerLeft,
            duration: motionDuration(context),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.tabSelected,
                  borderRadius: radius,
                ),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _side(context, labels.$1, second: false, dot: firstDotLabel),
              _side(context, labels.$2, second: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _side(
    BuildContext context,
    String label, {
    required bool second,
    String? dot,
  }) {
    final selected = isSecond == second;
    return Expanded(
      child: Semantics(
        label: [label, ?dot].join(', '),
        button: true,
        selected: selected,
        onTap: () => onChanged(second),
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => onChanged(second),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 7,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.labelLarge!.copyWith(
                          color: selected ? AppColors.text : AppColors.navIcon,
                        ),
                      ),
                    ),
                  ),
                  if (dot != null)
                    const SizedBox.square(
                      dimension: 8,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.habitDot,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
