import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/clock.dart';
import '../../core/save_guard.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/circle_button.dart';
import '../../core/widgets/form_page.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../data/habit_repository.dart';
import '../../data/providers.dart';
import '../../domain/habit_history.dart';
import 'habit_fields.dart';

enum _MenuAction { archive, delete }

class EditHabitPage extends ConsumerStatefulWidget {
  const EditHabitPage({super.key, required this.id});

  final int id;

  @override
  ConsumerState<EditHabitPage> createState() => _EditHabitPageState();
}

class _EditHabitPageState extends ConsumerState<EditHabitPage> {
  late final HabitWithHistory _initial = ref
      .read(habitsProvider)
      .requireValue
      .firstWhere((item) => item.habit.id == widget.id);
  late final _name = TextEditingController(text: _initial.habit.name);
  late final _target = TextEditingController(text: _initial.habit.target);
  late var _hasTarget = _initial.habit.target != null;
  late var _category = _initial.habit.category;
  late var _weekdays =
      _initial.history.weekdaysOn(ref.read(todayProvider)) ?? everyDay;
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  /// Menutup layar kalau [action] berhasil.
  Future<void> _run(Future<void> Function(HabitRepository) action) async {
    setState(() => _saving = true);
    final repository = ref.read(habitRepositoryProvider);
    final saved = await trySave(context, () => action(repository));
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
    }
  }

  Future<void> _save() => _run(
    (repository) => repository.update(
      widget.id,
      name: _name.text,
      category: _category,
      target: _hasTarget ? _target.text : null,
      reminderMinutes: _initial.habit.reminderMinutes,
      weekdays: _weekdays,
    ),
  );

  Future<void> _openMenu() async {
    final action = await showAppSheet<_MenuAction>(
      context,
      title: _initial.habit.name,
      children: const [SizedBox(height: 20), _MenuContent()],
    );
    if (!mounted || action == null) return;
    switch (action) {
      case _MenuAction.archive:
        await _run((repository) => repository.archive(widget.id));
      case _MenuAction.delete:
        await _confirmDelete();
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showAppSheet<bool>(
      context,
      title: 'Hapus ${_initial.habit.name}?',
      children: const [SizedBox(height: 6), _DeleteContent()],
    );
    if (!mounted || confirmed != true) return;
    await _run((repository) => repository.delete(widget.id));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _name,
      builder: (context, _) => FormPage(
        title: 'Edit habit',
        saveLabel: 'Simpan perubahan',
        onSave: _saving || _weekdays == 0 || _name.text.trim().isEmpty
            ? null
            : _save,
        action: CircleButton(
          icon: AppIcons.more,
          label: 'Pilihan lain',
          strokeWidth: 3.6,
          onPressed: _openMenu,
        ),
        children: [
          HabitNameField(controller: _name),
          CategoryPicker(
            compact: true,
            selected: _category,
            onSelected: (category) => setState(() => _category = category),
          ),
          WeekdayPicker(
            weekdays: _weekdays,
            onChanged: (weekdays) => setState(() => _weekdays = weekdays),
          ),
          TargetField(
            enabled: _hasTarget,
            controller: _target,
            onEnabled: (enabled) => setState(() => _hasTarget = enabled),
          ),
        ],
      ),
    );
  }
}

class _MenuContent extends StatelessWidget {
  const _MenuContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.listCard),
          clipBehavior: Clip.antiAlias,
          child: const Column(
            children: [
              _MenuRow(
                action: _MenuAction.archive,
                icon: AppIcons.archive,
                iconColor: AppColors.habitIcon,
                circleColor: AppColors.habitCircle,
                title: 'Arsipkan',
                note: 'Berhenti dulu, riwayat tetap ada',
              ),
              Divider(height: 1, color: AppColors.cardBorder),
              _MenuRow(
                action: _MenuAction.delete,
                icon: AppIcons.trash,
                iconColor: AppColors.dangerIcon,
                circleColor: AppColors.dangerCircle,
                title: 'Hapus permanen',
                note: 'Riwayatnya ikut hilang',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.action,
    required this.icon,
    required this.iconColor,
    required this.circleColor,
    required this.title,
    required this.note,
  });

  final _MenuAction action;
  final String icon;
  final Color iconColor;
  final Color circleColor;
  final String title;
  final String note;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: () => Navigator.of(context).pop(action),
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
          ],
        ),
      ),
    );
  }
}

class _DeleteContent extends StatelessWidget {
  const _DeleteContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Semua catatan habit ini ikut hilang dan tidak bisa dikembalikan.',
            style: paragraphStyle,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Batal'),
              ),
            ),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  backgroundColor: AppColors.danger,
                  foregroundColor: AppColors.onDanger,
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Hapus'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
