// [SWREQ-CORE-007] Sahte RFID: kabindeki etiketlerin elle yönetilmesi.
//
// Bilgisayar test sürümünde (RFID_REAL=false) okuyucu [MockRfidService]
// olur. Mobil kabin işlemleri çekmece kapalıyken kabini tarar ve açılış
// öncesi / kapanış sonrası taramaları karşılaştırır (#420). Gerçek bir kabin
// olmadığında bu karşılaştırmayı anlamlı kılmak için:
//
//   - İşlem açılış öncesi taramadan hemen önce [MockRfidController.report]
//     ile neyi beklediğini bildirir (kabin etiket listesi, işlemin etiketleri,
//     beklenen hareket). İlk kez görülen kabin etiketleri ve çıkarılacak /
//     sayılacak işlem etiketleri kabine konur; yani kabin sunucunun dediği
//     gibi başlar.
//   - Geliştirme panelinden ([MockRfidPanelHost]) etiket konup çıkarılarak
//     çekmece açıkken yapılan hareket taklit edilir; kapanış taraması bunu görür.
//
// Gerçek okuyucuda provider `null` döner; işlemlerdeki çağrılar hiçbir şey yapmaz.
//
// Sınıf: Class B

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_hardware/pharmed_hardware.dart';

import '../../../providers/providers.dart';

/// İşlemin kabinde beklediği hareket.
enum MockRfidMove {
  /// İşlemin etiketleri kabine konacak (dolum).
  place,

  /// İşlemin etiketleri kabinden çıkarılacak (alım, boşaltma, fazla stok çözümü).
  remove,

  /// Etiketler yerinde kalacak (sayım).
  keep,
}

/// Aktif işlemin bildirdiği bağlam.
class MockRfidHint {
  const MockRfidHint({required this.title, required this.move, required this.operationEpcs});

  final String title;
  final MockRfidMove move;
  final Set<String> operationEpcs;
}

/// Sahte okuyucu açıksa denetleyici, değilse `null`.
final mockRfidControllerProvider = Provider<MockRfidController?>((ref) {
  final service = ref.read(rfidServiceProvider);
  if (service is! MockRfidService) return null;
  final controller = MockRfidController(service);
  ref.onDispose(controller.dispose);
  return controller;
});

class MockRfidController extends ChangeNotifier {
  MockRfidController(this._service) {
    _service.tags.addListener(notifyListeners);
  }

  final MockRfidService _service;
  final Map<String, String> _labels = {};
  final Set<String> _seen = {};
  final Set<String> _cabinEpcs = {};
  final Set<String> _foreignEpcs = {};
  MockRfidHint? _hint;
  int _foreignSeq = 0;

  /// Okuyucunun şu an gördüğü etiketler (EPC → RSSI).
  Map<String, int> get present => _service.tags.value;

  MockRfidHint? get hint => _hint;

  bool isPresent(String epc) => present.containsKey(epc);

  String? labelOf(String epc) => _labels[epc];

  /// İşlem dışındaki bilinen etiketler: kabin listesi, eklenen yabancılar ve
  /// okunan diğerleri.
  List<String> get otherEpcs {
    final op = _hint?.operationEpcs ?? const <String>{};
    return ({..._cabinEpcs, ..._foreignEpcs, ...present.keys}..removeAll(op)).toList()..sort();
  }

  /// İşlem açılış öncesi taramadan hemen önce çağırır.
  void report({
    required String title,
    required MockRfidMove move,
    required Set<String> operationEpcs,
    Iterable<PrescriptionItem> items = const [],
    Map<String, CabinExpectedEpc> cabinTags = const {},
    Map<String, String> labels = const {},
  }) {
    for (final MapEntry(key: epc, value: e) in cabinTags.entries) {
      final name = e.prescriptionItem?.medicine?.name ?? e.cabinStock?.medicine?.name;
      if (name != null) _labels[epc] = name;
    }
    for (final item in items) {
      final epc = item.rfidTag;
      final name = item.medicine?.name;
      if (epc != null && name != null) _labels[epc] = name;
    }
    _labels.addAll(labels);
    _cabinEpcs.addAll(cabinTags.keys);

    // Kabin sunucunun dediği gibi başlar: ilk kez görülen kabin etiketleri ve
    // (konacaklar hariç) işlem etiketleri kabindedir. Kullanıcının daha önce
    // çıkardığı etiket geri konmaz.
    final next = Map.of(present);
    final inside = {...cabinTags.keys, if (move != MockRfidMove.place) ...operationEpcs};
    for (final epc in inside) {
      if (_seen.add(epc)) next[epc] = MockRfidService.insideRssi;
    }
    _seen.addAll(operationEpcs);
    _hint = MockRfidHint(title: title, move: move, operationEpcs: Set.unmodifiable(operationEpcs));
    _service.setTags(next);
    notifyListeners();
  }

  void toggle(String epc) => isPresent(epc) ? _service.removeTag(epc) : _service.putTag(epc);

  /// İşlemin beklediği hareketi uygular (dolumda koyar, alımda çıkarır).
  void applyExpectedMove() {
    final hint = _hint;
    if (hint == null) return;
    final next = Map.of(present);
    switch (hint.move) {
      case MockRfidMove.place:
        for (final epc in hint.operationEpcs) {
          next[epc] = MockRfidService.insideRssi;
        }
      case MockRfidMove.remove:
        hint.operationEpcs.forEach(next.remove);
      case MockRfidMove.keep:
        return;
    }
    _service.setTags(next);
  }

  /// Hiçbir ilaca atanmamış yeni bir etiketi kabine koyar.
  void addForeignTag() {
    _foreignSeq++;
    final epc = 'E2MOCK${_foreignSeq.toRadixString(16).toUpperCase().padLeft(18, '0')}';
    _foreignEpcs.add(epc);
    _labels[epc] = 'Yabancı etiket #$_foreignSeq';
    _service.putTag(epc);
  }

  /// Kabini sunucunun kabin etiket listesine döndürür.
  void resetToCabinList() {
    _service.setTags({for (final epc in _cabinEpcs) epc: MockRfidService.insideRssi});
  }

  @override
  void dispose() {
    _service.tags.removeListener(notifyListeners);
    super.dispose();
  }
}
