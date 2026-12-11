import '../services/sound_effects.dart';
import 'package:material_ui/material_ui.dart';

import '../models/army_options.dart';

/// Compact multi-detachment selector shared by Settings and New Game.
/// Selection validation stays in ArmyOptions, not in this UI widget.
class DetachmentSelector extends StatelessWidget {
  const DetachmentSelector({
    super.key,
    required this.army,
    required this.gameSize,
    required this.selected,
    required this.onChanged,
  });

  final String army;
  final int gameSize;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  bool _canAdd(DetachmentOption option) {
    if (selected.contains(option.name)) return false;
    return ArmyOptions.isValidSelection(
      army,
      gameSize,
      [...selected, option.name],
    );
  }

  Future<void> _openPicker(BuildContext context) async {
    final chosen = await showDialog<String>(
      context: context,
      builder: (_) => _DetachmentPickerDialog(
        options: ArmyOptions.optionsFor(army),
        selected: selected,
        canAdd: _canAdd,
        spent: ArmyOptions.spentFor(army, selected),
        budget: ArmyOptions.budgetFor(gameSize),
      ),
    );
    if (chosen == null) return;
    final updated = [...selected, chosen];
    if (ArmyOptions.isValidSelection(army, gameSize, updated)) {
      onChanged(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = ArmyOptions.optionsFor(army);
    if (options.isEmpty) {
      return const Text('No detachment options available for this army.');
    }

    final spent = ArmyOptions.spentFor(army, selected);
    final budget = ArmyOptions.budgetFor(gameSize);
    final hasRoom = options.any(_canAdd);
    final special = gameSize <= 1000 &&
        selected.length == 1 &&
        ArmyOptions.optionsFor(army)
            .any((option) => option.name == selected.first && option.dp == 3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Detachments',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Text('$spent / $budget DP'),
          ],
        ),
        const SizedBox(height: 8),
        if (selected.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('No detachments selected.'),
          ),
        for (final name in selected)
          Padding(
            key: ValueKey('selected-detachment-$name'),
            padding: const EdgeInsets.only(bottom: 7),
            child: Container(
              decoration: BoxDecoration(
                border:
                    Border.all(color: Theme.of(context).colorScheme.outline),
              ),
              padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                options
                                    .firstWhere((o) => o.name == name)
                                    .disposition,
                                textAlign: TextAlign.end,
                                softWrap: true,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${options.firstWhere((o) => o.name == name).dp} DP',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove $name',
                    icon: const Icon(Icons.close),
                    onPressed: SoundEffects.press(() => onChanged(
                          selected.where((item) => item != name).toList(),
                        )),
                  ),
                ],
              ),
            ),
          ),
        OutlinedButton.icon(
          key: const ValueKey('add-detachment-button'),
          onPressed:
              SoundEffects.press(hasRoom ? () => _openPicker(context) : null),
          icon: const Icon(Icons.add),
          label: const Text('Add Detachment'),
        ),
        if (!hasRoom && selected.isNotEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'No additional detachments fit the remaining DP. Remove one to change your selection.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        if (special)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              '1,000-point exception: a single 3 DP detachment is allowed.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        if (gameSize == 3000)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'The app currently uses a 3 DP budget at 3,000 points; confirm your event rules.',
              style: TextStyle(fontSize: 12),
            ),
          ),
      ],
    );
  }
}

class _DetachmentPickerDialog extends StatefulWidget {
  const _DetachmentPickerDialog({
    required this.options,
    required this.selected,
    required this.canAdd,
    required this.spent,
    required this.budget,
  });

  final List<DetachmentOption> options;
  final List<String> selected;
  final bool Function(DetachmentOption) canAdd;
  final int spent;
  final int budget;

  @override
  State<_DetachmentPickerDialog> createState() =>
      _DetachmentPickerDialogState();
}

class _DetachmentPickerDialogState extends State<_DetachmentPickerDialog> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.options.where((option) {
      final haystack =
          '${option.name} ${option.disposition} ${option.dp} DP'.toLowerCase();
      return haystack.contains(query.trim().toLowerCase());
    }).toList();

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: 440,
          height: 460,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Add Detachment',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text('${widget.spent} / ${widget.budget} DP allocated'),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('detachment-search'),
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Search detachments',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) => setState(() => query = value),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(child: Text('No matching detachments.'))
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final option = filtered[index];
                          final alreadySelected =
                              widget.selected.contains(option.name);
                          final enabled = widget.canAdd(option);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: OutlinedButton(
                              key: ValueKey('picker-${option.name}'),
                              onPressed: SoundEffects.press(enabled
                                  ? () => Navigator.pop(context, option.name)
                                  : null),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(option.name),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${option.dp} DP · ${option.disposition}'
                                            '${alreadySelected ? ' · Selected' : enabled ? '' : ' · Over budget'}',
                                            style:
                                                const TextStyle(fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (enabled) const Icon(Icons.add),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: SoundEffects.press(() => Navigator.pop(context)),
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
