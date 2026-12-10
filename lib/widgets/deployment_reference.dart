import '../services/sound_effects.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';

/// Deployment diagrams and the accompanying reference key.
///
/// The maps are simplified references, not exact objective or terrain layouts.
class DeploymentReference extends StatefulWidget {
  const DeploymentReference(
      {super.key, required this.deployment, this.showKey = true});

  final String deployment;
  final bool showKey;

  @override
  State<DeploymentReference> createState() => _DeploymentReferenceState();
}

class _DeploymentReferenceState extends State<DeploymentReference> {
  static const fileNames = <String, String>{
    'Dawn of War': 'dawn_of_war',
    'Hammer and Anvil': 'hammer_and_anvil',
    'Search and Destroy': 'search_and_destroy',
    'Tipping Point': 'tipping_point',
    'Sweeping Engagement': 'sweeping_engagement',
    'Crucible of Battle': 'crucible_of_battle',
  };

  static const dimensions = <String, String>{
    'Dawn of War':
        'Deployment zones: 12" deep from the long battlefield edges.',
    'Hammer and Anvil':
        'Deployment zones: 18" deep from the short battlefield edges.',
    'Search and Destroy':
        'Opposite corner zones; central exclusion is approximately 9". Check the official deployment card.',
    'Tipping Point':
        'Stepped short-edge zones. Check the official card for exact step distances.',
    'Sweeping Engagement':
        'Stepped long-edge zones. Check the official card for exact step distances.',
    'Crucible of Battle':
        'Diagonal short-edge zones. Check the official card for exact boundaries.',
  };

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GameProvider>();
    final showInches = provider.showInchMeasurements;
    final file = fileNames[widget.deployment];
    final muted = Theme.of(context).colorScheme.onSurface;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Show inch measurements'),
        subtitle:
            const Text('Hide or show the measurement marks on the diagram.'),
        value: showInches,
        onChanged: SoundEffects.selection((value) => context
            .read<GameProvider>()
            .setShowInchMeasurements(value ?? false)),
        controlAffinity: ListTileControlAffinity.leading,
      ),
      if (file != null)
        Image.asset(
          'assets/images/deployments/${file}_${showInches ? 'inches' : 'plain'}.png',
          fit: BoxFit.contain,
          semanticLabel:
              '${widget.deployment} deployment diagram${showInches ? ' with inch measurements' : ''}',
        )
      else
        const Text('Deployment diagram unavailable.'),
      if (showInches) ...[
        const SizedBox(height: 8),
        const Text('Battlefield: 60" × 44"',
            style: TextStyle(fontWeight: FontWeight.bold)),
        Text(dimensions[widget.deployment] ??
            'Refer to the official deployment card.'),
      ],
      const SizedBox(height: 8),
      Text(
        'Simplified reference only. Objective and terrain markers are illustrative. '
        'Use the official deployment card for exact setup positions.',
        style: TextStyle(fontSize: 12, color: muted),
      ),
      if (widget.showKey) ...[
        const SizedBox(height: 20),
        const DeploymentCardKey(),
      ],
    ]);
  }
}

/// Monochrome version of the deployment-card key, with named symbols.
class DeploymentCardKey extends StatelessWidget {
  const DeploymentCardKey({super.key});

  @override
  Widget build(BuildContext context) {
    const bold = TextStyle(fontWeight: FontWeight.bold);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Deployment Card Key',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      const Text('Deployment zones', style: bold),
      const SizedBox(height: 6),
      const _KeyEntry(
          symbol: 'A',
          name: 'Attacker deployment zone',
          description:
              'Attacker units set up wholly within this zone. Dark grey on the diagram (red on official cards).'),
      const _KeyEntry(
          symbol: 'D',
          name: 'Defender deployment zone',
          description:
              'Defender units set up wholly within this zone. Light grey on the diagram (blue on official cards).'),
      const _KeyEntry(
          symbol: '—',
          name: 'No Man’s Land',
          description:
              'Any battlefield area that is outside both deployment zones.'),
      const SizedBox(height: 12),
      const Text('Territory and battlefield edges', style: bold),
      const SizedBox(height: 6),
      const _KeyEntry(
          symbol: 'A½',
          name: 'Attacker territory',
          description:
              'The half of the battlefield containing the Attacker’s deployment zone.'),
      const _KeyEntry(
          symbol: 'D½',
          name: 'Defender territory',
          description:
              'The half of the battlefield containing the Defender’s deployment zone.'),
      const _KeyEntry(
          symbol: 'A│',
          name: 'Attacker battlefield edge',
          description: 'The designated Attacker edge of the board.'),
      const _KeyEntry(
          symbol: 'D│',
          name: 'Defender battlefield edge',
          description: 'The designated Defender edge of the board.'),
      const SizedBox(height: 12),
      const Text('Objective points', style: bold),
      const SizedBox(height: 6),
      const _KeyEntry(
          symbol: 'H',
          name: 'Home objective',
          description: 'Home objective point (square in the diagrams).'),
      const _KeyEntry(
          symbol: 'C',
          name: 'Central objective',
          description: 'Central objective point (circle in the diagrams).'),
      const _KeyEntry(
          symbol: 'E',
          name: 'Expansion objective',
          description: 'Expansion objective point (diamond in the diagrams).'),
      const SizedBox(height: 12),
      const Text('Terrain symbols', style: bold),
      const SizedBox(height: 6),
      const _KeyEntry(
          symbol: 'DT',
          name: 'Dense terrain',
          description:
              'Green on the official key. Letters on a terrain feature identify its matching terrain component.'),
      const _KeyEntry(
          symbol: 'LT',
          name: 'Light terrain',
          description:
              'Yellow on the official key. Letters correspond to the marked terrain set component.'),
      const _KeyEntry(
          symbol: '≠',
          name: 'Separate terrain areas',
          description: 'The shown features count as separate terrain areas.'),
      const _KeyEntry(
          symbol: '◎',
          name: 'Single terrain area',
          description: 'The shown features are treated as one terrain area.'),
    ]);
  }
}

class _KeyEntry extends StatelessWidget {
  const _KeyEntry(
      {required this.symbol, required this.name, required this.description});
  final String symbol;
  final String name;
  final String description;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 42,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                border:
                    Border.all(color: Theme.of(context).colorScheme.onSurface)),
            child: Text(symbol,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(description),
              ])),
        ]),
      );
}
