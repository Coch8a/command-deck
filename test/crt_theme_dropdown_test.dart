import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wargame_tracker/theme/command_deck_theme.dart';

void main() {
  test('dropdown text size is defined in both non-CRT themes', () {
    for (final dark in [false, true]) {
      final theme = commandDeckTheme(crt: false, dark: dark, glow: false);
      expect(theme.textTheme.titleMedium, isNotNull);
      expect(theme.textTheme.titleMedium!.fontSize, isNotNull);
      expect(theme.textTheme.titleMedium!.fontSize, greaterThan(0));
    }
  });

  testWidgets('dropdown remains usable when CRT is disabled', (tester) async {
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en')],
      theme: commandDeckTheme(crt: false, dark: true, glow: false),
      home: Scaffold(
        body: DropdownButtonFormField<String>(
          initialValue: 'Space Marines',
          items: const [
            DropdownMenuItem(
                value: 'Space Marines', child: Text('Space Marines')),
            DropdownMenuItem(
                value: 'Adeptus Mechanicus', child: Text('Adeptus Mechanicus')),
          ],
          onChanged: (_) {},
        ),
      ),
    ));
    expect(tester.takeException(), isNull);
  });
}
