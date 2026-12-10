import 'package:roka_moka_app/constants/webservice.dart';
import 'package:roka_moka_app/core/network/api_client.dart';
import 'package:roka_moka_app/core/network/api_exception.dart';

/// Lançada quando o usuário tenta acessar um emblema que ainda não conquistou
/// (backend responde 403). Usada para exibir o bloqueio de visualização das obras.
class EmblemForbiddenException extends ApiException {
  EmblemForbiddenException(super.message) : super(statusCode: 403);
}

class EmblemService {
  final ApiClient _api;

  EmblemService({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  Future<Map<String, dynamic>> createEmblem({
    required int exhibitionId,
    String? nome,
    String? descricao,
  }) async {
    final response = await _api.post(
      Uri.parse(createEmblemEndpoint),
      json: {
        'exhibitionId': exhibitionId,
        if (nome != null && nome.isNotEmpty) 'nome': nome,
        if (descricao != null && descricao.isNotEmpty) 'descricao': descricao,
      },
    );
    return response.bodyMap('Erro ao criar emblema.');
  }

  Future<Map<String, dynamic>> getEmblemById(int id) async {
    final response = await _api.get(
      Uri.parse(getEmblemByIdEndpoint(id.toString())),
    );
    if (response.statusCode == 403) {
      throw EmblemForbiddenException(
        response.serverMessage ?? 'Você ainda não conquistou este emblema.',
      );
    }
    return response.bodyMap('Erro ao buscar emblema.');
  }

  /// Emblemas de uma exposição (`GET /emblems?exhibitionId=`). O backend
  /// responde 404 quando a exposição não tem emblema: retorna lista vazia.
  Future<List<Map<String, dynamic>>> listEmblemsByExhibition(
    int exhibitionId,
  ) async {
    final response = await _api.get(
      Uri.parse(emblemsByExhibitionEndpoint(exhibitionId)),
    );
    if (response.statusCode == 404) return const [];
    return response.bodyList('Erro ao listar emblemas.');
  }

  Future<void> deleteEmblem(int id) async {
    final response = await _api.delete(
      Uri.parse(deleteEmblemEndpoint(id.toString())),
    );
    response.ensureSuccess('Erro ao deletar emblema.');
  }
}
