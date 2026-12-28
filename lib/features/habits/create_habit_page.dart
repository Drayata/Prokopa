import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/save_guard.dart';
import '../../core/widgets/form_page.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import 'habit_fields.dart';

class CreateHabitPage extends ConsumerStatefulWidget {
  const CreateHabitPage({super.key});

  @override
  ConsumerState<CreateHabitPage> createState() => _CreateHabitPageState();
}

class _CreateHabitPageState extends ConsumerState<CreateHabitPage> {
  final _name = TextEditingController();
  var _category = HabitCategory.sport;
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final saved = await trySave(
      context,
      () => ref
          .read(habitRepositoryProvider)
          .create(name: _name.text, category: _category),
    );
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _name,
      builder: (context, _) => FormPage(
        title: 'Habit baru',
        saveLabel: 'Simpan habit',
        onSave: _saving || _name.text.trim().isEmpty ? null : _save,
        children: [
          HabitNameField(controller: _name),
          CategoryPicker(
            selected: _category,
            onSelected: (category) => setState(() => _category = category),
          ),
        ],
      ),
    );
  }
}
