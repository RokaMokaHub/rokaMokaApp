import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:roka_moka_app/domain/providers/user_provider.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_button.dart';
import 'package:roka_moka_app/presentation/widgets/snack_bar_rejeitada.dart';

import '../../constants/routes.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final VoidCallback onShowPermissions;
  final VoidCallback onShowCreateExposure;
  final VoidCallback onShowEditExposure;
  final VoidCallback onShowLocations;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onShowPermissions,
    required this.onShowCreateExposure,
    required this.onShowEditExposure,
    required this.onShowLocations,
  });

  List<_NavItem> _navItems(UserRole role) {
    return [
      const _NavItem(Icons.person_outline_rounded, 'Perfil'),
      // _NavItem(Icons.gps_fixed_sharp, 'Explorar'), // retirado no MVP
      const _NavItem(Icons.qr_code_scanner, 'Capturar'),
      const _NavItem(FontAwesomeIcons.box, 'Coleções'),
      const _NavItem(FontAwesomeIcons.medal, 'Emblemas'),
      if (role == UserRole.comum || role == UserRole.anon)
        const _NavItem(
          FontAwesomeIcons.bell,
          'Cargo',
          tooltip: 'Solicitar cargo',
          isRequestRole: true,
        )
      else
        const _NavItem(Icons.more_horiz, 'Mais'),
    ];
  }

  void _handleNavigation(int index, BuildContext context, UserRole role) {
    // Último item (índice 4) é o "Mais" ou "Solicitar Cargo"
    if (index == 4) {
      switch (role) {
        case UserRole.administrador:
          _showAdminModal(context);
          break;
        case UserRole.curador:
          _showCuratorModal(context);
          break;
        case UserRole.pesquisador:
          _showResearcherModal(context);
          break;
        case UserRole.comum:
          Navigator.pushNamed(context, permissionRequestRoute);
          break;
        case UserRole.anon:
          final snackBar = const SnackBarRejeitada(
            titulo: "Usuário anônimo não pode solicitar cargo!",
            subtitulo: "Crie uma conta para solicitar.",
          ).buildSnackBar(context);
          ScaffoldMessenger.of(context).showSnackBar(snackBar);
          break;
      }
    } else {
      onTap(index);
    }
  }

  void _showAdminModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (modalContext) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_none),
                  title: const Text('Permissões'),
                  onTap: () {
                    Navigator.pop(modalContext);
                    onShowPermissions();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.image_outlined),
                  title: const Text('Exposição'),
                  onTap: () {
                    Navigator.pop(modalContext);
                    _showExposureChoiceDialog(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: const Text('Locais'),
                  onTap: () {
                    Navigator.pop(modalContext);
                    onShowLocations();
                  },
                ),
              ],
            ),
          ),
    );
  }

  void _showCuratorModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (modalContext) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications_none),
                  title: const Text('Permissões'),
                  onTap: () {
                    Navigator.pop(modalContext);
                    onShowPermissions();
                  },
                ),
              ],
            ),
          ),
    );
  }

  /// Pesquisador: exposição e locais (o backend libera a escrita em
  /// `/exhibition/**` e `/location/**` para ADMINISTRATOR e RESEARCHER).
  void _showResearcherModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (modalContext) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.image_outlined),
                  title: const Text('Exposição'),
                  onTap: () {
                    Navigator.pop(modalContext);
                    _showExposureChoiceDialog(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: const Text('Locais'),
                  onTap: () {
                    Navigator.pop(modalContext);
                    onShowLocations();
                  },
                ),
              ],
            ),
          ),
    );
  }

  void _showExposureChoiceDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (ctx) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, AppSpacing.xl, 28, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Exposição',
                    style: GoogleFonts.poppins(
                      fontSize: AppFontSize.title,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brand,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'O que você deseja fazer?',
                    style: GoogleFonts.poppins(
                      fontSize: AppFontSize.base,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  _buildDialogButton(
                    label: 'Inserir',
                    onPressed: () {
                      Navigator.pop(ctx);
                      onShowCreateExposure();
                    },
                  ),
                  const SizedBox(height: 14),
                  _buildDialogButton(
                    label: 'Editar',
                    onPressed: () {
                      Navigator.pop(ctx);
                      onShowEditExposure();
                    },
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildDialogButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return AppGradientButton(label: label, onPressed: onPressed);
  }

  @override
  Widget build(BuildContext context) {
    final role = context.watch<UserProvider>().role;
    final items = _navItems(role);
    final isAnon = role == UserRole.anon;

    return BottomNavigationBar(
      iconSize: AppSizes.iconMd,
      currentIndex: currentIndex,
      backgroundColor: AppColors.surface,
      selectedItemColor: AppColors.brand,
      unselectedItemColor: AppColors.textSecondary,
      selectedLabelStyle: const TextStyle(
        fontSize: AppFontSize.xs,
        fontWeight: FontWeight.w500,
      ),
      unselectedLabelStyle: const TextStyle(
        fontSize: AppFontSize.xs,
        fontWeight: FontWeight.w500,
      ),
      type: BottomNavigationBarType.fixed,
      onTap: (index) => _handleNavigation(index, context, role),
      items:
          items.map((item) {
            final isDisabled = isAnon && item.isRequestRole;

            return BottomNavigationBarItem(
              icon: _buildIcon(
                item.icon,
                isDisabled ? AppColors.neutral500 : null,
              ),
              label: item.label,
              tooltip: item.tooltip,
            );
          }).toList(),
    );
  }

  /// Constrói o ícone tratando tanto ícones do Material (`IconData`) quanto do
  /// Font Awesome (`FaIconData`, introduzido no font_awesome_flutter 11), que
  /// não são mais `IconData` e exigem o widget `FaIcon`.
  Widget _buildIcon(Object icon, Color? color) {
    final Widget glyph;
    if (icon is FaIconData) {
      // Glifos do Font Awesome preenchem mais a caixa que os do Material;
      // 20 fica visualmente equivalente ao ícone Material de 24.
      glyph = FaIcon(icon, color: color, size: 20);
    } else if (icon is IconData) {
      glyph = Icon(icon, color: color);
    } else {
      return const SizedBox.shrink();
    }
    // Caixa fixa para todos os rótulos ficarem na mesma linha.
    return SizedBox.square(
      dimension: AppSizes.iconMd,
      child: Center(child: glyph),
    );
  }
}

/// Item da barra inferior. `icon` é `IconData` (Material) ou `FaIconData`
/// (Font Awesome), que não têm supertipo comum além de `Object`.
class _NavItem {
  final Object icon;
  final String label;
  final String? tooltip;

  /// Item "Cargo" (solicitar cargo), desabilitado para usuário anônimo.
  final bool isRequestRole;

  const _NavItem(
    this.icon,
    this.label, {
    this.tooltip,
    this.isRequestRole = false,
  });
}
