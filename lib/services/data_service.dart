import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../models/game_models.dart';
import '../models/detachment_reference.dart';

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
    this.detachmentRules = const {},
    this.detachmentStratagems = const {},
  });

  final List<Mission> missions;
  final List<SecondaryObjective> secondaries;
  final List<RuleEntry> rules;
  final List<Stratagem> stratagems;
  final String armyName;
  final String detachment;

  /// Parsed online detachment records keyed by their exact display names.
  /// If a named record is absent (older JSON or offline), use local rules.
  final Map<String, List<RuleEntry>> detachmentRules;
  final Map<String, List<Stratagem>> detachmentStratagems;

  List<RuleEntry> rulesForDetachment(String name) {
    final remote = detachmentRules[name];
    if (remote != null) return remote;
    if (name == detachment) {
      return rules.where((entry) => entry.category == name).toList();
    }
    return DetachmentReference.rulesFor(name);
  }

  List<Stratagem> stratagemsForDetachment(String name) {
    final remote = detachmentStratagems[name];
    if (remote != null) return remote;
    if (name == detachment) return stratagems;
    return DetachmentReference.stratagemsFor(name);
  }

  /// Army-wide entries, never a detachment's special rule.
  List<RuleEntry> get commonArmyRules =>
      rules.where((entry) => entry.category != detachment).toList();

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
      final parsedDetachmentRules = <String, List<RuleEntry>>{};
      final parsedDetachmentStratagems = <String, List<Stratagem>>{};
      // Older bundled JSON lacks `detachments`; retain compatibility.
      // A malformed online detachment record rejects this file and triggers
      // the existing bundled-data fallback.
      if (data['detachments'] case final List records) {
        for (final record in records) {
          final det = Map<String, dynamic>.from(record as Map);
          final name = det['name'] as String;
          if (name.isEmpty || parsedDetachmentRules.containsKey(name)) {
            throw const FormatException('Invalid or duplicate detachment name');
          }
          final detRules = (det['rules'] as List)
              .map((e) =>
                  RuleEntry.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
          final detStratagems = (det['stratagems'] as List)
              .map((e) =>
                  Stratagem.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
          if (detRules.isEmpty || detStratagems.isEmpty) {
            throw const FormatException('Empty detachment rule set');
          }
          // Parse the DP and disposition fields too, so invalid entries
          // cannot appear to be successfully loaded online.
          final dp = (det['dp'] as num).toInt();
          final disposition = det['disposition'] as String;
          if (dp <= 0 || disposition.isEmpty) {
            throw const FormatException('Invalid detachment metadata');
          }
          parsedDetachmentRules[name] = detRules;
          parsedDetachmentStratagems[name] = detStratagems;
        }
      } else if (data.containsKey('detachments')) {
        throw const FormatException('Invalid detachment list');
      }
      return <String, dynamic>{
        'army': data['army'] as String,
        'detachment': data['detachment'] as String,
        'rules': rules,
        'stratagems': stratagems,
        'detachmentRules': parsedDetachmentRules,
        'detachmentStratagems': parsedDetachmentStratagems,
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
        detachmentRules:
            spaceMarines['detachmentRules'] as Map<String, List<RuleEntry>>,
        detachmentStratagems: spaceMarines['detachmentStratagems']
            as Map<String, List<Stratagem>>,
      );
    } finally {
      if (ownClient) httpClient.close();
    }
  }
}
