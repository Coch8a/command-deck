import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/game_provider.dart';
import 'services/sound_effects.dart';
import 'screens/home_screen.dart';
import 'theme/command_deck_theme.dart';
import 'theme/crt_preferences.dart';
import 'widgets/crt_overlay.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SoundEffects.initialize();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => CrtPreferences()..initialize()),
      ],
      child: const CommandDeckApp(),
    ),
  );
}

class CommandDeckApp extends StatelessWidget {
  const CommandDeckApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<GameProvider>().darkTheme;
    final crt = context.watch<CrtPreferences>();
    final visualTheme = commandDeckTheme(
      crt: crt.enabled,
      dark: dark,
      glow: crt.enabled && crt.textGlow,
    );
    return MaterialApp(
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en')],
      title: 'Command Deck',
      debugShowCheckedModeBanner: false,
      theme: visualTheme,
      // Avoid interpolating old screen text styles with the CRT font theme.
      themeAnimationDuration: Duration.zero,
      // The CRT theme is an independent display mode; existing dark/light
      // preference is preserved and used again when CRT is disabled.
      home: const HomeScreen(),
      builder: (context, child) => CrtOverlay(
        enabled: crt.enabled,
        scanlines: crt.scanlines,
        movingBand: crt.movingBand,
        strength: crt.strength,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
