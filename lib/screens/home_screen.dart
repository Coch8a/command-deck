import '../services/sound_effects.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import 'setup_screen.dart';
import 'game_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Command Deck')),
      body: Center(
        child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
                padding: const EdgeInsets.all(20),
                child: state.loading
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            const Text('Command Deck',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    fontSize: 24, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            Text(
                                state.hasGame
                                    ? '${state.army} · ${state.detachment.isEmpty ? 'No detachment' : state.detachment}'
                                    : '${state.defaultArmy} · ${state.defaultDetachment.isEmpty ? 'No detachment' : state.defaultDetachment}',
                                textAlign: TextAlign.center),
                            const SizedBox(height: 24),
                            if (state.loadError != null)
                              Text(state.loadError!,
                                  textAlign: TextAlign.center),
                            ElevatedButton(
                                onPressed: SoundEffects.press(
                                    state.catalog == null
                                        ? null
                                        : () => Navigator.push(
                                            context,
                                            MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    const SetupScreen()))),
                                child: const Text('New Game')),
                            if (state.hasGame) ...[
                              const SizedBox(height: 10),
                              OutlinedButton(
                                  onPressed: SoundEffects.press(() =>
                                      Navigator.push(
                                          context,
                                          MaterialPageRoute<void>(
                                              builder: (_) =>
                                                  const GameScreen()))),
                                  child: const Text('Continue Game')),
                            ],
                            const SizedBox(height: 10),
                            OutlinedButton(
                                onPressed: SoundEffects.press(() =>
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute<void>(
                                            builder: (_) =>
                                                const SettingsScreen()))),
                                child: const Text('Settings')),
                            const SizedBox(height: 20),
                          ]))),
      ),
    );
  }
}
