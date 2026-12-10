import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/army_options.dart';
import '../providers/game_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool? dark;
  int? size;
  String? army;
  String? detachment;
  bool? inches;
  TextEditingController? url;
  bool saving = false;

  @override
  void dispose() {
    url?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameProvider>();
    url ??= TextEditingController(text: state.remoteDataUrl);
    final selectedArmy = army ?? state.defaultArmy;
    final possibleDetachments = ArmyOptions.detachmentsFor(selectedArmy);
    final selectedDetachment = possibleDetachments.contains(detachment)
        ? detachment!
        : (army == null && possibleDetachments.contains(state.defaultDetachment)
            ? state.defaultDetachment
            : possibleDetachments.first);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        SwitchListTile(
          title: const Text('Dark theme'),
          value: dark ?? state.darkTheme,
          onChanged: (value) => setState(() => dark = value),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          key: ValueKey('defaultArmy-$selectedArmy'),
          initialValue: selectedArmy,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Default army'),
          items: ArmyOptions.armies
              .map((name) => DropdownMenuItem(value: name, child: Text(name)))
              .toList(),
          onChanged: (value) => setState(() {
            army = value;
            detachment = ArmyOptions.initialDetachment(value ?? selectedArmy);
          }),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          key: ValueKey('defaultDetachment-$selectedArmy'),
          initialValue: selectedDetachment,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Default detachment'),
          items: possibleDetachments
              .map((name) => DropdownMenuItem(
                    value: name,
                    child: Text(name.isEmpty ? 'No detachment selected' : name),
                  ))
              .toList(),
          onChanged: (value) => setState(() => detachment = value),
        ),
        if (!ArmyOptions.hasBundledRules(selectedArmy, selectedDetachment))
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child:
                Text('Rules reference not yet available for this selection.'),
          ),
        const SizedBox(height: 16),
        DropdownButtonFormField<int>(
          initialValue: size ?? state.defaultGameSize,
          decoration: const InputDecoration(labelText: 'Default game size'),
          items: [1000, 2000, 3000]
              .map((n) => DropdownMenuItem(value: n, child: Text('$n points')))
              .toList(),
          onChanged: (value) => setState(() => size = value),
        ),
        const SizedBox(height: 16),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Show inch measurements by default'),
          value: inches ?? state.showInchMeasurements,
          onChanged: (value) => setState(() => inches = value ?? true),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: url,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Optional HTTPS JSON base URL',
            helperText:
                'Empty uses bundled data; offline falls back to bundled data.',
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: saving
              ? null
              : () async {
                  setState(() => saving = true);
                  await state.updateSettings(
                    dark: dark ?? state.darkTheme,
                    size: size ?? state.defaultGameSize,
                    army: selectedArmy,
                    detachment: selectedDetachment,
                    inches: inches ?? state.showInchMeasurements,
                    url: url!.text,
                  );
                  await state.reloadData();
                  if (context.mounted) Navigator.pop(context);
                },
          child: Text(saving ? 'Saving...' : 'Save Settings'),
        ),
      ]),
    );
  }
}
