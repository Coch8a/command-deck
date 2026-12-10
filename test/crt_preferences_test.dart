import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wargame_tracker/theme/crt_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('CRT controls are saved and restored', () async {
    SharedPreferences.setMockInitialValues({});
    final first = CrtPreferences();
    await first.initialize();
    expect(first.enabled, isTrue);
    await first.setScanlines(false);
    await first.setMovingBand(false);
    await first.setTextGlow(false);
    await first.setStrength(0.6);
    await first.setEnabled(false);

    final restored = CrtPreferences();
    await restored.initialize();
    expect(restored.enabled, isFalse);
    expect(restored.scanlines, isFalse);
    expect(restored.movingBand, isFalse);
    expect(restored.textGlow, isFalse);
    expect(restored.strength, closeTo(0.6, 0.0001));
  });

  test('strength is clamped to safe range', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = CrtPreferences();
    await prefs.initialize();
    await prefs.setStrength(2);
    expect(prefs.strength, 1);
    await prefs.setStrength(-1);
    expect(prefs.strength, 0);
  });
}
