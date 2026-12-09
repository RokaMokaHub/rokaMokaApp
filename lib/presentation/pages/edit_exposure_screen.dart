import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/presentation/widgets/app_state_view.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_button.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../widgets/qr_scanner_page.dart';
import 'package:roka_moka_app/constants/auth_messages.dart';
import 'package:roka_moka_app/domain/services/artwork_service.dart';
import 'package:roka_moka_app/domain/services/exposure_service.dart';
import 'package:roka_moka_app/domain/services/location_service.dart';
import 'package:roka_moka_app/domain/validators/link_validator.dart';
import 'package:roka_moka_app/presentation/pages/location_form_screen.dart';
import 'package:roka_moka_app/presentation/widgets/relogin_prompt.dart';
import 'package:roka_moka_app/presentation/widgets/snack_bar_aceita.dart';
import 'package:roka_moka_app/presentation/widgets/snack_bar_rejeitada.dart';
import 'package:roka_moka_app/domain/services/emblem_service.dart';
import 'package:roka_moka_app/presentation/widgets/urgent_alert_dialog.dart';
import 'package:roka_moka_app/presentation/widgets/emblem_dialogs.dart';
import 'package:roka_moka_app/presentation/widgets/exposure_form_widgets.dart';

class EditExposureScreen extends StatefulWidget {
  final VoidCallback onBack;

  const EditExposureScreen({super.key, required this.onBack});

  @override
  State<EditExposureScreen> createState() => EditExposureScreenState();
}

class EditExposureScreenState extends State<EditExposureScreen> {
  /// Trata o voltar (seta da tela ou botão do Android). Na etapa de edição
  /// volta para a lista de exposições; na lista, sai da tela.
  void handleBack() {
    if (_step == 1) {
      setState(() => _step = 0);
    } else {
      widget.onBack();
    }
  }

  // Etapa 0 = selecionar exposição; Etapa 1 = editar
  int _step = 0;

  // Dados da etapa 0
  List<Map<String, dynamic>> _exhibitions = [];
  bool _isLoadingExhibitions = true;
  String? _loadExhibitionsError;

  // Dados da etapa 1
  final _formKey = GlobalKey<FormState>();
  int? _selectedExhibitionId;
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _descricaoController = TextEditingController();
  String? _localSelecionadoId;
  List<Location> _locais = const [];
  bool _isLoadingLocais = true;
  List<ObraEdit> _obras = [];
  bool _isLoadingObraData = true;
  String? _loadObraError;
  bool _isSaving = false;
  bool _isDeleting = false;

  // Emblemas indexados por exhibitionId, carregados da API
  final Map<int, Map<String, dynamic>> _emblemByExhibitionId = {};

  final ExposureService _exposureService = ExposureService();
  final ArtworkService _artworkService = ArtworkService();
  final LocationService _locationService = LocationService();
  final EmblemService _emblemService = EmblemService();

  @override
  void initState() {
    super.initState();
    _loadExhibitions();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    for (final obra in _obras) {
      obra.dispose();
    }
    super.dispose();
  }

  // ── Etapa 0: carregar lista de exposições ──────────────────────────────────

  Future<void> _loadExhibitions() async {
    setState(() {
      _isLoadingExhibitions = true;
      _loadExhibitionsError = null;
    });
    try {
      final list = await _exposureService.listExhibitions();
      if (!mounted) return;

      // Emblema de cada exposição direto do backend; falha numa exposição
      // não impede a lista de aparecer.
      final emblems = await Future.wait(
        list.map((ex) async {
          try {
            final found = await _emblemService.listEmblemsByExhibition(
              ex['id'] as int,
            );
            return found.isEmpty ? null : found.first;
          } catch (_) {
            return null;
          }
        }),
      );
      _emblemByExhibitionId.clear();
      for (var k = 0; k < list.length; k++) {
        final emblem = emblems[k];
        if (emblem != null) {
          _emblemByExhibitionId[list[k]['id'] as int] = emblem;
        }
      }

      if (!mounted) return;
      setState(() {
        _exhibitions = list;
        _isLoadingExhibitions = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingExhibitions = false;
        _loadExhibitionsError = e.toString();
      });
    }
  }

  void _selectExhibition(Map<String, dynamic> exhibition) {
    setState(() {
      _selectedExhibitionId = exhibition['id'] as int?;
      _step = 1;
      _isLoadingObraData = true;
      _loadObraError = null;
    });
    _loadExhibitionData(_selectedExhibitionId!);
  }

  // ── Etapa 1: carregar dados da exposição selecionada ──────────────────────

  Future<void> _loadExhibitionData(int id) async {
    try {
      final results = await Future.wait([
        _exposureService.getExhibitionById(id),
        _artworkService.listArtworksByExhibition(id),
        _locationService.listLocations(),
      ]);

      final exhibition = results[0] as Map<String, dynamic>;
      final artworks = results[1] as List<Map<String, dynamic>>;
      final locations = results[2] as List<Location>;

      if (!mounted) return;

      // Pré-preenche campos da exposição
      _nomeController.text = exhibition['name'] as String? ?? '';
      _descricaoController.text = exhibition['description'] as String? ?? '';

      // Tenta pré-selecionar o local pelo nome retornado (ExhibitionOutputDTO.location = nome)
      final locationName = exhibition['location'] as String?;
      Location? matchedLocation;
      if (locations.isNotEmpty) {
        try {
          matchedLocation = locations.firstWhere((l) => l.name == locationName);
        } catch (_) {
          matchedLocation = locations.first;
        }
      }

      // Converte artworks em ObraEdit
      final obras =
          artworks.map((a) {
            final o = ObraEdit(
              id: a['id'] as int,
              imagemBase64Atual: a['image'] as String?,
            );
            o.artistaController.text = a['nomeArtista'] as String? ?? '';
            o.tituloController.text = a['nome'] as String? ?? '';
            o.descricaoController.text = a['descricao'] as String? ?? '';
            o.linkController.text = a['link'] as String? ?? '';
            o.qrCodeValue = a['qrCode'] as String?;
            return o;
          }).toList();

      setState(() {
        _locais = locations;
        _isLoadingLocais = false;
        _localSelecionadoId = matchedLocation?.id;
        _obras = obras;
        _isLoadingObraData = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingObraData = false;
        _loadObraError = e.toString();
      });
    }
  }

  // ── Salvar ────────────────────────────────────────────────────────────────

  Future<void> _salvarEdicao() async {
    if (!_formKey.currentState!.validate()) return;

    if (_localSelecionadoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBarRejeitada(
          titulo: 'Local não selecionado',
          subtitulo: 'Por favor, selecione um local antes de salvar.',
        ).buildSnackBar(context),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _exposureService.updateExhibition(
        id: _selectedExhibitionId!,
        name: _nomeController.text,
        description: _descricaoController.text,
        locationId: int.parse(_localSelecionadoId!),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      await _tratarErroEdicao('Erro ao atualizar exposição', e);
      return;
    }

    // Quando a exposição tem um emblema ativo, o backend ignora os campos
    // estruturais (nome, artista, QR Code, imagem) e só persiste descrição/link.
    // Detectamos isso comparando o que foi enviado com o ArtworkOutputDTO de
    // resposta e avisamos o usuário ao final.
    var algumCampoEstruturalIgnorado = false;

    for (final obra in _obras) {
      try {
        final saved = await _artworkService.updateArtwork(
          id: obra.id,
          nome: obra.tituloController.text,
          nomeArtista: obra.artistaController.text,
          descricao: obra.descricaoController.text,
          link: LinkValidator.normalizeOrNull(obra.linkController.text) ?? '',
          qrCode: obra.qrCodeValue,
          imagem: obra.imagemNova,
        );

        if (_campoEstruturalFoiIgnorado(obra, saved)) {
          algumCampoEstruturalIgnorado = true;
        }
        _reconciliarObra(obra, saved);
      } catch (e) {
        if (!mounted) return;
        setState(() => _isSaving = false);
        await _tratarErroEdicao('Erro ao atualizar obra', e);
        return;
      }
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (algumCampoEstruturalIgnorado) {
      await _avisarEmblemaAtivo();
      if (!mounted) return;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBarAceita(
          titulo: 'Exposição atualizada!',
          subtitulo: 'As alterações foram salvas com sucesso.',
        ).buildSnackBar(context),
      );
    }
    widget.onBack();
  }

  /// Detecta, comparando o enviado com o `ArtworkOutputDTO` retornado, se algum
  /// campo estrutural foi ignorado pelo backend (indício de emblema ativo).
  /// A imagem não entra na comparação por não ser confiável de forma reativa.
  bool _campoEstruturalFoiIgnorado(ObraEdit obra, Map<String, dynamic> saved) {
    if (saved.isEmpty) return false;
    final nomeSalvo = (saved['nome'] ?? '').toString();
    final artistaSalvo = (saved['nomeArtista'] ?? '').toString();
    final qrCodeSalvo = (saved['qrCode'] ?? '').toString();
    return nomeSalvo != obra.tituloController.text ||
        artistaSalvo != obra.artistaController.text ||
        qrCodeSalvo != (obra.qrCodeValue ?? '');
  }

  /// Atualiza os controllers da obra com o estado realmente persistido pelo
  /// servidor, para que a UI não exiba valores que não foram salvos.
  void _reconciliarObra(ObraEdit obra, Map<String, dynamic> saved) {
    if (saved.isEmpty) return;
    obra.tituloController.text = (saved['nome'] ?? '').toString();
    obra.artistaController.text = (saved['nomeArtista'] ?? '').toString();
    obra.descricaoController.text = (saved['descricao'] ?? '').toString();
    obra.linkController.text = (saved['link'] ?? '').toString();
    obra.qrCodeValue = saved['qrCode']?.toString();
    obra.imagemNova = null;
  }

  Future<void> _avisarEmblemaAtivo() async {
    await showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Emblema ativo'),
            content: const Text(
              'Esta exposição possui um emblema ativo. Por isso, apenas a descrição e o '
              'link das obras foram atualizados — nome, artista, QR Code e imagem não '
              'podem mais ser alterados.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Entendi'),
              ),
            ],
          ),
    );
  }

  /// Exibe o erro de salvamento. Se o servidor recusou por permissões defasadas
  /// (403 → [permissionChangedMessage]), oferece re-login em vez do snackbar.
  Future<void> _tratarErroEdicao(String titulo, Object e) async {
    final msg =
        e.toString().startsWith('Exception: ')
            ? e.toString().substring('Exception: '.length)
            : e.toString();
    if (msg == permissionChangedMessage) {
      await promptPermissionChangedReLogin(context);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBarRejeitada(titulo: titulo, subtitulo: msg).buildSnackBar(context),
    );
  }

  // ── Excluir exposição ─────────────────────────────────────────────────────

  Future<void> _excluirExposicao(int exhibitionId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (_) => const UrgentAlertDialog(
            title: 'Excluir exposição',
            content:
                'Tem certeza que deseja excluir esta exposição? Esta ação não pode ser desfeita.',
            confirmText: 'Excluir',
            cancelText: 'Cancelar',
          ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      await _exposureService.deleteExhibition(exhibitionId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBarAceita(
          titulo: 'Exposição excluída!',
          subtitulo: 'A exposição foi removida com sucesso.',
        ).buildSnackBar(context),
      );
      setState(() {
        _isDeleting = false;
        _step = 0;
      });
      _loadExhibitions();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBarRejeitada(
          titulo: 'Erro ao excluir exposição',
          subtitulo: e.toString(),
        ).buildSnackBar(context),
      );
    }
  }

  // ── Excluir obra ──────────────────────────────────────────────────────────

  Future<void> _excluirObra(int index) async {
    if (_obras.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBarRejeitada(
          titulo: 'Não é possível excluir',
          subtitulo: 'A exposição deve ter ao menos uma obra.',
        ).buildSnackBar(context),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (_) => const UrgentAlertDialog(
            title: 'Excluir obra',
            content:
                'Tem certeza que deseja excluir esta obra? Esta ação não pode ser desfeita.',
            confirmText: 'Excluir',
            cancelText: 'Cancelar',
          ),
    );

    if (confirmed != true || !mounted) return;

    final obra = _obras[index];
    try {
      await _artworkService.deleteArtwork(obra.id);
      if (!mounted) return;
      setState(() {
        _obras.removeAt(index);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBarAceita(
          titulo: 'Obra excluída!',
          subtitulo: 'A obra foi removida com sucesso.',
        ).buildSnackBar(context),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBarRejeitada(
          titulo: 'Erro ao excluir obra',
          subtitulo: e.toString(),
        ).buildSnackBar(context),
      );
    }
  }

  // ── Dialog de detalhes do emblema ─────────────────────────────────────────

  Future<void> _showEmblemDetailDialog(
    Map<String, dynamic> emblem,
    Map<String, dynamic> exhibition,
  ) async {
    final int exId = exhibition['id'] as int;
    final int? emblemId = emblem['id'] as int?;

    final shouldDelete = await showEmblemDetailDialog(
      context,
      nome: emblem['nome'] as String? ?? '',
      descricao: emblem['descricao'] as String? ?? '',
      exposicaoNome: exhibition['name'] as String? ?? '',
    );

    if (!shouldDelete || emblemId == null || !mounted) return;

    // Confirmação antes de excluir
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (_) => const UrgentAlertDialog(
            title: 'Excluir emblema',
            content:
                'Tem certeza que deseja excluir este emblema? Esta ação não pode ser desfeita.',
            confirmText: 'Excluir',
            cancelText: 'Cancelar',
          ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await _emblemService.deleteEmblem(emblemId);
      if (!mounted) return;
      setState(() => _emblemByExhibitionId.remove(exId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBarAceita(
          titulo: 'Emblema excluído!',
          subtitulo: 'O emblema foi removido com sucesso.',
        ).buildSnackBar(context),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBarRejeitada(
          titulo: 'Erro ao excluir emblema',
          subtitulo: e.toString(),
        ).buildSnackBar(context),
      );
    }
  }

  // ── Gerenciar emblema ─────────────────────────────────────────────────────

  Future<void> _gerenciarEmblema(Map<String, dynamic> exhibition) async {
    final exId = exhibition['id'] as int;
    final emblemExistente = _emblemByExhibitionId[exId];

    if (emblemExistente != null) {
      await _showEmblemDetailDialog(emblemExistente, exhibition);
      return;
    }

    final result = await showCreateEmblemSheet(
      context,
      exhibitionName: exhibition['name'] as String? ?? '',
      onCreate:
          (nome, descricao) => _emblemService.createEmblem(
            exhibitionId: exId,
            nome: nome,
            descricao: descricao,
          ),
    );
    if (!mounted) return;

    final emblem = result.emblem;
    if (emblem != null) {
      setState(() => _emblemByExhibitionId[exId] = emblem);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBarAceita(
          titulo: 'Emblema criado!',
          subtitulo: 'O emblema foi cadastrado com sucesso.',
        ).buildSnackBar(context),
      );
    } else if (result.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBarRejeitada(
          titulo: 'Erro ao criar emblema',
          subtitulo: result.error.toString(),
        ).buildSnackBar(context),
      );
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _step == 0 ? _buildSelectStep() : _buildEditStep(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      toolbarHeight: 90,
      title: Text(
        _step == 0 ? 'Editar Exposição' : 'Editar Exposição',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      centerTitle: true,
      leading: IconButton(
        tooltip: 'Voltar',
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: handleBack,
      ),
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(AppRadius.xl),
            bottomRight: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
    );
  }

  // ── Etapa 0: lista de exposições ──────────────────────────────────────────

  Widget _buildSelectStep() {
    if (_isLoadingExhibitions) {
      return const AppStateView.loading();
    }
    if (_loadExhibitionsError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Erro ao carregar exposições',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(_loadExhibitionsError!),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(
              onPressed: _loadExhibitions,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }
    if (_exhibitions.isEmpty) {
      return const Center(child: Text('Nenhuma exposição cadastrada.'));
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            28,
            AppSpacing.lg,
            20,
          ),
          child: Column(
            children: [
              Text(
                'Selecione a exposição\nque deseja editar',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.brand,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xxs,
            ),
            itemCount: _exhibitions.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final ex = _exhibitions[index];
              final exId = ex['id'] as int;
              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
                elevation: 2,
                shadowColor: Colors.black12,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: AppColors.brandGradient,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: const Icon(
                          Icons.image_outlined,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ex['name'] as String? ?? '',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            if (ex['description'] != null &&
                                (ex['description'] as String).isNotEmpty)
                              Text(
                                ex['description'] as String,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.edit_outlined, color: AppColors.brand),
                        tooltip: 'Editar exposição',
                        onPressed: () => _selectExhibition(ex),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.workspace_premium_outlined,
                          color:
                              _emblemByExhibitionId.containsKey(exId)
                                  ? AppColors.brand
                                  : AppColors.brand,
                        ),
                        tooltip: 'Gerenciar emblema',
                        onPressed: () => _gerenciarEmblema(ex),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        tooltip: 'Excluir exposição',
                        onPressed:
                            _isDeleting ? null : () => _excluirExposicao(exId),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }

  // ── Etapa 1: formulário de edição ─────────────────────────────────────────

  Widget _buildEditStep() {
    if (_isLoadingObraData) {
      return const AppStateView.loading();
    }
    if (_loadObraError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Erro ao carregar dados',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(_loadObraError!),
            const SizedBox(height: AppSpacing.md),
            ElevatedButton(
              onPressed: () => _loadExhibitionData(_selectedExhibitionId!),
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FormSectionHeader('Dados da exposição'),
            const SizedBox(height: AppSpacing.md),
            ExposureTextField(
              controller: _nomeController,
              label: 'Nome da exposição',
              required: true,
            ),
            const SizedBox(height: AppSpacing.md),
            LocationDropdownField(
              locais: _locais,
              selectedId: _localSelecionadoId,
              isLoading: _isLoadingLocais,
              onChanged: (v) => setState(() => _localSelecionadoId = v),
            ),
            const SizedBox(height: AppSpacing.sm),
            AddLocationButton(onPressed: _openAddLocationForm),
            const SizedBox(height: AppSpacing.md),
            ExposureTextField(
              controller: _descricaoController,
              label: 'Descrição da exposição',
              maxLines: 4,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_obras.isNotEmpty) ...[
              FormSectionHeader('Obras da exposição'),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _obras.length,
                itemBuilder: (context, index) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.md),
                      _buildObraHeader(index),
                      _buildObraForm(_obras[index]),
                    ],
                  );
                },
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            _buildSalvarButton(),
            const SizedBox(height: AppSpacing.lg),
            _buildEmblemaSectionStep1(),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  // ── Widgets auxiliares ────────────────────────────────────────────────────

  Widget _buildObraHeader(int index) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xs,
        bottom: AppSpacing.xxs,
      ),
      child: Row(
        children: [
          ObraCounterBadge(index: index, total: _obras.length),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            tooltip: 'Excluir obra',
            onPressed: () => _excluirObra(index),
          ),
        ],
      ),
    );
  }

  Widget _buildObraForm(ObraEdit obra) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        children: [
          ExposureTextField(
            controller: obra.artistaController,
            label: 'Nome do artista',
            required: true,
          ),
          const SizedBox(height: AppSpacing.md),
          ExposureTextField(
            controller: obra.tituloController,
            label: 'Título da obra',
          ),
          const SizedBox(height: AppSpacing.md),
          ExposureTextField(
            controller: obra.descricaoController,
            label: 'Texto sobre a obra',
            maxLines: 4,
            maxLength: 400,
          ),
          const SizedBox(height: AppSpacing.md),
          ExposureTextField(
            controller: obra.linkController,
            label: 'Link da obra',
            validator: (value) => LinkValidator.validate(value).errorMessage,
          ),
          const SizedBox(height: AppSpacing.md),
          QrCodeField(
            value: obra.qrCodeValue,
            onScan: () => _scanQrCode(obra),
            onClear: () => setState(() => obra.qrCodeValue = null),
          ),
          const SizedBox(height: AppSpacing.md),
          ArtworkImagePicker(
            file: obra.imagemNova,
            currentBase64: obra.imagemBase64Atual,
            onChanged: (f) => setState(() => obra.imagemNova = f),
          ),
        ],
      ),
    );
  }

  Widget _buildEmblemaSectionStep1() {
    final emblem = _emblemByExhibitionId[_selectedExhibitionId];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormSectionHeader('Emblema da exposição'),
        const SizedBox(height: AppSpacing.sm),
        if (emblem != null)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.orange[100],
                  child: const Icon(
                    Icons.emoji_events,
                    size: 28,
                    color: AppColors.brand,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        emblem['nome'] as String? ?? '',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: AppColors.brand,
                        ),
                      ),
                      if ((emblem['descricao'] as String?)?.isNotEmpty ?? false)
                        Text(
                          emblem['descricao'] as String,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          Row(
            children: [
              Icon(
                Icons.workspace_premium_outlined,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'Nenhum emblema cadastrado. Adicione um usando o ícone  na lista de exposições.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildSalvarButton() {
    return AppGradientButton(
      label: 'Salvar alterações',
      fontSize: 15,
      isLoading: _isSaving,
      onPressed: _isSaving ? null : _salvarEdicao,
    );
  }

  Future<void> _scanQrCode(ObraEdit obra) async {
    final result = await QrScannerPage.scan(context);
    if (result != null && mounted) {
      setState(() => obra.qrCodeValue = result);
    }
  }

  Future<void> _openAddLocationForm() async {
    final shouldReload = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => LocationFormScreen(locationService: _locationService),
      ),
    );
    if (shouldReload == true) {
      final locations = await _locationService.listLocations();
      if (!mounted) return;
      setState(() {
        _locais = locations;
        _isLoadingLocais = false;
      });
    }
  }
}

// ── Modelo interno ─────────────────────────────────────────────────────────

class ObraEdit {
  final int id;
  final String? imagemBase64Atual;

  final TextEditingController artistaController = TextEditingController();
  final TextEditingController tituloController = TextEditingController();
  final TextEditingController descricaoController = TextEditingController();
  final TextEditingController linkController = TextEditingController();
  String? qrCodeValue;
  XFile? imagemNova;

  ObraEdit({required this.id, this.imagemBase64Atual});

  void dispose() {
    artistaController.dispose();
    tituloController.dispose();
    descricaoController.dispose();
    linkController.dispose();
  }
}
