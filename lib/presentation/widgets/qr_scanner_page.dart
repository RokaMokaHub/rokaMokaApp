import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Tela de leitura de QR Code em tela cheia.
///
/// Use [QrScannerPage.scan] para abrir a câmera e receber o valor lido,
/// ou `null` se o usuário cancelar.
class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  static Future<String?> scan(BuildContext context) {
    return Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const QrScannerPage()));
  }

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
  );

  bool _handled = false;

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        _handled = true;
        Navigator.of(context).pop(value);
        return;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final windowSize = size.width * 0.7;
    final scanWindow = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: windowSize,
      height: windowSize,
    );

    return Scaffold(
      backgroundColor: AppColors.scrim,
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => _ScannerError(error: error),
          ),
          _ScanOverlay(scanWindow: scanWindow),
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    tooltip: 'Fechar',
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.textOnBrand,
                      size: 30,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const Spacer(),
                const Text(
                  'Aponte a câmera para o QR Code da obra',
                  style: TextStyle(
                    color: AppColors.textOnBrand,
                    fontSize: AppFontSize.lg,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ValueListenableBuilder<MobileScannerState>(
                      valueListenable: _controller,
                      builder: (context, state, _) {
                        final torch = state.torchState;
                        if (torch == TorchState.unavailable) {
                          return const SizedBox(width: AppSpacing.xxl);
                        }
                        return IconButton(
                          tooltip: 'Lanterna',
                          icon: Icon(
                            torch == TorchState.on
                                ? Icons.flash_on
                                : Icons.flash_off,
                            color: AppColors.textOnBrand,
                            size: 30,
                          ),
                          onPressed: _controller.toggleTorch,
                        );
                      },
                    ),
                    IconButton(
                      tooltip: 'Trocar câmera',
                      icon: const Icon(
                        Icons.cameraswitch,
                        color: AppColors.textOnBrand,
                        size: 30,
                      ),
                      onPressed: _controller.switchCamera,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanOverlay extends StatelessWidget {
  final Rect scanWindow;

  const _ScanOverlay({required this.scanWindow});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ScanOverlayPainter(scanWindow),
      ),
    );
  }
}

class _ScanOverlayPainter extends CustomPainter {
  final Rect scanWindow;

  _ScanOverlayPainter(this.scanWindow);

  @override
  void paint(Canvas canvas, Size size) {
    final window = RRect.fromRectAndRadius(
      scanWindow,
      const Radius.circular(AppRadius.md),
    );

    final background = Path()..addRect(Offset.zero & size);
    final cutout = Path()..addRRect(window);
    canvas.drawPath(
      Path.combine(PathOperation.difference, background, cutout),
      Paint()..color = AppColors.scrim.withValues(alpha: 0.55),
    );

    canvas.drawRRect(
      window,
      Paint()
        ..color = AppColors.brand
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(_ScanOverlayPainter oldDelegate) =>
      oldDelegate.scanWindow != scanWindow;
}

class _ScannerError extends StatelessWidget {
  final MobileScannerException error;

  const _ScannerError({required this.error});

  @override
  Widget build(BuildContext context) {
    final message =
        error.errorCode == MobileScannerErrorCode.permissionDenied
            ? 'Permissão da câmera negada. Habilite nas configurações do aparelho.'
            : 'Não foi possível iniciar a câmera.';
    return ColoredBox(
      color: AppColors.scrim,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textOnBrand,
              fontSize: AppFontSize.lg,
            ),
          ),
        ),
      ),
    );
  }
}
