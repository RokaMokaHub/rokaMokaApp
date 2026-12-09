import 'package:flutter/material.dart';

/// Valida o formulário e, se houver erro, rola até o primeiro campo inválido
/// (o mais alto na tela). Retorna `true` quando o formulário é válido.
bool validateAndScrollToFirstError(GlobalKey<FormState> formKey) {
  final invalid = formKey.currentState!.validateGranularly();
  if (invalid.isEmpty) return true;

  BuildContext? firstContext;
  double? firstTop;
  for (final field in invalid) {
    final box = field.context.findRenderObject();
    if (box is! RenderBox || !box.attached) continue;
    final top = box.localToGlobal(Offset.zero).dy;
    if (firstTop == null || top < firstTop) {
      firstTop = top;
      firstContext = field.context;
    }
  }

  if (firstContext != null) {
    Scrollable.ensureVisible(
      firstContext,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      alignment: 0.1,
    );
  }
  return false;
}
