import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wargame_tracker/services/data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<String> bundledAsset(String path) async {
    if (path == 'assets/data/adeptus_mechanicus.json') {
      throw StateError('Adeptus Mechanicus must never be bundled');
    }
    // Use the actual bundled assets, not a copied snapshot.
    return DefaultAssetBundleTestLoader.load(path);
  }

  test('offline loads Space Marines but no Adeptus Mechanicus rules', () async {
    final catalog = await DataCatalog.load(assetLoader: bundledAsset);
    expect(catalog.hasArmy('Space Marines'), isTrue);
    expect(catalog.hasArmy('Adeptus Mechanicus'), isFalse);
    expect(catalog.sources['adeptus_mechanicus.json'], 'unavailable');
    expect(
        catalog.stratagemsForArmyDetachment(
            'Adeptus Mechanicus', 'Haloscreed Battle Clade'),
        isEmpty);
  });

  test('online Adeptus Mechanicus file loads independently', () async {
    final remote = jsonEncode(<String, dynamic>{
      'army': 'Adeptus Mechanicus',
      'detachment': 'Haloscreed Battle Clade',
      'rules': [
        <String, dynamic>{
          'name': 'Doctrina Imperatives',
          'category': 'Army Rule',
          'summary': 'Online-only marker',
        }
      ],
      'stratagems': [
        <String, dynamic>{
          'name': 'Online test stratagem',
          'cp': 1,
          'phase': 'Movement',
          'summary': 'Online-only marker',
        }
      ],
      'detachments': [
        <String, dynamic>{
          'name': 'Haloscreed Battle Clade',
          'dp': 3,
          'disposition': 'Priority Assets',
          'rules': [
            <String, dynamic>{
              'name': 'Noospheric Transference',
              'category': 'Haloscreed Battle Clade',
              'summary': 'Online-only marker',
            }
          ],
          'stratagems': [
            <String, dynamic>{
              'name': 'Online Haloscreed stratagem',
              'cp': 1,
              'phase': 'Movement',
              'summary': 'Online-only marker',
            }
          ],
        }
      ],
    });
    final client = MockClient((request) async {
      if (request.url.path.endsWith('adeptus_mechanicus.json')) {
        return http.Response(remote, 200);
      }
      return http.Response('not found', 404);
    });
    final catalog = await DataCatalog.load(
      baseUrl: 'https://example.org/game-data/',
      client: client,
      assetLoader: bundledAsset,
    );
    expect(catalog.sources['adeptus_mechanicus.json'], 'online');
    expect(catalog.hasArmy('Adeptus Mechanicus'), isTrue);
    expect(catalog.commonArmyRulesFor('Adeptus Mechanicus').single.name,
        'Doctrina Imperatives');
    expect(
        catalog
            .stratagemsForArmyDetachment(
                'Adeptus Mechanicus', 'Haloscreed Battle Clade')
            .single
            .name,
        'Online Haloscreed stratagem');
    client.close();
  });

  test('bad remote Adeptus Mechanicus data remains unavailable', () async {
    final client =
        MockClient((request) async => http.Response('{"army":"wrong"}', 200));
    final catalog = await DataCatalog.load(
      baseUrl: 'https://example.org/game-data/',
      client: client,
      assetLoader: bundledAsset,
    );
    expect(catalog.hasArmy('Adeptus Mechanicus'), isFalse);
    expect(catalog.sources['adeptus_mechanicus.json'], 'unavailable');
    client.close();
  });
}

// Loads only the three assets used by this test with Flutter's root bundle.
class DefaultAssetBundleTestLoader {
  static Future<String> load(String path) async {
    return rootBundle.loadString(path);
  }
}
