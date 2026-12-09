import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';

enum AppSnackBarType { success, error, info }

/// Snackbar padrão do app (cartão colorido com ícone, título, subtítulo e
/// botão fechar). Base comum de `SnackBarAceita`, `SnackBarRejeitada` e
/// `SnackBarNeutro`.
SnackBar buildAppSnackBar(
  BuildContext context, {
  required AppSnackBarType type,
  required String titulo,
  required String subtitulo,
}) {
  final messenger = ScaffoldMessenger.of(context);

  final (
    Color background,
    IconData icon,
    Color fgColor,
    Color closeColor,
  ) = switch (type) {
    AppSnackBarType.success => (
      AppColors.successSurface,
      Icons.check_circle_outline,
      Colors.black87,
      Colors.black54,
    ),
    AppSnackBarType.error => (
      AppColors.errorSurface,
      Icons.cancel_outlined,
      Colors.black87,
      Colors.black54,
    ),
    AppSnackBarType.info => (
      AppColors.infoSurface,
      Icons.info_outline,
      Colors.black54,
      Colors.black38,
    ),
  };

  return SnackBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    behavior: SnackBarBehavior.fixed,
    duration: const Duration(seconds: 3),
    content: Container(
      width: double.infinity,
      // O padding direito fica a cargo do IconButton (alvo de toque de 48dp).
      padding: const EdgeInsets.only(
        left: AppSpacing.md,
        top: AppSpacing.xs,
        bottom: AppSpacing.xs,
        right: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Icon(icon, color: fgColor),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    subtitulo,
                    style: TextStyle(color: fgColor, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Fechar',
            icon: Icon(Icons.close, color: closeColor),
            onPressed: messenger.hideCurrentSnackBar,
          ),
        ],
      ),
    ),
  );
}
