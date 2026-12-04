import 'package:material_ui/material_ui.dart';

import '../features/home/home_screen.dart';
import '../features/library/library_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/rankings/rankings_screen.dart';
import 'l10n.dart';

/// Navegação principal: 4 abas, no máximo 2 toques até uma partida.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Só a aba visível é construída: abas fora da tela não ocupam memória.
    final body = switch (_index) {
      0 => HomeScreen(onOpenLibrary: () => setState(() => _index = 1)),
      1 => const LibraryScreen(),
      2 => const RankingsScreen(),
      _ => const ProfileScreen(),
    };
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home), label: l.navHome),
          NavigationDestination(icon: const Icon(Icons.grid_view_outlined),
              selectedIcon: const Icon(Icons.grid_view), label: l.navGames),
          NavigationDestination(icon: const Icon(Icons.emoji_events_outlined),
              selectedIcon: const Icon(Icons.emoji_events), label: l.navRankings),
          NavigationDestination(icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person), label: l.navProfile),
        ],
      ),
    );
  }
}
