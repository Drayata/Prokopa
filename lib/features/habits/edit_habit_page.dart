import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/clock.dart';
import '../../core/save_guard.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/circle_button.dart';
import '../../core/widgets/form_page.dart';
import '../../core/widgets/menu_row.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../data/habit_repository.dart';
import '../../data/providers.dart';
import '../../data/reminder_notifications.dart';
import '../../data/reminder_sync.dart';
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
  late var _hasReminder = _initial.habit.reminderMinutes != null;
  late var _reminder = _initial.habit.reminderMinutes ?? 19 * 60 + 30;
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
      reminderMinutes: _hasReminder ? _reminder : null,
      weekdays: _weekdays,
    ),
  );

  Future<void> _enableReminder(bool enabled) async {
    setState(() => _hasReminder = enabled);
    if (!enabled) return;
    final messenger = ScaffoldMessenger.of(context);
    if (await ref.read(reminderNotificationsProvider).requestPermission()) {
      return;
    }
    if (!mounted) return;
    setState(() => _hasReminder = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(reminderPermissionDenied)));
  }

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
    final confirmed = await showConfirmSheet(
      context,
      title: 'Hapus ${_initial.habit.name}?',
      message:
          'Semua catatan habit ini ikut hilang dan tidak bisa dikembalikan.',
      confirmLabel: 'Hapus',
    );
    if (!mounted || !confirmed) return;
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
          ReminderField(
            enabled: _hasReminder,
            minutes: _reminder,
            onEnabled: _enableReminder,
            onChanged: (minutes) => setState(() => _reminder = minutes),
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
          child: Column(
            children: [
              MenuRow(
                icon: AppIcons.archive,
                title: 'Arsipkan',
                note: 'Berhenti dulu, riwayat tetap ada',
                onTap: () => Navigator.of(context).pop(_MenuAction.archive),
              ),
              const Divider(height: 1, color: AppColors.cardBorder),
              MenuRow(
                icon: AppIcons.trash,
                iconColor: AppColors.dangerIcon,
                circleColor: AppColors.dangerCircle,
                title: 'Hapus permanen',
                note: 'Riwayatnya ikut hilang',
                onTap: () => Navigator.of(context).pop(_MenuAction.delete),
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
