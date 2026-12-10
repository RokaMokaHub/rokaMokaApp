import 'package:flutter/foundation.dart';
import 'package:roka_moka_app/core/network/api_exception.dart';

/// Mensagem genérica para falhas inesperadas (bugs, respostas malformadas).
const String genericErrorMessage =
    'Algo deu errado. Tente novamente em instantes.';

/// Converte um erro capturado num texto apto a ser exibido ao usuário.
///
/// - [ApiException]: a mensagem já foi preparada pela camada de rede.
/// - `String` lançada diretamente: mantida (legado de alguns fluxos).
/// - `Exception('...')`: remove o prefixo técnico `Exception: `.
/// - Qualquer outro erro (TypeError, FormatException...): mensagem genérica,
///   para não vazar detalhes internos na interface.
String friendlyErrorMessage(Object error) {
  if (error is ApiException) return error.message;
  if (error is String && error.isNotEmpty) return error;

  final text = error.toString();
  const prefix = 'Exception: ';
  if (error is Exception && text.startsWith(prefix)) {
    return text.substring(prefix.length);
  }

  if (kDebugMode) debugPrint('Erro não tratado: $error');
  return genericErrorMessage;
}

/// `true` se o erro indica que o servidor recusou uma ação privilegiada por
/// permissões defasadas no token (ver `promptPermissionChangedReLogin`).
bool isPermissionChangedError(Object error) =>
    error is PermissionChangedException;
