import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Programmatically drawn CRT palette; no external textures or artwork.
abstract final class CommandDeckPalette {
  static const background = Color(0xFF0B0F08);
  static const panel = Color(0xFF1B250F);
  static const border = Color(0xFF3F4D29);
  static const dim = Color(0xFF8FA644);
  static const phosphor = Color(0xFFC7D96A);
}

ThemeData commandDeckTheme(
    {required bool crt, required bool dark, required bool glow}) {
  final brightness = crt || dark ? Brightness.dark : Brightness.light;
  final foreground =
      crt ? CommandDeckPalette.phosphor : (dark ? Colors.white : Colors.black);
  final background = crt
      ? CommandDeckPalette.background
      : (dark ? Colors.black : Colors.white);
  final surface = crt ? CommandDeckPalette.panel : background;
  final border = crt ? CommandDeckPalette.border : foreground;
  final cs = ColorScheme.fromSeed(
    seedColor: foreground,
    brightness: brightness,
  ).copyWith(
    primary: foreground,
    onPrimary: background,
    surface: surface,
    onSurface: foreground,
    outline: border,
    secondary: crt ? CommandDeckPalette.dim : foreground,
  );
  final baseText = ThemeData(brightness: brightness).textTheme;
  // material_ui defines its own TextTheme type, which is not interchangeable
  // with the Flutter Material TextTheme returned by GoogleFonts.*TextTheme().
  // Apply the Google font family to material_ui's native theme instead.
  final text = baseText.apply(
    fontFamily: crt ? GoogleFonts.shareTechMono().fontFamily : null,
    bodyColor: foreground,
    displayColor: foreground,
  );
  final head = crt
      ? GoogleFonts.vt323(
          color: foreground,
          fontSize: 32,
          letterSpacing: 1.3,
          shadows: glow
              ? [
                  Shadow(
                      color: foreground.withValues(alpha: 0.35), blurRadius: 5)
                ]
              : null,
        )
      : null;
  // Match the inherit:false styles created by material_ui ThemeData.
  // AnimatedDefaultTextStyle cannot interpolate between opposite values.
  final stableHead =
      head?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic);
  final styled = crt
      ? text.copyWith(
          headlineLarge: stableHead?.copyWith(fontSize: 42),
          headlineMedium: stableHead?.copyWith(fontSize: 36),
          headlineSmall: stableHead?.copyWith(fontSize: 32),
          titleLarge: stableHead?.copyWith(fontSize: 30),
          titleMedium: stableHead?.copyWith(fontSize: 25),
          titleSmall: stableHead?.copyWith(fontSize: 22),
          labelLarge: stableHead?.copyWith(fontSize: 23),
        )
      : text;
  // Keep every text slot consistent when switching between CRT and light/dark.
  final safeText = styled.copyWith(
    displayLarge: styled.displayLarge
        ?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic),
    displayMedium: styled.displayMedium
        ?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic),
    displaySmall: styled.displaySmall
        ?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic),
    headlineLarge: styled.headlineLarge
        ?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic),
    headlineMedium: styled.headlineMedium
        ?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic),
    headlineSmall: styled.headlineSmall
        ?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic),
    titleLarge: styled.titleLarge
        ?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic),
    // material_ui 1.13.0 DropdownButton assumes titleMedium.fontSize
    // is non-null when it computes the dense button height. Flutter's
    // stock non-CRT theme can leave this unset, so give it a real size.
    titleMedium: (styled.titleMedium ?? const TextStyle()).copyWith(
      inherit: false,
      fontSize: styled.titleMedium?.fontSize ?? 16.0,
      textBaseline: TextBaseline.alphabetic,
    ),
    titleSmall: styled.titleSmall
        ?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic),
    bodyLarge: styled.bodyLarge
        ?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic),
    bodyMedium: styled.bodyMedium
        ?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic),
    bodySmall: styled.bodySmall
        ?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic),
    labelLarge: styled.labelLarge
        ?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic),
    labelMedium: styled.labelMedium
        ?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic),
    labelSmall: styled.labelSmall
        ?.copyWith(inherit: false, textBaseline: TextBaseline.alphabetic),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: background,
    colorScheme: cs,
    textTheme: safeText,
    // material_ui ListTile / SwitchListTile require a non-null baseline.
    listTileTheme: ListTileThemeData(
      titleTextStyle: safeText.titleMedium?.copyWith(
        textBaseline: TextBaseline.alphabetic,
      ),
      subtitleTextStyle: safeText.bodyMedium?.copyWith(
        textBaseline: TextBaseline.alphabetic,
      ),
      leadingAndTrailingTextStyle: safeText.bodyMedium?.copyWith(
        textBaseline: TextBaseline.alphabetic,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: foreground,
      centerTitle: false,
      titleTextStyle: crt ? stableHead?.copyWith(fontSize: 30) : null,
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: border),
        borderRadius: BorderRadius.circular(crt ? 3 : 0),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: background,
        backgroundColor: foreground,
        textStyle:
            crt ? stableHead?.copyWith(color: background, fontSize: 24) : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(crt ? 3 : 0),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: foreground,
        side: BorderSide(color: border),
        textStyle: crt ? stableHead?.copyWith(fontSize: 24) : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(crt ? 3 : 0),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(crt ? 3 : 0),
        borderSide: BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(crt ? 3 : 0),
        borderSide: BorderSide(color: border),
      ),
    ),
    dividerColor: border,
  );
}
