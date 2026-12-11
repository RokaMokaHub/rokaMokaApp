/// Regras de upload da imagem de uma obra, aplicadas no app antes do envio.
///
/// O backend só limita o tamanho (`spring.servlet.multipart.max-file-size`) e
/// não valida o tipo do arquivo; por isso o app recusa aqui o que não for
/// imagem e o que for grande demais, com uma mensagem clara, em vez de esperar
/// um erro genérico do servidor.
class ImageValidator {
  ImageValidator._();

  /// Extensões aceitas (comparadas sem diferenciar maiúsculas).
  static const List<String> allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];

  /// Tamanho máximo do arquivo, já depois do redimensionamento feito pelo
  /// seletor de imagem (ver [pickMaxDimension] e [pickQuality]).
  static const int maxBytes = 5 * 1024 * 1024;

  /// Lado máximo (px) pedido ao `image_picker`: a imagem é reduzida antes do
  /// upload, o que mantém o arquivo pequeno e a listagem em base64 leve.
  static const double pickMaxDimension = 1920;

  /// Qualidade JPEG pedida ao `image_picker` (0–100).
  static const int pickQuality = 85;

  static const String invalidTypeMessage =
      'Formato não suportado. Use uma imagem JPG, PNG ou WEBP.';

  static String get tooLargeMessage =>
      'A imagem excede o limite de ${maxBytes ~/ (1024 * 1024)} MB. '
      'Escolha uma imagem menor.';

  /// Valida um arquivo pelo nome (ou caminho), tipo MIME e tamanho em bytes.
  /// Retorna a mensagem de erro, ou `null` se a imagem puder ser enviada.
  ///
  /// O tipo MIME tem prioridade quando informado; muitas plataformas não o
  /// preenchem, e então vale a extensão do nome.
  static String? validate({
    required String name,
    String? mimeType,
    required int lengthInBytes,
  }) {
    if (!_isAllowedType(name, mimeType)) return invalidTypeMessage;
    if (lengthInBytes <= 0) return invalidTypeMessage;
    if (lengthInBytes > maxBytes) return tooLargeMessage;
    return null;
  }

  static bool _isAllowedType(String name, String? mimeType) {
    final mime = mimeType?.toLowerCase().trim();
    if (mime != null && mime.isNotEmpty) {
      return mime == 'image/jpeg' ||
          mime == 'image/jpg' ||
          mime == 'image/png' ||
          mime == 'image/webp';
    }
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return false;
    return allowedExtensions.contains(name.substring(dot + 1).toLowerCase());
  }
}
