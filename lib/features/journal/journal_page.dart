import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/calendar_date.dart';
import '../../core/clock.dart';
import '../../core/date_format.dart';
import '../../core/widgets/add_button.dart';
import '../../core/widgets/bottom_fade.dart';
import '../../core/widgets/circle_button.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../core/widgets/tab_page.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../domain/entry_window.dart';
import '../../domain/journal_search.dart';
import 'mood_view.dart';

class JournalPage extends ConsumerStatefulWidget {
  const JournalPage({super.key});

  @override
  ConsumerState<JournalPage> createState() => _JournalPageState();
}

class _JournalPageState extends ConsumerState<JournalPage> {
  final _query = TextEditingController();
  var _searching = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _closeSearch() => setState(() {
    _searching = false;
    _query.clear();
  });

  /// Hari ini, atau hari kosong terdekat kalau hari ini sudah ditulis.
  void _write(List<Journal> journals) {
    final today = ref.read(todayProvider);
    final written = {for (final journal in journals) journal.date};
    for (var back = 0; back <= EntryWindow.newJournal.daysBack; back++) {
      final date = today.addDays(-back);
      if (!written.contains(date)) return context.go('/journal/write/$date');
    }
    context.go('/journal/$today');
  }

  @override
  Widget build(BuildContext context) {
    final journals = ref.watch(journalsProvider);
    final drafts = ref.watch(journalDraftsProvider);
    if (journals.hasError || drafts.hasError) {
      return Stack(
        children: [
          const TabPage(title: 'Jurnal'),
          Center(
            child: Text(
              'Data jurnal tidak bisa dibuka.',
              style: paragraphStyle,
            ),
          ),
        ],
      );
    }
    if (!journals.hasValue || !drafts.hasValue) {
      return const TabPage(title: 'Jurnal');
    }
    final all = journals.requireValue;
    final isEmpty = all.isEmpty && drafts.requireValue.isEmpty;

    return PopScope(
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeSearch();
      },
      child: Stack(
        children: [
          if (isEmpty) ...[
            const TabPage(title: 'Jurnal'),
            const EmptyState(
              icon: AppIcons.journal,
              iconColor: AppColors.journalIcon,
              circleColor: AppColors.journalCircle,
              title: 'Belum ada jurnal',
              message: 'Satu kalimat saja sudah cukup.',
            ),
          ] else
            ListenableBuilder(
              listenable: _query,
              builder: (context, _) =>
                  _list(all, _searching ? const [] : drafts.requireValue),
            ),
          const BottomFade(),
          AddButton(
            label: 'Tulis jurnal',
            color: AppColors.journal,
            iconColor: AppColors.onJournal,
            onPressed: () => _write(all),
          ),
        ],
      ),
    );
  }

  Widget _list(List<Journal> all, List<JournalDraft> drafts) {
    final padding = MediaQuery.viewPaddingOf(context);
    final found = [
      for (final journal in all)
        if (journalMatches(
          _query.text,
          title: journal.title,
          body: journal.body,
        ))
          journal,
    ];
    final written = {for (final journal in all) journal.date};

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20, padding.top, 20, 16),
          sliver: SliverToBoxAdapter(
            child: _searching
                ? _SearchField(controller: _query, onClose: _closeSearch)
                : Row(
                    children: [
                      const Expanded(child: TabHeader(title: 'Jurnal')),
                      CircleButton(
                        icon: AppIcons.search,
                        label: 'Cari jurnal',
                        onPressed: () => setState(() => _searching = true),
                      ),
                    ],
                  ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            190 + padding.bottom + MediaQuery.viewInsetsOf(context).bottom,
          ),
          sliver: SliverList.list(
            children: [
              for (final draft in drafts)
                _DraftCard(
                  date: draft.date,
                  onTap: () => context.go(
                    written.contains(draft.date)
                        ? '/journal/${draft.date}/edit'
                        : '/journal/write/${draft.date}',
                  ),
                ),
              if (found.isEmpty && _searching)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 48),
                  child: Text(
                    'Tidak ada jurnal yang cocok',
                    textAlign: TextAlign.center,
                    style: paragraphStyle,
                  ),
                ),
              for (final (index, journal) in found.indexed) ...[
                if (index == 0 ||
                    found[index - 1].date.firstOfMonth !=
                        journal.date.firstOfMonth)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 14),
                    child: Semantics(
                      header: true,
                      child: Text(
                        formatMonth(journal.date),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                _JournalCard(journal: journal),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onClose});

  final TextEditingController controller;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            cursorColor: AppColors.journal,
            style: Theme.of(context).textTheme.titleMedium,
            decoration: InputDecoration(
              hintText: 'Cari judul atau isi',
              isDense: true,
              focusedBorder: fieldBorder(AppRadius.field, AppColors.journal),
            ),
          ),
        ),
        CircleButton(
          icon: AppIcons.close,
          label: 'Tutup pencarian',
          onPressed: onClose,
        ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          child: Material(
            color: AppColors.card,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.listCard),
              side: const BorderSide(color: AppColors.cardBorder),
            ),
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DraftCard extends StatelessWidget {
  const _DraftCard({required this.date, required this.onTap});

  final CalendarDate date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _Card(
      onTap: onTap,
      child: Row(
        spacing: 14,
        children: [
          const SizedBox(
            width: 40,
            child: Center(
              child: StrokeIcon(
                AppIcons.pencil,
                color: AppColors.journalAccent,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                Text('Lanjutkan draf', style: text.titleMedium),
                Text(
                  formatWeekday(date),
                  style: text.bodyMedium!.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JournalCard extends StatelessWidget {
  const _JournalCard({required this.journal});

  final Journal journal;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final title = journal.title.trim();
    final body = journal.body.trim().replaceAll(RegExp(r'\s+'), ' ');
    final muted = text.bodyMedium!.copyWith(color: AppColors.textMuted);
    final isLate = journal.createdOn.isAfter(journal.date);

    return _Card(
      onTap: () => context.go('/journal/${journal.date}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          SizedBox(
            width: 40,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(
                    '${journal.date.day}',
                    style: text.headlineMedium!.copyWith(height: 30 / 26),
                  ),
                  Text(formatShortWeekday(journal.date), style: muted),
                ],
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 5,
              children: [
                if (title.isNotEmpty)
                  Text(
                    title,
                    style: text.titleMedium!.copyWith(height: 21 / 16),
                  ),
                if (body.isNotEmpty)
                  Text(
                    body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelLarge!.copyWith(
                      height: 20 / 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                if (journal.mood != null || isLate)
                  Row(
                    spacing: 6,
                    children: [
                      if (journal.mood case final mood?) ...[
                        MoodFace(mood, color: AppColors.journalAccent),
                        Text(
                          mood.label,
                          style: text.bodyMedium!.copyWith(
                            color: AppColors.journalAccent,
                          ),
                        ),
                      ],
                      if (isLate)
                        Expanded(
                          child: Text(
                            'ditulis ${formatShortDay(journal.createdOn)}',
                            textAlign: TextAlign.end,
                            style: muted,
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
