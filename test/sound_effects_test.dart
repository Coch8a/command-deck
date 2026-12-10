import 'package:flutter_test/flutter_test.dart';
import 'package:wargame_tracker/services/sound_effects.dart';

void main() {
  test('muted controls still call their original actions', () {
    SoundEffects.enabled.value = false;
    var count = 0;
    SoundEffects.press(() => count++)!();
    SoundEffects.confirmation(() => count++)!();
    expect(count, 2);
    SoundEffects.enabled.value = true;
  });

  test('selection callbacks preserve the selected value', () {
    SoundEffects.enabled.value = false;
    String? selection;
    SoundEffects.selection<String>((value) => selection = value)!(
        'Space Marines');
    expect(selection, 'Space Marines');
    SoundEffects.enabled.value = true;
  });

  test('disabled button callbacks stay disabled', () {
    expect(SoundEffects.press(null), isNull);
    expect(SoundEffects.confirmation(null), isNull);
    expect(SoundEffects.selection<bool>(null), isNull);
  });
}
