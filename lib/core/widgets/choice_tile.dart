import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Kotak pilihan yang berubah hijau saat terpilih. [builder] menerima warna
/// isinya.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.label,
    required this.selected,
    required this.radius,
    required this.onTap,
    required this.builder,
  });

  final String label;
  final bool selected;
  final double radius;
  final VoidCallback onTap;
  final Widget Function(Color color) builder;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(
        color: selected
            ? AppColors.habitSelectedBorder
            : AppColors.optionBorder,
      ),
    );
    return Semantics(
      label: label,
      button: true,
      selected: selected,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? AppColors.habitSelected : AppColors.card,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Center(
            child: builder(selected ? AppColors.text : AppColors.textMuted),
          ),
        ),
      ),
    );
  }
}
