import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';

/// Cabeçalho com gradiente das abas principais (Coleções, Emblemas).
///
/// O espaço superior respeita a status bar/notch do aparelho, mantendo no
/// mínimo os 60dp do layout original.
class AppTabHeader extends StatelessWidget {
  final String title;

  const AppTabHeader({super.key, required this.title});

  /// Padding superior: o valor de design ([designTop]) ou status bar + 16dp,
  /// o que for maior.
  static double topPadding(BuildContext context, {double designTop = 60}) {
    return math.max(
      designTop,
      MediaQuery.paddingOf(context).top + AppSpacing.md,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppRadius.xl),
          bottomRight: Radius.circular(AppRadius.xl),
        ),
      ),
      padding: EdgeInsets.only(top: topPadding(context), bottom: 20),
      alignment: Alignment.center,
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: const TextStyle(
            fontSize: AppFontSize.title,
            fontWeight: FontWeight.bold,
            color: AppColors.textOnBrand,
          ),
        ),
      ),
    );
  }
}
