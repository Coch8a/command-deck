import '../services/sound_effects.dart';
import 'package:material_ui/material_ui.dart';
import '../screens/game_screen.dart';
import '../screens/mission_screen.dart';
import '../screens/army_screen.dart';
import '../screens/stratagem_screen.dart';
import '../screens/secondary_screen.dart';

class GameNavigation extends StatelessWidget {
  const GameNavigation({super.key, required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    const items = <(String, IconData)>[
      ('Score', Icons.track_changes),
      ('Mission', Icons.map_outlined),
      ('Rules', Icons.menu_book_outlined),
      ('Strats', Icons.bolt_outlined),
      ('Deck', Icons.layers_outlined),
    ];
    final pages = [
      const GameScreen(),
      const MissionScreen(),
      const ArmyScreen(),
      const StratagemScreen(),
      const SecondaryScreen(),
    ];
    return BottomNavigationBar(
      currentIndex: index,
      type: BottomNavigationBarType.fixed,
      showUnselectedLabels: true,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      selectedItemColor: Theme.of(context).colorScheme.onSurface,
      unselectedItemColor:
          Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
      items: [
        for (final item in items)
          BottomNavigationBarItem(
            icon: Icon(item.$2, size: 18),
            label: item.$1,
          ),
      ],
      onTap: SoundEffects.selection<int>((next) {
        if (next == index) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => pages[next]),
        );
      }),
    );
  }
}
