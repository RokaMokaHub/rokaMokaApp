import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';

/// Estado de tela centralizado: carregando, erro ou vazio.
///
/// Os padrões reproduzem o visual que as telas já usavam (ícone cinza 48,
/// título em negrito, "Tentar novamente" como TextButton). O texto é anunciado
/// pelo leitor de tela como live region.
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
    this.iconSize = 48,
    this.iconColor = Colors.grey,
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
       iconSize = 48,
       iconColor = Colors.grey,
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
      child: Semantics(
        liveRegion: true,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: iconSize, color: iconColor),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (title != null)
              Text(
                title!,
                style:
                    titleStyle ?? const TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            if (message != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(message!, style: messageStyle, textAlign: TextAlign.center),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: AppSpacing.xs),
              TextButton(
                onPressed: onRetry,
                child: const Text('Tentar novamente'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
