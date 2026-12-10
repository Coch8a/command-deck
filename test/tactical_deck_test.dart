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
              name: 'Demo',
              deployment: '',
              description: '',
              scoring: '',
              disposition: '')
        ],
        secondaries: [
          for (var i = 0; i < 18; i++)
            SecondaryObjective(
                id: '$i',
                name: 'Card $i',
                description: 'Score',
                points: 5,
                scoreOptions: const [3, 5])
        ],
        rules: [],
        stratagems: [],
        armyName: 'Space Marines',
        detachment: 'Gladius Task Force');
    game.startGame(selectedMission: 'Demo', selectedSize: 2000);
  });

  test('two cards per Command phase, retained into the next round', () {
    expect(game.drawTwo(), 2);
    expect(game.drawTwo(), 0);
    expect(game.active.length, 2);
    game.changeRound(2);
    expect(game.drawTwo(), 2);
    expect(game.active.length, 4);
  });

  test('once-per-battle CP redraw', () {
    game.drawTwo();
    game.changeCp(2);
    final id = game.active.first.id;
    expect(game.redraw(id), isTrue);
    expect(game.cp, 1);
    expect(game.redraw(game.active.first.id), isFalse);
    expect(game.active.length, 2);
  });

  test('end-turn multi-discard gives exactly one CP', () {
    game.drawTwo();
    final ids = game.active.map((e) => e.id).toList();
    game.beginPlay();
    game.beginEndTurn();
    expect(game.discardForCp(ids), isTrue);
    expect(game.cp, 1);
    expect(game.discardForCp(ids), isFalse);
    expect(game.active, isEmpty);
  });

  test('only listed card scores are accepted', () {
    game.drawOne();
    final id = game.active.first.id;
    expect(game.complete(id, 4), isFalse);
    expect(game.complete(id, 3), isTrue);
    expect(game.secondaryTotal, 3);
    expect(game.complete(id, 3), isFalse);
  });

  test('undo completion restores card and score', () {
    game.drawOne();
    final id = game.active.first.id;
    expect(game.complete(id, 5), isTrue);
    expect(game.undoSecondaryAction(), isTrue);
    expect(game.secondaryTotal, 0);
    expect(game.active.any((card) => card.id == id), isTrue);
    expect(game.undoSecondaryAction(), isFalse);
  });

  test('end-turn cannot discard in command phase', () {
    game.drawTwo();
    expect(game.discardForCp([game.active.first.id]), isFalse);
  });
}
