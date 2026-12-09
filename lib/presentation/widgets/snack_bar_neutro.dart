import 'package:flutter/material.dart';
import 'package:roka_moka_app/presentation/widgets/app_snack_bar.dart';

/// Use `SnackBarNeutro(...).buildSnackBar(context)` com `ScaffoldMessenger.showSnackBar`.
class SnackBarNeutro {
  final String titulo;
  final String subtitulo;

  const SnackBarNeutro({required this.titulo, required this.subtitulo});

  SnackBar buildSnackBar(BuildContext context) => buildAppSnackBar(
    context,
    type: AppSnackBarType.info,
    titulo: titulo,
    subtitulo: subtitulo,
  );
}
