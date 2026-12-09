import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/presentation/widgets/app_state_view.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_button.dart';
import 'package:roka_moka_app/presentation/widgets/base64_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/snack_bar_rejeitada.dart';
import 'package:roka_moka_app/domain/services/artwork_service.dart';

/// Tela que exibe os detalhes de uma obra após leitura do QRCode
class PostQRCodeScreen extends StatefulWidget {
  final String qrCode;

  const PostQRCodeScreen({super.key, required this.qrCode});

  @override
  State<PostQRCodeScreen> createState() => _PostQRCodeScreenState();
}

class _PostQRCodeScreenState extends State<PostQRCodeScreen> {
  final ArtworkService _artworkService = ArtworkService();

  Map<String, dynamic>? artworkData;
  bool isLoading = true;
  bool isCollecting = false;
  bool collected = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchArtworkDetails();
  }

  Future<void> _fetchArtworkDetails() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final responseBody = await _artworkService.fetchArtworkByQrcode(
        widget.qrCode,
      );

      final rawDescription = (responseBody['descricao'] as String?) ?? '';
      final description =
          rawDescription.length > 400
              ? '${rawDescription.substring(0, 400)}...'
              : rawDescription;

      setState(() {
        artworkData = {
          'title': responseBody['nome'] ?? 'Sem título',
          'author': responseBody['nomeArtista'] ?? 'Desconhecido',
          'description': description,
          'imageUrl': responseBody['image'] ?? '',
          'link': (responseBody['link'] as String?) ?? '',
        };
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Erro ao carregar os detalhes da obra: ${e.toString()}';
        isLoading = false;
      });
    }
  }

  Future<void> _onCollectStar() async {
    if (isCollecting || collected) return;
    setState(() => isCollecting = true);

    try {
      final mokadex = await _artworkService.collectStar(widget.qrCode);

      // Extrair nome da exposição da resposta
      String? exhibitionName;
      final collectionSet = mokadex['collectionSet'];
      if (collectionSet is List && collectionSet.isNotEmpty) {
        final exhibition = collectionSet.first['exhibition'];
        if (exhibition is Map) {
          exhibitionName = exhibition['name'] as String?;
        }
      }

      // Verificar se desbloqueou um emblema
      final emblemSet = mokadex['emblemSet'];
      final unlockedEmblem =
          emblemSet is List && emblemSet.isNotEmpty ? emblemSet.first : null;

      if (mounted) {
        setState(() {
          collected = true;
          isCollecting = false;
        });

        await showDialog<void>(
          context: context,
          builder:
              (ctx) => Dialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 28,
                        horizontal: AppSpacing.lg,
                      ),
                      decoration: const BoxDecoration(
                        gradient: AppColors.brandGradient,
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(51),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.star,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Estrela coletada!',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        20,
                        AppSpacing.lg,
                        AppSpacing.xs,
                      ),
                      child: Column(
                        children: [
                          if (exhibitionName != null) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.museum,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  exhibitionName,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (unlockedEmblem != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.amber.withAlpha(30),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.emoji_events,
                                size: 28,
                                color: Colors.amber,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'Emblema desbloqueado!',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.brandText,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              unlockedEmblem['nome'] ?? '',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        20,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: AppGradientButton(
                          label: 'Continuar',
                          onPressed: () {
                            Navigator.of(ctx).pop();
                            Navigator.of(context).pop(true);
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => isCollecting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBarRejeitada(
            titulo: 'Erro ao coletar estrela',
            subtitulo: e.toString(),
          ).buildSnackBar(context),
        );
      }
    }
  }

  Widget _buildErrorState() {
    return Column(
      children: [
        _OrangeHeader(onBackButtonPressed: () => Navigator.pop(context, false)),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 64,
                  color: AppColors.brand,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Obra não encontrada',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.brandDark,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Não foi possível carregar os detalhes desta obra. Verifique se o QR code está correto ou tente novamente.',
                  style: TextStyle(
                    fontSize: 18,
                    height: 1.6,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body:
          isLoading
              ? const AppStateView.loading()
              : errorMessage != null
              ? _buildErrorState()
              : Column(
                children: [
                  _OrangeHeader(
                    onBackButtonPressed: () => Navigator.pop(context, false),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: AppSpacing.md),
                          _ArtworkDetailsCard(
                            imageUrl: artworkData!['imageUrl'],
                            title: artworkData!['title'],
                            author: artworkData!['author'],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight:
                                  MediaQuery.of(context).size.height * 0.2,
                            ),
                            child: SingleChildScrollView(
                              child: Text(
                                artworkData!['description'],
                                textAlign: TextAlign.justify,
                                style: const TextStyle(
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          _LinkSection(link: artworkData!['link'] as String),
                          const SizedBox(height: AppSpacing.lg),
                          _CollectStarButton(
                            onPressed: _onCollectStar,
                            isCollecting: isCollecting,
                            collected: collected,
                          ),
                          const SizedBox(height: AppSpacing.xl),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
    );
  }
}

class _OrangeHeader extends StatelessWidget {
  final VoidCallback onBackButtonPressed;

  const _OrangeHeader({required this.onBackButtonPressed});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      height: 80 + topPadding,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(AppRadius.pill),
          bottomRight: Radius.circular(AppRadius.pill),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: topPadding),
        child: Align(
          alignment: Alignment.topLeft,
          child: IconButton(
            tooltip: 'Voltar',
            icon: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
            onPressed: onBackButtonPressed,
          ),
        ),
      ),
    );
  }
}

class _ArtworkDetailsCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String author;

  const _ArtworkDetailsCard({
    required this.imageUrl,
    required this.title,
    required this.author,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 300,
          width: 220,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                spreadRadius: 2,
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(AppSpacing.xxs),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Base64Image(
              imageUrl,
              width: 212,
              height: 292,
              placeholderIconSize: 80,
              semanticLabel: title,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.brand,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          author,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontStyle: FontStyle.italic,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _LinkSection extends StatelessWidget {
  final String link;

  const _LinkSection({required this.link});

  @override
  Widget build(BuildContext context) {
    if (link.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mais informações:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.brandMuted,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        InkWell(
          onTap: () async {
            final uri = Uri.tryParse(link);
            if (uri != null && await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
          child: Text(
            link,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.blue,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}

class _CollectStarButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isCollecting;
  final bool collected;

  const _CollectStarButton({
    required this.onPressed,
    required this.isCollecting,
    required this.collected,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: (isCollecting || collected) ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: collected ? Colors.grey : AppColors.brandMuted,
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      child:
          isCollecting
              ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
              : Text(
                collected ? 'Coletada!' : 'Coletar Estrela',
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
    );
  }
}
