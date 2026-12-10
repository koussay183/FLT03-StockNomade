import 'package:material_ui/material_ui.dart';

/// Thème visuel de l'application (Material 3).
/// Toutes les couleurs sont définies ici : on change l'apparence de toute
/// l'application en modifiant un seul fichier.
class AppTheme {
  AppTheme._();

  // Couleurs de la marque StockNomade.
  static const Color primary = Color(0xFF2A4BD7); // bleu
  static const Color accent = Color(0xFFFF8A3D); // orange
  static const Color success = Color(0xFF1E9E6A); // vert (ventes, bénéfices)
  static const Color danger = Color(0xFFE5484D); // rouge (rupture, alertes)
  static const Color warning = Color(0xFFF5A524); // jaune (stock faible)

  /// Dégradé utilisé sur l'écran de connexion et l'en-tête du tableau de bord.
  static const LinearGradient brandGradient = LinearGradient(
    colors: [Color(0xFF1E3A8A), Color(0xFF2A4BD7), Color(0xFF4F6BFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: primary, brightness: brightness);
    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark ? const Color(0xFF0F1220) : const Color(0xFFF4F6FB),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: isDark ? const Color(0xFF1A1F33) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1A1F33) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: isDark ? const Color(0xFF151A2C) : Colors.white,
        indicatorColor: scheme.primaryContainer,
      ),
    );
  }
}
