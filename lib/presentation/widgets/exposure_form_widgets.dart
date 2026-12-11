import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:roka_moka_app/domain/services/location_service.dart';
import 'package:roka_moka_app/domain/validators/image_validator.dart';
import 'package:roka_moka_app/presentation/widgets/base64_image.dart';
import 'package:roka_moka_app/presentation/widgets/snack_bar_rejeitada.dart';

/// Widgets compartilhados pelos formulários de criar e editar exposição.
/// Visual idêntico ao que existia duplicado em cada tela.

const double _fieldRadius = 30;
const double _fieldBorderWidth = 2;

const OutlineInputBorder _fieldBorder = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(_fieldRadius)),
  borderSide: BorderSide(color: AppColors.brand, width: _fieldBorderWidth),
);

const OutlineInputBorder _fieldErrorBorder = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(_fieldRadius)),
  borderSide: BorderSide(color: AppColors.error, width: _fieldBorderWidth),
);

InputDecoration _fieldDecoration(String label, {bool alignLabel = false}) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: AppColors.disabled),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: AppSpacing.sm,
    ),
    border: _fieldBorder,
    enabledBorder: _fieldBorder,
    focusedBorder: _fieldBorder,
    errorBorder: _fieldErrorBorder,
    focusedErrorBorder: _fieldErrorBorder,
    alignLabelWithHint: alignLabel,
    errorMaxLines: 2,
  );
}

/// Campo de texto arredondado com borda laranja.
class ExposureTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool required;
  final int maxLines;
  final int? maxLength;
  final String? Function(String?)? validator;

  const ExposureTextField({
    super.key,
    required this.controller,
    required this.label,
    this.required = false,
    this.maxLines = 1,
    this.maxLength,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      decoration: _fieldDecoration(label, alignLabel: maxLines > 1),
      validator: (value) {
        if (required && (value == null || value.isEmpty)) {
          return 'Por favor, insira $label';
        }
        return validator?.call(value);
      },
    );
  }
}

/// Dropdown de seleção de local da exposição.
class LocationDropdownField extends StatelessWidget {
  final List<Location> locais;
  final String? selectedId;
  final bool isLoading;
  final ValueChanged<String?> onChanged;

  const LocationDropdownField({
    super.key,
    required this.locais,
    required this.selectedId,
    required this.isLoading,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final hasSelected = locais.any((l) => l.id == selectedId);
    return DropdownButtonFormField<String>(
      isExpanded: true,
      dropdownColor: AppColors.surface,
      decoration: _fieldDecoration('Selecione o local'),
      initialValue: hasSelected ? selectedId : null,
      items:
          locais
              .map((l) => DropdownMenuItem(value: l.id, child: Text(l.name)))
              .toList(),
      onChanged: isLoading ? null : onChanged,
      hint:
          isLoading
              ? const Text('Carregando locais...')
              : const Text('Escolha um local'),
      validator:
          (v) =>
              v == null || v.isEmpty ? 'Por favor, selecione um local' : null,
    );
  }
}

/// Título de seção com barrinha em gradiente à esquerda.
class FormSectionHeader extends StatelessWidget {
  final String title;

  const FormSectionHeader(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 22,
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            header: true,
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: AppFontSize.xl,
                fontWeight: FontWeight.bold,
                color: AppColors.brandText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pílula "Obra X de Y" (com "· nova" para obra ainda não salva).
class ObraCounterBadge extends StatelessWidget {
  final int index;
  final int total;
  final bool isNew;

  const ObraCounterBadge({
    super.key,
    required this.index,
    required this.total,
    this.isNew = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Obra ${index + 1} de $total${isNew ? ' · nova' : ''}',
        style: GoogleFonts.poppins(
          fontSize: AppFontSize.sm,
          fontWeight: FontWeight.w600,
          color: AppColors.textOnBrand,
        ),
      ),
    );
  }
}

/// Botão de texto "Adicionar local", alinhado à direita.
class AddLocationButton extends StatelessWidget {
  final VoidCallback onPressed;

  const AddLocationButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton.icon(
        onPressed: onPressed,
        icon: const Icon(
          Icons.add_location_alt_outlined,
          color: AppColors.brandText,
        ),
        label: const Text(
          'Adicionar local',
          style: TextStyle(color: AppColors.brandText),
        ),
      ),
    );
  }
}

/// Campo "QR Code Vinculado": toque para escanear, X para remover.
class QrCodeField extends StatelessWidget {
  final String? value;
  final VoidCallback onScan;
  final VoidCallback onClear;

  const QrCodeField({
    super.key,
    required this.value,
    required this.onScan,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null;
    final color = hasValue ? AppColors.brand : AppColors.disabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'QR Code Vinculado',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppFontSize.lg,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          button: true,
          label: hasValue ? 'QR Code $value' : 'Escanear QR Code',
          excludeSemantics: !hasValue,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_fieldRadius),
              border: Border.all(
                color: AppColors.brand,
                width: _fieldBorderWidth,
              ),
              color: AppColors.surface,
            ),
            child: InkWell(
              onTap: onScan,
              borderRadius: BorderRadius.circular(_fieldRadius),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                child: Row(
                  children: [
                    Icon(
                      hasValue ? Icons.qr_code : Icons.qr_code_scanner,
                      color: color,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        value ?? 'Toque para escanear o QR Code',
                        style: TextStyle(
                          color: color,
                          fontSize: AppFontSize.md,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (hasValue)
                      IconButton(
                        tooltip: 'Remover QR Code',
                        onPressed: onClear,
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.disabled,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Quadro "Imagem da obra" 120×120. Toque escolhe uma imagem da galeria; se
/// já houver uma imagem nova selecionada, o toque a remove.
///
/// A imagem é reduzida pelo seletor e validada por [ImageValidator] (tipo e
/// tamanho) antes de ser aceita; se for recusada, um aviso explica o motivo.
class ArtworkImagePicker extends StatelessWidget {
  final XFile? file;
  final String? currentBase64;
  final ValueChanged<XFile?> onChanged;

  static const double _size = 120;

  const ArtworkImagePicker({
    super.key,
    required this.file,
    required this.onChanged,
    this.currentBase64,
  });

  Future<void> _onTap(BuildContext context) async {
    if (file != null) {
      onChanged(null);
      return;
    }
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: ImageValidator.pickMaxDimension,
      maxHeight: ImageValidator.pickMaxDimension,
      imageQuality: ImageValidator.pickQuality,
    );
    if (picked == null) return;

    final erro = ImageValidator.validate(
      name: picked.name.isNotEmpty ? picked.name : picked.path,
      mimeType: picked.mimeType,
      lengthInBytes: await picked.length(),
    );
    if (erro != null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBarRejeitada(
          titulo: 'Imagem não aceita',
          subtitulo: erro,
        ).buildSnackBar(context),
      );
      return;
    }
    onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    const fallback = Center(
      child: Icon(Icons.attachment, color: AppColors.disabled, size: 40),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Imagem da obra',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: AppFontSize.lg,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Semantics(
          button: true,
          label:
              file != null ? 'Remover imagem selecionada' : 'Escolher imagem',
          child: Ink(
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: AppColors.brand,
                width: _fieldBorderWidth,
              ),
              color: AppColors.surface,
            ),
            child: InkWell(
              onTap: () => _onTap(context),
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child:
                    file != null
                        ? Image.file(
                          File(file!.path),
                          width: _size,
                          height: _size,
                          fit: BoxFit.cover,
                        )
                        : Base64Image(
                          currentBase64,
                          width: _size,
                          height: _size,
                          fallback: fallback,
                        ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
