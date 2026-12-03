import 'package:flutter/foundation.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/clinical_sources.dart';

/// Seçili kaydın yatışları + reçeteleri (demo) ve PharMed'deki karşılıkları;
/// hepsini ya da tek tek aktarım.
class ClinicalNotifier extends ChangeNotifier {
  ClinicalNotifier({
    required this.patient,
    required DemoClinicalRepository demo,
    required PharmedTransferService transfer,
    required this.names,
  }) : _demo = demo,
       _transfer = transfer;

  final Patient patient;
  final ReferenceNames names;
  final DemoClinicalRepository _demo;
  final PharmedTransferService _transfer;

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
        _error = 'Yatışlar alınamadı: ${e.message}';
        return <Hospitalization>[];
      },
    )..sort((a, b) => (b.admissionDate ?? DateTime(0)).compareTo(a.admissionDate ?? DateTime(0)));

    for (final h in hosps) {
      final rp = await _demo.prescriptionsOf(h);
      if (_disposed) return;
      tree[h] = rp.when(
        ok: (l) => l..sort((a, b) => (b.prescriptionDate ?? DateTime(0)).compareTo(a.prescriptionDate ?? DateTime(0))),
        error: (e) {
          _error ??= 'Reçeteler alınamadı: ${e.message}';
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
    _notify();
  }

  /// "Dahiliye · Oda 12 / Yatak 3"
  String placeOf(Hospitalization h) {
    final room = h.room?.name ?? (h.roomId != null ? '#${h.roomId}' : '-');
    final bed = h.bed?.name ?? (h.bedId != null ? '#${h.bedId}' : '-');
    return '${names.service(h.physicalService)} · Oda $room / Yatak $bed';
  }

  String doctorOf(Hospitalization h) => names.doctor(h.doctor);

  Future<Result<List<PrescriptionItem>>> itemsOf(Prescription p) => _demo.itemsOf(p);

  Future<Result<Prescription?>> createPrescription(Prescription p, List<PrescriptionItem> items) =>
      _demo.createPrescription(p, items);

  // ── Aktarım ───────────────────────────────────────────────────────

  Future<String?> transferPatient() => _run('Hasta aktarılıyor…', () async {
    final r = await _transfer.ensurePatient(patient);
    return r.when(ok: (_) => null, error: (e) => e.message);
  });

  Future<String?> transferHospitalization(Hospitalization h) => _run('Yatış aktarılıyor…', () async {
    final r = await _transfer.ensureHospitalization(patient, h);
    return r.when(ok: (_) => null, error: (e) => e.message);
  });

  Future<String?> transferPrescription(Hospitalization h, Prescription p) => _run('Reçete aktarılıyor…', () async {
    return _transferPrescription(h, p);
  });

  /// Hasta + tüm yatışlar + tüm reçeteler. PharMed'de olanlar atlanır; ilk
  /// hatada durur (hata mesajını döndürür).
  Future<String?> transferAll() => _run('Hepsi aktarılıyor…', () async {
    final rp = await _transfer.ensurePatient(patient);
    if (rp.isError) return rp.when(ok: (_) => null, error: (e) => e.message);
    for (final entry in _tree.entries) {
      final rh = await _transfer.ensureHospitalization(patient, entry.key);
      if (rh.isError) {
        return rh.when(ok: (_) => null, error: (e) => 'Yatış ${entry.key.code ?? '-'}: ${e.message}');
      }
      for (final p in entry.value) {
        final err = await _transferPrescription(entry.key, p);
        if (err != null) return 'Reçete ${p.code ?? '-'}: $err';
      }
    }
    return null;
  });

  Future<String?> _transferPrescription(Hospitalization h, Prescription p) async {
    final ri = await _demo.itemsOf(p);
    if (ri.isError) return ri.when(ok: (_) => null, error: (e) => 'Kalemler alınamadı: ${e.message}');
    final r = await _transfer.transferPrescription(patient, h, p, ri.data ?? const []);
    return r.when(ok: (_) => null, error: (e) => e.message);
  }

  /// İşlemi çalıştırır, ardından PharMed karşılıklarını yeniler. Hata mesajı ya da null.
  Future<String?> _run(String label, Future<String?> Function() op) async {
    if (_busy != null) return 'Başka bir işlem sürüyor.';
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
