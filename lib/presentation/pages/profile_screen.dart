import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:roka_moka_app/constants/routes.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:roka_moka_app/domain/providers/user_provider.dart';
import 'package:roka_moka_app/domain/services/auth_service.dart';
import 'package:roka_moka_app/domain/services/user_service.dart';
import 'package:roka_moka_app/presentation/widgets/app_tab_header.dart';

import '../widgets/urgent_alert_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final authService = AuthService();
  final userService = UserService();
  String _appVersion = '';
  String? _firstName;
  String? _lastName;
  String? _userName;
  int _emblemCount = 0;
  int _starCount = 0;

  @override
  void initState() {
    super.initState();
    _loadName();
    _loadAppVersion();
    _loadMokadexSummary();
  }

  Future<void> _loadAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _appVersion = 'Versão ${info.version}';
    });
  }

  Future<void> _loadMokadexSummary() async {
    try {
      final data = await userService.getMokadexSummary();
      final body = data['body'];
      if (!mounted) return;
      setState(() {
        _emblemCount = body['emblemCount'] ?? 0;
        _starCount = body['starCount'] ?? 0;
      });
    } catch (_) {}
  }

  Future<void> _loadName() async {
    final fetchedFirstName = await authService.getFirstName();
    final fetchedLastName = await authService.getLastName();
    final fetchedUsername = await authService.getUserName();

    if (!mounted) return;
    setState(() {
      _firstName = fetchedFirstName;
      _lastName = fetchedLastName;
      _userName = fetchedUsername;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        top: false,
        bottom: false,
        // A versão fica no rodapé quando o conteúdo cabe na tela e desce para
        // depois dos botões quando não cabe, sem sobrepor nada.
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.only(
                      top: AppTabHeader.topPadding(context, designTop: 80),
                      bottom: 20,
                    ),
                    decoration: const BoxDecoration(color: AppColors.brandDark),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 148,
                            height: 148,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.divider,
                              border: Border.all(
                                color: AppColors.surface,
                                width: 2,
                              ),
                              image: const DecorationImage(
                                image: AssetImage(
                                  'lib/presentation/assets/images/user_icon.png',
                                ),
                                fit: BoxFit.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            child: Text(
                              [
                                _firstName ?? _userName ?? 'Usuário',
                                _lastName ?? '',
                              ].where((p) => p.isNotEmpty).join(' '),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: AppFontSize.display,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textOnBrand,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  _buildStack(_emblemCount, _starCount),
                  _buildListButtons(context),
                ],
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                children: [
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.lg,
                      bottom: AppSpacing.md,
                    ),
                    child: Text(
                      _appVersion,
                      style: const TextStyle(
                        fontSize: AppFontSize.xs,
                        color: AppColors.textFaint,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildStack(int emblemCount, int starCount) {
  return Stack(
    children: [
      Column(
        children: [
          Container(
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.brandDark,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(80),
                bottomRight: Radius.circular(80),
              ),
            ),
          ),
          Container(color: AppColors.surface, height: 100),
        ],
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 20,
        children: [
          _buildCards(emblemCount, ['rotas', 'completas']),
          _buildCards(starCount, ['QR Codes', 'coletados']),
        ],
      ),
    ],
  );
}

Widget _buildCards(int quantity, List<String> texts) {
  return Container(
    width: 158,
    height: 90,
    decoration: const BoxDecoration(
      color: AppColors.divider,
      borderRadius: BorderRadius.all(Radius.circular(15)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(0.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            quantity.toString(),
            style: const TextStyle(
              fontSize: AppFontSize.xl,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            texts.first,
            style: const TextStyle(
              fontSize: AppFontSize.lg,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            texts.last,
            style: const TextStyle(
              fontSize: AppFontSize.lg,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _buildListButtons(BuildContext context) {
  return Padding(
    padding: const EdgeInsetsDirectional.only(
      start: AppSpacing.md,
      end: AppSpacing.md,
    ),
    child: Column(
      spacing: 25,
      children: [
        _buildButton('Editar perfil', context),
        _buildButton('Trocar senha', context),
        _buildButton('Sair', context),
      ],
    ),
  );
}

Widget _buildButton(String descrButton, BuildContext context) {
  return Container(
    width: double.infinity,
    height: 48,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.brandDark, AppColors.brand], // Cores do degradê
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(25), // Bordas arredondadas
    ),
    child: ElevatedButton(
      onPressed: () async {
        if (descrButton == 'Editar perfil') {
          Navigator.pushNamed(context, editProfileRoute);
        } else if (descrButton == 'Trocar senha') {
          Navigator.pushNamed(context, switchPasswordRoute);
        } else if (descrButton == 'Sair') {
          final shouldLogout = await showDialog<bool>(
            context: context,
            builder:
                (context) => const UrgentAlertDialog(
                  title: 'Tem certeza que deseja sair?',
                  content:
                      'Se esta for uma conta anonima, você perderá o acesso permanentemente.',
                ),
          );
          if (!context.mounted) return;

          if (shouldLogout == true) {
            final userProvider = context.read<UserProvider>();
            await AuthService().clearAuthData();
            await userProvider.clear();
            if (!context.mounted) return;
            Navigator.pushNamedAndRemoveUntil(
              context,
              loginRoute,
              (route) => false,
            );
          }
        }
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        padding: EdgeInsets.zero,
      ),
      child: Text(
        descrButton,
        style: const TextStyle(
          fontSize: AppFontSize.base,
          fontWeight: FontWeight.w600,
          color: AppColors.textOnBrand,
        ),
      ),
    ),
  );
}
