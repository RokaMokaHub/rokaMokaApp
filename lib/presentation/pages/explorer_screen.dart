import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class ExplorerScreen extends StatelessWidget {
  const ExplorerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'lib/presentation/assets/images/explore_image.png',
            fit: BoxFit.cover,
          ),
          Container(color: AppColors.scrim.withValues(alpha: 0.9)),
          const Center(
            child: Text(
              'Em breve!',
              style: TextStyle(
                fontSize: AppFontSize.display,
                color: AppColors.textOnBrand,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
