// [SWREQ-CORE-LOG-007] Loglarda kişisel veri maskeleme (#345).

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_data/pharmed_data.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

class _CaptureSink implements LogSink {
  final entries = <LogEntry>[];
  @override
  void write(LogEntry entry) => entries.add(entry);
}

// Kontrol haneleri tutan, gerçek kişiye ait olmayan test numarası.
const _validTc = '10000000146';

void main() {
  group('LogPrivacy.isTcKimlik', () {
    test('kontrol haneleri tutan numara geçerli', () {
      expect(LogPrivacy.isTcKimlik(_validTc), isTrue);
    });

    test('kontrol hanesi tutmayan ya da 0 ile başlayan numara geçersiz', () {
      expect(LogPrivacy.isTcKimlik('10000000147'), isFalse);
      expect(LogPrivacy.isTcKimlik('01234567890'), isFalse);
      expect(LogPrivacy.isTcKimlik('1234567890'), isFalse);
    });
  });

  group('LogPrivacy.scrubText', () {
    test('metindeki TC no ve e-posta maskelenir', () {
      expect(LogPrivacy.scrubText('hasta $_validTc bulunamadı'), 'hasta *********** bulunamadı');
      expect(LogPrivacy.scrubText('kullanıcı ali.veli@hastane.gov.tr'), 'kullanıcı ***');
    });

    test('kontrol hanesi tutmayan 11 haneli sayılar (barkod, stok no) dokunulmaz', () {
      expect(LogPrivacy.scrubText('barkod 86912345678'), 'barkod 86912345678');
      expect(LogPrivacy.scrubText('stockId=123'), 'stockId=123');
    });
  });

  group('LogPrivacy.scrubMap', () {
    test('kişisel alanlar her zaman maskelenir', () {
      final out = LogPrivacy.scrubMap({
        'tcNo': _validTc,
        'birtDate': '1990-01-01',
        'phone': '05551234567',
        'protocolNo': 'P-1234',
        'password': 'x',
        'accessToken': 'y',
        'weigh': 70,
        'quantity': 2,
      });
      expect(out, {
        'tcNo': '***',
        'birtDate': '***',
        'phone': '***',
        'protocolNo': '***',
        'password': '***',
        'accessToken': '***',
        'weigh': '***',
        'quantity': 2,
      });
    });

    test('kişi nesnesinde ad ve adres maskelenir, ilaç/istasyon adı açık kalır', () {
      final out = LogPrivacy.scrubMap({
        'drugName': 'Parol 500 mg',
        'stationName': 'Dahiliye 1',
        'patient': {'id': 7, 'name': 'Ayşe', 'surname': 'Yılmaz', 'address': 'Antalya', 'fatherName': 'Mehmet'},
        'doctor': {'id': 3, 'name': 'Dr. Ali', 'surname': 'Kaya'},
      });
      expect(out['drugName'], 'Parol 500 mg');
      expect(out['stationName'], 'Dahiliye 1');
      expect(out['patient'], {'id': 7, 'name': '***', 'surname': '***', 'address': '***', 'fatherName': '***'});
      expect((out['doctor'] as Map)['name'], '***');
    });

    test('kişi dışındaki adres (kart adresi) açık kalır', () {
      expect(LogPrivacy.scrubMap({'address': 'A', 'port': 2}), {'address': 'A', 'port': 2});
    });

    test('null değerler olduğu gibi kalır, listeler içi taranır', () {
      final out = LogPrivacy.scrubMap({
        'surname': null,
        'items': [
          {'name': 'Ali', 'tcNo': _validTc},
          {'name': 'Parol'},
        ],
      });
      expect(out['surname'], isNull);
      expect(out['items'], [
        {'name': '***', 'tcNo': '***'},
        {'name': 'Parol'},
      ]);
    });
  });

  group('LogRedactor (ağ gövdeleri)', () {
    test('istek gövdesindeki hasta bilgisi maskelenir', () {
      final text = LogRedactor.compact({
        'hospitalization': {
          'protocolNo': '2026-001',
          'patient': {'name': 'Ayşe', 'surname': 'Yılmaz', 'tcNo': _validTc},
        },
        'note': 'Hasta $_validTc için',
        'quantity': 1,
      })!;
      expect(text, isNot(contains('Ayşe')));
      expect(text, isNot(contains('Yılmaz')));
      expect(text, isNot(contains(_validTc)));
      expect(text, isNot(contains('2026-001')));
      expect(text, contains('"quantity":1'));
    });

    // #452 — giriş istekleri de loglanır; kimlik bilgileri açık metin girmez.
    test('login, yaka kartı ve parmak izi gövdelerinde kimlik bilgisi maskelenir', () {
      final login = LogRedactor.compact({
        'email': 'hemsire@hastane.org',
        'password': 'Gizli123!',
        'macAddress': 'dev-uuid-1',
      })!;
      expect(login, isNot(contains('hemsire@hastane.org')));
      expect(login, isNot(contains('Gizli123!')));
      expect(login, contains('dev-uuid-1'));

      final badge = LogRedactor.compact({'manageCardValue': '0012345678', 'macAddress': 'dev-uuid-1'})!;
      expect(badge, isNot(contains('0012345678')));

      final fingerprint = LogRedactor.compact({
        'sample': {'template': 'QUJDREVG', 'quality': 80},
      })!;
      expect(fingerprint, isNot(contains('QUJDREVG')));

      final refresh = LogRedactor.compact({'refreshToken': 'rt-abc'})!;
      expect(refresh, isNot(contains('rt-abc')));
    });
  });

  group('MedLogger', () {
    late _CaptureSink sink;
    setUp(() {
      sink = _CaptureSink();
      MedLogger.addSink(sink);
    });

    test('context, mesaj ve hata metni maskelenir', () {
      MedLogger.error(
        unit: LogUnit.intake,
        swreq: 'S',
        message: 'TC $_validTc için alım başarısız',
        context: {
          'patient': {'name': 'Ayşe', 'surname': 'Yılmaz'},
          'drugName': 'Parol',
        },
        error: Exception('kullanıcı a@b.com bulunamadı'),
      );
      final e = sink.entries.last;
      expect(e.message, 'TC *********** için alım başarısız');
      expect(e.context?['patient'], {'name': '***', 'surname': '***'});
      expect(e.context?['drugName'], 'Parol');
      expect(e.errorText, contains('***'));
      expect(e.errorText, isNot(contains('a@b.com')));

      final json = DeviceLogMapper.toJson(e, appRunId: 'run')!;
      expect(json.toString(), isNot(contains('Yılmaz')));
      expect(json.toString(), isNot(contains(_validTc)));
    });

    test('önceki adımlara giren debug kaydı da maskelenir', () {
      MedLogger.debug(unit: LogUnit.intake, swreq: 'S', message: 'seçildi', context: {'surname': 'Yılmaz'});
      MedLogger.warn(unit: LogUnit.intake, swreq: 'S', message: 'uyarı');
      final crumbs = sink.entries.last.breadcrumbs ?? const [];
      expect(crumbs.any((l) => l.contains('seçildi')), isTrue);
      expect(crumbs.any((l) => l.contains('Yılmaz')), isFalse);
    });
  });
}
