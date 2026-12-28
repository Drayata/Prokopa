import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/calendar_date.dart';
import '../../core/clock.dart';
import '../../core/date_format.dart';
import '../../core/save_guard.dart';
import '../../core/widgets/form_page.dart';
import '../../core/widgets/pair_switch.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../data/database.dart';
import '../../data/providers.dart';
import '../../domain/enums.dart';
import '../../domain/sleep.dart';
import 'sleep_data.dart';
import 'sleep_dial.dart';
import 'sleep_page.dart';

typedef _Night = ({int bed, int wake, SleepQuality quality});

class SleepEditorPage extends ConsumerStatefulWidget {
  const SleepEditorPage({super.key, required this.date});

  /// Tanggal bangun.
  final CalendarDate date;

  @override
  ConsumerState<SleepEditorPage> createState() => _SleepEditorPageState();
}

class _SleepEditorPageState extends ConsumerState<SleepEditorPage> {
  late var _date = widget.date;

  /// Malam yang sudah diubah tetapi belum disimpan, per tanggal bangun.
  final _edited = <CalendarDate, _Night>{};
  var _saving = false;

  /// Isi yang belum diubah: catatan yang ada, atau jam dari catatan terakhir.
  _Night _initial(List<Sleep> sleeps) {
    final existing = sleeps
        .where((sleep) => sleep.wakeDate == _date)
        .firstOrNull;
    final base = existing ?? sleeps.firstOrNull;
    return (
      bed: base?.bedMinutes ?? 22 * 60,
      wake: base?.wakeMinutes ?? 6 * 60,
      quality: existing?.quality ?? SleepQuality.fair,
    );
  }

  _Night get _night =>
      _edited[_date] ?? _initial(ref.read(sleepsProvider).value ?? const []);

  /// Selalu berangkat dari [_night] supaya dua ketukan dalam satu frame tidak
  /// saling menimpa.
  void _edit({
    int Function(int bed)? bed,
    int Function(int wake)? wake,
    SleepQuality? quality,
  }) {
    final night = _night;
    setState(
      () => _edited[_date] = (
        bed: bed?.call(night.bed) ?? night.bed,
        wake: wake?.call(night.wake) ?? night.wake,
        quality: quality ?? night.quality,
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final repository = ref.read(sleepRepositoryProvider);
    final saved = await trySave(context, () async {
      for (final MapEntry(key: date, value: night) in {
        ..._edited,
        _date: _night,
      }.entries) {
        await repository.save(
          date,
          bedMinutes: night.bed,
          wakeMinutes: night.wake,
          quality: night.quality,
        );
      }
    });
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    ref.watch(sleepsProvider);
    final night = _night;
    final hasInvalid = {
      ..._edited,
      _date: night,
    }.values.any((night) => night.bed == night.wake);

    return FormPage(
      title: 'Catat tidur',
      subtitle: formatDayRange(_date.addDays(-1), _date),
      saveLabel: 'Simpan jam tidur',
      saveStyle: filledStyle(AppColors.sleep, AppColors.onSleep),
      onSave: _saving || hasInvalid ? null : _save,
      children: [
        PairSwitch(
          labels: const ('Malam sebelumnya', 'Semalam'),
          isSecond: _date == today,
          onChanged: (second) =>
              setState(() => _date = second ? today : today.addDays(-1)),
        ),
        SleepDial(times: (bed: night.bed, wake: night.wake)),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Expanded(
                child: _TimeCard(
                  label: 'Mulai tidur',
                  color: AppColors.text,
                  minutes: night.bed,
                  onChanged: (change) => _edit(bed: change),
                ),
              ),
              Expanded(
                child: _TimeCard(
                  label: 'Bangun',
                  color: AppColors.dialWake,
                  minutes: night.wake,
                  onChanged: (change) => _edit(wake: change),
                ),
              ),
            ],
          ),
        ),
        FormSection(
          label: 'Kualitas tidur',
          child: Row(
            spacing: 8,
            children: [
              for (final quality in SleepQuality.values)
                Expanded(
                  child: SleepChip(
                    label: quality.label,
                    selected: quality == night.quality,
                    onTap: () => _edit(quality: quality),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimeCard extends StatelessWidget {
  const _TimeCard({
    required this.label,
    required this.color,
    required this.minutes,
    required this.onChanged,
  });

  final String label;
  final Color color;
  final int minutes;

  /// Menerima cara mengubah menitnya, bukan hasilnya.
  final ValueChanged<int Function(int minutes)> onChanged;

  Future<void> _pick(BuildContext context) async {
    final theme = Theme.of(context);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
      helpText: label,
      builder: (context, child) => Theme(
        data: theme.copyWith(
          colorScheme: theme.colorScheme.copyWith(
            primary: AppColors.sleep,
            onPrimary: AppColors.onSleep,
            primaryContainer: AppColors.sleepSelected,
            onPrimaryContainer: AppColors.text,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) onChanged((_) => picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        spacing: 4,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 7,
            children: [
              SizedBox.square(
                dimension: 9,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                ),
              ),
              Flexible(
                child: ExcludeSemantics(
                  child: Text(
                    label,
                    style: text.labelLarge!.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Semantics(
            label: '$label ${formatClock(minutes)}',
            button: true,
            onTap: () => _pick(context),
            excludeSemantics: true,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.smallField),
                onTap: () => _pick(context),
                child: SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatClock(minutes),
                      style: text.headlineLarge!.copyWith(
                        fontSize: 32,
                        height: 40 / 32,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 10,
            children: [
              _step(AppIcons.minus, 'lebih awal', -5),
              _step(AppIcons.plus, 'lebih lambat', 5),
            ],
          ),
        ],
      ),
    );
  }

  Widget _step(String icon, String direction, int change) => Flexible(
    child: IconButton(
      tooltip: '$label 5 menit $direction',
      style: IconButton.styleFrom(
        fixedSize: const Size(60, 44),
        shape: const StadiumBorder(),
        backgroundColor: AppColors.smallButton,
        side: const BorderSide(color: AppColors.buttonBorder),
      ),
      onPressed: () =>
          onChanged((minutes) => (minutes + change) % minutesPerDay),
      icon: StrokeIcon(icon, color: AppColors.text, size: 18, strokeWidth: 2.2),
    ),
  );
}
