import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:roka_moka_app/constants/webservice.dart';
import 'package:roka_moka_app/core/network/api_client.dart';
import 'package:roka_moka_app/core/network/api_exception.dart';

import 'auth_service.dart';

//Classe responsavel pela criacao de usuario via banco de dados
class UserService {
  final AuthService _authService;
  final ApiClient _api;

  UserService({AuthService? authService, ApiClient? apiClient})
    : _authService = authService ?? AuthService(),
      _api = apiClient ?? ApiClient(authService: authService);

  String _jwtFrom(Map<String, dynamic> envelope) {
    final body = envelope['body'];
    final token = body is Map ? body['jwt'] : null;
    if (token is! String || token.isEmpty) {
      throw const ApiException('Resposta inválida do servidor.');
    }
    return token;
  }

  // Criando user
  Future<Map<String, dynamic>> createUser(
    String email,
    String password,
    String name,
    String firstName,
    String lastName,
  ) async {
    final deviceId = await getDeviceId();
    final response = await _api.post(
      Uri.parse(createUserEndpoint),
      authenticated: false,
      json: {
        'email': email,
        'password': password,
        'name': name,
        'deviceId': deviceId,
        'firstName': firstName,
        'lastName': lastName,
      },
    );

    final data = response.envelope('Erro desconhecido ao criar o usuário.');
    await _authService.saveAuthData(
      token: _jwtFrom(data),
      email: email,
      userName: name,
      deviceId: deviceId,
      firstName: firstName,
      lastName: lastName,
    );
    return data;
  }

  // Resetando senha
  Future<Map<String, dynamic>> resetPassword(
    String email,
    String oldPassword,
    String newPassword,
    String name,
  ) async {
    final response = await _api.post(
      Uri.parse(resetPasswordEndpoint),
      json: {
        'email': email,
        'oldPassword': oldPassword,
        'newPassword': newPassword,
        'name': name,
      },
    );
    return response.envelope('Erro ao alterar a senha.');
  }

  // Criando usuário anônimo
  Future<Map<String, dynamic>> createAnonymousUser(String userName) async {
    final deviceId = await getDeviceId();
    final response = await _api.post(
      Uri.parse(createAnonUserEndpoint),
      authenticated: false,
      json: {'userName': userName, 'deviceId': deviceId},
    );

    final data = response.envelope('Erro ao criar usuário anônimo.');
    await _authService.saveAuthDataAnon(
      token: _jwtFrom(data),
      userName: userName,
      deviceId: deviceId,
    );
    return data;
  }

  //recupera informacoes do usuario
  Future<Map<String, dynamic>> getUserInfo() async {
    final response = await _api.get(Uri.parse(getUserInfoEndpoint));
    return response.envelope('Erro ao obter informações do usuário.');
  }

  //envia email para recuperar senha
  Future<Map<String, dynamic>> sendEmailForgotPassword(String email) async {
    final response = await _api.post(
      sendEmailForgotPasswordEndpoint(email),
      authenticated: false,
    );
    return response.envelope('Erro ao enviar email.');
  }

  //reseta senha sem estar logado
  Future<Map<String, dynamic>> resetPasswordWithoutLogin(
    String newPassword,
    String token,
  ) async {
    final response = await _api.post(
      Uri.parse(forgotPasswordEndpoint),
      authenticated: false,
      json: {'newPassword': newPassword, 'token': token},
    );
    return response.envelope('Erro ao redefinir senha.');
  }

  // Obter resumo do Mokadex (estrelas e emblemas)
  Future<Map<String, dynamic>> getMokadexSummary() async {
    final response = await _api.get(Uri.parse(mokadexSummaryEndpoint));
    return response.envelope('Erro ao obter resumo do Mokadex.');
  }

  // Obter ID do dispositivo
  Future<String> getDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id;
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor ?? 'ios-unknown';
    }

    return 'unsupported-platform';
  }
}
