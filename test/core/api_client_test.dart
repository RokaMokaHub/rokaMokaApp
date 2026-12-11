import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:roka_moka_app/constants/webservice.dart';
import 'package:roka_moka_app/core/network/api_client.dart';
import 'package:roka_moka_app/core/network/api_exception.dart';
import 'package:roka_moka_app/core/utils/error_message.dart';
import 'package:roka_moka_app/domain/services/auth_service.dart';

class _FakeAuth extends AuthService {
  final String? token;
  _FakeAuth(this.token);

  @override
  Future<String?> getToken() async => token;
}

ApiClient _client(
  Future<http.Response> Function(http.Request) handler, {
  String? token = 'tkn',
  Duration? timeout,
}) => ApiClient(
  client: MockClient(handler),
  authService: _FakeAuth(token),
  timeout: timeout,
);

void main() {
  final uri = Uri.parse('https://api.test/x');

  group('ApiClient', () {
    test('anexa Bearer token e extrai body do envelope', () async {
      late http.Request seen;
      final api = _client((req) async {
        seen = req;
        return http.Response(
          jsonEncode({
            'body': {'id': 1},
          }),
          200,
        );
      });

      final body = (await api.get(uri)).bodyMap('falhou');

      expect(seen.headers[HttpHeaders.authorizationHeader], 'Bearer tkn');
      expect(body, {'id': 1});
    });

    test('sem token falha antes da rede com 401', () async {
      var called = false;
      final api = _client((_) async {
        called = true;
        return http.Response('{}', 200);
      }, token: null);

      await expectLater(
        api.get(uri),
        throwsA(
          isA<ApiException>().having((e) => e.isUnauthorized, '401', true),
        ),
      );
      expect(called, isFalse);
    });

    test('requisição pública não envia Authorization', () async {
      late http.Request seen;
      final api = _client((req) async {
        seen = req;
        return http.Response('{"body":{}}', 200);
      }, token: null);

      await api.post(uri, authenticated: false, json: {'a': 1});

      expect(
        seen.headers.containsKey(HttpHeaders.authorizationHeader),
        isFalse,
      );
      expect(jsonDecode(seen.body), {'a': 1});
    });

    test('4xx usa exceptionMessage do servidor', () async {
      final api = _client(
        (_) async => http.Response(
          jsonEncode({'exceptionMessage': 'Nome já usado'}),
          400,
        ),
      );

      final response = await api.get(uri);
      expect(
        () => response.ensureSuccess('fallback'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.message, 'message', 'Nome já usado')
              .having((e) => e.statusCode, 'status', 400),
        ),
      );
    });

    test('5xx esconde a mensagem interna do servidor', () async {
      final api = _client(
        (_) async => http.Response(
          jsonEncode({
            'exceptionMessage': 'ERROR: relation "x" does not exist',
          }),
          500,
        ),
      );

      final response = await api.get(uri);
      expect(
        () => response.ensureSuccess('fallback'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            isNot(contains('relation')),
          ),
        ),
      );
    });

    test('413 (upload grande demais) vira mensagem amigável', () async {
      final api = _client(
        (_) async =>
            http.Response('<html>413 Request Entity Too Large</html>', 413),
      );

      final response = await api.get(uri);
      expect(
        () => response.ensureSuccess('fallback'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.message, 'message', payloadTooLargeMessage)
              .having((e) => e.statusCode, 'statusCode', 413),
        ),
      );
    });

    test('corpo não-JSON (ex.: HTML de proxy) não quebra o parse', () async {
      final api = _client(
        (_) async => http.Response('<html>Bad Gateway</html>', 502),
      );

      final response = await api.get(uri);
      expect(response.data, isNull);
      expect(() => response.ensureSuccess('x'), throwsA(isA<ApiException>()));
    });

    test('falha de socket vira erro de rede', () async {
      final api = _client((_) async => throw const SocketException('off'));

      await expectLater(
        api.get(uri),
        throwsA(
          isA<ApiException>().having((e) => e.isNetworkError, 'rede', true),
        ),
      );
    });

    test('timeout vira erro de rede', () async {
      final api = _client(
        (_) => Completer<http.Response>().future,
        timeout: const Duration(milliseconds: 10),
      );

      await expectLater(
        api.get(uri),
        throwsA(
          isA<ApiException>().having((e) => e.isNetworkError, 'rede', true),
        ),
      );
    });

    test('Basic auth codifica usuário e senha', () async {
      late http.Request seen;
      final api = _client((req) async {
        seen = req;
        return http.Response('{"body":{"jwt":"j"}}', 200);
      }, token: null);

      await api.getWithBasicAuth(uri, user: 'ana', password: 's3nh@');

      expect(
        seen.headers[HttpHeaders.authorizationHeader],
        'Basic ${base64Encode(utf8.encode('ana:s3nh@'))}',
      );
    });
  });

  group('pathSegment / endpoints', () {
    test('QR code com ../ não escapa do endpoint de coleta', () {
      final url = Uri.parse(
        collectStarEndpoint('../../evaluation/permission/accept/5'),
      );
      expect(url.path, startsWith('/mokadex/collect/'));
      expect(url.pathSegments, hasLength(3));
    });

    test('QR code com ? e # não injeta query nem fragmento', () {
      final url = Uri.parse(getArtworkByQrcodeEndpoint('abc?x=1#f'));
      expect(url.query, isEmpty);
      expect(url.fragment, isEmpty);
      expect(url.pathSegments.last, 'abc?x=1#f');
    });

    test('segmentos . e .. e vazio são recusados', () {
      for (final v in ['', ' ', '.', '..']) {
        expect(() => pathSegment(v), throwsA(isA<ApiException>()), reason: v);
      }
    });

    test('identificador comum passa intacto', () {
      expect(pathSegment('ABC-123'), 'ABC-123');
    });
  });

  group('friendlyErrorMessage', () {
    test('ApiException mostra a mensagem', () {
      expect(friendlyErrorMessage(const ApiException('Oi')), 'Oi');
    });

    test('remove prefixo Exception:', () {
      expect(friendlyErrorMessage(Exception('Falhou')), 'Falhou');
    });

    test('erro inesperado vira mensagem genérica', () {
      expect(
        friendlyErrorMessage(const FormatException('Unexpected <')),
        genericErrorMessage,
      );
      expect(friendlyErrorMessage(TypeError()), genericErrorMessage);
    });

    test('PermissionChangedException é detectada', () {
      expect(
        isPermissionChangedError(const PermissionChangedException()),
        isTrue,
      );
      expect(
        isPermissionChangedError(const ApiException('x', statusCode: 403)),
        isFalse,
      );
    });
  });
}
