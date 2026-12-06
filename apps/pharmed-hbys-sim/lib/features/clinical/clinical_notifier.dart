import 'package:flutter/foundation.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/clinical_sources.dart';
import '../../l10n/l10n.dart';

/// Seçili kaydın yatışları + reçeteleri (demo) ve PharMed'deki karşılıkları;
/// hepsini ya da tek tek aktarım, yatış güncellemesinin PharMed'e yazılması ve
/// aktarılmış reçetelerin PharMed'deki durumları.
class ClinicalNotifier extends ChangeNotifier {
  ClinicalNotifier({
    required this.patient,
    required DemoClinicalRepository demo,
    required PharmedTransferService transfer,
    required PharmedClinicalRepository pharmed,
    required this.names,
  }) : _demo = demo,
       _transfer = transfer,
       _pharmed = pharmed;

  final Patient patient;
  final ReferenceNames names;
  final DemoClinicalRepository _demo;
  final PharmedTransferService _transfer;
  final PharmedClinicalRepository _pharmed;

  /// PharMed reçete id → PharMed'deki kalem satırları (durumlar için; hastanın
  /// tüm kalemleri tek istekte).
  Map<int, List<PrescriptionItem>> _pharmedItems = const {};

  /// Yatış → reçeteleri (yatış açılış tarihine göre yeniden eskiye).
  Map<Hospitalization, List<Prescription>> _tree = const {};
  Map<Hospitalization, List<Prescription>> get tree => _tree;

  PharmedLinks _links = const PharmedLinks();
  PharmedLinks get links => _links;

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  String? _linksError;
  String? get linksError => _linksError;

  /// Süren aktarım/işlem açıklaması; null → boşta.
  String? _busy;
  String? get busy => _busy;

  bool _disposed = false;

  bool get inPharmed => _links.patient != null;
  Hospitalization? pharmedHospitalization(Hospitalization demo) => _links.hospitalizations[demo.code];
  Prescription? pharmedPrescription(Prescription demo) => _links.prescriptions[demo.code];

  /// Aktarılmış reçetenin PharMed'deki kalemleri (durumlarıyla); yoksa boş.
  List<PrescriptionItem> pharmedItemsOf(Prescription demo) {
    final id = pharmedPrescription(demo)?.id;
    return id == null ? const [] : _pharmedItems[id] ?? const [];
  }

  /// Yatış PharMed'de var ama servis / oda / yatak / doktor farklı mı?
  bool hospitalizationOutOfSync(Hospitalization demo) {
    final ph = pharmedHospitalization(demo);
    return ph != null && hospitalizationPlacementDiffers(demo, ph);
  }

  bool get allTransferred =>
      inPharmed &&
      _tree.keys.every((h) => pharmedHospitalization(h) != null) &&
      _tree.values.expand((l) => l).every((p) => pharmedPrescription(p) != null);

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();

    await names.ensureLoaded();
    if (_disposed) return;
    final rh = await _demo.hospitalizationsOf(patient);
    if (_disposed) return;
    final tree = <Hospitalization, List<Prescription>>{};
    final hosps = rh.when(
      ok: (l) => l,
      error: (e) {
        _error = simL10n().common_hospitalizationsLoadError(e.message);
        return <Hospitalization>[];
      },
    )..sort((a, b) => (b.admissionDate ?? DateTime(0)).compareTo(a.admissionDate ?? DateTime(0)));

    for (final h in hosps) {
      final rp = await _demo.prescriptionsOf(h);
      if (_disposed) return;
      tree[h] = rp.when(
        ok: (l) => l..sort((a, b) => (b.prescriptionDate ?? DateTime(0)).compareTo(a.prescriptionDate ?? DateTime(0))),
        error: (e) {
          _error ??= simL10n().common_prescriptionsLoadError(e.message);
          return const <Prescription>[];
        },
      );
    }
    _tree = tree;
    _loading = false;
    _notify();
    await refreshLinks();
  }

  /// PharMed karşılıklarını yeniden arar (hasta → TC, yatış/reçete → kod).
  Future<void> refreshLinks() async {
    _linksError = null;
    final res = await _transfer.links(patient, _tree);
    if (_disposed) return;
    res.when(ok: (l) => _links = l, error: (e) => _linksError = e.message);

    final items = <int, List<PrescriptionItem>>{};
    final pp = _links.patient;
    if (res.isSuccess && pp != null && _links.prescriptions.isNotEmpty) {
      final ri = await _pharmed.itemsOf(pp);
      if (_disposed) return;
      ri.when(
        ok: (rows) {
          for (final r in rows) {
            final id = r.prescriptionId;
            if (id != null) items.putIfAbsent(id, () => []).add(r);
          }
        },
        error: (e) => _linksError ??= simL10n().common_prescriptionItemsLoadError(e.message),
      );
    }
    _pharmedItems = items;
    _notify();
  }

  /// "Dahiliye · Oda 12 / Yatak 3"
  String placeOf(Hospitalization h) => names.placeOf(h);

  String doctorOf(Hospitalization h) => names.doctor(h.doctor);

  Future<Result<List<PrescriptionItem>>> itemsOf(Prescription p) => _demo.itemsOf(p);

  Future<Result<Prescription?>> createPrescription(Prescription p, List<PrescriptionItem> items) =>
      _demo.createPrescription(p, items);

  // ── Aktarım ───────────────────────────────────────────────────────

  Future<String?> transferPatient() => _run(simL10n().clinical_busy_transferPatient, () async {
    final r = await _transfer.ensurePatient(patient);
    return r.when(ok: (_) => null, error: (e) => e.message);
  });

  Future<String?> transferHospitalization(Hospitalization h) => _run(simL10n().clinical_busy_transferHospitalization, () async {
    final r = await _transfer.ensureHospitalization(patient, h);
    return r.when(ok: (_) => null, error: (e) => e.message);
  });

  Future<String?> transferPrescription(Hospitalization h, Prescription p) => _run(simL10n().clinical_busy_transferPrescription, () async {
    return _transferPrescription(h, p);
  });

  /// Simülatörde güncellenen yatışı PharMed'deki karşılığına yazar. Karşılık yoksa
  /// bir şey yapmaz. Hata mesajı ya da null.
  Future<String?> syncHospitalization(Hospitalization h) => _run(simL10n().clinical_busy_syncHospitalization, () async {
    final r = await _transfer.syncHospitalization(patient, h);
    return r.when(ok: (_) => null, error: (e) => e.message);
  });

  /// Hasta + tüm yatışlar + tüm reçeteler. PharMed'de olanlar atlanır; ilk
  /// hatada durur (hata mesajını döndürür).
  Future<String?> transferAll() => _run(simL10n().clinical_busy_transferAll, () async {
    final rp = await _transfer.ensurePatient(patient);
    if (rp.isError) return rp.when(ok: (_) => null, error: (e) => e.message);
    for (final entry in _tree.entries) {
      final rh = await _transfer.ensureHospitalization(patient, entry.key);
      if (rh.isError) {
        return rh.when(ok: (_) => null, error: (e) => simL10n().clinical_hospitalizationPrefixedError(entry.key.code ?? '-', e.message));
      }
      for (final p in entry.value) {
        final err = await _transferPrescription(entry.key, p);
        if (err != null) return simL10n().clinical_prescriptionPrefixedError(p.code ?? '-', err);
      }
    }
    return null;
  });

  Future<String?> _transferPrescription(Hospitalization h, Prescription p) async {
    final ri = await _demo.itemsOf(p);
    if (ri.isError) return ri.when(ok: (_) => null, error: (e) => simL10n().common_itemsLoadError(e.message));
    final r = await _transfer.transferPrescription(patient, h, p, ri.data ?? const []);
    return r.when(ok: (_) => null, error: (e) => e.message);
  }

  /// İşlemi çalıştırır, ardından PharMed karşılıklarını yeniler. Hata mesajı ya da null.
  Future<String?> _run(String label, Future<String?> Function() op) async {
    if (_busy != null) return simL10n().clinical_otherOperationError;
    _busy = label;
    _notify();
    final err = await op();
    if (_disposed) return err;
    _busy = null;
    _notify();
    await refreshLinks();
    return err;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
