import 'package:roka_moka_app/constants/webservice.dart';
import 'package:roka_moka_app/core/network/api_client.dart';

//Classe utilizada para solicitar acesso como pesquisador ou curador ou verificar status
class RequestRoleService {
  final ApiClient _api;

  RequestRoleService({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  /// Solicita acesso como pesquisador.
  Future<Map<String, dynamic>> requestAccessAsResearcher() async {
    final response = await _api.post(
      Uri.parse(requestAccessResearcherEndpoint),
    );
    return response.envelope('Erro ao solicitar acesso.');
  }

  /// Solicita acesso como curador
  Future<Map<String, dynamic>> requestAccessAsCurator() async {
    final response = await _api.post(Uri.parse(requestAccessCuratorEndpoint));
    return response.envelope('Erro ao solicitar acesso.');
  }

  /// Verifica o status da permissao
  Future<Map<String, dynamic>> checkPermissionStatus() async {
    final response = await _api.get(Uri.parse(statusRequestAccessEndpoint));
    return response.envelope('Erro ao verificar status da permissão.');
  }
}
