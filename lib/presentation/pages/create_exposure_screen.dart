import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_button.dart';
import 'package:image_picker/image_picker.dart';
import '../widgets/qr_scanner_page.dart';
import 'package:roka_moka_app/domain/services/location_service.dart';
import 'package:roka_moka_app/domain/validators/link_validator.dart';
import 'package:roka_moka_app/presentation/pages/location_form_screen.dart';
import 'package:roka_moka_app/presentation/pages/review_exposure_screen.dart';
import 'package:roka_moka_app/presentation/widgets/snack_bar_rejeitada.dart';
import 'package:roka_moka_app/presentation/widgets/exposure_form_widgets.dart';

// Classe principal da tela de criação de exposição
class CreateExposureScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback? onConfirmed;

  const CreateExposureScreen({
    super.key,
    required this.onBack,
    this.onConfirmed,
  });

  @override
  State<CreateExposureScreen> createState() => _CreateExposureScreenState();
}

class _CreateExposureScreenState extends State<CreateExposureScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nomeExposicaoController =
      TextEditingController();
  final TextEditingController _descricaoExposicaoController =
      TextEditingController();

  final LocationService _locationService = LocationService();

  String? _localSelecionadoId;
  List<Location> _locais = const [];
  bool _isLoadingLocais = true;

  final List<Obra> _obras = [Obra()];

  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FormSectionHeader('Dados da exposição'),
              const SizedBox(height: AppSpacing.md),
              ExposureTextField(
                controller: _nomeExposicaoController,
                label: 'Nome da exposição',
                required: true,
                maxLength: 30,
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
                controller: _descricaoExposicaoController,
                label: 'Descrição da exposição',
                maxLines: 4,
                maxLength: 255,
              ),
              const SizedBox(height: AppSpacing.lg),
              _buildObras(),
              const SizedBox(height: AppSpacing.xl),
              _buildSalvarButton(),
              const SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      toolbarHeight: 90,
      title: const Text(
        'Inserir Exposição',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      centerTitle: true,
      leading: IconButton(
        tooltip: 'Voltar',
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: widget.onBack,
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

  Widget _buildObraHeader(int index) {
    return Row(
      children: [ObraCounterBadge(index: index, total: _obras.length)],
    );
  }

  Widget _buildObras() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
                _buildObraForm(_obras, index),
              ],
            );
          },
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => setState(() => _obras.add(Obra())),
            icon: Icon(Icons.add, color: AppColors.brand),
            label: Text(
              'Adicionar obra',
              style: TextStyle(color: AppColors.brand),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildObraForm(List<Obra> obras, int index) {
    final obra = obras[index];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        children: [
          if (obras.length > 1)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => setState(() => obras.removeAt(index)),
                icon: const Icon(Icons.delete),
                label: const Text('Excluir obra'),
              ),
            ),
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
            maxLength: 255,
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
            file: obra.imagem,
            onChanged: (f) => setState(() => obra.imagem = f),
          ),
        ],
      ),
    );
  }

  Widget _buildSalvarButton() {
    return AppGradientButton(
      label: 'Salvar exposição',
      fontSize: 15,
      onPressed: _salvarExposicao,
    );
  }

  Future<void> _scanQrCode(Obra obra) async {
    final result = await QrScannerPage.scan(context);
    if (result != null && mounted) {
      setState(() => obra.qrCodeValue = result);
    }
  }

  Future<void> _salvarExposicao() async {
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

    final locationName =
        _locais.firstWhere((l) => l.id == _localSelecionadoId).name;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder:
            (_) => ReviewExposureScreen(
              exhibitionName: _nomeExposicaoController.text,
              locationName: locationName,
              artworksCount: _obras.length,
              description: _descricaoExposicaoController.text,
              locationId: int.parse(_localSelecionadoId!),
              obras: _obras,
              onBack: widget.onConfirmed ?? widget.onBack,
            ),
      ),
    );
  }

  Future<void> _openAddLocationForm() async {
    final shouldReload = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => LocationFormScreen(locationService: _locationService),
      ),
    );

    if (shouldReload == true) {
      await _loadLocations();
    }
  }

  Future<void> _loadLocations() async {
    setState(() {
      _isLoadingLocais = true;
    });

    try {
      final locations = await _locationService.listLocations();
      if (!mounted) {
        return;
      }

      setState(() {
        _locais = locations;
        _isLoadingLocais = false;
        if (!_locais.any((location) => location.id == _localSelecionadoId)) {
          _localSelecionadoId = null;
        }
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _locais = const [];
        _isLoadingLocais = false;
        _localSelecionadoId = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBarRejeitada(
          titulo: 'Erro ao carregar locais',
          subtitulo: e.toString(),
        ).buildSnackBar(context),
      );
    }
  }

  @override
  void dispose() {
    _nomeExposicaoController.dispose();
    _descricaoExposicaoController.dispose();
    for (var obra in _obras) {
      obra.dispose();
    }
    super.dispose();
  }
}

class Obra {
  final TextEditingController artistaController = TextEditingController();
  final TextEditingController tituloController = TextEditingController();
  final TextEditingController descricaoController = TextEditingController();
  final TextEditingController linkController = TextEditingController();
  XFile? imagem;
  String? qrCodeValue;

  void dispose() {
    artistaController.dispose();
    tituloController.dispose();
    descricaoController.dispose();
    linkController.dispose();
  }
}
