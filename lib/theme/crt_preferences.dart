import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Visual-only settings. Does not modify match data or rules.
class CrtPreferences extends ChangeNotifier {
  static const _prefix = 'crt_';
  bool enabled = true;
  bool scanlines = true;
  bool movingBand = true;
  bool textGlow = true;
  double strength = 0.35;

  SharedPreferences? _prefs;

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    enabled = _prefs!.getBool('${_prefix}enabled') ?? true;
    scanlines = _prefs!.getBool('${_prefix}scanlines') ?? true;
    movingBand = _prefs!.getBool('${_prefix}movingBand') ?? true;
    textGlow = _prefs!.getBool('${_prefix}textGlow') ?? true;
    strength =
        (_prefs!.getDouble('${_prefix}strength') ?? 0.35).clamp(0.0, 1.0);
    notifyListeners();
  }

  Future<void> setEnabled(bool value) async {
    enabled = value;
    notifyListeners();
    await _prefs?.setBool('${_prefix}enabled', value);
  }

  Future<void> setScanlines(bool value) async {
    scanlines = value;
    notifyListeners();
    await _prefs?.setBool('${_prefix}scanlines', value);
  }

  Future<void> setMovingBand(bool value) async {
    movingBand = value;
    notifyListeners();
    await _prefs?.setBool('${_prefix}movingBand', value);
  }

  Future<void> setTextGlow(bool value) async {
    textGlow = value;
    notifyListeners();
    await _prefs?.setBool('${_prefix}textGlow', value);
  }

  Future<void> setStrength(double value) async {
    strength = value.clamp(0.0, 1.0);
    notifyListeners();
    await _prefs?.setDouble('${_prefix}strength', strength);
  }
}
