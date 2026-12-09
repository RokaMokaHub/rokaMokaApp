import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:roka_moka_app/core/theme/app_colors.dart';

/// Exibe uma imagem codificada em base64 (formato usado pela API nas obras).
///
/// Decodifica a string uma única vez (e de novo apenas se ela mudar), em vez
/// de a cada rebuild, e trata string vazia/inválida com um ícone de fallback.
class Base64Image extends StatefulWidget {
  final String? data;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double placeholderIconSize;
  final String? semanticLabel;

  /// Widget exibido quando não há imagem, ela é inválida ou falha ao
  /// decodificar. Se nulo, usa um ícone centralizado.
  final Widget? fallback;

  const Base64Image(
    this.data, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholderIconSize = 64,
    this.semanticLabel,
    this.fallback,
  });

  @override
  State<Base64Image> createState() => _Base64ImageState();
}

class _Base64ImageState extends State<Base64Image> {
  Uint8List? _bytes;
  bool _invalid = false;

  @override
  void initState() {
    super.initState();
    _decode();
  }

  @override
  void didUpdateWidget(covariant Base64Image oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) _decode();
  }

  void _decode() {
    final data = widget.data;
    _bytes = null;
    _invalid = false;
    if (data == null || data.isEmpty) return;
    try {
      _bytes = base64Decode(data);
    } catch (_) {
      _invalid = true;
    }
  }

  Widget _placeholder(IconData icon) {
    if (widget.fallback != null) return widget.fallback!;
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Center(
        child: Icon(
          icon,
          size: widget.placeholderIconSize,
          color: AppColors.textSecondary,
          semanticLabel: widget.semanticLabel,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes;
    if (bytes == null) {
      return _placeholder(_invalid ? Icons.broken_image : Icons.image_outlined);
    }

    // Limita a resolução decodificada ao tamanho exibido para poupar memória.
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheWidth =
        widget.width != null && widget.width!.isFinite
            ? (widget.width! * dpr).round()
            : null;

    return Image.memory(
      bytes,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      semanticLabel: widget.semanticLabel,
      errorBuilder: (_, _, _) => _placeholder(Icons.broken_image),
    );
  }
}
