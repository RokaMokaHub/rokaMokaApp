import 'package:flutter/material.dart';
import 'package:roka_moka_app/constants/routes.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:roka_moka_app/core/utils/error_message.dart';
import 'package:roka_moka_app/domain/services/artwork_service.dart';
import 'package:roka_moka_app/domain/services/exposure_service.dart';
import 'package:roka_moka_app/presentation/widgets/app_state_view.dart';
import 'package:roka_moka_app/presentation/widgets/app_tab_header.dart';

class CollectionsScreen extends StatefulWidget {
  const CollectionsScreen({super.key});

  @override
  State<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen> {
  final ExposureService _exposureService = ExposureService();
  final ArtworkService _artworkService = ArtworkService();

  bool _isLoading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _colecoes = [];

  @override
  void initState() {
    super.initState();
    _loadExhibitions();
  }

  Future<void> _loadExhibitions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final exhibitions = await _exposureService.listExhibitions();

      final missingResults = await Future.wait(
        exhibitions.map(
          (e) => _artworkService
              .getMissingArtworks(e['id'] as int)
              .catchError((_) => <Map<String, dynamic>>[]),
        ),
      );

      final colecoes = List.generate(exhibitions.length, (i) {
        final e = exhibitions[i];
        final total = (e['numberOfArtworks'] as int?) ?? 0;
        final missing = missingResults[i].length;
        final progresso = total - missing;
        return {
          'id': e['id'],
          'titulo': e['name'] ?? '',
          'museu': e['location'] ?? '',
          'total': total,
          'progresso': progresso,
          'completo': missing == 0 && total > 0,
        };
      });

      // Exposições completas vão para o final
      colecoes.sort((a, b) {
        final aCompleto = a['completo'] as bool;
        final bCompleto = b['completo'] as bool;
        if (aCompleto == bCompleto) return 0;
        return aCompleto ? 1 : -1;
      });

      if (mounted) {
        setState(() {
          _colecoes = colecoes;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = friendlyErrorMessage(e);
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AppTabHeader(title: 'Coleções'),
          const SizedBox(height: AppSpacing.xl),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const AppStateView.loading();
    }

    if (_errorMessage != null) {
      return AppStateView.error(
        title: 'Erro ao carregar coleções',
        message: 'Verifique sua conexão e tente novamente.',
        onRetry: _loadExhibitions,
      );
    }

    if (_colecoes.isEmpty) {
      return const AppStateView(
        icon: Icons.collections_outlined,
        title: 'Nenhuma exposição disponível',
        message: 'Quando houver exposições, elas aparecerão aqui.',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadExhibitions,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: _colecoes.length,
        itemBuilder: (context, index) {
          final colecao = _colecoes[index];
          final int total = colecao['total'] as int;
          final int progresso = colecao['progresso'] as int;
          final double progressoPercentual =
              total > 0 ? progresso / total : 0.0;

          return Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: const BorderSide(color: AppColors.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    colecao['titulo'] as String,
                    style: const TextStyle(
                      fontSize: AppFontSize.lg,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brandText,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Stack(
                    children: [
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(AppRadius.xs),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: progressoPercentual.clamp(0.0, 1.0),
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: AppColors.brand,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '$progresso/$total',
                    style: const TextStyle(
                      fontSize: AppFontSize.xs,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 32,
                            color: AppColors.neutral500,
                          ),
                          SizedBox(width: AppSpacing.xxs),
                        ],
                      ),
                      Expanded(
                        child: Text(
                          colecao['museu'] as String,
                          style: const TextStyle(
                            fontSize: AppFontSize.lg,
                            color: AppColors.textMuted,
                          ),
                          softWrap: true,
                          maxLines: null,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Semantics(
                        button: true,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          onTap: () async {
                            final novoProgresso = await Navigator.pushNamed(
                              context,
                              collectionInfoRoute,
                              arguments: colecao['id'],
                            );

                            if (novoProgresso != null && mounted) {
                              setState(() {
                                _colecoes[index]['progresso'] = novoProgresso;
                                final t = _colecoes[index]['total'] as int;
                                final completo = (novoProgresso as int) >= t;
                                _colecoes[index]['completo'] = completo;
                                if (completo) {
                                  final completada = _colecoes.removeAt(index);
                                  _colecoes.add(completada);
                                }
                              });
                            }
                          },
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: AppSizes.touchTarget,
                            ),
                            child: Center(
                              widthFactor: 1,
                              child: Ink(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      colecao['completo'] as bool
                                          ? AppColors.neutral500
                                          : null,
                                  gradient:
                                      colecao['completo'] as bool
                                          ? null
                                          : AppColors.brandGradient,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.lg,
                                  ),
                                ),
                                child: Text(
                                  progresso >= total
                                      ? 'Completa'
                                      : 'Visualizar',
                                  style: const TextStyle(
                                    fontSize: AppFontSize.xs,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textOnBrand,
                                  ),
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
          );
        },
      ),
    );
  }
}
