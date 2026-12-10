import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wargame_tracker/models/game_models.dart';
import 'package:wargame_tracker/providers/game_provider.dart';
import 'package:wargame_tracker/services/data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('mission dataset covers all 25 ordered disposition matchups', () async {
    final raw = await rootBundle.loadString('assets/data/missions.json');
    final missions = (jsonDecode(raw) as List)
        .map((j) => Mission.fromJson(Map<String, dynamic>.from(j as Map)))
        .toList();
    expect(missions.length, 25);
    expect(missions.map((m) => m.name).toSet().length, 25);
    expect(
        missions
            .map((m) => '${m.disposition}|${m.opponentDisposition}')
            .toSet()
            .length,
        25);
  });

  test('starting a match stores selected matchup and independent deployment',
      () {
    final state = GameProvider();
    state.catalog = DataCatalog(
      missions: [
        const Mission(
            name: 'Purge and Secure',
            deployment: 'Dawn of War',
            disposition: 'Take and Hold',
            opponentDisposition: 'Reconnaissance',
            description: '',
            scoring: '')
      ],
      secondaries: [],
      rules: [],
      stratagems: [],
      armyName: 'Space Marines',
      detachment: 'Gladius Task Force',
    );
    state.startGame(
        selectedMission: 'Purge and Secure',
        selectedSize: 2000,
        selectedDeployment: 'Search and Destroy',
        selectedDisposition: 'Take and Hold',
        selectedOpponentDisposition: 'Reconnaissance');
    expect(state.mission, 'Purge and Secure');
    expect(state.deployment, 'Search and Destroy');
    expect(state.disposition, 'Take and Hold');
    expect(state.opponentDisposition, 'Reconnaissance');
  });
}
