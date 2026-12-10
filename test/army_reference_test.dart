import 'package:flutter_test/flutter_test.dart';
import 'package:wargame_tracker/models/game_models.dart';
import 'package:wargame_tracker/services/data_service.dart';
import 'package:wargame_tracker/widgets/stratagem_filter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Space Marines catalog contains doctrines and six stratagems', () async {
    final catalog = await DataCatalog.load();
    expect(catalog.armyName, 'Space Marines');
    expect(catalog.detachment, 'Gladius Task Force');
    expect(catalog.rules.map((e) => e.name), contains('Codex Discipline'));
    expect(catalog.stratagems.length, 6);
    expect(catalog.stratagems.every((s) => s.cp == 1), isTrue);
    expect(
        catalog.stratagems.every((s) =>
            s.when.isNotEmpty && s.target.isNotEmpty && s.effect.isNotEmpty),
        isTrue);
  });

  test('search, phase and CP filters operate together', () {
    final items = [
      Stratagem.fromJson({
        'name': 'Armour of Contempt',
        'phase': 'Shooting / Fight',
        'cp': 1,
        'summary': 'Defence',
        'when': 'Opponent attacks',
      }),
      Stratagem.fromJson({
        'name': 'Adaptive Strategy',
        'phase': 'Command',
        'cp': 1,
        'summary': 'Doctrine',
      }),
    ];
    expect(filterStratagems(items, search: 'armour').length, 1);
    expect(filterStratagems(items, phase: 'Fight').length, 1);
    expect(filterStratagems(items, phase: 'Command', cp: 1).length, 1);
    expect(filterStratagems(items, cp: 2), isEmpty);
  });
}
