import 'package:flutter_test/flutter_test.dart';
import 'package:roka_moka_app/domain/validators/image_validator.dart';

void main() {
  const umMb = 1024 * 1024;

  group('ImageValidator.validate', () {
    for (final nome in [
      'foto.jpg',
      'foto.JPEG',
      '/data/cache/IMG_01.png',
      'x.webp',
    ]) {
      test('aceita $nome', () {
        expect(
          ImageValidator.validate(name: nome, lengthInBytes: umMb),
          isNull,
        );
      });
    }

    for (final nome in [
      'doc.pdf',
      'anim.gif',
      'foto.heic',
      'semextensao',
      'a.',
    ]) {
      test('recusa $nome pelo tipo', () {
        expect(
          ImageValidator.validate(name: nome, lengthInBytes: umMb),
          ImageValidator.invalidTypeMessage,
        );
      });
    }

    test('MIME informado tem prioridade sobre a extensão', () {
      expect(
        ImageValidator.validate(
          name: 'arquivo.bin',
          mimeType: 'image/png',
          lengthInBytes: umMb,
        ),
        isNull,
      );
      expect(
        ImageValidator.validate(
          name: 'foto.jpg',
          mimeType: 'application/pdf',
          lengthInBytes: umMb,
        ),
        ImageValidator.invalidTypeMessage,
      );
    });

    test('aceita exatamente o limite e recusa acima dele', () {
      expect(
        ImageValidator.validate(
          name: 'foto.jpg',
          lengthInBytes: ImageValidator.maxBytes,
        ),
        isNull,
      );
      expect(
        ImageValidator.validate(
          name: 'foto.jpg',
          lengthInBytes: ImageValidator.maxBytes + 1,
        ),
        ImageValidator.tooLargeMessage,
      );
    });

    test('recusa arquivo vazio', () {
      expect(
        ImageValidator.validate(name: 'foto.jpg', lengthInBytes: 0),
        isNotNull,
      );
    });
  });
}
