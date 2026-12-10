import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wargame_tracker/services/data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<String> bundled(String path) => rootBundle.loadString(path);

  test('online detachment rules are used for a two-detachment army', () async {
    final client = MockClient((request) async {
      final filename = request.url.pathSegments.last;
      if (filename != 'space_marines.json') {
        final text = await bundled('assets/data/$filename');
        return http.Response.bytes(utf8.encode(text), 200);
      }
      final data = jsonDecode(await bundled('assets/data/space_marines.json'))
          as Map<String, dynamic>;
      final remote = <String, dynamic>{
        ...data,
        'detachments': [
          {
            'name': "Medusa's Wrath",
            'dp': 2,
            'disposition': 'Purge the Foe',
            'rules': [
              {
                'name': 'Remote Medusa Rule',
                'category': "Medusa's Wrath",
                'summary': 'Remote rule text'
              },
            ],
            'stratagems': [
              {
                'name': 'Remote Medusa Stratagem',
                'cp': 1,
                'phase': 'Fight',
                'summary': 'Remote effect'
              },
            ],
          },
          {
            'name': 'Ironclad Champions',
            'dp': 1,
            'disposition': 'Priority Assets',
            'rules': [
              {
                'name': 'Remote Ironclad Rule',
                'category': 'Ironclad Champions',
                'summary': 'Remote rule text'
              },
            ],
            'stratagems': [
              {
                'name': 'Remote Ironclad Stratagem',
                'cp': 1,
                'phase': 'Shooting',
                'summary': 'Remote effect'
              },
            ],
          },
        ]
      };
      return http.Response.bytes(utf8.encode(jsonEncode(remote)), 200);
    });
    final catalog = await DataCatalog.load(
      baseUrl: 'https://example.org/reference/',
      client: client,
      assetLoader: bundled,
    );
    expect(catalog.sources['space_marines.json'], 'online');
    expect(catalog.rulesForDetachment("Medusa's Wrath").single.name,
        'Remote Medusa Rule');
    expect(catalog.rulesForDetachment('Ironclad Champions').single.name,
        'Remote Ironclad Rule');
    final combined = [
      ...catalog.stratagemsForDetachment("Medusa's Wrath"),
      ...catalog.stratagemsForDetachment('Ironclad Champions'),
    ];
    expect(combined.map((e) => e.name),
        containsAll(['Remote Medusa Stratagem', 'Remote Ironclad Stratagem']));
  });

  test('older bundled data continues supplying offline detachment rules',
      () async {
    final catalog = await DataCatalog.load(assetLoader: bundled);
    expect(catalog.rulesForDetachment("Medusa's Wrath"), isNotEmpty);
    expect(catalog.stratagemsForDetachment('Ironclad Champions'), hasLength(3));
    expect(catalog.stratagemsForDetachment('Gladius Task Force'), hasLength(6));
  });

  test('invalid online detachment data falls back to bundled data', () async {
    final client = MockClient((request) async {
      final name = request.url.pathSegments.last;
      final text = await bundled('assets/data/$name');
      if (name != 'space_marines.json') {
        return http.Response.bytes(utf8.encode(text), 200);
      }
      final json = jsonDecode(text) as Map<String, dynamic>;
      json['detachments'] = [
        {
          'name': 'Bad record',
          'dp': 1,
          'disposition': 'Priority Assets',
          'rules': 'not a list',
          'stratagems': []
        },
      ];
      return http.Response.bytes(utf8.encode(jsonEncode(json)), 200);
    });
    final catalog = await DataCatalog.load(
      baseUrl: 'https://example.org/reference/',
      client: client,
      assetLoader: bundled,
    );
    expect(catalog.sources['space_marines.json'], 'bundled');
    expect(catalog.rulesForDetachment("Medusa's Wrath"), isNotEmpty);
  });
}
