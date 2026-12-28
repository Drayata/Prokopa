import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/calendar_date.dart';
import '../../core/clock.dart';
import '../../core/date_format.dart';
import '../../core/motion.dart';
import '../../core/save_guard.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/choice_tile.dart';
import '../../core/widgets/circle_button.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../data/database.dart';
import '../../data/journal_repository.dart';
import '../../data/providers.dart';
import '../../domain/entry_window.dart';
import '../../domain/enums.dart';
import 'draft_date_picker.dart';
import 'mood_view.dart';

/// Menulis jurnal baru atau mengedit yang sudah ada. Perubahan disimpan sebagai
/// draf sambil menulis, jadi tidak hilang kalau aplikasi ditutup.
class JournalEditorPage extends ConsumerStatefulWidget {
  const JournalEditorPage({super.key, required this.date});

  final CalendarDate date;

  @override
  ConsumerState<JournalEditorPage> createState() => _JournalEditorPageState();
}

class _JournalEditorPageState extends ConsumerState<JournalEditorPage> {
  late final JournalRepository _repository = ref.read(
    journalRepositoryProvider,
  );
  late final AppLifecycleListener _lifecycle;
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _bodyFocus = FocusNode();
  Timer? _draftTimer;
  var _draftPending = false;

  late CalendarDate _date = widget.date;

  /// Null untuk jurnal baru.
  Journal? _existing;
  JournalContent _original = emptyJournal;
  Mood? _mood;
  var _loaded = false;
  var _saving = false;
  var _pickingDate = false;

  JournalContent get _content =>
      (mood: _mood, title: _title.text, body: _body.text);

  bool get _isDirty => _content != _original;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onInactive: _flushDraft);
    _load(widget.date);
  }

  @override
  void dispose() {
    // Layarnya sudah hilang, jadi kegagalan di sini tidak bisa ditampilkan.
    if (_draftPending) _writeDraft().ignore();
    _lifecycle.dispose();
    _title.dispose();
    _body.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  Future<void> _load(CalendarDate date) async {
    final journal = await _repository.find(date);
    final draft = await _repository.findDraft(date);
    if (!mounted) return;
    setState(() {
      _date = date;
      _existing = journal;
      _original = journal == null
          ? emptyJournal
          : (mood: journal.mood, title: journal.title, body: journal.body);
      _mood = draft == null ? _original.mood : draft.mood;
      _title.text = draft?.title ?? _original.title;
      _body.text = draft?.body ?? _original.body;
      _loaded = true;
      _pickingDate = false;
    });
  }

  void _changed() {
    setState(() {});
    _draftPending = true;
    _draftTimer?.cancel();
    _draftTimer = Timer(const Duration(milliseconds: 500), _flushDraft);
  }

  void _cancelDraft() {
    _draftPending = false;
    _draftTimer?.cancel();
  }

  /// Draf dihapus kalau isinya sudah sama dengan yang tersimpan.
  Future<void> _writeDraft() {
    _cancelDraft();
    return _isDirty
        ? _repository.saveDraft(_date, _content)
        : _repository.deleteDraft(_date);
  }

  /// Menulis draf sekarang juga kalau ada perubahan yang masih menunggu.
  Future<bool> _flushDraft() async {
    if (!_draftPending) return true;
    final saved = await trySave(context, _writeDraft);
    if (!saved) _draftPending = true;
    return saved;
  }

  Future<void> _switchDate(CalendarDate date) async {
    if (await _flushDraft()) await _load(date);
  }

  Future<void> _openWritten(CalendarDate date) async {
    if (await _flushDraft() && mounted) context.go('/journal/$date');
  }

  Future<void> _save() async {
    if (!_isDirty) return Navigator.of(context).pop();
    _cancelDraft();
    setState(() => _saving = true);
    final saved = await trySave(
      context,
      () => _repository.save(_date, _content),
    );
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
      _changed();
    }
  }

  Future<void> _confirmClose() async {
    FocusScope.of(context).unfocus();
    final discard = await showConfirmSheet(
      context,
      title: 'Buang tulisan ini?',
      message: _existing == null
          ? 'Tulisanmu belum disimpan dan akan hilang.'
          : 'Perubahanmu belum disimpan. Jurnal kembali seperti semula.',
      cancelLabel: 'Lanjut menulis',
      confirmLabel: 'Buang',
    );
    if (!mounted || !discard) return;
    _cancelDraft();
    final deleted = await trySave(
      context,
      () => _repository.deleteDraft(_date),
    );
    if (mounted && deleted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    final canStore =
        _existing != null ||
        EntryWindow.newJournal.contains(_date, today: today);

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _confirmClose();
      },
      child: AppScaffold(
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _Header(
                      date: _date,
                      // Jurnal yang sudah ada tidak bisa dipindah tanggal.
                      onPickDate: _existing == null
                          ? () => setState(() => _pickingDate = !_pickingDate)
                          : null,
                    ),
                  ),
                  Expanded(
                    child: _loaded
                        ? _form(today, canStore)
                        : const SizedBox.shrink(),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.journal,
                        foregroundColor: AppColors.onJournal,
                        disabledBackgroundColor: AppColors.journal.withValues(
                          alpha: 0.45,
                        ),
                        disabledForegroundColor: AppColors.onJournal,
                      ),
                      onPressed:
                          !_loaded || _saving || !canStore || _content.isEmpty
                          ? null
                          : _save,
                      child: const Text('Simpan jurnal'),
                    ),
                  ),
                ],
              ),
              if (_pickingDate)
                Positioned.fill(
                  top: 56,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onTap: () => setState(() => _pickingDate = false),
                  ),
                ),
              Positioned(
                left: 0,
                right: 0,
                top: 58,
                child: AnimatedSwitcher(
                  duration: motionDuration(context),
                  child: _pickingDate
                      ? DraftDatePicker(
                          today: today,
                          selected: _date,
                          written: {
                            for (final journal
                                in ref.watch(journalsProvider).value ??
                                    const <Journal>[])
                              journal.date,
                          },
                          onSelected: _switchDate,
                          onWritten: _openWritten,
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _form(CalendarDate today, bool canStore) {
    final text = Theme.of(context).textTheme;
    final createdOn = _existing?.createdOn ?? today;
    final words = RegExp(r'\S+').allMatches(_body.text).length;
    final note = canStore
        ? [
            '$words kata',
            if (createdOn.isAfter(_date))
              'ditulis ${formatShortDay(createdOn)}',
          ].join(', ')
        : 'Batas 7 hari sudah lewat. Salin tulisanmu ke tanggal lain.';

    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Semantics(
                    header: true,
                    child: Text(
                      _date == today
                          ? 'Bagaimana harimu?'
                          : 'Bagaimana hari itu?',
                      style: text.displaySmall,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _MoodPicker(
                  selected: _mood,
                  onSelected: (mood) {
                    _mood = mood == _mood ? null : mood;
                    _changed();
                  },
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: GestureDetector(
                    onTap: _bodyFocus.requestFocus,
                    excludeFromSemantics: true,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 180),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(AppRadius.editor),
                        border: Border.all(color: AppColors.optionBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          _PlainField(
                            label: 'Judul jurnal',
                            hint: 'Judul',
                            controller: _title,
                            style: text.titleLarge!.copyWith(
                              fontSize: 21,
                              height: 28 / 21,
                              fontWeight: FontWeight.w700,
                            ),
                            onChanged: _changed,
                            onSubmitted: _bodyFocus.requestFocus,
                          ),
                          _PlainField(
                            label: 'Isi jurnal',
                            hint: 'Tulis apa saja',
                            controller: _body,
                            focusNode: _bodyFocus,
                            style: text.bodyLarge!.copyWith(
                              color: AppColors.journalText,
                            ),
                            onChanged: _changed,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    note,
                    style: text.bodyMedium!.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.date, required this.onPickDate});

  final CalendarDate date;
  final VoidCallback? onPickDate;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      formatWeekday(date),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleSmall,
    );
    return Row(
      spacing: 8,
      children: [
        CircleButton(
          icon: AppIcons.close,
          label: 'Tutup',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        Expanded(
          child: Center(
            child: onPickDate == null
                ? label
                : Semantics(
                    label: 'Ganti tanggal, sekarang ${formatWeekday(date)}',
                    button: true,
                    onTap: onPickDate,
                    excludeSemantics: true,
                    child: Material(
                      color: AppColors.circleButton,
                      shape: const StadiumBorder(
                        side: BorderSide(color: AppColors.buttonBorder),
                      ),
                      child: InkWell(
                        customBorder: const StadiumBorder(),
                        onTap: onPickDate,
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 48),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
                            children: [
                              Flexible(child: label),
                              const StrokeIcon(
                                AppIcons.chevronDown,
                                color: AppColors.text,
                                size: 16,
                                strokeWidth: 2,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(width: CircleButton.size),
      ],
    );
  }
}

class _MoodPicker extends StatelessWidget {
  const _MoodPicker({required this.selected, required this.onSelected});

  final Mood? selected;
  final ValueChanged<Mood> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        for (final mood in Mood.values)
          Expanded(
            child: SizedBox(
              height: 80,
              child: ChoiceTile(
                label: mood.label,
                selected: mood == selected,
                radius: AppRadius.listCard,
                selectedColor: AppColors.journal,
                selectedBorder: AppColors.journal,
                selectedInk: AppColors.onJournal,
                onTap: () => onSelected(mood),
                builder: (color) => Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    MoodFace(mood, color: color, size: 30),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        mood.label,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          height: 16 / 13,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Isian tanpa kotak, kotaknya digambar oleh kartu di luarnya.
class _PlainField extends StatelessWidget {
  const _PlainField({
    required this.label,
    required this.hint,
    required this.controller,
    required this.style,
    required this.onChanged,
    this.focusNode,
    this.onSubmitted,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final TextStyle style;
  final VoidCallback onChanged;

  /// Null untuk isian banyak baris.
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final isSingleLine = onSubmitted != null;
    return Semantics(
      label: label,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        maxLines: isSingleLine ? 1 : null,
        keyboardType: isSingleLine
            ? TextInputType.text
            : TextInputType.multiline,
        textInputAction: isSingleLine
            ? TextInputAction.next
            : TextInputAction.newline,
        textCapitalization: TextCapitalization.sentences,
        cursorColor: AppColors.journal,
        style: style,
        onChanged: (_) => onChanged(),
        onEditingComplete: onSubmitted,
        decoration: InputDecoration(
          hintText: hint,
          isDense: true,
          filled: false,
          contentPadding: EdgeInsets.symmetric(vertical: isSingleLine ? 4 : 0),
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }
}
