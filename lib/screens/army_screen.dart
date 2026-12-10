import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import '../models/army_options.dart';
import '../models/game_models.dart';
import '../widgets/navigation.dart';

class ArmyScreen extends StatelessWidget {
  const ArmyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameProvider>();
    final supported = ArmyOptions.hasBundledRules(state.army, state.detachment);
    final rules =
        supported ? (state.catalog?.rules ?? <RuleEntry>[]) : <RuleEntry>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Army Rules')),
      bottomNavigationBar: const GameNavigation(index: 2),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(state.army,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(state.detachment.isEmpty
              ? 'No detachment selected'
              : state.detachment),
          const SizedBox(height: 16),
          if (rules.isEmpty)
            const Text(
                'No rules reference is available for the selected army and detachment.'),
          for (final rule in rules)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(rule.name),
              subtitle: Text(rule.category),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (rule.timing.isNotEmpty) ...[
                          Text('When: ${rule.timing}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                        ],
                        Text(rule.summary),
                        if (rule.details.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(rule.details),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
