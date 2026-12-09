import 'package:flutter/widgets.dart';

/// Escala de espaçamento (grade de 4dp).
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  /// Padding horizontal padrão de telas.
  static const double screen = md;

  /// Padding de formulários (cards brancos de login/cadastro).
  static const double form = lg;
}

/// Raios de borda.
abstract final class AppRadius {
  static const double xs = 4;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double pill = 50;

  static const BorderRadius button = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius card = BorderRadius.all(Radius.circular(md));
  static const BorderRadius field = BorderRadius.all(Radius.circular(pill));
}

/// Tamanhos fixos de UI.
abstract final class AppSizes {
  /// Alvo mínimo de toque (Material 48dp / iOS 44pt).
  static const double touchTarget = 48;
  static const double iconSm = 18;
  static const double iconMd = 24;
  static const double iconLg = 30;
}
