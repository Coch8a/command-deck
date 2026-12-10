import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wargame_tracker/services/data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<String> bundled(String path) => rootBundle.loadString(path);

  test('successful HTTPS fetch uses all three online files', () async {
    final client = MockClient((request) async {
      expect(request.url.scheme, 'https');
      final body =
          await bundled('assets/data/${request.url.pathSegments.last}');
      return http.Response.bytes(
        utf8.encode(body),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final result = await DataCatalog.load(
      baseUrl: 'https://example.org/reference/',
      client: client,
      assetLoader: bundled,
    );
    expect(result.onlineCount, 3);
    expect(result.bundledCount, 0);
    expect(result.missions, isNotEmpty);
    expect(result.stratagems, isNotEmpty);
  });

  test('HTTP errors use bundled files without losing data', () async {
    final client = MockClient((request) async => http.Response('missing', 404));
    final result = await DataCatalog.load(
      baseUrl: 'https://example.org/reference/',
      client: client,
      assetLoader: bundled,
    );
    expect(result.onlineCount, 0);
    expect(result.bundledCount, 3);
    expect(result.secondaries, isNotEmpty);
  });

  test('malformed remote JSON falls back per file', () async {
    final client = MockClient((request) async {
      if (request.url.path.endsWith('missions.json')) {
        return http.Response('{invalid', 200);
      }
      final body =
          await bundled('assets/data/${request.url.pathSegments.last}');
      return http.Response.bytes(
        utf8.encode(body),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final result = await DataCatalog.load(
      baseUrl: 'https://example.org/reference/',
      client: client,
      assetLoader: bundled,
    );
    expect(result.sources['missions.json'], 'bundled');
    expect(result.onlineCount, 2);
    expect(result.bundledCount, 1);
  });

  test('non-HTTPS URL does not make a network request', () async {
    final client = MockClient((request) async {
      fail('HTTP request should not be sent');
    });
    final result = await DataCatalog.load(
      baseUrl: 'http://example.org/reference/',
      client: client,
      assetLoader: bundled,
    );
    expect(result.bundledCount, 3);
  });
}
