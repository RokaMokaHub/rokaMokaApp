import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:roka_moka_app/core/utils/error_message.dart';
import 'package:roka_moka_app/domain/services/request_role_service.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_app_bar.dart';
import 'package:roka_moka_app/presentation/widgets/snack_bar_rejeitada.dart';

import '../widgets/snack_bar_aceita.dart';

class SolicitarPermissaoScreen extends StatefulWidget {
  final VoidCallback onBack;

  const SolicitarPermissaoScreen({super.key, required this.onBack});

  @override
  State<SolicitarPermissaoScreen> createState() =>
      _SolicitarPermissaoScreenState();
}

class _SolicitarPermissaoScreenState extends State<SolicitarPermissaoScreen> {
  final RequestRoleService _accessService = RequestRoleService();

  String? selectedCargo;
  bool solicitacaoFeita = false;
  bool carregandoPermissao = true;
  String? statusPermissao;

  @override
  void initState() {
    super.initState();
    _carregarPermissaoAtual();
  }

  Future<void> _carregarPermissaoAtual() async {
    try {
      final data = await _accessService.checkPermissionStatus();
      final body = data['body'];
      final role = body['targetRole'];
      final status = body['status'];

      setState(() {
        selectedCargo = _verificaRoleBanco(role);
        statusPermissao = status;
        solicitacaoFeita = selectedCargo != null && selectedCargo!.isNotEmpty;
        carregandoPermissao = false;
      });
    } catch (e) {
      debugPrint('Erro ao carregar status da permissão: $e');
      setState(() => carregandoPermissao = false);
    }
  }

  Future<void> _solicitarPermissao() async {
    if (selectedCargo == null || selectedCargo!.isEmpty) {
      final snackBar = const SnackBarRejeitada(
        titulo: "Solicitação rejeitada!",
        subtitulo: "Selecione um cargo.",
      ).buildSnackBar(context);
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
      return;
    }

    try {
      if (selectedCargo == 'Curador') {
        await _accessService.requestAccessAsCurator();
      } else if (selectedCargo == 'Pesquisador') {
        await _accessService.requestAccessAsResearcher();
      } else {
        throw Exception("Cargo inválido.");
      }
      if (!mounted) return;

      setState(() {
        solicitacaoFeita = true;
      });

      final snackBar = const SnackBarAceita(
        titulo: "Solicitação enviada!",
        subtitulo: "Sua solicitação foi enviada com sucesso.",
      ).buildSnackBar(context);
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    } catch (e) {
      if (!mounted) return;
      final snackBar = SnackBarRejeitada(
        titulo: "Erro ao solicitar!",
        subtitulo: friendlyErrorMessage(e),
      ).buildSnackBar(context);
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }

  String _verificaRoleBanco(String role) {
    switch (role) {
      case 'CURATOR':
        return 'Curador';
      case 'RESEARCHER':
        return 'Pesquisador';
      default:
        return '';
    }
  }

  Widget _buildCargoTile({
    required String cargo,
    required String descricao,
    required IconData icon,
  }) {
    bool isSelected = selectedCargo == cargo;

    final enabled = !(solicitacaoFeita || carregandoPermissao);

    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: isSelected,
      enabled: enabled,
      child: Opacity(
        opacity: carregandoPermissao ? 0.6 : 1,
        // Material próprio: o Ink pinta dentro do Opacity.
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Ink(
              decoration: BoxDecoration(
                color: AppColors.neutral300,
                border: Border.all(
                  color: isSelected ? AppColors.brand : AppColors.neutral500,
                  width: isSelected ? 3 : 2,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: InkWell(
                onTap:
                    enabled
                        ? () => setState(() => selectedCargo = cargo)
                        : null,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      Icon(icon, color: AppColors.textMuted, size: 48),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              cargo,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: AppFontSize.xl,
                                color: AppColors.neutral600,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              descricao,
                              style: const TextStyle(
                                fontSize: AppFontSize.lg,
                                color: AppColors.neutral600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppGradientAppBar(
        title: 'Solicitar Permissão',
        onBack: widget.onBack,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Escolha o cargo que deseja solicitar a permissão:',
              style: TextStyle(
                fontSize: AppFontSize.xl,
                fontWeight: FontWeight.w600,
                color: AppColors.neutral600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            _buildCargoTile(
              cargo: 'Curador',
              descricao: 'Gerencie e organize conteúdos das exposições.',
              icon: Icons.photo_outlined,
            ),
            _buildCargoTile(
              cargo: 'Pesquisador',
              descricao: 'Descrição sobre as funções atribuídas ao cargo.',
              icon: Icons.search,
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                gradient:
                    (solicitacaoFeita || carregandoPermissao)
                        ? null
                        : AppColors.brandGradient,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                color:
                    (solicitacaoFeita || carregandoPermissao)
                        ? AppColors.neutral400
                        : null,
              ),
              child: ElevatedButton(
                onPressed:
                    (solicitacaoFeita || carregandoPermissao)
                        ? null
                        : _solicitarPermissao,
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                ),
                child: const Text(
                  'Solicitar cargo',
                  style: TextStyle(
                    color: AppColors.textOnBrand,
                    fontSize: AppFontSize.lg,
                  ),
                ),
              ),
            ),
            if (solicitacaoFeita) ...[
              const SizedBox(height: AppSpacing.xl),
              const Divider(),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'Status da solicitação:',
                      style: TextStyle(
                        fontSize: AppFontSize.xl,
                        fontWeight: FontWeight.w500,
                        color: AppColors.neutral600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: AppSpacing.xxl,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.neutral600),
                        color:
                            statusPermissao == 'DENY'
                                ? AppColors.danger
                                : AppColors.neutral200,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '$selectedCargo',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textMuted,
                                fontSize: AppFontSize.lg,
                              ),
                            ),
                            TextSpan(
                              text:
                                  statusPermissao == 'DENY'
                                      ? ' – Solicitação rejeitada.'
                                      : ' – Aguardando análise.',
                              style: const TextStyle(
                                fontWeight: FontWeight.normal,
                                color: AppColors.textPrimary,
                                fontSize: AppFontSize.lg,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
