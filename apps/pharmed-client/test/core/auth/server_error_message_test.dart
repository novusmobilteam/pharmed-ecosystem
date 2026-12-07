// [SWREQ-DATA-AUTH-003] Giriş hatasında sunucu mesajının çıkarılması (#450).

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_data/pharmed_data.dart';

void main() {
  group('serverErrorMessage', () {
    test('ApiError: error, yoksa message', () {
      expect(serverErrorMessage({'error': 'Şifre hatalı'}), 'Şifre hatalı');
      expect(serverErrorMessage({'message': 'Kullanıcı pasif'}), 'Kullanıcı pasif');
      expect(serverErrorMessage({'error': '  ', 'message': 'Kullanıcı pasif'}), 'Kullanıcı pasif');
    });

    test('ProblemDetails: detail, errors, sonra title', () {
      expect(serverErrorMessage({'title': 'Bad Request', 'detail': 'İstasyon bulunamadı'}), 'İstasyon bulunamadı');
      expect(
        serverErrorMessage({
          'title': 'One or more validation errors occurred.',
          'errors': {
            'Email': ['E-posta zorunlu'],
          },
        }),
        'E-posta zorunlu',
      );
      expect(serverErrorMessage({'title': 'Unauthorized', 'status': 401}), 'Unauthorized');
    });

    test('errors listesi: metin ya da {message}', () {
      expect(serverErrorMessage({'errors': ['Kart tanımsız']}), 'Kart tanımsız');
      expect(
        serverErrorMessage({
          'errors': [
            {'message': 'Kart tanımsız'},
          ],
        }),
        'Kart tanımsız',
      );
    });

    test('string olmayan alanlar patlatmaz', () {
      expect(serverErrorMessage({'error': {'code': 1}, 'message': 42}), isNull);
    });

    test('düz metin gövde: kısa metin evet, HTML/boş hayır', () {
      expect(serverErrorMessage('Kullanıcı bulunamadı'), 'Kullanıcı bulunamadı');
      expect(serverErrorMessage('<html><body>502</body></html>'), isNull);
      expect(serverErrorMessage(''), isNull);
      expect(serverErrorMessage(null), isNull);
    });
  });
}
