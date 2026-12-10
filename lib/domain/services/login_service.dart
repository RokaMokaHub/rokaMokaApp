import 'package:roka_moka_app/constants/webservice.dart';
import 'package:roka_moka_app/core/network/api_client.dart';
import 'package:roka_moka_app/core/network/api_exception.dart';
import 'package:roka_moka_app/domain/services/user_service.dart';

import 'auth_service.dart';

//Classe responsavel pelo login via banco do usuario
class LoginService {
  final AuthService _authService;
  final ApiClient _api;
  final UserService _userService;

  LoginService({
    AuthService? authService,
    ApiClient? apiClient,
    UserService? userService,
  }) : _authService = authService ?? AuthService(),
       _api = apiClient ?? ApiClient(authService: authService),
       _userService = userService ?? UserService(authService: authService);

  Future<void> login(String nome, String password) async {
    final deviceId = await _userService.getDeviceId();
    final response = await _api.getWithBasicAuth(
      Uri.parse(loginEndpoint),
      user: nome,
      password: password,
    );

    final body = response.bodyMap('Erro ao fazer login.');
    final token = body['jwt'];
    if (token is! String || token.isEmpty) {
      throw const ApiException('Resposta inválida do servidor.');
    }

    // Limpa resquícios de uma sessão anterior antes de gravar a nova.
    await _authService.clearAuthData();
    await _authService.saveAuthData(
      token: token,
      email: '',
      userName: nome,
      deviceId: deviceId,
      firstName: '',
      lastName: '',
    );

    final userInfo = await _userService.getUserInfo();
    final user = userInfo['body'] is Map ? userInfo['body'] as Map : userInfo;
    await _authService.saveAuthData(
      token: token,
      email: '${user['email'] ?? nome}',
      userName: nome,
      deviceId: deviceId,
      firstName: '${user['firstName'] ?? nome}',
      lastName: '${user['lastName'] ?? ''}',
    );
  }
}
