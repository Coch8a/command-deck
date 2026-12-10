import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wargame_tracker/models/army_options.dart';
import 'package:wargame_tracker/providers/game_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('settings survive a provider restart', () async {
    final first = GameProvider();
    await first.initialize();
    await first.updateSettings(
      dark: true,
      size: 1000,
      url: '',
      army: 'Orks',
      detachment: '',
      inches: false,
    );
    final restored = GameProvider();
    await restored.initialize();
    expect(restored.darkTheme, true);
    expect(restored.defaultGameSize, 1000);
    expect(restored.defaultArmy, 'Orks');
    expect(restored.defaultDetachment, '');
    expect(restored.showInchMeasurements, false);
  });

  test('army choices have a safe detachment option', () {
    for (final army in ArmyOptions.armies) {
      expect(ArmyOptions.detachmentsFor(army), isNotEmpty);
    }
    expect(ArmyOptions.detachmentsFor('Space Marines'),
        contains('Gladius Task Force'));
    expect(ArmyOptions.detachmentsFor('Orks'), ['']);
  });

  test('new match uses saved defaults and preserves army selection', () async {
    final state = GameProvider();
    await state.initialize();
    await state.updateSettings(
      dark: false,
      size: 3000,
      url: '',
      army: 'Necrons',
      detachment: '',
      inches: true,
    );
    state.startGame(selectedMission: 'Test Mission', selectedSize: 3000);
    expect(state.army, 'Necrons');
    expect(state.detachment, '');
    expect(state.gameSize, 3000);
  });

  test('unavailable detachment never claims bundled Space Marines rules', () {
    expect(ArmyOptions.hasBundledRules('Space Marines', 'Gladius Task Force'),
        true);
    expect(ArmyOptions.hasBundledRules('Necrons', ''), false);
    expect(ArmyOptions.hasBundledRules('Space Marines', ''), false);
  });
}
