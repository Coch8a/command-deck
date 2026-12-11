import '../services/sound_effects.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/game_models.dart';
import '../providers/game_provider.dart';
import '../widgets/navigation.dart';

class SecondaryScreen extends StatelessWidget {
  const SecondaryScreen({super.key});

  Future<void> _score(
      BuildContext context, GameProvider state, SecondaryObjective card) async {
    final allowed = state.allowedAward(card);
    final choices = card.scoreOptions.isEmpty
        ? [for (var i = 0; i <= allowed; i++) i]
        : card.scoreOptions.where((v) => v <= allowed).toList();
    if (choices.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Not enough VP capacity in this round.')),
      );
      return;
    }
    final score = await showDialog<int>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              title: Text('Score ${card.name}'),
              content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(card.description),
                    const SizedBox(height: 12),
                    const Text(
                        'Choose the VP earned after checking the conditions:'),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, children: [
                      for (final value in choices)
                        OutlinedButton(
                            onPressed: SoundEffects.press(
                                () => Navigator.pop(dialogContext, value)),
                            child: Text('$value VP'))
                    ]),
                  ]),
              actions: [
                TextButton(
                    onPressed:
                        SoundEffects.press(() => Navigator.pop(dialogContext)),
                    child: const Text('Cancel'))
              ],
            ));
    if (score != null && !state.complete(card.id, score) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to record score.')));
    }
  }

  Future<void> _discardForCp(BuildContext context, GameProvider state) async {
    final ids = <String>{};
    final chosen = await showDialog<List<String>>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
            builder: (context, change) => AlertDialog(
                  title: const Text('End-turn discard'),
                  content: SingleChildScrollView(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Text(
                        'Select one or more cards to discard for 1 CP total.'),
                    for (final card in state.active)
                      CheckboxListTile(
                        title: Text(card.name),
                        value: ids.contains(card.id),
                        onChanged: SoundEffects.selection((v) => change(() {
                              if (v == true) {
                                ids.add(card.id);
                              } else {
                                ids.remove(card.id);
                              }
                            })),
                      ),
                  ])),
                  actions: [
                    TextButton(
                        onPressed: SoundEffects.press(
                            () => Navigator.pop(dialogContext)),
                        child: const Text('Cancel')),
                    TextButton(
                        onPressed: SoundEffects.press(ids.isEmpty
                            ? null
                            : () => Navigator.pop(dialogContext, ids.toList())),
                        child: const Text('Discard and gain 1 CP')),
                  ],
                )));
    if (chosen != null) state.discardForCp(chosen);
  }

  Future<void> _confirmSpecial(
      BuildContext context, GameProvider state, SecondaryObjective card) async {
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
              title: Text('Replace ${card.name}?'),
              content: Text(
                  '${card.specialRule}\n\nConfirm that the special condition is met. This replacement costs no CP.'),
              actions: [
                TextButton(
                    onPressed:
                        SoundEffects.press(() => Navigator.pop(c, false)),
                    child: const Text('Cancel')),
                TextButton(
                    onPressed: SoundEffects.press(() => Navigator.pop(c, true)),
                    child: const Text('Replace')),
              ],
            ));
    if (confirmed == true &&
        !state.replaceSpecial(card.id) &&
        context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Replacement not available for this card now.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameProvider>();
    final inCommand = state.phase == 'command';
    final inEnd = state.phase == 'end';
    return Scaffold(
      appBar: AppBar(
          title: Row(children: const [
        Icon(Icons.layers_outlined, size: 18),
        SizedBox(width: 8),
        Flexible(
            child: Text('Tactical Secondaries',
                maxLines: 1, overflow: TextOverflow.ellipsis))
      ])),
      bottomNavigationBar: const GameNavigation(index: 4),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(
            'Round ${state.round}/5   ·   Deck ${state.remaining.length}   ·   Active ${state.active.length}'),
        Text('Secondary VP ${state.secondaryTotal}/45   ·   CP ${state.cp}'),
        const SizedBox(height: 12),
        Text(
            'Current step: ${inCommand ? 'Command phase' : inEnd ? 'End of turn' : 'Playing turn'}'),
        const SizedBox(height: 8),
        if (inCommand) ...[
          ElevatedButton(
              onPressed: SoundEffects.confirmation(
                  state.drawsUsed >= 2 || state.remaining.isEmpty
                      ? null
                      : state.drawTwo),
              child:
                  Text('Draw secondaries (${2 - state.drawsUsed} remaining)')),
          OutlinedButton(
              onPressed: SoundEffects.press(state.remaining.isEmpty ||
                      state.redrawUsed ||
                      state.cp < 1 ||
                      state.active.isEmpty
                  ? null
                  : () => _selectRedraw(context, state)),
              child: const Text(
                  'Replace 1 active card for 1 CP (once per battle)')),
          OutlinedButton(
              onPressed: SoundEffects.press(state.beginPlay),
              child: const Text('Finish Command phase')),
        ] else if (!inEnd) ...[
          OutlinedButton(
              onPressed: SoundEffects.press(state.beginEndTurn),
              child: const Text('Go to end of turn')),
        ] else ...[
          OutlinedButton(
              onPressed: SoundEffects.press(
                  state.endTurnCpClaimed || state.active.isEmpty
                      ? null
                      : () => _discardForCp(context, state)),
              child: const Text('Discard cards for 1 CP (once per turn)')),
          const Text(
              'Use the battle-round control on the score sheet to start the next round.'),
        ],
        OutlinedButton(
            onPressed: SoundEffects.press(state.undoSecondaryAction),
            child: const Text('Undo previous deck action')),
        const Divider(height: 28),
        const Text('ACTIVE MISSIONS',
            style: TextStyle(fontWeight: FontWeight.bold)),
        if (state.active.isEmpty)
          const Padding(
              padding: EdgeInsets.all(12),
              child: Text('No active secondary missions.')),
        for (final card in state.active)
          Card(
              child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(card.name,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(card.description),
                        const SizedBox(height: 8),
                        Text('Scoring: ${card.timing}'),
                        Text(
                            'Possible awards: ${card.scoreOptions.isEmpty ? 'up to ${card.points}' : card.scoreOptions.join(' / ')} VP'),
                        if (card.specialRule.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('Special: ${card.specialRule}'),
                        ],
                        const SizedBox(height: 12),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          ElevatedButton(
                              onPressed: SoundEffects.press(
                                  () => _score(context, state, card)),
                              child: const Text('Score and complete')),
                          if (inCommand &&
                              state.remaining.isNotEmpty &&
                              const <String>{
                                'a_grievous_blow',
                                'bring_it_down',
                                'behind_enemy_lines',
                                'defend_stronghold',
                                'forward_position',
                                'cleanse',
                                'plunder'
                              }.contains(card.id))
                            OutlinedButton(
                                onPressed: SoundEffects.press(() =>
                                    _confirmSpecial(context, state, card)),
                                child: const Text('Special replacement')),
                        ]),
                      ]))),
        const Divider(height: 28),
        const Text('COMPLETED / DISCARDED',
            style: TextStyle(fontWeight: FontWeight.bold)),
        if (state.resolved.isEmpty) const Text('No resolved cards yet.'),
        for (final entry in state.resolved.reversed)
          ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(entry.card.name),
              subtitle: Text(
                  'Round ${entry.round} · ${entry.completed ? 'Completed' : 'Discarded'}'),
              trailing: Text('${entry.awarded} VP')),
      ]),
    );
  }

  Future<void> _selectRedraw(BuildContext context, GameProvider state) async {
    final selected = await showDialog<String>(
        context: context,
        builder: (c) => SimpleDialog(
              title: const Text('Choose a card to replace (1 CP)'),
              children: [
                for (final card in state.active)
                  SimpleDialogOption(
                      onPressed:
                          SoundEffects.press(() => Navigator.pop(c, card.id)),
                      child: Text(card.name))
              ],
            ));
    if (selected != null) state.redraw(selected);
  }
}
