import 'package:flutter/material.dart';

/// Tema visual do app: paleta em tons de verde (associação direta com o
/// contexto agrícola do projeto), com bom contraste para uso a pleno sol no
/// campo, conforme o requisito não funcional de usabilidade para o perfil do
/// produtor rural (seção 3.2 do TCC).
class AppTheme {
  AppTheme._();

  static const Color _seed = Color(0xFF2E7D32);

  static const Color alertColor = Color(0xFFC62828);
  static const Color okColor = Color(0xFF2E7D32);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(seedColor: _seed);
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: const CardThemeData(
        elevation: 1,
        margin: EdgeInsets.symmetric(vertical: 6, horizontal: 0),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        isDense: true,
      ),
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        centerTitle: false,
        elevation: 0,
      ),
    );
  }
}
