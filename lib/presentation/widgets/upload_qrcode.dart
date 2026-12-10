import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:roka_moka_app/core/utils/error_message.dart';

import 'snack_bar_rejeitada.dart';

class QrCodeUploadField extends StatefulWidget {
  final String label;
  final Function(XFile? qrCodeFile) onQrCodeSelected;

  const QrCodeUploadField({
    super.key,
    required this.label,
    required this.onQrCodeSelected,
  });

  @override
  State<QrCodeUploadField> createState() => _QrCodeUploadFieldState();
}

class _QrCodeUploadFieldState extends State<QrCodeUploadField> {
  XFile? _qrCodeImageFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickQrCodeImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);
      setState(() {
        _qrCodeImageFile = pickedFile;
      });
      widget.onQrCodeSelected(_qrCodeImageFile);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBarRejeitada(
            titulo: 'Erro ao selecionar QR Code',
            subtitulo: friendlyErrorMessage(e),
          ).buildSnackBar(context),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Selecionar Imagem do QR Code"),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text("Galeria"),
                  onTap: () {
                    _pickQrCodeImage(ImageSource.gallery);
                    Navigator.of(dialogContext).pop();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: const Text("Câmera"),
                  onTap: () {
                    _pickQrCodeImage(ImageSource.camera);
                    Navigator.of(dialogContext).pop();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _showImageSourceDialog,
      child: Container(
        height: 120,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.neutral400),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_qrCodeImageFile != null)
              Expanded(
                child: Image.file(
                  File(_qrCodeImageFile!.path),
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: AppColors.danger,
                          size: 32,
                        ),
                        SizedBox(height: AppSpacing.xxs),
                        Text(
                          'Erro ao carregar',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: AppFontSize.xs),
                        ),
                      ],
                    );
                  },
                ),
              )
            else
              const Icon(
                Icons.qr_code_sharp,
                size: 32,
                color: AppColors.neutral500,
              ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _qrCodeImageFile != null ? 'Alterar QR Code' : widget.label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.neutral700),
            ),
          ],
        ),
      ),
    );
  }
}
