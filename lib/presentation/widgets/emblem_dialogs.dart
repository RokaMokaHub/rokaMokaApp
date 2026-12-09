import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_button.dart';
import 'package:roka_moka_app/presentation/widgets/exposure_form_widgets.dart';

/// Mostra os detalhes de um emblema. Retorna `true` se o usuário tocou em
/// "Excluir emblema".
Future<bool> showEmblemDetailDialog(
  BuildContext context, {
  required String nome,
  required String descricao,
  required String exposicaoNome,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder:
        (ctx) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _EmblemDialogHeader(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    20,
                    AppSpacing.lg,
                    AppSpacing.xs,
                  ),
                  child: Column(
                    children: [
                      Text(
                        nome,
                        style: GoogleFonts.poppins(
                          fontSize: AppFontSize.xl,
                          fontWeight: FontWeight.bold,
                          color: AppColors.brandText,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (exposicaoNome.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.collections_outlined,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Flexible(
                              child: Text(
                                exposicaoNome,
                                style: GoogleFonts.poppins(
                                  fontSize: AppFontSize.sm,
                                  color: AppColors.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (descricao.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        const Divider(height: 1),
                        const SizedBox(height: 14),
                        Text(
                          descricao,
                          style: GoogleFonts.poppins(
                            fontSize: AppFontSize.md,
                            color: AppColors.textMuted,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    20,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(ctx, true),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.danger,
                        size: 18,
                      ),
                      label: Text(
                        'Excluir emblema',
                        style: GoogleFonts.poppins(
                          fontSize: AppFontSize.md,
                          color: AppColors.danger,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.danger),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.xs,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: AppGradientButton(
                      label: 'Fechar',
                      fontSize: AppFontSize.base,
                      onPressed: () => Navigator.pop(ctx, false),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
        ),
  );
  return result == true;
}

class _EmblemDialogHeader extends StatelessWidget {
  const _EmblemDialogHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 28,
        horizontal: AppSpacing.lg,
      ),
      decoration: const BoxDecoration(gradient: AppColors.brandGradient),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.surface.withAlpha(51),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events,
              size: 40,
              color: AppColors.textOnBrand,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Emblema',
            style: GoogleFonts.poppins(
              fontSize: AppFontSize.sm,
              color: AppColors.textOnBrandMuted,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Resultado do sheet de criação: [emblem] em caso de sucesso, [error] em
/// caso de falha. Ambos nulos quando o usuário fechou sem criar.
typedef CreateEmblemResult = ({Map<String, dynamic>? emblem, Object? error});

/// Abre o bottom sheet "Adicionar Emblema". [onCreate] faz a chamada à API.
Future<CreateEmblemResult> showCreateEmblemSheet(
  BuildContext context, {
  required String exhibitionName,
  required Future<Map<String, dynamic>> Function(String nome, String descricao)
  onCreate,
}) async {
  final result = await showModalBottomSheet<CreateEmblemResult>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    ),
    builder:
        (_) => _CreateEmblemSheet(
          exhibitionName: exhibitionName,
          onCreate: onCreate,
        ),
  );
  return result ?? (emblem: null, error: null);
}

class _CreateEmblemSheet extends StatefulWidget {
  final String exhibitionName;
  final Future<Map<String, dynamic>> Function(String nome, String descricao)
  onCreate;

  const _CreateEmblemSheet({
    required this.exhibitionName,
    required this.onCreate,
  });

  @override
  State<_CreateEmblemSheet> createState() => _CreateEmblemSheetState();
}

class _CreateEmblemSheetState extends State<_CreateEmblemSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _descricaoController = TextEditingController();
  bool _isCreating = false;

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isCreating = true);
    final nav = Navigator.of(context);
    try {
      final emblem = await widget.onCreate(
        _nomeController.text,
        _descricaoController.text,
      );
      if (!mounted) return;
      nav.pop<CreateEmblemResult>((emblem: emblem, error: null));
    } catch (e) {
      if (!mounted) return;
      nav.pop<CreateEmblemResult>((emblem: null, error: e));
    }
  }

  @override
  Widget build(BuildContext context) {
    // O padding do teclado fica fora da rolagem: a área visível termina
    // acima do teclado e o botão pode ser alcançado rolando.
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Adicionar Emblema',
                style: GoogleFonts.poppins(
                  fontSize: AppFontSize.xl,
                  fontWeight: FontWeight.bold,
                  color: AppColors.brandText,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                widget.exhibitionName,
                style: const TextStyle(
                  fontSize: AppFontSize.sm,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ExposureTextField(
                controller: _nomeController,
                label: 'Nome do emblema',
                required: true,
                maxLength: 30,
              ),
              const SizedBox(height: AppSpacing.sm),
              ExposureTextField(
                controller: _descricaoController,
                label: 'Descrição (opcional)',
                maxLines: 3,
                maxLength: 255,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: AppGradientButton(
                  label: 'Criar Emblema',
                  fontSize: AppFontSize.base,
                  isLoading: _isCreating,
                  onPressed: _isCreating ? null : _create,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
