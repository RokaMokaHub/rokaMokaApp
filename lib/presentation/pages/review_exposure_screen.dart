import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:roka_moka_app/constants/auth_messages.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:roka_moka_app/domain/services/artwork_service.dart';
import 'package:roka_moka_app/domain/services/exposure_service.dart';
import 'package:roka_moka_app/domain/validators/link_validator.dart';
import 'package:roka_moka_app/presentation/pages/create_exposure_screen.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_app_bar.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_button.dart';
import 'package:roka_moka_app/presentation/widgets/relogin_prompt.dart';
import 'package:roka_moka_app/presentation/widgets/snack_bar_aceita.dart';
import 'package:roka_moka_app/presentation/widgets/snack_bar_rejeitada.dart';

class ReviewExposureScreen extends StatefulWidget {
  final String exhibitionName;
  final String locationName;
  final int artworksCount;
  final String description;
  final int locationId;
  final List<Obra> obras;
  final VoidCallback onBack;

  const ReviewExposureScreen({
    super.key,
    required this.exhibitionName,
    required this.locationName,
    required this.artworksCount,
    required this.description,
    required this.locationId,
    required this.obras,
    required this.onBack,
  });

  @override
  State<ReviewExposureScreen> createState() => _ReviewExposureScreenState();
}

class _ReviewExposureScreenState extends State<ReviewExposureScreen> {
  final ExposureService _exposureService = ExposureService();
  final ArtworkService _artworkService = ArtworkService();
  bool _isLoading = false;

  String _mensagemErro(Object e) {
    final msg = e.toString();
    if (msg.startsWith('Exception: ')) {
      return msg.substring('Exception: '.length);
    }
    return msg;
  }

  /// Mostra o erro adequado. Se o servidor recusou por permissões defasadas
  /// (token com `scope` anterior ao upgrade de cargo), oferece re-login em vez
  /// do snackbar genérico de erro.
  Future<void> _exibirErro(String titulo, Object e) async {
    if (_mensagemErro(e) == permissionChangedMessage) {
      await promptPermissionChangedReLogin(context);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBarRejeitada(
        titulo: titulo,
        subtitulo: _mensagemErro(e),
      ).buildSnackBar(context),
    );
  }

  Future<void> _confirmar() async {
    setState(() => _isLoading = true);

    int? exhibitionId;

    try {
      exhibitionId = await _exposureService.createExhibition(
        name: widget.exhibitionName,
        description: widget.description,
        locationId: widget.locationId,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      await _exibirErro('Erro ao criar exposição', e);
      return;
    }

    if (!mounted) return;

    if (exhibitionId == null) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBarRejeitada(
          titulo: 'Erro ao criar exposição',
          subtitulo: 'ID da exposição não foi retornado pelo servidor.',
        ).buildSnackBar(context),
      );
      return;
    }

    for (var obra in widget.obras) {
      bool success;
      try {
        success = await _artworkService.createArtworkMultipart(
          exhibitionId: exhibitionId,
          nome: obra.tituloController.text,
          descricao: obra.descricaoController.text,
          nomeArtista: obra.artistaController.text,
          link: LinkValidator.normalizeOrNull(obra.linkController.text) ?? '',
          imagem: obra.imagem,
          qrCode: obra.qrCodeValue,
        );
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        await _exibirErro('Erro ao salvar obra', e);
        return;
      }

      if (!success) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBarRejeitada(
            titulo: 'Erro ao salvar obra',
            subtitulo: 'Erro desconhecido ao salvar uma das obras.',
          ).buildSnackBar(context),
        );
        return;
      }
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBarAceita(
        titulo: 'Exposição salva!',
        subtitulo: 'A exposição foi cadastrada com sucesso.',
      ).buildSnackBar(context),
    );
    Navigator.of(context).pop();
    widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Confirme todas as informações da exposição antes de salvar:',
              style: GoogleFonts.poppins(
                fontSize: AppFontSize.xl,
                fontWeight: FontWeight.bold,
                color: AppColors.textFaint,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildInfoRow('Nome', widget.exhibitionName),
            _buildInfoRow('Local', widget.locationName),
            _buildInfoRow(
              'Quantidade de obras adicionadas',
              widget.artworksCount.toString(),
            ),
            const SizedBox(height: AppSpacing.xl),
            _buildConfirmarButton(),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return const AppGradientAppBar(title: 'Revisão');
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: AppFontSize.xl,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: AppFontSize.lg,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmarButton() {
    return AppGradientButton(
      label: 'Confirmar',
      fontSize: AppFontSize.base,
      isLoading: _isLoading,
      onPressed: _confirmar,
    );
  }
}
