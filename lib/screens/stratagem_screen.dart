import '../services/sound_effects.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import '../models/army_options.dart';
import '../models/game_models.dart';
import '../widgets/navigation.dart';
import '../widgets/stratagem_filter.dart';

class StratagemScreen extends StatefulWidget {
  const StratagemScreen({super.key});

  @override
  State<StratagemScreen> createState() => _StratagemScreenState();
}

class _StratagemScreenState extends State<StratagemScreen> {
  String search = '';
  String phase = 'All';
  int? cp;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameProvider>();
    final supported = state.army == ArmyOptions.supportedArmy;
    final catalog = state.catalog;
    final entries = <Stratagem>[
      if (supported && catalog != null)
        for (final name in state.detachments)
          ...catalog.stratagemsForDetachment(name),
    ];
    final filtered =
        filterStratagems(entries, search: search, phase: phase, cp: cp);
    return Scaffold(
      appBar: AppBar(
          title: Row(children: const [
        Icon(Icons.bolt_outlined, size: 18),
        SizedBox(width: 8),
        Text('Stratagems')
      ])),
      bottomNavigationBar: const GameNavigation(index: 3),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(state.army,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(state.detachments.isEmpty
              ? 'No detachment selected'
              : state.detachments.join(' + ')),
          if (!supported)
            const Text(
                'No stratagem reference is available for this selection.'),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(labelText: 'Search stratagems'),
            onChanged: (value) => setState(() => search = value),
          ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final option in const [
              'All',
              'Command',
              'Movement',
              'Shooting',
              'Fight'
            ])
              ChoiceChip(
                label: Text(option),
                selected: phase == option,
                onSelected: SoundEffects.selection(
                    (_) => setState(() => phase = option)),
              ),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            ChoiceChip(
                label: const Text('Any CP'),
                selected: cp == null,
                onSelected:
                    SoundEffects.selection((_) => setState(() => cp = null))),
            ChoiceChip(
                label: const Text('1 CP'),
                selected: cp == 1,
                onSelected:
                    SoundEffects.selection((_) => setState(() => cp = 1))),
            ChoiceChip(
                label: const Text('2 CP'),
                selected: cp == 2,
                onSelected:
                    SoundEffects.selection((_) => setState(() => cp = 2))),
          ]),
          const SizedBox(height: 12),
          Text('${filtered.length} stratagems'),
          for (final entry in filtered)
            ExpansionTile(
              onExpansionChanged: (_) => SoundEffects.toggle(),
              tilePadding: EdgeInsets.zero,
              title: Text('${entry.name} · ${entry.cp} CP'),
              subtitle: Text(entry.phase),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Detail(label: 'When', value: entry.when),
                      _Detail(label: 'Target', value: entry.target),
                      _Detail(
                          label: 'Effect',
                          value: entry.effect.isEmpty
                              ? entry.summary
                              : entry.effect),
                    ],
                  ),
                ),
              ],
            ),
          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('No matching stratagems.'),
            ),
        ],
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(value.isEmpty ? 'See current rules reference.' : value),
          ],
        ),
      );
}
