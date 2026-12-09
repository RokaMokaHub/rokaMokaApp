import 'package:flutter/material.dart';
import 'package:roka_moka_app/presentation/widgets/app_snack_bar.dart';

/// Use `SnackBarAceita(...).buildSnackBar(context)` com `ScaffoldMessenger.showSnackBar`.
class SnackBarAceita {
  /// Mantido por compatibilidade; não é exibido.
  final String? nome;
  final String titulo;
  final String subtitulo;

  const SnackBarAceita({
    this.nome,
    required this.titulo,
    required this.subtitulo,
  });

  SnackBar buildSnackBar(BuildContext context) => buildAppSnackBar(
    context,
    type: AppSnackBarType.success,
    titulo: titulo,
    subtitulo: subtitulo,
  );
}
