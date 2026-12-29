import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/providers.dart';
import '../data/reminder_sync.dart';
import 'router.dart';
import 'theme.dart';

class ProkopaApp extends ConsumerStatefulWidget {
  const ProkopaApp({super.key});

  @override
  ConsumerState<ProkopaApp> createState() => _ProkopaAppState();
}

class _ProkopaAppState extends ConsumerState<ProkopaApp> {
  /// Null sampai diketahui layar mana yang dibuka lebih dulu.
  GoRouter? _router;

  @override
  void initState() {
    super.initState();
    _openFirstPage();
  }

  Future<void> _openFirstPage() async {
    var isFirstRun = false;
    try {
      isFirstRun = await ref.read(settingsRepositoryProvider).isFirstRun();
    } on Exception {
      // Dashboard menampilkan sendiri pesan kalau database tidak bisa dibuka.
    }
    if (!mounted) return;
    setState(
      () => _router = createRouter(
        initialLocation: isFirstRun ? '/start' : '/dashboard',
      ),
    );
  }

  @override
  void dispose() {
    _router?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(reminderSyncProvider);
    final router = _router;
    if (router == null) return const ColoredBox(color: AppColors.field);
    return MaterialApp.router(
      title: 'Prokopa',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: router,
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
