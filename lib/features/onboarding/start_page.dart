import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../core/save_guard.dart';
import '../../core/text_limit.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/form_page.dart';
import '../../core/widgets/mountain_painter.dart';
import '../../data/providers.dart';
import '../../data/settings_repository.dart';

/// Layar pertama setelah aplikasi dipasang. Namanya boleh dikosongkan.
class StartPage extends ConsumerStatefulWidget {
  const StartPage({super.key});

  @override
  ConsumerState<StartPage> createState() => _StartPageState();
}

class _StartPageState extends ConsumerState<StartPage> {
  final _name = TextEditingController();
  var _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _finish(String destination) async {
    setState(() => _saving = true);
    final settings = ref.read(settingsRepositoryProvider);
    final name = _name.text.trim();
    final saved = await trySave(context, () async {
      if (name.isNotEmpty) await settings.set(SettingKey.name, name);
      await settings.set(SettingKey.onboardingDone, 'true');
    });
    if (!mounted) return;
    if (saved) {
      context.go(destination);
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppScaffold(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ExcludeSemantics(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(AppRadius.startImage),
                        ),
                        child: CustomPaint(
                          size: const Size.fromHeight(300),
                          painter: MountainPainter(
                            progress: 0.198,
                            showTrail: true,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 44, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            header: true,
                            child: Text('Prokopa', style: text.displayMedium),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Maju sedikit, setiap hari.',
                            style: text.bodyLarge!.copyWith(
                              height: 25 / 17,
                              color: AppColors.navIcon,
                            ),
                          ),
                          const SizedBox(height: 41),
                          FormSection(
                            label: 'Nama panggilan',
                            child: Semantics(
                              label: 'Nama panggilan',
                              child: TextField(
                                controller: _name,
                                textCapitalization: TextCapitalization.words,
                                textInputAction: TextInputAction.done,
                                inputFormatters: [
                                  limitRunes(userNameMaxLength),
                                ],
                                style: text.bodyLarge!.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                                decoration: const InputDecoration(
                                  hintText: 'Tulis namamu',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 6,
                      children: [
                        FilledButton(
                          onPressed: _saving
                              ? null
                              : () => _finish('/habits/new'),
                          child: const Text('Buat habit pertama'),
                        ),
                        TextButton(
                          style: TextButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            foregroundColor: AppColors.navIcon,
                            textStyle: text.titleSmall,
                          ),
                          onPressed: _saving
                              ? null
                              : () => _finish('/dashboard'),
                          child: const Text('Nanti saja'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
