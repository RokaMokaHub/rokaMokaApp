import 'package:flutter/material.dart';
import 'package:roka_moka_app/constants/routes.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_typography.dart';
import 'package:roka_moka_app/core/utils/error_message.dart';
import 'package:roka_moka_app/domain/services/artwork_service.dart';
import 'package:roka_moka_app/domain/services/exposure_service.dart';
import 'package:roka_moka_app/domain/services/user_service.dart';
import 'package:roka_moka_app/presentation/widgets/app_state_view.dart';
import 'package:roka_moka_app/presentation/widgets/base64_image.dart';

class CollectionInfoScreen extends StatefulWidget {
  final dynamic id;

  const CollectionInfoScreen({super.key, required this.id});

  @override
  State<CollectionInfoScreen> createState() => _CollectionInfoScreenState();
}

class _CollectionInfoScreenState extends State<CollectionInfoScreen> {
  final ExposureService _exposureService = ExposureService();
  final ArtworkService _artworkService = ArtworkService();
  final UserService _userService = UserService();

  bool _isLoading = true;
  String? _errorMessage;

  Map<String, dynamic>? _exhibition;
  List<Map<String, dynamic>> _artworks = [];
  List<Map<String, dynamic>> _missingArtworks = [];
  Map<String, dynamic>? _userEmblem;

  int get _totalStars => (_exhibition?['numberOfArtworks'] as int?) ?? 0;
  int get _collectedStars => _totalStars - _missingArtworks.length;
  bool get _emblemUnlocked => _missingArtworks.isEmpty && _totalStars > 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final id = int.parse(widget.id.toString());
      final results = await Future.wait([
        _exposureService.getExhibitionById(id),
        _artworkService.listArtworksByExhibition(id),
        _artworkService.getMissingArtworks(id),
        _userService.getUserInfo(),
      ]);

      var artworks = results[1] as List<Map<String, dynamic>>;

      // Se a lista não trouxer a imagem da primeira obra, busca os detalhes
      if (artworks.isNotEmpty &&
          (artworks.first['image'] == null ||
              (artworks.first['image'] as String).isEmpty)) {
        try {
          final firstId = artworks.first['id'].toString();
          final detail = await _artworkService.fetchArtworkById(firstId);
          if (detail['image'] != null &&
              (detail['image'] as String).isNotEmpty) {
            artworks = [
              {...artworks.first, 'image': detail['image']},
              ...artworks.skip(1),
            ];
          }
        } catch (_) {}
      }

      // Extrai emblema do usuário para esta exposição
      Map<String, dynamic>? userEmblem;
      try {
        final userInfo = results[3] as Map<String, dynamic>;
        final emblemSet = userInfo['body']?['mokaDex']?['emblemSet'];
        if (emblemSet is List) {
          for (final e in emblemSet) {
            if (e is Map<String, dynamic>) {
              final exh = e['exhibition'];
              if (exh is Map && exh['id'] == id) {
                userEmblem = e;
                break;
              }
            }
          }
        }
      } catch (_) {}

      if (mounted) {
        setState(() {
          _exhibition = results[0] as Map<String, dynamic>;
          _artworks = artworks;
          _missingArtworks = results[2] as List<Map<String, dynamic>>;
          _userEmblem = userEmblem;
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

  bool _isArtworkMissing(Map<String, dynamic> artwork) {
    return _missingArtworks.any((m) => m['id'] == artwork['id']);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Stack(
          children: [_buildHeader(context), const AppStateView.loading()],
        ),
      );
    }

    if (_errorMessage != null || _exhibition == null) {
      return Scaffold(
        body: Stack(
          children: [
            _buildHeader(context),
            AppStateView.error(
              title: 'Erro ao carregar exposição',
              message: 'Verifique sua conexão e tente novamente.',
              onRetry: _loadData,
            ),
          ],
        ),
      );
    }

    final exhibition = _exhibition!;
    final String title = exhibition['name'] ?? '';
    final String museum = exhibition['location'] ?? '';
    final String description = exhibition['description'] ?? '';
    final String? headerImageUrl =
        _artworks.isNotEmpty ? _artworks.first['image'] as String? : null;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 50,
            left: 0,
            right: 0,
            child: _buildHeaderImage(context, headerImageUrl),
          ),
          _buildHeader(context),
          Positioned(
            top: 260,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'Exposição',
                      style: TextStyle(
                        fontSize: AppFontSize.lg,
                        color: AppColors.neutral500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: AppFontSize.title,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandMuted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: AppColors.neutral500,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Flexible(
                          child: Text(
                            museum,
                            style: const TextStyle(
                              color: AppColors.neutral500,
                              fontSize: AppFontSize.md,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      description,
                      style: const TextStyle(fontSize: AppFontSize.md),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Estrelas coletadas',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: AppFontSize.lg,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value:
                                _totalStars > 0
                                    ? (_collectedStars / _totalStars).clamp(
                                      0.0,
                                      1.0,
                                    )
                                    : 0,
                            minHeight: 6,
                            backgroundColor: AppColors.neutral300,
                            color: AppColors.brandMuted,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          '$_collectedStars/$_totalStars',
                          style: const TextStyle(color: AppColors.brandMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Emblema',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: AppFontSize.lg,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildEmblemSection(),
                    if (_artworks.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Obras da exposição',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: AppFontSize.lg,
                          ),
                        ),
                      ),
                      ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.zero,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _artworks.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final artwork = _artworks[index];
                          final bool collected = !_isArtworkMissing(artwork);
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              collected ? Icons.star : Icons.star_border,
                              color:
                                  collected
                                      ? AppColors.brand
                                      : AppColors.neutral500,
                            ),
                            title: Text(
                              artwork['nome'] ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: AppFontSize.md,
                              ),
                            ),
                            subtitle: Text(
                              artwork['nomeArtista'] ?? '',
                              style: const TextStyle(
                                color: AppColors.neutral500,
                                fontSize: AppFontSize.xs,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        gradient:
                            _emblemUnlocked ? null : AppColors.brandGradient,
                        color: _emblemUnlocked ? AppColors.neutral500 : null,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: ElevatedButton(
                        onPressed:
                            _emblemUnlocked
                                ? null
                                : () async {
                                  await Navigator.pushNamed(
                                    context,
                                    qrCodeRoute,
                                  );
                                  if (mounted) _loadData();
                                },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          disabledBackgroundColor: Colors.transparent,
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: Text(
                          'Coletar via QR Code',
                          style: TextStyle(
                            fontSize: AppFontSize.lg,
                            fontWeight: FontWeight.bold,
                            color:
                                _emblemUnlocked
                                    ? AppColors.textOnBrandMuted
                                    : AppColors.textOnBrand,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmblemSection() {
    if (_userEmblem != null) {
      final String nome = _userEmblem!['nome'] as String? ?? '';
      final String descricao = _userEmblem!['descricao'] as String? ?? '';
      return Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(
              color: AppColors.emblemSurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events,
              size: 60,
              color: AppColors.brand,
            ),
          ),
          if (nome.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              nome,
              style: const TextStyle(
                fontSize: AppFontSize.lg,
                fontWeight: FontWeight.bold,
                color: AppColors.brandMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (descricao.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              descricao,
              style: const TextStyle(
                fontSize: AppFontSize.sm,
                color: AppColors.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      );
    }

    if (_emblemUnlocked) {
      return Column(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: const BoxDecoration(
              color: AppColors.noticeSurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.hourglass_top,
              size: 60,
              color: AppColors.notice,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Emblema em processamento...',
            style: TextStyle(fontSize: AppFontSize.sm, color: AppColors.notice),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xxs),
          const Text(
            'Atualize a tela de emblemas em alguns instantes.',
            style: TextStyle(
              fontSize: AppFontSize.xs,
              color: AppColors.neutral500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    return Container(
      width: 120,
      height: 120,
      decoration: const BoxDecoration(
        color: AppColors.neutral200,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.lock, size: 60, color: AppColors.neutral500),
    );
  }

  Widget _buildHeaderImage(BuildContext context, String? imageBase64) {
    final height = MediaQuery.of(context).size.height * 0.28;
    return Base64Image(
      imageBase64,
      height: height,
      width: double.infinity,
      fallback: _fallbackImage(height),
    );
  }

  Widget _fallbackImage(double height) => Container(
    height: height,
    width: double.infinity,
    color: AppColors.surfaceMuted,
    child: const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.image_not_supported_outlined,
          size: 48,
          color: AppColors.textHint,
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          'Imagem indisponível',
          style: TextStyle(color: AppColors.textHint, fontSize: AppFontSize.md),
        ),
      ],
    ),
  );

  Widget _buildHeader(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        child: Container(
          height: 70,
          width: double.infinity,
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.only(top: 20.0, left: AppSpacing.xs),
            child: IconButton(
              tooltip: 'Voltar',
              icon: const Icon(Icons.arrow_back, color: AppColors.textOnBrand),
              onPressed: () => Navigator.pop(context, _collectedStars),
            ),
          ),
        ),
      ),
    );
  }
}
