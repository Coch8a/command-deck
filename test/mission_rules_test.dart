import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all 25 missions have explicit scoring conditions and timings',
      () async {
    final raw = await rootBundle.loadString('assets/data/missions.json');
    final missions = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    expect(missions.length, 25);
    for (final mission in missions) {
      final score = mission['scoring'] as String;
      expect(score, contains('VP'), reason: '${mission['name']} lacks points');
      expect(score, contains('turn'),
          reason: '${mission['name']} lacks an actionable timing');
      expect(score, isNot(contains('Check the official')),
          reason: '${mission['name']} is still a placeholder');
    }
  });

  test('Vital Link states action and each VP condition', () async {
    final raw = await rootBundle.loadString('assets/data/missions.json');
    final missions = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    final vital =
        missions.singleWhere((mission) => mission['name'] == 'Vital Link');
    final score = vital['scoring'] as String;
    expect(score, contains('Maintain Control'));
    expect(score, contains('2 VP'));
    expect(score, contains('1 VP'));
    expect(score, contains('4 VP'));
    expect(score, contains('10 VP'));
  });
}
