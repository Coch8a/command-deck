import 'package:flutter_test/flutter_test.dart';
import 'package:wargame_tracker/models/game_models.dart';
import 'package:wargame_tracker/providers/game_provider.dart';
import 'package:wargame_tracker/services/data_service.dart';

void main() {
  late GameProvider game;
  setUp(() {
    game = GameProvider();
    game.catalog = DataCatalog(
        missions: [
          const Mission(
              name: 'Practice',
              deployment: 'Sample',
              description: '',
              scoring: '',
              disposition: 'Take and Hold')
        ],
        secondaries: [
          for (var i = 0; i < 6; i++)
            SecondaryObjective(
                id: '$i', name: 'Card $i', description: '', points: 5)
        ],
        rules: [],
        stratagems: [],
        armyName: 'Space Marines',
        detachment: 'Gladius Task Force');
    game.startGame(selectedMission: 'Practice', selectedSize: 2000);
  });

  test('primary round and category scoring caps', () {
    game.setPrimary(0, 99);
    expect(game.primary[0], 15);
    game.setPrimary(1, 15);
    game.setPrimary(2, 15);
    game.setPrimary(3, 15);
    expect(game.primaryTotal, 45);
    expect(game.primary[3], 0);
  });

  test('round scores can increment and decrement independently', () {
    game.setPrimary(0, 1);
    game.setSecondary(0, 1);
    game.setPrimary(1, 2);
    expect(game.primaryTotal, 3);
    expect(game.secondaryTotal, 1);
    game.setPrimary(0, 0);
    game.setSecondary(0, 0);
    expect(game.primaryTotal, 2);
    expect(game.secondaryTotal, 0);
  });

  test('completed card VP cannot be manually subtracted', () {
    game.drawOne();
    expect(game.complete(game.active.single.id, 5), isTrue);
    expect(game.lockedSecondaryPoints(0), 5);
    game.setSecondary(0, 4);
    expect(game.secondary[0], 5);
  });

  test('draw removes cards from remaining pool', () {
    expect(game.remaining.length, 6);
    game.drawTwo();
    expect(game.active.length, 2);
    expect(game.remaining.length, 4);
    final activeIds = game.active.map((c) => c.id).toSet();
    expect(activeIds.length, 2);
  });

  test('completed card awards points once', () {
    game.drawOne();
    final id = game.active.single.id;
    expect(game.complete(id, 5), isTrue);
    expect(game.complete(id, 5), isFalse);
    expect(game.secondaryTotal, 5);
    expect(game.resolved.length, 1);
  });

  test('discard awards no points', () {
    game.drawOne();
    game.beginPlay();
    game.beginEndTurn();
    expect(game.discardForCp([game.active.single.id]), isTrue);
    expect(game.secondaryTotal, 0);
    expect(game.resolved.single.completed, isFalse);
  });

  test('secondary scoring remains within round cap', () {
    game.drawTwo();
    game.complete(game.active.first.id, 5);
    game.complete(game.active.first.id, 5);
    game.changeRound(2);
    game.drawTwo();
    game.changeRound(1);
    game.complete(game.active.first.id, 5);
    expect(game.secondary[0], 15);
    expect(game.allowedAward(game.active.first), 0);
    expect(game.complete(game.active.first.id, 5), isFalse);
  });

  test('game scores include optional other points', () {
    game.setPrimary(0, 10);
    game.changeBonus(10);
    expect(game.total, 20);
  });
}
