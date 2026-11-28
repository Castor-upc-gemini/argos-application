import 'package:flutter/material.dart';
import 'argos_colors.dart';

/// Extensión de tema para acceder fácilmente a los tokens semánticos de Argos
/// que varían entre Tormenta (oscuro) y Bosque (claro).
class ArgosThemeExtension extends ThemeExtension<ArgosThemeExtension> {
  final Color background;
  final Color card;
  final Color surfaceSecondary;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color ctaBackground;
  final Color ctaText;
  final Color secondaryAccent;
  final Color secondaryAccentText;
  final Color normaCodeColor;

  const ArgosThemeExtension({
    required this.background,
    required this.card,
    required this.surfaceSecondary,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.ctaBackground,
    required this.ctaText,
    required this.secondaryAccent,
    required this.secondaryAccentText,
    required this.normaCodeColor,
  });

  static const tormenta = ArgosThemeExtension(
    background: ArgosColors.tormentaBackground,
    card: ArgosColors.tormentaCard,
    surfaceSecondary: ArgosColors.tormentaSurfaceSecondary,
    border: ArgosColors.tormentaBorder,
    textPrimary: ArgosColors.tormentaTextPrimary,
    textSecondary: ArgosColors.tormentaTextSecondary,
    ctaBackground: ArgosColors.tormentaCtaBg,
    ctaText: ArgosColors.tormentaCtaText,
    secondaryAccent: ArgosColors.tormentaCard,
    secondaryAccentText: ArgosColors.tormentaTextPrimary,
    normaCodeColor: ArgosColors.tormentaCtaBg,
  );

  static const bosque = ArgosThemeExtension(
    background: ArgosColors.bosqueBackground,
    card: ArgosColors.bosqueCard,
    surfaceSecondary: ArgosColors.bosqueSurfaceSecondary,
    border: ArgosColors.bosqueBorder,
    textPrimary: ArgosColors.bosqueTextPrimary,
    textSecondary: ArgosColors.bosqueTextSecondary,
    ctaBackground: ArgosColors.bosqueCtaBg,
    ctaText: ArgosColors.bosqueCtaText,
    secondaryAccent: ArgosColors.bosqueSecondary,
    secondaryAccentText: ArgosColors.bosqueSecondaryText,
    normaCodeColor: ArgosColors.bosqueNormaLink,
  );

  @override
  ArgosThemeExtension copyWith({
    Color? background,
    Color? card,
    Color? surfaceSecondary,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? ctaBackground,
    Color? ctaText,
    Color? secondaryAccent,
    Color? secondaryAccentText,
    Color? normaCodeColor,
  }) {
    return ArgosThemeExtension(
      background: background ?? this.background,
      card: card ?? this.card,
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      ctaBackground: ctaBackground ?? this.ctaBackground,
      ctaText: ctaText ?? this.ctaText,
      secondaryAccent: secondaryAccent ?? this.secondaryAccent,
      secondaryAccentText: secondaryAccentText ?? this.secondaryAccentText,
      normaCodeColor: normaCodeColor ?? this.normaCodeColor,
    );
  }

  @override
  ArgosThemeExtension lerp(
    covariant ThemeExtension<ArgosThemeExtension>? other,
    double t,
  ) {
    if (other is! ArgosThemeExtension) return this;
    return ArgosThemeExtension(
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      surfaceSecondary:
          Color.lerp(surfaceSecondary, other.surfaceSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      ctaBackground: Color.lerp(ctaBackground, other.ctaBackground, t)!,
      ctaText: Color.lerp(ctaText, other.ctaText, t)!,
      secondaryAccent: Color.lerp(secondaryAccent, other.secondaryAccent, t)!,
      secondaryAccentText:
          Color.lerp(secondaryAccentText, other.secondaryAccentText, t)!,
      normaCodeColor: Color.lerp(normaCodeColor, other.normaCodeColor, t)!,
    );
  }
}

/// Proveedor del modo de tema: `ThemeMode.system` por defecto + botón sol/luna en Home.
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
  }

  /// Alterna manualmente entre Oscuro (Tormenta) y Claro (Bosque)
  void toggleTheme(Brightness currentBrightness) {
    if (_themeMode == ThemeMode.system) {
      _themeMode = currentBrightness == Brightness.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    } else if (_themeMode == ThemeMode.dark) {
      _themeMode = ThemeMode.light;
    } else {
      _themeMode = ThemeMode.dark;
    }
    notifyListeners();
  }
}

/// Configuración tipográfica y visual de los temas Tormenta y Bosque.
class ArgosTheme {
  ArgosTheme._();

  static const String fontHeading = 'PlusJakartaSans';
  static const String fontBody = 'Inter';
  static const String fontMono = 'JetBrainsMono';

  /// Tema Oscuro · Tormenta
  static ThemeData get tormentaDark => _buildTheme(
        brightness: Brightness.dark,
        ext: ArgosThemeExtension.tormenta,
      );

  /// Tema Claro · Bosque
  static ThemeData get bosqueLight => _buildTheme(
        brightness: Brightness.light,
        ext: ArgosThemeExtension.bosque,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ArgosThemeExtension ext,
  }) {
    final textTheme = TextTheme(
      displayLarge: TextStyle(
        fontFamily: fontHeading,
        fontWeight: FontWeight.w800,
        fontSize: 32,
        color: ext.textPrimary,
      ),
      headlineLarge: TextStyle(
        fontFamily: fontHeading,
        fontWeight: FontWeight.w800,
        fontSize: 26,
        color: ext.textPrimary,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontHeading,
        fontWeight: FontWeight.w700,
        fontSize: 22,
        color: ext.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: fontHeading,
        fontWeight: FontWeight.w700,
        fontSize: 18,
        color: ext.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: fontHeading,
        fontWeight: FontWeight.w600,
        fontSize: 16,
        color: ext.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontBody,
        fontWeight: FontWeight.w500,
        fontSize: 16,
        color: ext.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontBody,
        fontWeight: FontWeight.w400,
        fontSize: 14,
        color: ext.textPrimary,
      ),
      bodySmall: TextStyle(
        fontFamily: fontBody,
        fontWeight: FontWeight.w400,
        fontSize: 12,
        color: ext.textSecondary,
      ),
      labelLarge: TextStyle(
        fontFamily: fontHeading,
        fontWeight: FontWeight.w700,
        fontSize: 16,
        color: ext.ctaText,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontBody,
      scaffoldBackgroundColor: ext.background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: ext.ctaBackground,
        onPrimary: ext.ctaText,
        secondary: ext.secondaryAccent,
        onSecondary: ext.secondaryAccentText,
        error: ArgosColors.semaforoRojo,
        onError: ArgosColors.semaforoRojoTexto,
        surface: ext.card,
        onSurface: ext.textPrimary,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: ext.background,
        foregroundColor: ext.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontHeading,
          fontWeight: FontWeight.w700,
          fontSize: 20,
          color: ext.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: ext.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: ext.border, width: 1.2),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: ext.border,
        thickness: 1,
      ),
      // Mínimo 48 dp de altura en toda la app (Sección 6: controles con guantes)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ext.ctaBackground,
          foregroundColor: ext.ctaText,
          minimumSize: const Size(double.infinity, 54),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          elevation: 0,
          textStyle: const TextStyle(
            fontFamily: fontHeading,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ext.textPrimary,
          minimumSize: const Size(double.infinity, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: ext.border, width: 1.5),
          textStyle: const TextStyle(
            fontFamily: fontHeading,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ext.surfaceSecondary,
        hintStyle: TextStyle(color: ext.textSecondary, fontSize: 14),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: ext.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: ext.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: ext.ctaBackground, width: 1.8),
        ),
      ),
      extensions: [ext],
    );
  }
}

extension ArgosThemeContext on BuildContext {
  ArgosThemeExtension get argosTheme =>
      Theme.of(this).extension<ArgosThemeExtension>() ??
      ArgosThemeExtension.tormenta;
}
