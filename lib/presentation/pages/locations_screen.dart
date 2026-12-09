import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_spacing.dart';
import 'package:roka_moka_app/presentation/widgets/app_state_view.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';
import 'package:roka_moka_app/presentation/widgets/app_gradient_button.dart';
import 'package:roka_moka_app/domain/services/location_service.dart';
import 'package:roka_moka_app/presentation/pages/location_form_screen.dart';
import 'package:roka_moka_app/presentation/widgets/snack_bar_rejeitada.dart';
import 'package:roka_moka_app/presentation/widgets/urgent_alert_dialog.dart';

import '../widgets/snack_bar_aceita.dart';

class LocationsScreen extends StatefulWidget {
  final VoidCallback onBack;
  final LocationService? locationService;

  const LocationsScreen({
    super.key,
    required this.onBack,
    this.locationService,
  });

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  late final LocationService _locationService;
  bool _isLoading = true;
  List<Location> _locations = const [];

  @override
  void initState() {
    super.initState();
    _locationService = widget.locationService ?? LocationService();
    _loadLocations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        toolbarHeight: 90,
        title: const Text(
          'Locais',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        leading: IconButton(
          tooltip: 'Voltar',
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: widget.onBack,
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.brandGradient,
            borderRadius: BorderRadius.only(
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
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            20,
            AppSpacing.md,
            AppSpacing.md,
          ),
          child: Column(
            children: [
              _buildAddButton(context),
              const SizedBox(height: 18),
              Expanded(child: _buildBody(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return AppGradientButton(
      label: 'Adicionar novo local',
      fontSize: 15,
      onPressed: () => _openForm(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const AppStateView.loading();
    }

    if (_locations.isEmpty) {
      return RefreshIndicator(
        onRefresh: _loadLocations,
        child: ListView(
          children: const [
            SizedBox(height: 120),
            Center(
              child: Text(
                'Nenhum local cadastrado.',
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadLocations,
      child: ListView.separated(
        itemCount: _locations.length,
        separatorBuilder: (_, index) => const SizedBox(height: 18),
        itemBuilder: (context, index) {
          final location = _locations[index];
          return _LocationCard(
            location: location,
            onEdit: () => _openForm(context, location: location),
            onDelete: () => _confirmDelete(location),
          );
        },
      ),
    );
  }

  Future<void> _openForm(BuildContext context, {Location? location}) async {
    final shouldReload = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder:
            (_) => LocationFormScreen(
              locationService: _locationService,
              location: location,
            ),
      ),
    );

    if (shouldReload == true) {
      await _loadLocations();
    }
  }

  Future<void> _loadLocations() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final locations = await _locationService.listLocations();
      if (!mounted) {
        return;
      }
      setState(() {
        _locations = locations;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _locations = const [];
        _isLoading = false;
      });
      final snackBar = SnackBarRejeitada(
        titulo: 'Erro ao carregar locais',
        subtitulo: e.toString(),
      ).buildSnackBar(context);
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }

  Future<void> _confirmDelete(Location location) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return UrgentAlertDialog(
          title: 'Excluir local',
          content: 'Deseja realmente excluir "${location.name}"?',
          confirmText: 'Excluir',
          cancelText: 'Cancelar',
        );
      },
    );

    if (confirm == true) {
      await _deleteLocation(location);
    }
  }

  Future<void> _deleteLocation(Location location) async {
    try {
      await _locationService.deleteLocation(location.id);

      if (!mounted) return;

      final snackBar = SnackBarAceita(
        titulo: 'Sucesso!',
        subtitulo: 'Local excluído com sucesso.',
      ).buildSnackBar(context);

      ScaffoldMessenger.of(context).showSnackBar(snackBar);

      await _loadLocations();
    } catch (e) {
      if (!mounted) return;

      final snackBar = SnackBarRejeitada(
        titulo: 'Erro ao excluir local',
        subtitulo: e.toString(),
      ).buildSnackBar(context);

      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }
}

class _LocationCard extends StatelessWidget {
  final Location location;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _LocationCard({
    required this.location,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border, width: 2.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              location.name,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit_outlined, color: AppColors.brand),
            tooltip: 'Editar local',
            onPressed: onEdit,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            tooltip: 'Excluir local',
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
