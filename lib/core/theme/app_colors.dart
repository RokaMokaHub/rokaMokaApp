import 'package:flutter/material.dart';

/// Paleta do app. Os valores reproduzem exatamente as cores do design atual;
/// use estes tokens em vez de `Color(0x...)` ou `Colors.*` nas telas.
abstract final class AppColors {
  // Marca
  static const Color brandDark = Color(0xFFB23F1A);
  static const Color brand = Color(0xFFE94C19);
  static const Color brandMuted = Color(0xFFD1572A);
  static const Color brandDeep = Color(0xFF9E2700);
  static const Color brandSurface = Color(0xFFFFF3EE);

  /// Laranja para texto pequeno sobre branco: 4.97:1 (WCAG AA).
  /// [brand] tem 3.81:1 e só passa em texto grande, ícones e bordas.
  static const Color brandText = Color(0xFFC9400F);

  // Texto
  static const Color textPrimary = Color(0xDD000000);
  static const Color textSecondary = Color(0xFF555555);

  /// #757575: contraste 4.6:1 sobre branco (WCAG AA). Antes #ABABAB (2.3:1).
  static const Color textHint = Color(0xFF757575);
  static const Color textOnBrand = Colors.white;

  // Superfícies e bordas
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFF2F2F2);
  static const Color border = Color(0xFFB9B9B9);
  static const Color borderStrong = Color(0xFFABABAB);
  static const Color divider = Color(0xFFD9D9D9);
  static const Color disabled = Color(0xFF444444);
  static const Color disabledSurface = Color(0xFF999999);

  // Feedback
  static const Color error = Color(0xFF960000);
  static const Color success = Color(0xFF34A34C);
  static const Color successSurface = Color(0xFFCBF7C4);
  static const Color errorSurface = Color(0xFFF89E9E);
  static const Color infoSurface = Color(0xFFE8E8E8);
  static const Color star = Colors.amber;

  /// Gradiente padrão de botões e cabeçalhos.
  static const LinearGradient brandGradient = LinearGradient(
    colors: [brandDark, brand],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Botão "Aceitar" (permissões).
  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF34A34C), Color(0xFF55C26C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Botão "Rejeitar" (permissões).
  static const LinearGradient dangerGradient = LinearGradient(
    colors: [Color(0xFFB21A1A), Color(0xFFE91919)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
