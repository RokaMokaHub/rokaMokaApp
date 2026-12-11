import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:roka_moka_app/core/network/api_exception.dart';
import 'package:roka_moka_app/domain/services/auth_service.dart';

/// Cliente HTTP único da API do Roká Móka.
///
/// Centraliza o que antes era repetido em cada serviço:
///  - anexa o Bearer token do [AuthService] (ou falha cedo se não houver sessão);
///  - aplica timeout, para a UI nunca ficar presa num carregamento infinito;
///  - converte falhas de rede em [ApiException.network];
///  - decodifica o JSON com tolerância (um proxy pode responder HTML em 502);
///  - expõe o envelope `{ body, error, exceptionMessage }` via [ApiResponse].
class ApiClient {
  static const Duration defaultTimeout = Duration(seconds: 20);
  static const Duration uploadTimeout = Duration(seconds: 90);

  final http.Client _client;
  final AuthService _authService;
  final Duration _timeout;

  ApiClient({http.Client? client, AuthService? authService, Duration? timeout})
    : _client = client ?? http.Client(),
      _authService = authService ?? AuthService(),
      _timeout = timeout ?? defaultTimeout;

  Future<ApiResponse> get(Uri uri, {bool authenticated = true}) =>
      _send('GET', uri, authenticated: authenticated);

  Future<ApiResponse> post(
    Uri uri, {
    Object? json,
    bool authenticated = true,
    Map<String, String>? extraHeaders,
  }) => _send(
    'POST',
    uri,
    json: json,
    authenticated: authenticated,
    extraHeaders: extraHeaders,
  );

  Future<ApiResponse> patch(Uri uri, {Object? json}) =>
      _send('PATCH', uri, json: json);

  Future<ApiResponse> delete(Uri uri) => _send('DELETE', uri);

  /// `GET` com autenticação HTTP Basic (usado apenas pelo login).
  Future<ApiResponse> getWithBasicAuth(
    Uri uri, {
    required String user,
    required String password,
  }) {
    final credentials = base64Encode(utf8.encode('$user:$password'));
    return _send(
      'GET',
      uri,
      authenticated: false,
      extraHeaders: {HttpHeaders.authorizationHeader: 'Basic $credentials'},
    );
  }

  /// Envia um `multipart/form-data` autenticado.
  Future<ApiResponse> multipart(
    String method,
    Uri uri, {
    required Map<String, String> fields,
    List<http.MultipartFile> files = const [],
  }) async {
    final request =
        http.MultipartRequest(method, uri)
          ..headers[HttpHeaders.authorizationHeader] = await _bearer()
          ..fields.addAll(fields)
          ..files.addAll(files);
    return _guard(() async {
      final streamed = await _client.send(request).timeout(uploadTimeout);
      final response = await http.Response.fromStream(
        streamed,
      ).timeout(uploadTimeout);
      return ApiResponse._fromHttp(response);
    });
  }

  Future<ApiResponse> _send(
    String method,
    Uri uri, {
    Object? json,
    bool authenticated = true,
    Map<String, String>? extraHeaders,
  }) async {
    final headers = <String, String>{
      HttpHeaders.contentTypeHeader: 'application/json',
      HttpHeaders.acceptHeader: 'application/json',
      if (authenticated) HttpHeaders.authorizationHeader: await _bearer(),
      ...?extraHeaders,
    };

    return _guard(() async {
      final request =
          http.Request(method, uri)
            ..headers.addAll(headers)
            ..followRedirects = false;
      if (json != null) request.body = jsonEncode(json);

      final streamed = await _client.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(
        streamed,
      ).timeout(_timeout);
      return ApiResponse._fromHttp(response);
    });
  }

  Future<String> _bearer() async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw const ApiException(
        'Sua sessão expirou. Faça login novamente.',
        statusCode: 401,
      );
    }
    return 'Bearer $token';
  }

  Future<ApiResponse> _guard(Future<ApiResponse> Function() call) async {
    try {
      return await call();
    } on TimeoutException {
      throw const ApiException.network(
        'O servidor demorou para responder. Tente novamente.',
      );
    } on SocketException {
      throw const ApiException.network();
    } on HandshakeException {
      throw const ApiException.network(
        'Não foi possível estabelecer uma conexão segura com o servidor.',
      );
    } on http.ClientException {
      throw const ApiException.network();
    }
  }
}

/// Mensagem exibida quando o servidor recusa o envio por tamanho (HTTP 413).
const String payloadTooLargeMessage =
    'O arquivo enviado é maior do que o servidor aceita. '
    'Escolha uma imagem menor.';

/// Resposta decodificada da API.
class ApiResponse {
  final int statusCode;

  /// JSON decodificado, ou `null` se o corpo estiver vazio ou não for JSON.
  final Object? data;

  const ApiResponse(this.statusCode, this.data);

  factory ApiResponse._fromHttp(http.Response response) {
    Object? data;
    if (response.bodyBytes.isNotEmpty) {
      // A API responde JSON em UTF-8; se os bytes não forem UTF-8 válido,
      // usa a decodificação do pacote http (charset do Content-Type).
      String text;
      try {
        text = utf8.decode(response.bodyBytes);
      } on FormatException {
        text = response.body;
      }
      try {
        data = jsonDecode(text);
      } on FormatException {
        data = null;
      }
    }
    return ApiResponse(response.statusCode, data);
  }

  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  bool get isNotFoundOrBadRequest => statusCode == 404 || statusCode == 400;

  /// O campo `body` do envelope.
  Object? get body => data is Map ? (data as Map)['body'] : null;

  /// Mensagem de erro enviada pelo servidor (`exceptionMessage` ou `error`).
  String? get serverMessage {
    final d = data;
    if (d is! Map) return null;
    final msg = d['exceptionMessage'] ?? d['error'];
    return msg?.toString();
  }

  /// Lança [ApiException] se a resposta não for 2xx.
  ///
  /// Em 5xx usa uma mensagem genérica: o texto do servidor pode conter
  /// detalhes internos (SQL, stack) que não devem chegar ao usuário.
  void ensureSuccess(String fallbackMessage) {
    if (isSuccess) return;
    throw toException(fallbackMessage);
  }

  ApiException toException(String fallbackMessage) {
    // 413 vem do Spring (limite de multipart) ou do proxy reverso, em geral
    // sem o envelope da API: a mensagem do servidor não serve ao usuário.
    if (statusCode == HttpStatus.requestEntityTooLarge) {
      return ApiException(payloadTooLargeMessage, statusCode: statusCode);
    }
    if (statusCode >= 500) {
      return ApiException(
        'O servidor encontrou um problema. Tente novamente mais tarde.',
        statusCode: statusCode,
      );
    }
    final msg = serverMessage;
    return ApiException(
      (msg == null || msg.isEmpty) ? fallbackMessage : msg,
      statusCode: statusCode,
    );
  }

  /// Envelope completo (`{body, ...}`) como mapa; útil para serviços legados
  /// cujas telas leem `data['body']`.
  Map<String, dynamic> envelope(String fallbackMessage) {
    ensureSuccess(fallbackMessage);
    final d = data;
    if (d is Map<String, dynamic>) return d;
    throw const ApiException('Resposta inválida do servidor.');
  }

  /// `body` como objeto JSON.
  Map<String, dynamic> bodyMap(String fallbackMessage) {
    ensureSuccess(fallbackMessage);
    final b = body;
    if (b is Map<String, dynamic>) return b;
    throw const ApiException('Resposta inválida do servidor.');
  }

  /// `body` como lista de objetos JSON (itens que não são objetos são ignorados).
  List<Map<String, dynamic>> bodyList(String fallbackMessage) {
    ensureSuccess(fallbackMessage);
    final b = body;
    if (b is List) return b.whereType<Map<String, dynamic>>().toList();
    return const [];
  }
}
