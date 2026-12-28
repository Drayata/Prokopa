import 'package:material_ui/material_ui.dart';

import 'router.dart';
import 'theme.dart';

class ProkopaApp extends StatefulWidget {
  const ProkopaApp({super.key});

  @override
  State<ProkopaApp> createState() => _ProkopaAppState();
}

class _ProkopaAppState extends State<ProkopaApp> {
  final _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Prokopa',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      routerConfig: _router,
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
