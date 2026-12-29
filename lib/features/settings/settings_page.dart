import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/calendar_date.dart';
import '../../core/clock.dart';
import '../../core/date_format.dart';
import '../../core/save_guard.dart';
import '../../core/text_limit.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/circle_button.dart';
import '../../core/widgets/menu_row.dart';
import '../../core/widgets/name_avatar.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../data/backup_format.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../data/reminder_notifications.dart';
import '../../data/reminder_sync.dart';
import '../../data/settings_repository.dart';

final _archivedHabitsProvider = Provider.autoDispose<List<Habit>>(
  (ref) => [
    for (final item in ref.watch(habitsProvider).value ?? const [])
      if (item.habit.archivedOn != null) item.habit,
  ],
);

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  CircleButton(
                    icon: AppIcons.chevronLeft,
                    label: 'Kembali',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        'Pengaturan',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ),
                  const SizedBox(width: CircleButton.size),
                ],
              ),
            ),
            const Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 28, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 28,
                  children: [
                    _Section(title: 'Nama panggilan', child: _NameCard()),
                    _Section(title: 'Tampilan', child: _ThemeChoices()),
                    _Section(title: 'Data', child: _DataCard()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
        ),
        child,
      ],
    );
  }
}

class _NameCard extends ConsumerStatefulWidget {
  const _NameCard();

  @override
  ConsumerState<_NameCard> createState() => _NameCardState();
}

class _NameCardState extends ConsumerState<_NameCard> {
  final _name = TextEditingController();
  final _focus = FocusNode();
  late final SettingsRepository _settings;
  late final AppLifecycleListener _lifecycle;
  var _saved = '';

  @override
  void initState() {
    super.initState();
    _settings = ref.read(settingsRepositoryProvider);
    _lifecycle = AppLifecycleListener(onInactive: _save);
    _focus.addListener(_onFocusChanged);
    ref.listenManual(settingProvider(SettingKey.name), (_, name) {
      _saved = name.value ?? '';
      if (!_focus.hasFocus) _name.text = _saved;
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    // Layarnya sudah hilang, jadi kegagalan di sini tidak bisa ditampilkan.
    if (_changed case final name?) {
      _settings.set(SettingKey.name, name).ignore();
    }
    _lifecycle.dispose();
    _focus.dispose();
    _name.dispose();
    super.dispose();
  }

  /// Nama baru yang belum disimpan. Null kalau kosong atau tidak berubah.
  String? get _changed {
    final name = _name.text.trim();
    return name.isEmpty || name == _saved ? null : name;
  }

  Future<void> _save() async {
    if (_changed case final name?) {
      await trySave(context, () => _settings.set(SettingKey.name, name));
    }
  }

  void _onFocusChanged() {
    if (_focus.hasFocus) return;
    if (_changed == null) _name.text = _saved;
    _save();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 76),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.listCard),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        spacing: 12,
        children: [
          ListenableBuilder(
            listenable: _name,
            builder: (context, _) {
              final name = _name.text.trim();
              return NameAvatar(name: name.isEmpty ? _saved : name);
            },
          ),
          Expanded(
            child: Semantics(
              label: 'Nama panggilan',
              child: TextField(
                controller: _name,
                focusNode: _focus,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                onTapOutside: (_) => _focus.unfocus(),
                inputFormatters: [limitRunes(userNameMaxLength)],
                style: Theme.of(context).textTheme.titleMedium,
                decoration: InputDecoration(
                  hintText: 'Tulis namamu',
                  fillColor: AppColors.field,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  enabledBorder: fieldBorder(
                    AppRadius.smallField,
                    AppColors.buttonBorder,
                  ),
                  focusedBorder: fieldBorder(
                    AppRadius.smallField,
                    AppColors.habitSelectedBorder,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeChoices extends StatelessWidget {
  const _ThemeChoices();

  @override
  Widget build(BuildContext context) {
    return const IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Expanded(
            child: _ThemeTile(
              title: 'Gelap',
              note: 'Dipakai',
              selected: true,
              background: AppColors.field,
              titleBar: AppColors.text,
              card: AppColors.cardInner,
              bar: AppColors.habitBar,
            ),
          ),
          Expanded(
            child: _ThemeTile(
              title: 'Terang',
              note: 'Segera hadir',
              selected: false,
              background: AppColors.text,
              titleBar: AppColors.card,
              card: AppColors.lightCard,
              bar: AppColors.lightBar,
            ),
          ),
        ],
      ),
    );
  }
}

/// Belum bisa ditekan karena baru ada satu mode.
class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.title,
    required this.note,
    required this.selected,
    required this.background,
    required this.titleBar,
    required this.card,
    required this.bar,
  });

  final String title;
  final String note;
  final bool selected;
  final Color background;
  final Color titleBar;
  final Color card;
  final Color bar;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget line(Color color, double widthFactor) => FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 8,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );

    return MergeSemantics(
      child: Semantics(
        selected: selected,
        enabled: selected,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.habitSelected : AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.listCard),
            border: Border.all(
              color: selected
                  ? AppColors.habitSelectedBorder
                  : AppColors.optionBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Opacity(
                opacity: selected ? 1 : 0.55,
                child: Container(
                  height: 104,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: BorderRadius.circular(AppRadius.smallField),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      line(titleBar, 0.47),
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: card,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const SizedBox(width: double.infinity),
                        ),
                      ),
                      line(bar, 0.7),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  title,
                  style: text.titleSmall!.copyWith(
                    color: selected ? AppColors.text : AppColors.textSecondary,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  note,
                  style: text.bodyMedium!.copyWith(
                    color: selected ? AppColors.onScenery : AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DataCard extends ConsumerStatefulWidget {
  const _DataCard();

  @override
  ConsumerState<_DataCard> createState() => _DataCardState();
}

class _DataCardState extends ConsumerState<_DataCard> {
  /// Mencegah ekspor dan impor berjalan bersamaan.
  var _busy = false;
  CalendarDate? _restoredOn;

  /// Menjalankan [action] dan menampilkan pesan yang dikembalikannya, atau
  /// pesan kegagalan.
  Future<void> _run(Future<String?> Function() action, String failure) async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    String? message;
    try {
      message = await action();
    } on BackupException catch (error) {
      message = error.message;
    } catch (_) {
      // Penyebabnya tidak ditampilkan karena bisa memuat isi data.
      message = failure;
    }
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 6),
          ),
        );
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _export() async {
    final confirmed = await showConfirmSheet(
      context,
      title: 'Simpan file backup?',
      message:
          'Isinya termasuk jurnal, dan bisa dibaca siapa pun yang memegang '
          'filenya.',
      confirmLabel: 'Simpan',
      isDestructive: false,
    );
    if (!mounted || !confirmed) return;
    final files = ref.read(backupFilesProvider);
    final settings = ref.read(settingsRepositoryProvider);
    final today = ref.read(todayProvider);
    await _run(() async {
      final backup = await ref.read(backupRepositoryProvider).export();
      if (await files.save(backup.fileName, backup.bytes)) {
        await settings.set(SettingKey.lastExportOn, '$today');
      }
      return null;
    }, 'Backup gagal disimpan. Coba lagi.');
  }

  Future<void> _import() async {
    final confirmed = await showConfirmSheet(
      context,
      title: 'Ganti data di HP ini?',
      message:
          'Habit, jurnal, dan jam tidur yang ada akan diganti dengan isi file '
          'backup.',
      confirmLabel: 'Pilih file',
      isDestructive: false,
    );
    if (!mounted || !confirmed) return;
    final files = ref.read(backupFilesProvider);
    final backups = ref.read(backupRepositoryProvider);
    final notifications = ref.read(reminderNotificationsProvider);
    final today = ref.read(todayProvider);
    await _run(() async {
      final bytes = await files.pick();
      if (bytes == null) return null;
      final hasReminder = await backups.restore(bytes);
      _restoredOn = today;
      return !hasReminder || await notifications.requestPermission()
          ? null
          : 'Data sudah dipulihkan. $reminderPermissionDenied';
    }, 'File tidak bisa dibuka. Datamu tidak berubah.');
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final archived = ref.watch(_archivedHabitsProvider).length;
    final lastExport = ref
        .watch(settingProvider(SettingKey.lastExportOn))
        .value;
    String when(CalendarDate date) => [
      if (date == today) 'hari ini',
      formatPastDay(date, today: today),
    ].join(', ');
    const divider = Divider(height: 1, color: AppColors.cardBorder);

    return Material(
      color: AppColors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.listCard),
        side: const BorderSide(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          MenuRow(
            icon: AppIcons.archive,
            title: 'Habit diarsipkan',
            note: archived == 0 ? 'Tidak ada' : '$archived habit',
            showChevron: true,
            onTap: () => showAppSheet<void>(
              context,
              title: 'Habit diarsipkan',
              children: const [SizedBox(height: 20), _ArchiveList()],
            ),
          ),
          divider,
          MenuRow(
            icon: AppIcons.export,
            title: 'Ekspor data',
            note: lastExport == null
                ? 'Simpan semua data ke satu file'
                : 'Terakhir: ${when(CalendarDate.parse(lastExport))}',
            showChevron: true,
            onTap: _busy ? null : _export,
          ),
          divider,
          MenuRow(
            icon: AppIcons.import,
            title: 'Impor data',
            note: switch (_restoredOn) {
              null => 'Pulihkan dari file backup',
              final date => 'Dipulihkan ${when(date)}',
            },
            showChevron: true,
            onTap: _busy ? null : _import,
          ),
        ],
      ),
    );
  }
}

class _ArchiveList extends ConsumerWidget {
  const _ArchiveList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final today = ref.watch(todayProvider);
    final habits = ref.watch(_archivedHabitsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (habits.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Tidak ada habit yang diarsipkan.',
              style: paragraphStyle,
            ),
          ),
        for (final (index, habit) in habits.indexed)
          Container(
            constraints: const BoxConstraints(minHeight: 76),
            margin: EdgeInsets.only(top: index == 0 ? 0 : 8),
            padding: const EdgeInsets.fromLTRB(18, 8, 14, 8),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppRadius.listCard),
            ),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 1,
                    children: [
                      Text(habit.name, style: text.titleMedium),
                      Text(
                        'sejak '
                        '${formatPastDay(habit.archivedOn!, today: today)}',
                        style: text.bodyMedium!.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    backgroundColor: AppColors.habitCircle,
                    foregroundColor: AppColors.habitAction,
                    textStyle: text.labelLarge!.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () => trySave(
                    context,
                    () => ref.read(habitRepositoryProvider).restore(habit.id),
                  ),
                  child: Text(
                    'Pulihkan',
                    semanticsLabel: 'Pulihkan ${habit.name}',
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 20),
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Tutup'),
        ),
      ],
    );
  }
}
