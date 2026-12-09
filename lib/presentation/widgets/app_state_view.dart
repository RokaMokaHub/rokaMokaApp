import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';

/// Estado de tela centralizado: carregando, erro ou vazio.
///
/// Padrão visual: ícone cinza 64, título laranja 18 em negrito, mensagem
/// cinza 14 explicando o que fazer e "Tentar novamente" como TextButton.
/// O texto é anunciado pelo leitor de tela como live region.
class AppStateView extends StatelessWidget {
  final IconData? icon;
  final double iconSize;
  final Color iconColor;
  final String? title;
  final TextStyle? titleStyle;
  final String? message;
  final TextStyle? messageStyle;
  final VoidCallback? onRetry;
  final bool _loading;

  const AppStateView({
    super.key,
    this.icon,
    this.iconSize = 64,
    this.iconColor = AppColors.textSecondary,
    this.title,
    this.titleStyle,
    this.message,
    this.messageStyle,
    this.onRetry,
  }) : _loading = false;

  /// Spinner centralizado, anunciado como "Carregando".
  const AppStateView.loading({super.key})
    : icon = null,
      iconSize = 0,
      iconColor = Colors.transparent,
      title = null,
      titleStyle = null,
      message = null,
      messageStyle = null,
      onRetry = null,
      _loading = true;

  /// Erro com ícone `error_outline` e botão "Tentar novamente".
  const AppStateView.error({
    super.key,
    required String this.title,
    this.titleStyle,
    this.message,
    this.messageStyle,
    this.onRetry,
  }) : icon = Icons.error_outline,
       iconSize = 64,
       iconColor = AppColors.textSecondary,
       _loading = false;

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(
        child: Semantics(
          label: 'Carregando',
          liveRegion: true,
          child: const CircularProgressIndicator(),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Semantics(
          liveRegion: true,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: iconSize, color: iconColor),
                const SizedBox(height: AppSpacing.md),
              ],
              if (title != null)
                Text(
                  title!,
                  style: titleStyle ?? _defaultTitleStyle,
                  textAlign: TextAlign.center,
                ),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  message!,
                  style: messageStyle ?? _defaultMessageStyle,
                  textAlign: TextAlign.center,
                ),
              ],
              if (onRetry != null) ...[
                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: onRetry,
                  child: const Text('Tentar novamente'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static const TextStyle _defaultTitleStyle = TextStyle(
    fontSize: AppFontSize.xl,
    fontWeight: FontWeight.bold,
    color: AppColors.brandText,
  );

  static const TextStyle _defaultMessageStyle = TextStyle(
    fontSize: AppFontSize.md,
    height: 1.5,
    color: AppColors.textSecondary,
  );
}
