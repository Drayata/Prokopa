import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/widgets/app_scaffold.dart';
import 'navbar.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return AppScaffold(
      // Navbar tetap di bawah, tidak naik menutupi hasil pencarian.
      resizeForKeyboard: false,
      child: Stack(
        children: [
          Positioned.fill(child: shell),
          Positioned(
            left: 28,
            right: 28,
            bottom: 24 + bottomInset,
            child: Navbar(
              currentIndex: shell.currentIndex,
              onSelected: (index) => shell.goBranch(
                index,
                initialLocation: index == shell.currentIndex,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
