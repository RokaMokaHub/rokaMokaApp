import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/utils/error_message.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_button.dart';

import '../widgets/qr_scanner_page.dart';
import '../widgets/snack_bar_rejeitada.dart';
import 'post_qr_code_screen.dart';

class QRCodeScreen extends StatefulWidget {
  final VoidCallback? onBack;

  const QRCodeScreen({super.key, this.onBack});

  @override
  State<QRCodeScreen> createState() => _QRCodeScreenState();
}

class _QRCodeScreenState extends State<QRCodeScreen> {
  bool _isScanning = false;

  Future<void> _scan() async {
    if (_isScanning) return;
    setState(() => _isScanning = true);

    try {
      final String? result = await QrScannerPage.scan(context);

      if (!mounted) return;

      if (result != null) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PostQRCodeScreen(qrCode: result),
          ),
        );
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBarRejeitada(
          titulo: 'Erro ao iniciar a câmera',
          subtitulo: e.message ?? friendlyErrorMessage(e),
        ).buildSnackBar(context),
      );
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage(
                'lib/presentation/assets/images/backgroundQRScreen.png',
              ),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Scaffold(
          backgroundColor: AppColors.scrim.withValues(alpha: 0.6),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      tooltip: 'Voltar',
                      icon: const Icon(
                        Icons.arrow_back,
                        color: AppColors.textOnBrand,
                        size: 30,
                      ),
                      onPressed: widget.onBack ?? () => Navigator.pop(context),
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  child: AppGradientButton(
                    label: 'Capturar Obra',
                    isLoading: _isScanning,
                    onPressed: _scan,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
