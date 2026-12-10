import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../models/game_models.dart';

class DataCatalog {
  DataCatalog(
      {required this.missions,
      required this.secondaries,
      required this.rules,
      required this.stratagems,
      required this.armyName,
      required this.detachment});
  final List<Mission> missions;
  final List<SecondaryObjective> secondaries;
  final List<RuleEntry> rules;
  final List<Stratagem> stratagems;
  final String armyName, detachment;

  static Future<String> _load(String name, {String? baseUrl}) async {
    // For network testing, serve the JSON files with identical names from an HTTPS endpoint.
    if (baseUrl != null && baseUrl.trim().isNotEmpty) {
      try {
        final base = Uri.parse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/');
        if (base.scheme != 'https')
          throw const FormatException('HTTPS required');
        final response = await http
            .get(base.resolve(name))
            .timeout(const Duration(seconds: 5));
        if (response.statusCode == 200) return response.body;
      } catch (_) {
        // Offline or invalid remote data: use the bundled sample files.
      }
    }
    return rootBundle.loadString('assets/data/$name');
  }

  static Future<DataCatalog> load({String? baseUrl}) async {
    Future<dynamic> loadJson(String filename) async {
      try {
        return jsonDecode(await _load(filename, baseUrl: baseUrl));
      } catch (_) {
        // If remote JSON is malformed, always fall back to local JSON.
        return jsonDecode(await rootBundle.loadString('assets/data/$filename'));
      }
    }

    final missionsJson = await loadJson('missions.json') as List<dynamic>;
    final secondariesJson = await loadJson('secondaries.json') as List<dynamic>;
    final spaceMarines =
        await loadJson('space_marines.json') as Map<String, dynamic>;
    return DataCatalog(
      missions: missionsJson
          .map((e) => Mission.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      secondaries: secondariesJson
          .map((e) =>
              SecondaryObjective.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      rules: (spaceMarines['rules'] as List)
          .map((e) => RuleEntry.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      stratagems: (spaceMarines['stratagems'] as List)
          .map((e) => Stratagem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      armyName: spaceMarines['army'] as String,
      detachment: spaceMarines['detachment'] as String,
    );
  }
}
