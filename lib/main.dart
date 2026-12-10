import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'providers/game_provider.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ChangeNotifierProvider(
    create: (_) => GameProvider()..initialize(),
    child: const CommandDeckApp(),
  ));
}

class CommandDeckApp extends StatelessWidget {
  const CommandDeckApp({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.watch<GameProvider>().darkTheme;
    ThemeData theme(Brightness brightness) {
      final black = brightness == Brightness.light;
      final foreground = black ? Colors.black : Colors.white;
      final background = black ? Colors.white : Colors.black;
      return ThemeData(
        useMaterial3: true,
        brightness: brightness,
        scaffoldBackgroundColor: background,
        colorScheme:
            ColorScheme.fromSeed(seedColor: foreground, brightness: brightness)
                .copyWith(
                    primary: foreground,
                    onPrimary: background,
                    surface: background,
                    onSurface: foreground),
        appBarTheme: AppBarTheme(
            backgroundColor: background,
            foregroundColor: foreground,
            centerTitle: false),
        cardTheme: CardThemeData(
            color: background,
            elevation: 0,
            shape: RoundedRectangleBorder(
                side: BorderSide(color: foreground),
                borderRadius: BorderRadius.zero)),
        elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
                foregroundColor: background,
                backgroundColor: foreground,
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero))),
        outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
                foregroundColor: foreground,
                side: BorderSide(color: foreground),
                shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero))),
        inputDecorationTheme: InputDecorationTheme(
            border: const OutlineInputBorder(borderRadius: BorderRadius.zero),
            enabledBorder:
                OutlineInputBorder(borderSide: BorderSide(color: foreground))),
      );
    }

    return MaterialApp(
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en')],
      title: 'Command Deck',
      debugShowCheckedModeBanner: false,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: const HomeScreen(),
    );
  }
}
