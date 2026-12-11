import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:roka_moka_app/constants/webservice.dart';
import 'package:roka_moka_app/core/network/api_client.dart';
import 'package:roka_moka_app/core/network/api_exception.dart';

//Classe responsável por lidar com as operações relacionadas a obras de arte.
class ArtworkService {
  final ApiClient _api;

  ArtworkService({ApiClient? apiClient}) : _api = apiClient ?? ApiClient();

  Future<http.MultipartFile> _imageFile(XFile imagem) async =>
      http.MultipartFile.fromBytes(
        'image',
        await imagem.readAsBytes(),
        filename: imagem.name,
        contentType: MediaType('image', 'jpeg'),
      );

  /// Cria uma obra de arte para uma dada exposição, lidando com upload de arquivos (imagem e QR code).
  /// Retorna o `ArtworkOutputDTO` criado (`{id, nome, descricao, nomeArtista,
  /// qrCode, link, image}`); lança [ApiException] em caso de falha.
  Future<Map<String, dynamic>> createArtworkMultipart({
    required int exhibitionId,
    required String nome,
    required String descricao,
    required String nomeArtista,
    String? link,
    XFile? imagem,
    String? qrCode,
  }) async {
    final response = await _api.multipart(
      'POST',
      Uri.parse(createArtworkEndpoint(exhibitionId.toString())),
      fields: {
        'nome': nome,
        'descricao': descricao,
        'nomeArtista': nomeArtista,
        'link': link ?? '',
        if (qrCode != null && qrCode.isNotEmpty) 'qrCode': qrCode,
      },
      files: [if (imagem != null) await _imageFile(imagem)],
    );

    if (response.isSuccess) {
      final body = response.body;
      return body is Map<String, dynamic> ? body : const {};
    }
    if (response.statusCode == 403) throw const PermissionChangedException();
    if ((response.serverMessage ?? '').contains(
      'value too long for type character varying',
    )) {
      throw ApiException(
        'Um ou mais campos da obra excedem o limite de 255 caracteres.',
        statusCode: response.statusCode,
      );
    }
    throw response.toException('Erro ao criar obra.');
  }

  /// Atualiza uma obra. Retorna o `ArtworkOutputDTO` efetivamente salvo pelo
  /// servidor (`{id, nome, descricao, nomeArtista, qrCode, link, image}`), que é
  /// a fonte da verdade: quando a exposição tem um emblema ativo, o backend
  /// ignora os campos estruturais e devolve os valores originais. O chamador usa
  /// esse retorno para reconciliar a UI e avisar sobre campos não aplicados.
  Future<Map<String, dynamic>> updateArtwork({
    required int id,
    required String nome,
    String? nomeArtista,
    String? descricao,
    String? link,
    String? qrCode,
    XFile? imagem,
  }) async {
    final response = await _api.multipart(
      'PATCH',
      Uri.parse(updateArtworkEndpoint),
      fields: {
        'id': id.toString(),
        'nome': nome,
        if (nomeArtista != null) 'nomeArtista': nomeArtista,
        if (descricao != null) 'descricao': descricao,
        if (link != null) 'link': link,
        if (qrCode != null && qrCode.isNotEmpty) 'qrCode': qrCode,
      },
      files: [if (imagem != null) await _imageFile(imagem)],
    );

    if (response.statusCode == 403) throw const PermissionChangedException();
    response.ensureSuccess('Erro ao atualizar obra.');
    final body = response.body;
    return body is Map<String, dynamic> ? body : <String, dynamic>{};
  }

  Future<List<Map<String, dynamic>>> listArtworksByExhibition(
    int exhibitionId,
  ) async {
    final response = await _api.get(
      Uri.parse(listArtworksByExhibitionEndpoint(exhibitionId.toString())),
    );
    return response.bodyList('Falha ao listar obras.');
  }

  Future<List<Map<String, dynamic>>> getMissingArtworks(
    int exhibitionId,
  ) async {
    final response = await _api.get(
      Uri.parse(getMissingArtworksEndpoint(exhibitionId.toString())),
    );
    return response.bodyList('Falha ao buscar obras não coletadas.');
  }

  Future<Map<String, dynamic>> fetchArtworkByQrcode(String qrcode) async {
    final response = await _api.get(
      Uri.parse(getArtworkByQrcodeEndpoint(qrcode)),
    );
    if (response.isNotFoundOrBadRequest) {
      throw ApiException(
        'Nenhuma obra encontrada para este QR code.',
        statusCode: response.statusCode,
      );
    }
    return response.bodyMap('Obra não encontrada para este QR code.');
  }

  /// Coleta uma estrela via QR code. Retorna o MokadexOutputDTO (body).
  Future<Map<String, dynamic>> collectStar(String qrcode) async {
    final response = await _api.post(Uri.parse(collectStarEndpoint(qrcode)));
    return response.bodyMap('Erro ao coletar estrela.');
  }

  Future<void> deleteArtwork(int id) async {
    final response = await _api.delete(
      Uri.parse(deleteArtworkEndpoint(id.toString())),
    );
    response.ensureSuccess('Erro ao deletar obra.');
  }

  /// Busca os detalhes de uma obra pelo ID.
  Future<Map<String, dynamic>> fetchArtworkById(String artworkId) async {
    final response = await _api.get(
      Uri.parse(getArtworkByIdEndpoint(artworkId)),
    );
    return response.bodyMap('Erro ao buscar obra.');
  }
}
