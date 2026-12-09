import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:roka_moka_app/constants/routes.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_button.dart';
import 'package:roka_moka_app/presentation/widgets/urgent_alert_dialog.dart';

class LoginScreen extends StatefulWidget {
  final bool sessionExpired;
  final bool permissionsChanged;

  const LoginScreen({
    super.key,
    this.sessionExpired = false,
    this.permissionsChanged = false,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.permissionsChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder:
              (_) => const UrgentAlertDialog(
                title: 'Perfil atualizado',
                content:
                    'Seu perfil foi atualizado. Faça login novamente para aplicar suas novas permissões.',
                confirmText: 'Fazer login',
                cancelText: 'Fechar',
                confirmTextColor: AppColors.surface,
              ),
        );
      });
    } else if (widget.sessionExpired) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder:
              (_) => const UrgentAlertDialog(
                title: 'Sessão expirada',
                content:
                    'Sua sessão expirou. Por favor, faça login novamente para continuar.',
                confirmText: 'Fazer login',
                cancelText: 'Fechar',
                confirmTextColor: AppColors.surface,
              ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Image.asset(
              'lib/presentation/assets/images/backgroundLogin.png',
              fit: BoxFit.cover,
              height: MediaQuery.of(context).size.height * 0.6,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SingleChildScrollView(
              child: Container(
                width: double.infinity,
                // minHeight (e não height fixo) para não estourar com fonte
                // grande ou telas baixas; o scroll cobre o excedente.
                constraints: BoxConstraints(
                  minHeight: MediaQuery.sizeOf(context).height * 0.5,
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: 0,
                  horizontal: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(36),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Olá!',
                      style: GoogleFonts.poppins(
                        fontSize: AppFontSize.display,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brand,
                      ),
                    ),
                    Text(
                      'A cada QR code, uma nova descoberta.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: AppColors.brandDeep,
                        fontWeight: FontWeight.w500,
                        fontSize: AppFontSize.xxl,
                      ),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      'Já tem uma conta?',
                      style: GoogleFonts.poppins(
                        fontSize: AppFontSize.lg,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: AppGradientButton(
                        label: 'Acessar',
                        fontSize: AppFontSize.md,
                        onPressed:
                            () => Navigator.pushNamed(context, connectRoute),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Usuário novo?',
                      style: GoogleFonts.poppins(
                        fontSize: AppFontSize.lg,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed:
                            () => Navigator.pushNamed(context, signupRoute),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.brandText,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.xl),
                          ),
                          side: const BorderSide(color: AppColors.brand),
                        ),
                        child: Text(
                          'Cadastre-se',
                          style: GoogleFonts.poppins(
                            color: AppColors.brandText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
