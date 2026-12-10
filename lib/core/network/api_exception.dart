import 'package:roka_moka_app/constants/auth_messages.dart';

/// Erro de uma chamada à API do Roká Móka.
///
/// [message] já é um texto apto a ser exibido ao usuário: as telas devem
/// mostrá-lo diretamente (ver `friendlyErrorMessage`). [statusCode] é `null`
/// quando a falha ocorreu antes de haver resposta HTTP (sem rede, timeout).
class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException(this.message, {this.statusCode});

  /// Falha de transporte: sem conexão, DNS, TLS ou tempo esgotado.
  const ApiException.network([
    this.message =
        'Não foi possível conectar ao servidor. Verifique sua internet e tente novamente.',
  ]) : statusCode = null;

  bool get isNetworkError => statusCode == null;
  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;

  @override
  String toString() => message;
}

/// O servidor recusou uma ação privilegiada (403) porque o JWT ainda carrega
/// o `scope` anterior a uma mudança de cargo. A tela deve oferecer re-login.
class PermissionChangedException extends ApiException {
  const PermissionChangedException()
    : super(permissionChangedMessage, statusCode: 403);
}
