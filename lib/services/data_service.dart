import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../models/game_models.dart';
import '../models/detachment_reference.dart';

class ArmyReferenceData {
  ArmyReferenceData({
    required this.army,
    required this.defaultDetachment,
    required this.rules,
    required this.stratagems,
    this.detachmentRules = const {},
    this.detachmentStratagems = const {},
  });

  final String army;
  final String defaultDetachment;
  final List<RuleEntry> rules;
  final List<Stratagem> stratagems;
  final Map<String, List<RuleEntry>> detachmentRules;
  final Map<String, List<Stratagem>> detachmentStratagems;

  List<RuleEntry> rulesForDetachment(String name) {
    final remote = detachmentRules[name];
    if (remote != null) return remote;
    if (name == defaultDetachment) {
      final embedded = rules.where((entry) => entry.category == name).toList();
      if (embedded.isNotEmpty) return embedded;
    }
    return DetachmentReference.rulesFor(name);
  }

  List<Stratagem> stratagemsForDetachment(String name) {
    final remote = detachmentStratagems[name];
    if (remote != null) return remote;
    if (name == defaultDetachment && stratagems.isNotEmpty) {
      return stratagems;
    }
    return DetachmentReference.stratagemsFor(name);
  }

  List<RuleEntry> get commonArmyRules {
    final detachmentNames = {...detachmentRules.keys, defaultDetachment};
    return rules
        .where((entry) => !detachmentNames.contains(entry.category))
        .toList();
  }
}

/// Reference content only; scores and preferences remain local to the device.
class DataCatalog {
  DataCatalog({
    required this.missions,
    required this.secondaries,
    required this.rules,
    required this.stratagems,
    required this.armyName,
    required this.detachment,
    this.armies = const {},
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
  final Map<String, ArmyReferenceData> armies;

  /// Retained for older app code paths.
  final Map<String, List<RuleEntry>> detachmentRules;
  final Map<String, List<Stratagem>> detachmentStratagems;

  ArmyReferenceData? armyData(String army) {
    final online = armies[army];
    if (online != null) return online;
    // Preserve callers constructing a single-army catalog directly in tests
    // or older parts of the app without the newly introduced armies map.
    if (armies.isEmpty && army == armyName) {
      return ArmyReferenceData(
        army: armyName,
        defaultDetachment: detachment,
        rules: rules,
        stratagems: stratagems,
        detachmentRules: detachmentRules,
        detachmentStratagems: detachmentStratagems,
      );
    }
    return null;
  }

  bool hasArmy(String army) => armyData(army) != null;

  List<RuleEntry> rulesForDetachment(String name) =>
      rulesForArmyDetachment(armyName, name);

  List<Stratagem> stratagemsForDetachment(String name) =>
      stratagemsForArmyDetachment(armyName, name);

  List<RuleEntry> get commonArmyRules => commonArmyRulesFor(armyName);

  List<RuleEntry> commonArmyRulesFor(String army) {
    final data = armyData(army);
    return data?.commonArmyRules ?? const [];
  }

  List<RuleEntry> rulesForArmyDetachment(String army, String name) {
    final data = armyData(army);
    return data?.rulesForDetachment(name) ?? const [];
  }

  List<Stratagem> stratagemsForArmyDetachment(String army, String name) {
    final data = armyData(army);
    return data?.stratagemsForDetachment(name) ?? const [];
  }

  /// One entry per filename: 'online' or 'bundled'.
  final Map<String, String> sources;
  int get onlineCount => sources.values.where((s) => s == 'online').length;
  int get bundledCount => sources.values.where((s) => s == 'bundled').length;

  static const filenames = <String>[
    'missions.json',
    'space_marines.json',
    'secondaries.json',
    'adeptus_mechanicus.json',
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

    // Army-specific remote data is optional, never bundled. A failure must not
    // make Adeptus Mechanicus rules appear available offline.
    Future<T?> readOnlineOnly<T>(
      String filename,
      T Function(dynamic) parser,
    ) async {
      if (base == null) {
        sources[filename] = 'unavailable';
        return null;
      }
      try {
        final response = await httpClient
            .get(base.resolve(filename))
            .timeout(const Duration(seconds: 6));
        if (response.statusCode == 200) {
          final parsed = parser(jsonDecode(utf8.decode(response.bodyBytes)));
          sources[filename] = 'online';
          return parsed;
        }
      } catch (_) {
        // Missing, malformed, or unreachable online army file.
      }
      sources[filename] = 'unavailable';
      return null;
    }

    List<Mission> parseMissions(dynamic json) {
      final list = (json as List)
          .map((e) => Mission.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (list.isEmpty) {
        throw const FormatException('Empty missions');
      }
      return list;
    }

    List<SecondaryObjective> parseSecondaries(dynamic json) {
      final list = (json as List)
          .map((e) =>
              SecondaryObjective.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      if (list.isEmpty) {
        throw const FormatException('Empty secondaries');
      }
      return list;
    }

    ArmyReferenceData parseArmyRecord(Map<String, dynamic> data) {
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

      return ArmyReferenceData(
        army: data['army'] as String,
        defaultDetachment: data['detachment'] as String,
        rules: rules,
        stratagems: stratagems,
        detachmentRules: parsedDetachmentRules,
        detachmentStratagems: parsedDetachmentStratagems,
      );
    }

    ArmyReferenceData parseSpaceMarines(dynamic json) {
      final root = Map<String, dynamic>.from(json as Map);
      if (root['army'] != 'Space Marines') {
        throw const FormatException('Expected Space Marines data');
      }
      // Deliberately ignore legacy additionalArmies fields in old online JSON.
      return parseArmyRecord(root);
    }

    ArmyReferenceData parseAdeptusMechanicus(dynamic json) {
      final root = Map<String, dynamic>.from(json as Map);
      if (root['army'] != 'Adeptus Mechanicus') {
        throw const FormatException('Expected Adeptus Mechanicus data');
      }
      return parseArmyRecord(root);
    }

    try {
      final missions = await read('missions.json', parseMissions);
      final primary = await read('space_marines.json', parseSpaceMarines);
      final secondaries = await read('secondaries.json', parseSecondaries);
      final armies = <String, ArmyReferenceData>{'Space Marines': primary};
      final mechanicus = await readOnlineOnly(
        'adeptus_mechanicus.json',
        parseAdeptusMechanicus,
      );
      if (mechanicus != null) {
        armies[mechanicus.army] = mechanicus;
      }
      return DataCatalog(
        missions: missions,
        secondaries: secondaries,
        rules: primary.rules,
        stratagems: primary.stratagems,
        armyName: primary.army,
        detachment: primary.defaultDetachment,
        armies: armies,
        sources: sources,
        detachmentRules: primary.detachmentRules,
        detachmentStratagems: primary.detachmentStratagems,
      );
    } finally {
      if (ownClient) {
        httpClient.close();
      }
    }
  }
}
