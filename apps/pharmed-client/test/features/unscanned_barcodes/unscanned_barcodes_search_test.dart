// [SWTEST-CLI-QR-001] Okutulmayan karekodlar: istemci tarafı arama.

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmed_client/features/unscanned_barcodes/notifier/unscanned_barcodes_notifier.dart';
import 'package:pharmed_core/pharmed_core.dart';

void main() {
  test('boş arama her kalemi eşler; ad ve hasta adında büyük/küçük harf duyarsız arar', () {
    const item = PrescriptionItem(patientName: 'Ayşe Kara');
    expect(UnscannedBarcodesNotifier.matches(item, ''), isTrue);
    expect(UnscannedBarcodesNotifier.matches(item, 'ayşe'), isTrue);
    expect(UnscannedBarcodesNotifier.matches(item, 'mehmet'), isFalse);
  });
}
