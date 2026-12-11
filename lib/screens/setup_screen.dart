import '../services/sound_effects.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../models/army_options.dart';
import 'game_screen.dart';
import '../widgets/deployment_reference.dart';
import '../widgets/detachment_selector.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  static const dispositions = [
    'Take and Hold',
    'Purge the Foe',
    'Disruption',
    'Reconnaissance',
    'Priority Assets',
  ];
  static const deployments = [
    'Dawn of War',
    'Hammer and Anvil',
    'Search and Destroy',
    'Tipping Point',
    'Sweeping Engagement',
    'Crucible of Battle',
  ];
  String ownDisposition = 'Take and Hold';
  String opponentDisposition = 'Take and Hold';
  String deployment = 'Dawn of War';
  int? gameSize;
  String? selectedArmy;
  List<String>? selectedDetachments;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameProvider>();
    final missions = state.catalog?.missions ?? [];
    if (missions.isEmpty) {
      return Scaffold(
          appBar: AppBar(title: const Text('New Game')),
          body: const Center(child: Text('Mission data unavailable.')));
    }
    final options = missions.where((m) =>
        m.disposition == ownDisposition &&
        m.opponentDisposition == opponentDisposition);
    final selected = options.isNotEmpty ? options.first : missions.first;
    final selectedSize = gameSize ?? state.defaultGameSize;
    final army = selectedArmy ?? state.defaultArmy;
    final chosen = selectedDetachments ??
        (selectedArmy == null ? state.defaultDetachments : <String>[]);
    final selectedNames = ArmyOptions.sanitize(army, selectedSize, chosen);
    return Scaffold(
      appBar: AppBar(title: const Text('New Game')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButtonFormField<String>(
          key: ValueKey('setupArmy-$army'),
          initialValue: army,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Army'),
          items: ArmyOptions.armies
              .map((name) => DropdownMenuItem(value: name, child: Text(name)))
              .toList(),
          onChanged: SoundEffects.selection((value) => setState(() {
                selectedArmy = value;
                selectedDetachments = value == null
                    ? <String>[]
                    : [
                        if (ArmyOptions.initialDetachment(value).isNotEmpty)
                          ArmyOptions.initialDetachment(value),
                      ];
              })),
        ),
        const SizedBox(height: 16),
        DetachmentSelector(
          army: army,
          gameSize: selectedSize,
          selected: selectedNames,
          onChanged: (value) {
            SoundEffects.toggle();
            setState(() => selectedDetachments = value);
          },
        ),
        if (ArmyOptions.optionsFor(army).isNotEmpty && selectedNames.isEmpty)
          const Text('Choose at least one detachment.'),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          key: const ValueKey('ownDisposition'),
          initialValue: ownDisposition,
          isExpanded: true,
          decoration:
              const InputDecoration(labelText: 'Your Force Disposition'),
          items: dispositions
              .map((d) => DropdownMenuItem(value: d, child: Text(d)))
              .toList(),
          onChanged: SoundEffects.selection((v) {
            if (v != null) setState(() => ownDisposition = v);
          }),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          key: const ValueKey('opponentDisposition'),
          initialValue: opponentDisposition,
          isExpanded: true,
          decoration:
              const InputDecoration(labelText: 'Opponent Force Disposition'),
          items: dispositions
              .map((d) => DropdownMenuItem(value: d, child: Text(d)))
              .toList(),
          onChanged: SoundEffects.selection((v) {
            if (v != null) setState(() => opponentDisposition = v);
          }),
        ),
        const SizedBox(height: 16),
        const Text('Primary Mission',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(selected.name),
        const SizedBox(height: 8),
        const Text('Mission selected from the Force Disposition matchup.',
            style: TextStyle(fontSize: 12)),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          key: const ValueKey('deployment'),
          initialValue: deployment,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Deployment Map'),
          items: deployments
              .map((d) => DropdownMenuItem(value: d, child: Text(d)))
              .toList(),
          onChanged: SoundEffects.selection((v) {
            if (v != null) setState(() => deployment = v);
          }),
        ),
        const SizedBox(height: 12),
        const Text('Deployment Preview',
            style: TextStyle(fontWeight: FontWeight.bold)),
        DeploymentReference(
          key: ValueKey(deployment),
          deployment: deployment,
          showKey: false,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          initialValue: selectedSize,
          decoration: const InputDecoration(labelText: 'Game Size'),
          items: [1000, 2000, 3000]
              .map((e) => DropdownMenuItem(value: e, child: Text('$e points')))
              .toList(),
          onChanged: SoundEffects.selection((v) => setState(() {
                gameSize = v;
                selectedDetachments = ArmyOptions.sanitize(
                    army, v ?? selectedSize, selectedNames);
              })),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
            onPressed: SoundEffects.confirmation(ArmyOptions.optionsFor(army)
                        .isNotEmpty &&
                    !ArmyOptions.isValidSelection(
                        army, selectedSize, selectedNames)
                ? null
                : () async {
                    if (state.hasGame) {
                      final ok = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                                title: const Text('Replace current game?'),
                                content: const Text(
                                    'Starting a new match overwrites the saved match.'),
                                actions: [
                                  TextButton(
                                      onPressed: SoundEffects.press(
                                          () => Navigator.pop(context, false)),
                                      child: const Text('Cancel')),
                                  TextButton(
                                      onPressed: SoundEffects.press(
                                          () => Navigator.pop(context, true)),
                                      child: const Text('Replace')),
                                ],
                              ));
                      if (ok != true || !context.mounted) return;
                    }
                    state.startGame(
                      selectedArmy: army,
                      selectedDetachments: selectedNames,
                      selectedMission: selected.name,
                      selectedSize: selectedSize,
                      selectedDeployment: deployment,
                      selectedDisposition: ownDisposition,
                      selectedOpponentDisposition: opponentDisposition,
                    );
                    if (!context.mounted) return;
                    Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute<void>(
                            builder: (_) => const GameScreen()),
                        (r) => r.isFirst);
                  }),
            child: const Text('Start Game')),
      ]),
    );
  }
}
