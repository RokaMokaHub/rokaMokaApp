import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Tema global. Serve como fallback para widgets que não definem estilo
/// próprio (spinners, TextButton, cursor, diálogos, bottom sheets), que antes
/// herdavam o roxo do template do Flutter.
ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.brand,
    primary: AppColors.brand,
    onPrimary: AppColors.textOnBrand,
    secondary: AppColors.brandDark,
    error: AppColors.error,
    surface: AppColors.surface,
  ).copyWith(surfaceTint: Colors.transparent);

  final base = ThemeData(colorScheme: scheme);

  return ThemeData(
    colorScheme: scheme,
    // Poppins é a fonte do design; antes só ~1/3 dos textos a usavam
    // (o restante caía no Roboto padrão).
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),
    primaryTextTheme: GoogleFonts.poppinsTextTheme(base.primaryTextTheme),
    scaffoldBackgroundColor: AppColors.surface,
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.brand,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.brand,
      selectionHandleColor: AppColors.brand,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.brandText,
        minimumSize: const Size(AppSizes.touchTarget, AppSizes.touchTarget),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg)),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    listTileTheme: const ListTileThemeData(iconColor: AppColors.textSecondary),
    snackBarTheme: const SnackBarThemeData(
      actionTextColor: AppColors.textOnBrand,
    ),
  );
}
