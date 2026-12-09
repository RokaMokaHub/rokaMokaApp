import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';

/// Barra de título das telas internas: gradiente da marca, cantos inferiores
/// arredondados, título centralizado e botão "Voltar".
class AppGradientAppBar extends StatelessWidget implements PreferredSizeWidget {
  static const double height = 72;

  final String title;

  /// Ação do botão voltar. Nulo = `Navigator.maybePop`.
  final VoidCallback? onBack;

  /// Mostra o botão voltar.
  final bool showBack;

  /// Desabilita o botão voltar (ex.: durante um salvamento).
  final bool backEnabled;

  const AppGradientAppBar({
    super.key,
    required this.title,
    this.onBack,
    this.showBack = true,
    this.backEnabled = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: height,
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      centerTitle: true,
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textOnBrand,
          fontWeight: FontWeight.bold,
        ),
      ),
      leading:
          showBack
              ? IconButton(
                tooltip: 'Voltar',
                icon: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textOnBrand,
                ),
                onPressed:
                    backEnabled
                        ? (onBack ?? () => Navigator.maybePop(context))
                        : null,
              )
              : null,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
    );
  }
}
