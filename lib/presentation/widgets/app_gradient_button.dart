import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';

/// Botão principal do app (pílula com gradiente laranja).
///
/// Substitui o padrão `GestureDetector` + `Container` + `LinearGradient`
/// repetido nas telas, adicionando: ripple de toque, semântica de botão para
/// leitores de tela, altura mínima de 48dp, estado desabilitado
/// (`onPressed == null`) e estado de carregamento (`isLoading`), que também
/// impede toques duplos.
class AppGradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  /// Ocupa toda a largura disponível (padrão) ou apenas o necessário.
  final bool expand;

  final Gradient gradient;

  /// Cor sólida usada no lugar do gradiente (ex.: botão cinza secundário).
  final Color? color;

  final Color disabledColor;
  final double fontSize;
  final FontWeight fontWeight;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final Widget? icon;

  const AppGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.expand = true,
    this.gradient = AppColors.brandGradient,
    this.color,
    this.disabledColor = AppColors.disabledSurface,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w600,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: 14,
    ),
    this.borderRadius = AppRadius.button,
    this.icon,
  });

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: onPressed == null ? disabledColor : color,
      gradient: onPressed == null || color != null ? null : gradient,
      borderRadius: borderRadius,
    );

    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: GoogleFonts.poppins(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: AppColors.textOnBrand,
      ),
    );

    Widget content;
    if (isLoading) {
      content = SizedBox(
        height: fontSize * 1.5,
        width: fontSize * 1.5,
        child: const CircularProgressIndicator(
          strokeWidth: 2.5,
          color: AppColors.textOnBrand,
        ),
      );
    } else if (icon != null) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          icon!,
          const SizedBox(width: AppSpacing.xs),
          Flexible(child: text),
        ],
      );
    } else {
      content = text;
    }

    return Semantics(
      button: true,
      enabled: _enabled,
      label: isLoading ? '$label, carregando' : null,
      excludeSemantics: isLoading,
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: Ink(
          decoration: decoration,
          child: InkWell(
            borderRadius: borderRadius,
            onTap: _enabled ? onPressed : null,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: AppSizes.touchTarget,
                minWidth: expand ? double.infinity : 0,
              ),
              child: Padding(
                padding: padding,
                child: Center(widthFactor: expand ? null : 1, child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
