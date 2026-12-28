import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Kotak pilihan yang berubah warna saat terpilih, bawaannya hijau habit. [builder] menerima warna
/// isinya.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.label,
    required this.selected,
    required this.radius,
    required this.onTap,
    required this.builder,
    this.selectedColor = AppColors.habitSelected,
    this.selectedBorder = AppColors.habitSelectedBorder,
    this.selectedInk = AppColors.text,
  });

  final String label;
  final bool selected;
  final double radius;
  final VoidCallback onTap;
  final Widget Function(Color color) builder;
  final Color selectedColor;
  final Color selectedBorder;
  final Color selectedInk;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(
        color: selected ? selectedBorder : AppColors.optionBorder,
      ),
    );
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? selectedColor : AppColors.card,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Center(
            child: builder(selected ? selectedInk : AppColors.textMuted),
          ),
        ),
      ),
    );
  }
}
