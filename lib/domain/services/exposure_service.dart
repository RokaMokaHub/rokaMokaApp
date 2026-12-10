import 'package:roka_moka_app/constants/webservice.dart';
import 'package:roka_moka_app/core/network/api_client.dart';
import 'package:roka_moka_app/core/network/api_exception.dart';

// Classe para lidar com os serviços de exposição
class ExposureService {
  final ApiClient _api;

  ExposureService({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  /// Cria uma nova exposição e retorna o ID dela.
  Future<int?> createExhibition({
    required String name,
    required String description,
    required int locationId,
  }) async {
    final response = await _api.post(
      Uri.parse(createExhibitionEndpoint),
      json: {
        'name': name,
        'description': description,
        'locationId': locationId,
      },
    );
    if (response.statusCode == 403) throw const PermissionChangedException();
    final id = response.bodyMap('Falha ao criar exposição.')['id'];
    return id is int ? id : int.tryParse('$id');
  }

  Future<List<Map<String, dynamic>>> listExhibitions() async {
    final response = await _api.get(Uri.parse(listExhibitionsEndpoint));
    return response.bodyList('Falha ao listar exposições.');
  }

  Future<void> updateExhibition({
    required int id,
    required String name,
    String? description,
    required int locationId,
  }) async {
    final response = await _api.patch(
      Uri.parse(updateExhibitionEndpoint),
      json: {
        'id': id,
        'name': name,
        'description': description ?? '',
        'locationId': locationId,
      },
    );
    if (response.statusCode == 403) throw const PermissionChangedException();
    response.ensureSuccess('Erro ao atualizar exposição.');
  }

  Future<void> deleteExhibition(int id) async {
    final response = await _api.delete(
      Uri.parse(deleteExhibitionEndpoint(id.toString())),
    );
    response.ensureSuccess('Erro ao deletar exposição.');
  }

  Future<Map<String, dynamic>> getExhibitionById(int id) async {
    final response = await _api.get(
      Uri.parse(getExhibitionByIdEndpoint(id.toString())),
    );
    return response.bodyMap('Falha ao buscar exposição.');
  }
}
