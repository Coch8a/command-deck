import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../models/game_models.dart';

/// Reference content only; scores and preferences remain local to the device.
class DataCatalog {
  DataCatalog({
    required this.missions,
    required this.secondaries,
    required this.rules,
    required this.stratagems,
    required this.armyName,
    required this.detachment,
    this.sources = const {},
  });

  final List<Mission> missions;
  final List<SecondaryObjective> secondaries;
  final List<RuleEntry> rules;
  final List<Stratagem> stratagems;
  final String armyName;
  final String detachment;

  /// One entry per filename: 'online' or 'bundled'.
  final Map<String, String> sources;
  int get onlineCount => sources.values.where((s) => s == 'online').length;
  int get bundledCount => sources.values.where((s) => s == 'bundled').length;

  static const filenames = <String>[
    'missions.json',
    'space_marines.json',
    'secondaries.json',
  ];

  static Future<DataCatalog> load({
    String? baseUrl,
    http.Client? client,
    Future<String> Function(String path)? assetLoader,
  }) async {
    final ownClient = client == null;
    final httpClient = client ?? http.Client();
    final loadAsset = assetLoader ?? rootBundle.loadString;
    final sources = <String, String>{};
    final rawUrl = baseUrl?.trim() ?? '';
    Uri? base;
    if (rawUrl.isNotEmpty) {
      final candidate =
          Uri.tryParse(rawUrl.endsWith('/') ? rawUrl : '$rawUrl/');
      if (candidate != null &&
          candidate.scheme == 'https' &&
          candidate.host.isNotEmpty) {
        base = candidate;
      }
    }

    Future<T> read<T>(String filename, T Function(dynamic) parser) async {
      if (base != null) {
        try {
          final response = await httpClient
              .get(base.resolve(filename))
              .timeout(const Duration(seconds: 6));
          if (response.statusCode == 200) {
            // Decode and parse before accepting the remote file. Invalid JSON
            // or incompatible schemas fall back to bundled content.
            final result = parser(jsonDecode(utf8.decode(response.bodyBytes)));
            sources[filename] = 'online';
            return result;
          }
        } catch (_) {
          // Network failure, timeout, or invalid remote data: use bundled file.
        }
      }
      final text = await loadAsset('assets/data/$filename');
      final result = parser(jsonDecode(text));
      sources[filename] = 'bundled';
      return result;
    }

    List<Mission> parseMissions(dynamic json) {
      final list = (json as List)
          .map((e) => Mission.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (list.isEmpty) throw const FormatException('Empty missions');
      return list;
    }

    List<SecondaryObjective> parseSecondaries(dynamic json) {
      final list = (json as List)
          .map((e) =>
              SecondaryObjective.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (list.isEmpty) throw const FormatException('Empty secondaries');
      return list;
    }

    Map<String, dynamic> parseSpaceMarines(dynamic json) {
      final data = Map<String, dynamic>.from(json as Map);
      final rules = (data['rules'] as List)
          .map((e) => RuleEntry.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final stratagems = (data['stratagems'] as List)
          .map((e) => Stratagem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (rules.isEmpty || stratagems.isEmpty) {
        throw const FormatException('Missing army rules or stratagems');
      }
      // Store parsed entries so each file is validated before being accepted.
      return <String, dynamic>{
        'army': data['army'] as String,
        'detachment': data['detachment'] as String,
        'rules': rules,
        'stratagems': stratagems,
      };
    }

    try {
      final missions = await read('missions.json', parseMissions);
      final spaceMarines = await read('space_marines.json', parseSpaceMarines);
      final secondaries = await read('secondaries.json', parseSecondaries);
      return DataCatalog(
        missions: missions,
        secondaries: secondaries,
        rules: spaceMarines['rules'] as List<RuleEntry>,
        stratagems: spaceMarines['stratagems'] as List<Stratagem>,
        armyName: spaceMarines['army'] as String,
        detachment: spaceMarines['detachment'] as String,
        sources: sources,
      );
    } finally {
      if (ownClient) httpClient.close();
    }
  }
}
