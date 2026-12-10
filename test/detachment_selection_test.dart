import 'package:flutter_test/flutter_test.dart';
import 'package:wargame_tracker/models/army_options.dart';
import 'package:wargame_tracker/models/detachment_reference.dart';

void main() {
  test('Space Marines costs and dispositions are correct', () {
    final names =
        ArmyOptions.spaceMarineDetachments.map((d) => d.name).toList();
    expect(
        names, ['Gladius Task Force', "Medusa's Wrath", 'Ironclad Champions']);
    expect(
        ArmyOptions.spentFor(
            'Space Marines', ["Medusa's Wrath", 'Ironclad Champions']),
        3);
    expect(ArmyOptions.spaceMarineDetachments[1].disposition, 'Purge the Foe');
  });

  test('Strike Force allows Medusa and Ironclad but not Gladius plus Ironclad',
      () {
    expect(
        ArmyOptions.isValidSelection(
            'Space Marines', 2000, ["Medusa's Wrath", 'Ironclad Champions']),
        isTrue);
    expect(
        ArmyOptions.isValidSelection('Space Marines', 2000,
            ['Gladius Task Force', 'Ironclad Champions']),
        isFalse);
  });

  test('Incursion allows one 3 DP Gladius but disallows 2 plus 1', () {
    expect(
        ArmyOptions.isValidSelection(
            'Space Marines', 1000, ['Gladius Task Force']),
        isTrue);
    expect(
        ArmyOptions.isValidSelection(
            'Space Marines', 1000, ["Medusa's Wrath", 'Ironclad Champions']),
        isFalse);
  });

  test('No duplicate detachments and no invalid selection', () {
    expect(
        ArmyOptions.isValidSelection('Space Marines', 2000,
            ['Ironclad Champions', 'Ironclad Champions']),
        isFalse);
    expect(
        ArmyOptions.sanitize('Space Marines', 2000,
            ['Ironclad Champions', "Medusa's Wrath", 'Ironclad Champions']),
        ['Ironclad Champions', "Medusa's Wrath"]);
  });

  test('New detachment rules and stratagems are available', () {
    expect(DetachmentReference.rulesFor("Medusa's Wrath"), hasLength(1));
    expect(DetachmentReference.stratagemsFor("Medusa's Wrath"), hasLength(4));
    expect(
        DetachmentReference.stratagemsFor('Ironclad Champions'), hasLength(3));
  });
}
