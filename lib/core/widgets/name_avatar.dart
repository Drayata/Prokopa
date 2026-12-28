import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Huruf pertama nama dalam lingkaran kuning. Kosong kalau belum ada nama.
class NameAvatar extends StatelessWidget {
  const NameAvatar({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 44,
        height: 44,
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.journal,
        ),
        child: FittedBox(
          child: Text(
            name.characters.take(1).toUpperCase().string,
            style: Theme.of(context).textTheme.headlineSmall!
                .copyWith(color: AppColors.onJournal),
          ),
        ),
      ),
    );
  }
}
