import '../services/sound_effects.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../widgets/navigation.dart';
import 'secondary_screen.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  Widget _vpControl({
    required int value,
    required VoidCallback onDecrease,
    required VoidCallback onIncrease,
    required bool canDecrease,
    required bool canIncrease,
  }) {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      IconButton(
        tooltip: 'Remove 1 VP',
        icon: const Icon(Icons.remove, size: 18),
        onPressed: SoundEffects.press(canDecrease ? onDecrease : null),
        constraints: const BoxConstraints(minWidth: 30, minHeight: 40),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
      ),
      SizedBox(
        width: 23,
        child: Text('$value',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      IconButton(
        tooltip: 'Add 1 VP',
        icon: const Icon(Icons.add, size: 18),
        onPressed: SoundEffects.press(canIncrease ? onIncrease : null),
        constraints: const BoxConstraints(minWidth: 30, minHeight: 40),
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
      ),
    ]);
  }

  Widget _scoreTable(BuildContext context, GameProvider state) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('SCORING BY ROUND',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Table(
        border: TableBorder.all(color: Theme.of(context).colorScheme.onSurface),
        columnWidths: const {
          0: FlexColumnWidth(1.05),
          1: FlexColumnWidth(1.55),
          2: FlexColumnWidth(1.55),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          const TableRow(children: [
            Padding(
                padding: EdgeInsets.all(8),
                child: Text('Round',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold))),
            Padding(
                padding: EdgeInsets.all(8),
                child: Text('Primary VP',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold))),
            Padding(
                padding: EdgeInsets.all(8),
                child: Text('Secondary VP',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.bold))),
          ]),
          for (var i = 0; i < 5; i++)
            TableRow(children: [
              Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text('${i + 1}', textAlign: TextAlign.center)),
              _vpControl(
                value: state.primary[i],
                canDecrease: state.primary[i] > 0,
                canIncrease: state.primary[i] < 15 && state.primaryTotal < 45,
                onDecrease: () => state.setPrimary(i, state.primary[i] - 1),
                onIncrease: () => state.setPrimary(i, state.primary[i] + 1),
              ),
              _vpControl(
                value: state.secondary[i],
                canDecrease:
                    state.secondary[i] > state.lockedSecondaryPoints(i),
                canIncrease:
                    state.secondary[i] < 15 && state.secondaryTotal < 45,
                onDecrease: () => state.setSecondary(i, state.secondary[i] - 1),
                onIncrease: () => state.setSecondary(i, state.secondary[i] + 1),
              ),
            ]),
        ],
      ),
      const SizedBox(height: 12),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Primary: ${state.primaryTotal} / 45',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        Text('Secondary: ${state.secondaryTotal} / 45',
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameProvider>();
    if (!state.hasGame) {
      return Scaffold(
        appBar: AppBar(
            title: Row(mainAxisSize: MainAxisSize.min, children: const [
          Icon(Icons.track_changes, size: 18),
          SizedBox(width: 8),
          Text('Score Sheet')
        ])),
        body: const Center(child: Text('Start a new game from Home.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
          title: Row(mainAxisSize: MainAxisSize.min, children: const [
        Icon(Icons.track_changes, size: 18),
        SizedBox(width: 8),
        Text('Score Sheet')
      ])),
      bottomNavigationBar: const GameNavigation(index: 0),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        Text('${state.army} / ${state.detachment}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        Text('${state.mission} · ${state.gameSize} pts'),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Battle Round',
              style: TextStyle(fontWeight: FontWeight.bold)),
          Row(children: [
            IconButton(
                tooltip: 'Previous round',
                onPressed: SoundEffects.press(state.round > 1
                    ? () => state.changeRound(state.round - 1)
                    : null),
                icon: const Icon(Icons.remove)),
            Text('${state.round} / 5',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            IconButton(
                tooltip: 'Next round',
                onPressed: SoundEffects.press(state.round < 5
                    ? () => state.changeRound(state.round + 1)
                    : null),
                icon: const Icon(Icons.add)),
          ]),
        ]),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Command Points',
              style: TextStyle(fontWeight: FontWeight.bold)),
          Row(children: [
            IconButton(
                onPressed:
                    SoundEffects.press(() => state.changeCp(state.cp - 1)),
                icon: const Icon(Icons.remove)),
            Text('${state.cp}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            IconButton(
                onPressed:
                    SoundEffects.press(() => state.changeCp(state.cp + 1)),
                icon: const Icon(Icons.add)),
          ]),
        ]),
        const SizedBox(height: 12),
        _scoreTable(context, state),
        const SizedBox(height: 20),
        Text('Active Secondaries (${state.active.length})',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        if (state.active.isEmpty)
          const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No active cards')),
        for (final card in state.active)
          ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(card.name),
              subtitle: Text('Up to ${card.points} VP')),
        OutlinedButton(
          onPressed: SoundEffects.press(() => Navigator.pushReplacement(
              context,
              MaterialPageRoute<void>(
                  builder: (_) => const SecondaryScreen()))),
          child: const Text('Manage Secondary Deck'),
        ),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Other VP'),
          Row(children: [
            IconButton(
                onPressed: SoundEffects.press(
                    () => state.changeBonus(state.bonus - 1)),
                icon: const Icon(Icons.remove)),
            Text('${state.bonus}'),
            IconButton(
                onPressed: SoundEffects.press(
                    () => state.changeBonus(state.bonus + 1)),
                icon: const Icon(Icons.add)),
          ]),
        ]),
        const Divider(thickness: 1),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('TOTAL SCORE',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          Text('${state.total} / 100',
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        ]),
      ]),
    );
  }
}
