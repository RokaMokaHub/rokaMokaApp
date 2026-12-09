import 'package:roka_moka_app/core/theme/app_typography.dart';
// show_tela_rejeicao.dart
import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';

void showTelaRejeicao({
  required BuildContext context,
  required void Function(String motivo) onSalvar,
}) {
  final TextEditingController motivoController = TextEditingController();

  showDialog(
    context: context,
    builder:
        (_) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Explique o motivo da rejeição:",
                  style: TextStyle(fontSize: AppFontSize.xl),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: TextField(
                    controller: motivoController,
                    maxLines: null,
                    expands: true,
                    decoration: const InputDecoration(
                      hintText: 'Você foi rejeitado pelo motivo tal.',
                      hintStyle: TextStyle(
                        fontSize: AppFontSize.xs,
                        color: AppColors.textHint,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(
                          Radius.circular(AppRadius.md),
                        ),
                      ),
                      contentPadding: EdgeInsets.all(AppSpacing.sm),
                    ),
                    textAlignVertical: TextAlignVertical.top,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                        ),
                        child: Ink(
                          decoration: BoxDecoration(
                            color: AppColors.neutral500,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            alignment: Alignment.center,
                            child: const Text(
                              "Cancelar",
                              style: TextStyle(
                                color: AppColors.textOnBrand,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          onSalvar(motivoController.text);
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                        ),
                        child: Ink(
                          decoration: BoxDecoration(
                            gradient: AppColors.brandGradient,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            alignment: Alignment.center,
                            child: const Text(
                              "Salvar",
                              style: TextStyle(
                                color: AppColors.textOnBrand,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
  );
}
