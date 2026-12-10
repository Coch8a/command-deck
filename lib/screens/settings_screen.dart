import '../services/sound_effects.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/army_options.dart';
import '../providers/game_provider.dart';
import '../theme/crt_preferences.dart';
import '../widgets/detachment_selector.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool? dark;
  int? size;
  String? army;
  List<String>? detachments;
  bool? inches;
  TextEditingController? url;
  bool saving = false;

  @override
  void dispose() {
    url?.dispose();
    super.dispose();
  }

  Future<void> _save(GameProvider state, {required bool close}) async {
    if (saving) return;
    setState(() => saving = true);
    final selectedArmy = army ?? state.defaultArmy;
    final selectedSize = size ?? state.defaultGameSize;
    final selectedNames = ArmyOptions.sanitize(selectedArmy, selectedSize,
        detachments ?? (army == null ? state.defaultDetachments : <String>[]));
    if (selectedArmy == ArmyOptions.supportedArmy &&
        !ArmyOptions.isValidSelection(
            selectedArmy, selectedSize, selectedNames)) {
      if (mounted) setState(() => saving = false);
      return;
    }
    try {
      await state.updateSettings(
        dark: dark ?? state.darkTheme,
        size: size ?? state.defaultGameSize,
        army: selectedArmy,
        detachments: selectedNames,
        inches: inches ?? state.showInchMeasurements,
        url: url!.text,
      );
      await state.reloadData();
      if (!mounted) return;
      if (close) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameProvider>();
    final crt = context.watch<CrtPreferences>();
    url ??= TextEditingController(text: state.remoteDataUrl);
    final selectedArmy = army ?? state.defaultArmy;
    final selectedSize = size ?? state.defaultGameSize;
    final selectedNames = ArmyOptions.sanitize(
      selectedArmy,
      selectedSize,
      detachments ?? (army == null ? state.defaultDetachments : <String>[]),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Sound Effects',
              style: TextStyle(fontWeight: FontWeight.bold)),
          ValueListenableBuilder<bool>(
            valueListenable: SoundEffects.enabled,
            builder: (context, soundEnabled, _) => SwitchListTile(
              title: const Text('Mute sound effects'),
              value: !soundEnabled,
              onChanged: (muted) {
                if (muted) {
                  SoundEffects.toggle();
                  SoundEffects.setEnabled(false);
                } else {
                  SoundEffects.setEnabled(true);
                  SoundEffects.toggle();
                }
              },
            ),
          ),
          const SizedBox(height: 12),
          const Text('Display Appearance',
              style: TextStyle(fontWeight: FontWeight.bold)),
          SwitchListTile(
            title: const Text('P31 phosphor CRT theme'),
            subtitle: const Text('Yellow-green terminal display'),
            value: crt.enabled,
            onChanged: SoundEffects.selection((value) => crt.setEnabled(value)),
          ),
          SwitchListTile(
            title: const Text('Horizontal scanlines'),
            value: crt.scanlines,
            onChanged: SoundEffects.selection(
                crt.enabled ? (value) => crt.setScanlines(value) : null),
          ),
          SwitchListTile(
            title: const Text('Moving refresh band'),
            value: crt.movingBand,
            onChanged: SoundEffects.selection(
                crt.enabled ? (value) => crt.setMovingBand(value) : null),
          ),
          SwitchListTile(
            title: const Text('Phosphor text glow'),
            value: crt.textGlow,
            onChanged: SoundEffects.selection(
                crt.enabled ? (value) => crt.setTextGlow(value) : null),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child:
                Text('CRT effect strength: ${(crt.strength * 100).round()}%'),
          ),
          Slider(
            value: crt.strength,
            min: 0,
            max: 1,
            divisions: 20,
            onChanged: crt.enabled ? (value) => crt.setStrength(value) : null,
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Dark theme (when CRT disabled)'),
            value: dark ?? state.darkTheme,
            onChanged:
                SoundEffects.selection((value) => setState(() => dark = value)),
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
            onChanged: SoundEffects.selection((value) => setState(() {
                  army = value;
                  detachments = value == ArmyOptions.supportedArmy
                      ? [ArmyOptions.supportedDetachment]
                      : <String>[];
                })),
          ),
          const SizedBox(height: 16),
          DetachmentSelector(
            army: selectedArmy,
            gameSize: selectedSize,
            selected: selectedNames,
            onChanged: (value) {
              SoundEffects.toggle();
              setState(() => detachments = value);
            },
          ),
          if (selectedArmy == ArmyOptions.supportedArmy &&
              selectedNames.isEmpty)
            const Text('Choose at least one detachment before saving.'),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            initialValue: size ?? state.defaultGameSize,
            decoration: const InputDecoration(labelText: 'Default game size'),
            items: [1000, 2000, 3000]
                .map(
                    (n) => DropdownMenuItem(value: n, child: Text('$n points')))
                .toList(),
            onChanged: SoundEffects.selection((value) => setState(() {
                  size = value;
                  detachments = ArmyOptions.sanitize(
                      selectedArmy, value ?? selectedSize, selectedNames);
                })),
          ),
          const SizedBox(height: 16),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show inch measurements by default'),
            value: inches ?? state.showInchMeasurements,
            onChanged: SoundEffects.selection(
                (value) => setState(() => inches = value ?? true)),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: url,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'HTTPS JSON base URL',
              helperText: 'Leave empty to use bundled data.',
            ),
          ),
          const SizedBox(height: 12),
          Text('Data source: ${state.dataSourceSummary}'),
          if (state.catalog != null)
            ...DataCatalogFilenames.all.map((name) => Text(
                  '$name: ${state.catalog!.sources[name] ?? 'unknown'}',
                )),
          if (state.lastDataRefresh != null)
            Text('Last checked: ${state.lastDataRefresh!.toLocal()}'),
          if (state.loadError != null) Text('Data error: ${state.loadError}'),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: SoundEffects.confirmation(
                saving ? null : () => _save(state, close: false)),
            child: Text(saving ? 'Refreshing...' : 'Refresh Game Data'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: SoundEffects.confirmation(
                saving ? null : () => _save(state, close: true)),
            child: Text(saving ? 'Saving...' : 'Save Settings'),
          ),
        ],
      ),
    );
  }
}

/// Stable filenames served by the Command Deck Data repository.
abstract final class DataCatalogFilenames {
  static const all = <String>[
    'missions.json',
    'space_marines.json',
    'secondaries.json',
  ];
}
