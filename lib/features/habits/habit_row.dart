import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/widgets/stroke_icon.dart';
import '../../domain/habit_history.dart';
import 'category_view.dart';
import 'flame.dart';
import 'habit_day.dart';

/// Ketuk untuk mencentang, tahan 500 ms untuk membuka edit, geser ikonnya untuk
/// memindahkan. Harus berada di dalam [SliverReorderableList].
class HabitRow extends StatefulWidget {
  const HabitRow({
    super.key,
    required this.data,
    required this.index,
    required this.tab,
    required this.onToggle,
    required this.onEdit,
  });

  final HabitRowData data;

  /// Posisi di daftar.
  final int index;
  final HabitTab tab;
  final VoidCallback onToggle;

  /// Null untuk habit yang diarsipkan, karena tidak bisa diedit.
  final VoidCallback? onEdit;

  @override
  State<HabitRow> createState() => _HabitRowState();
}

class _HabitRowState extends State<HabitRow>
    with SingleTickerProviderStateMixin {
  late final _hold = AnimationController(
    vsync: this,
    duration: kLongPressTimeout,
  );

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _release() => _hold.value = 0;

  String get _meta {
    final (:habit, :done, :streak, :isDaily) = widget.data;
    final progress = switch (streak) {
      _ when widget.tab == HabitTab.yesterday && !done => 'belum dicatat',
      0 => 'belum ada runtunan',
      _ => '$streak ${isDaily ? 'hari' : 'kali'} beruntun',
    };
    return [?habit.target, progress].join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final (:habit, :done, :streak, isDaily: _) = widget.data;
    final text = Theme.of(context).textTheme;
    final flame = flameLevel(streak);
    final onEdit = widget.onEdit;

    return Semantics(
      // Bukan `container`, supaya menyatu dengan aksi pindah dari daftarnya.
      label: habit.name,
      value: _meta,
      checked: done,
      onTap: widget.onToggle,
      onLongPress: onEdit,
      onLongPressHint: onEdit == null ? null : 'Edit habit',
      excludeSemantics: true,
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _hold,
              builder: (context, child) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _hold.value,
                child: child,
              ),
              child: const ColoredBox(color: AppColors.habitHold),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 76),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Sentuhan ikon dipisah: menahannya tidak boleh membuka edit,
                  // karena itu awal dari menggeser.
                  ReorderableDragStartListener(
                    index: widget.index,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onToggle,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 14, right: 12),
                        child: Center(
                          child: _CategoryCircle(
                            icon: habit.category.icon,
                            done: done,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: widget.onToggle,
                      onLongPressDown: onEdit == null
                          ? null
                          : (_) => _hold.forward(from: 0),
                      onLongPressCancel: onEdit == null ? null : _release,
                      onLongPress: onEdit == null
                          ? null
                          : () {
                              Feedback.forLongPress(context);
                              _release();
                              onEdit();
                            },
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 8, 16, 8),
                        child: Row(
                          spacing: 12,
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 1,
                                children: [
                                  Text(
                                    habit.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.titleMedium,
                                  ),
                                  Text(
                                    _meta,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.bodyMedium!.copyWith(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (flame > 0) Flame(level: flame),
                            _CheckCircle(done: done),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCircle extends StatelessWidget {
  const _CategoryCircle({required this.icon, required this.done});

  final String icon;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? AppColors.habitCircle : AppColors.cardInner,
      ),
      child: StrokeIcon(
        icon,
        color: done ? AppColors.habitIcon : AppColors.textSecondary,
        size: 21,
      ),
    );
  }
}

class _CheckCircle extends StatelessWidget {
  const _CheckCircle({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? AppColors.habitBar : null,
        border: Border.all(
          width: 2,
          color: done ? AppColors.habitBar : AppColors.checkRing,
        ),
      ),
      child: done
          ? const StrokeIcon(
              AppIcons.check,
              color: AppColors.onHabit,
              size: 18,
              strokeWidth: 3,
            )
          : null,
    );
  }
}
