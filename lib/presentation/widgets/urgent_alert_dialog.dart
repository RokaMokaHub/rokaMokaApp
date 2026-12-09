import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_button.dart';

class UrgentAlertDialog extends StatelessWidget {
  final String title;
  final String content;
  final String confirmText;
  final String cancelText;
  final Color confirmTextColor;

  const UrgentAlertDialog({
    super.key,
    required this.title,
    required this.content,
    this.confirmText = 'OK',
    this.cancelText = 'Cancelar',
    this.confirmTextColor = AppColors.danger,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, AppSpacing.xl, 28, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: AppFontSize.title,
                fontWeight: FontWeight.bold,
                color: AppColors.brand,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              content,
              style: GoogleFonts.poppins(
                fontSize: AppFontSize.base,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            _buildGradientButton(
              label: confirmText,
              onPressed: () => Navigator.pop(context, true),
            ),
            const SizedBox(height: 14),
            _buildGradientButton(
              label: cancelText,
              onPressed: () => Navigator.pop(context, false),
            ),
            const SizedBox(height: AppSpacing.xxs),
          ],
        ),
      ),
    );
  }

  Widget _buildGradientButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return AppGradientButton(label: label, onPressed: onPressed);
  }
}
