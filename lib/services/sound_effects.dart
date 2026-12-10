import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// UI-only mechanical switch sounds. No audio plays for typing or text changes.
class SoundEffects {
  SoundEffects._();

  static const _enabledKey = 'command_deck_sound_enabled';
  static const _volumeKey = 'command_deck_sound_volume';

  static final ValueNotifier<bool> enabled = ValueNotifier<bool>(true);
  static final ValueNotifier<double> volume = ValueNotifier<double>(0.42);

  static AudioPool? _clickPool;
  static AudioPool? _togglePool;
  static AudioPool? _confirmPool;

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    enabled.value = prefs.getBool(_enabledKey) ?? true;
    volume.value = (prefs.getDouble(_volumeKey) ?? 0.42).clamp(0.0, 1.0);

    // Audio is optional: even when an emulator has no audio output, input works.
    try {
      _clickPool = await AudioPool.createFromAsset(
          path: 'sfx/switch_click.wav', minPlayers: 2, maxPlayers: 5);
      _togglePool = await AudioPool.createFromAsset(
          path: 'sfx/toggle_clack.wav', minPlayers: 1, maxPlayers: 3);
      _confirmPool = await AudioPool.createFromAsset(
          path: 'sfx/relay_confirm.wav', minPlayers: 1, maxPlayers: 3);
    } catch (error) {
      debugPrint('Optional UI sound initialization failed: $error');
    }
  }

  static Future<void> setEnabled(bool value) async {
    enabled.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, value);
  }

  static Future<void> setVolume(double value) async {
    volume.value = value.clamp(0.0, 1.0);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_volumeKey, volume.value);
  }

  static void click() => _play(_clickPool);
  static void toggle() => _play(_togglePool);
  static void confirm() => _play(_confirmPool);

  static void _play(AudioPool? pool) {
    if (!enabled.value || volume.value == 0 || pool == null) return;
    // Never delay a user's button action while waiting for audio.
    unawaited(pool
        .start(volume: volume.value)
        .then((_) {})
        .catchError((Object error) {
      debugPrint('Optional UI sound playback failed: $error');
    }));
  }

  static VoidCallback? press(VoidCallback? action) => action == null
      ? null
      : () {
          click();
          action();
        };

  static VoidCallback? confirmation(VoidCallback? action) => action == null
      ? null
      : () {
          confirm();
          action();
        };

  static ValueChanged<T>? selection<T>(ValueChanged<T>? action) =>
      action == null
          ? null
          : (value) {
              toggle();
              action(value);
            };
}
