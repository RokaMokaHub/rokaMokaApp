import 'package:roka_moka_app/constants/webservice.dart';
import 'package:roka_moka_app/core/network/api_client.dart';

//Classe para gerenciar as solicitações de acesso
class ManageRoleRequestService {
  final ApiClient _api;

  ManageRoleRequestService({ApiClient? apiClient})
    : _api = apiClient ?? ApiClient();

  /// lista de permissoes
  Future<Map<String, dynamic>> listRequestpermissions() async {
    final response = await _api.get(Uri.parse(listPermissionsEndPoint));
    return response.envelope('Erro ao carregar lista de solicitações.');
  }

  //aceita permissoes
  Future<Map<String, dynamic>> acceptPermissions(int permissionId) async {
    final response = await _api.post(
      Uri.parse(acceptPermissionEndpoint(permissionId)),
    );
    return response.envelope('Erro ao aceitar solicitação.');
  }

  //rejeita permissoes
  Future<Map<String, dynamic>> rejectPermissions(
    int permissionId,
    String motivo,
    String userName,
  ) async {
    final response = await _api.post(
      Uri.parse(rejectPermissionEndpoint(permissionId)),
      json: {'id': permissionId, 'justificativa': motivo, 'userName': userName},
    );
    return response.envelope('Erro ao rejeitar solicitação.');
  }
}
