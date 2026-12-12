// [SWREQ-CORE-EX-001] Dil bağımsız hata kodu, kategori ve tekrar denenebilirlik (#351).

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_core/pharmed_core.dart';

void main() {
  test('ağ hataları altyapı, tekrar denenebilir', () {
    const e = TimeoutException(message: 'Zaman aşımı', requestId: 'abc');
    expect(e.code, 'net.timeout');
    expect(e.category, ErrorCategory.infra);
    expect(e.retryable, isTrue);
    expect(e.logContext['req'], 'abc');
  });

  test('servis kodları durum koduna göre ayrılır', () {
    ServiceException s(int code) => ServiceException(message: 'x', statusCode: code);
    expect(s(503).code, 'service.server_error');
    expect(s(503).retryable, isTrue);
    expect(s(401).category, ErrorCategory.user);
    expect(s(0).code, 'service.rejected');
    expect(s(0).category, ErrorCategory.rule);
    expect(s(0).retryable, isFalse);
    expect(s(422).params, {'statusCode': 422});
  });

  test('kod çeviriden bağımsızdır', () {
    const tr = NetworkUnavailableException(message: 'Ağ yok');
    const fr = NetworkUnavailableException(message: 'Pas de réseau');
    expect(tr.code, fr.code);
    expect(tr.logContext['errorCode'], 'net.unavailable');
    expect(tr.logContext['category'], 'infra');
  });

  test('sertifika hatası ayrı kodlanır, altyapı, tekrar denenmez (#456)', () {
    const e = NetworkUnavailableException(message: 'Sertifika', certificate: true);
    expect(e.code, 'net.certificate');
    expect(e.category, ErrorCategory.infra);
    expect(e.retryable, isFalse);
  });

  test('iş kuralı kodu kural adını taşır', () {
    const e = BusinessRuleException(message: 'Kapasite aşıldı', ruleCode: 'FILL_CAPACITY_EXCEEDED');
    expect(e.code, 'rule.FILL_CAPACITY_EXCEEDED');
    expect(e.category, ErrorCategory.rule);
  });

  test('donanım hataları sebebiyle kodlanır', () {
    final e = PrinterException(message: 'Kağıt yok', reason: PrinterFailureReason.values.first);
    expect(e.code, 'printer.${PrinterFailureReason.values.first.name}');
    expect(e.category, ErrorCategory.hardware);
  });
}
