import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../widgets/navigation.dart';
import '../widgets/deployment_reference.dart';

class MissionScreen extends StatelessWidget {
  const MissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameProvider>();
    final mission = state.selectedMission;
    const heading = TextStyle(fontWeight: FontWeight.bold, fontSize: 16);
    return Scaffold(
      appBar: AppBar(
          title: Row(children: const [
        Icon(Icons.map_outlined, size: 18),
        SizedBox(width: 8),
        Text('Mission')
      ])),
      bottomNavigationBar: const GameNavigation(index: 1),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(mission?.name ?? state.mission,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Text('Your disposition: ${state.disposition}'),
        Text('Opponent disposition: ${state.opponentDisposition}'),
        Text('Deployment: ${state.deployment}'),
        const SizedBox(height: 24),
        const Text('Mission Objectives', style: heading),
        const SizedBox(height: 8),
        Text(mission?.description ?? 'Mission reference unavailable.'),
        const SizedBox(height: 20),
        const Text('Primary Scoring', style: heading),
        const SizedBox(height: 8),
        Text(mission?.scoring ??
            'Refer to the selected Chapter Approved primary mission card.'),
        const SizedBox(height: 8),
        Text('Timing: ${mission?.scoringTiming ?? 'Check the mission card'}'),
        const SizedBox(height: 24),
        const Text('Deployment Layout', style: heading),
        const SizedBox(height: 8),
        DeploymentReference(
          key: ValueKey(state.deployment),
          deployment: state.deployment,
        ),
        const SizedBox(height: 24),
        const Text('Rules Reference', style: heading),
        const SizedBox(height: 8),
        const SelectableText('https://gdmissions.app/11th/primary-missions'),
      ]),
    );
  }
}
