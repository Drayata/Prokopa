import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/date_format.dart';
import '../../core/text_limit.dart';
import '../../core/time_picker.dart';
import '../../core/widgets/choice_tile.dart';
import '../../core/widgets/form_page.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../domain/enums.dart';
import '../../domain/habit_history.dart';
import '../../domain/sleep.dart' show minutesPerDay;
import 'category_view.dart';

class HabitNameField extends StatelessWidget {
  const HabitNameField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return FormSection(
      label: 'Nama habit',
      child: Semantics(
        label: 'Nama habit',
        child: TextField(
          controller: controller,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          inputFormatters: [limitRunes(habitNameMaxLength)],
          style: Theme.of(context).textTheme.bodyLarge!
              .copyWith(fontWeight: FontWeight.w500),
          decoration: const InputDecoration(
            hintText: 'Misalnya, jalan kaki sore',
          ),
        ),
      ),
    );
  }
}

class CategoryPicker extends StatelessWidget {
  const CategoryPicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.compact = false,
  });

  final HabitCategory selected;
  final ValueChanged<HabitCategory> onSelected;

  /// Enam kolom tanpa tulisan, nama kategori terpilih di kanan label.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final spacing = compact ? 8.0 : 10.0;
    return FormSection(
      label: 'Kategori',
      note: compact ? selected.label : null,
      child: GridView(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: compact ? 6 : 3,
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          mainAxisExtent: compact ? 52 : 96,
        ),
        children: [
          for (final category in HabitCategory.values)
            ChoiceTile(
              label: category.label,
              selected: category == selected,
              radius: compact ? AppRadius.field : AppRadius.listCard,
              onTap: () => onSelected(category),
              builder: (color) => compact
                  ? StrokeIcon(category.icon, color: color, size: 22)
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        StrokeIcon(category.icon, color: color, size: 28),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            category.label,
                            style: Theme.of(context).textTheme.labelLarge!
                                .copyWith(color: color),
                          ),
                        ),
                      ],
                    ),
            ),
        ],
      ),
    );
  }
}

const _days = [
  ('Sen', 'Senin'),
  ('Sel', 'Selasa'),
  ('Rab', 'Rabu'),
  ('Kam', 'Kamis'),
  ('Jum', 'Jumat'),
  ('Sab', 'Sabtu'),
  ('Min', 'Minggu'),
];

class WeekdayPicker extends StatelessWidget {
  const WeekdayPicker({
    super.key,
    required this.weekdays,
    required this.onChanged,
  });

  /// Bitmask, Senin 1 sampai Minggu 64.
  final int weekdays;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final count = [
      for (var i = 0; i < 7; i++)
        if (weekdays & (1 << i) != 0) i,
    ].length;
    return FormSection(
      label: 'Ulangi setiap',
      note: switch (count) {
        0 => 'Pilih minimal satu hari',
        7 => 'Setiap hari',
        _ => '$count hari per minggu',
      },
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          // Di layar sempit jaraknya mengecil supaya tombol tetap selebar 44.
          spacing: ((constraints.maxWidth - 7 * 44) / 6).clamp(0, 6),
          children: [
            for (final (index, (short, full)) in _days.indexed)
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ChoiceTile(
                    label: full,
                    selected: weekdays & (1 << index) != 0,
                    radius: AppRadius.dayButton,
                    onTap: () => onChanged(weekdays ^ (1 << index)),
                    builder: (color) => FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        short,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kartu dengan sakelar. Isiannya tampil hanya saat menyala.
class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.title,
    required this.offLabel,
    required this.enabled,
    required this.onEnabled,
    required this.fieldLabel,
    required this.field,
  });

  final String title;
  final String offLabel;
  final bool enabled;
  final ValueChanged<bool> onEnabled;
  final String fieldLabel;
  final Widget field;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 0, 14, 0),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.listCard),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          MergeSemantics(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 62),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: text.titleSmall),
                        Text(
                          enabled ? 'Aktif' : offLabel,
                          style: text.bodyMedium!.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(value: enabled, onChanged: onEnabled),
                ],
              ),
            ),
          ),
          if (enabled) ...[
            const Divider(height: 1, color: AppColors.cardBorder),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                spacing: 16,
                children: [
                  Text(fieldLabel, style: text.titleSmall),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: field,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class TargetField extends StatelessWidget {
  const TargetField({
    super.key,
    required this.enabled,
    required this.controller,
    required this.onEnabled,
  });

  final bool enabled;
  final TextEditingController controller;
  final ValueChanged<bool> onEnabled;

  @override
  Widget build(BuildContext context) {
    return _OptionCard(
      title: 'Target per hari',
      offLabel: 'Tanpa target',
      enabled: enabled,
      onEnabled: onEnabled,
      fieldLabel: 'Jumlah',
      field: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 212),
        child: Semantics(
          label: 'Target per hari',
          child: TextField(
            controller: controller,
            style: Theme.of(context).textTheme.titleMedium,
            decoration: InputDecoration(
              hintText: 'Misalnya, 8 gelas',
              isDense: true,
              fillColor: AppColors.field,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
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
    );
  }
}

const _reminderStep = 15;

/// Jam pengingat per 15 menit. Mengetuk jamnya membuka pemilih waktu.
class ReminderField extends StatelessWidget {
  const ReminderField({
    super.key,
    required this.enabled,
    required this.minutes,
    required this.onEnabled,
    required this.onChanged,
  });

  final bool enabled;
  final int minutes;
  final ValueChanged<bool> onEnabled;
  final ValueChanged<int> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await pickTime(
      context,
      label: 'Pengingat',
      minutes: minutes,
    );
    if (picked == null) return;
    onChanged((picked / _reminderStep).round() * _reminderStep % minutesPerDay);
  }

  @override
  Widget build(BuildContext context) {
    return _OptionCard(
      title: 'Pengingat',
      offLabel: 'Mati',
      enabled: enabled,
      onEnabled: onEnabled,
      fieldLabel: 'Jam',
      field: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        spacing: 8,
        children: [
          _step(AppIcons.minus, 'lebih awal', -_reminderStep),
          Flexible(
            child: Semantics(
              label: 'Jam pengingat ${formatClock(minutes)}',
              button: true,
              onTap: () => _pick(context),
              excludeSemantics: true,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.smallField),
                  onTap: () => _pick(context),
                  child: SizedBox(
                    width: 64,
                    height: 44,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatClock(minutes),
                        style: Theme.of(context).textTheme.titleLarge!
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          _step(AppIcons.plus, 'lebih lambat', _reminderStep),
        ],
      ),
    );
  }

  Widget _step(String icon, String direction, int change) => IconButton(
    tooltip: 'Pengingat 15 menit $direction',
    style: IconButton.styleFrom(
      fixedSize: const Size.square(44),
      backgroundColor: AppColors.smallButton,
      side: const BorderSide(color: AppColors.buttonBorder),
    ),
    onPressed: () => onChanged((minutes + change) % minutesPerDay),
    icon: StrokeIcon(icon, color: AppColors.text, size: 18, strokeWidth: 2.2),
  );
}
