import 'package:material_ui/material_ui.dart';

/// Identidade visual: formas planas, cantos arredondados, sem sombras
/// pesadas nem imagens. A beleza vem de cor e espaçamento.
class AppPalette {
  /// Paleta Okabe–Ito, legível por pessoas com daltonismo.
  static const game = <Color>[
    Color(0xFF0072B2), // azul
    Color(0xFFE69F00), // laranja
    Color(0xFF009E73), // verde
    Color(0xFFCC79A7), // rosa
    Color(0xFF56B4E9), // céu
    Color(0xFFD55E00), // vermelhão
    Color(0xFFF0E442), // amarelo
    Color(0xFF6E6E6E), // cinza
  ];

  static const seed = Color(0xFF3949AB);
}

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(seedColor: AppPalette.seed, brightness: brightness);
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    // Sem efeito de "tinta" animada: mais leve em celulares fracos.
    splashFactory: NoSplash.splashFactory,
    visualDensity: VisualDensity.standard,
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    appBarTheme: const AppBarTheme(centerTitle: false, scrolledUnderElevation: 0),
    // Botões maiores e mais fáceis de tocar (crianças e pessoas idosas).
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
  );
}
