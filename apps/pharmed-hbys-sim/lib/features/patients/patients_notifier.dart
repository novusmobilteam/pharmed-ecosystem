import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/patient_sources.dart';
import '../../core/providers.dart';

/// Sayfalı hasta listesi + seçim + seçilen kaydın detayı. Hem kayıtlar
/// (DemoPatient) hem PharMed hastaları sekmesi bunu kullanır.
class PatientsNotifier extends ChangeNotifier {
  PatientsNotifier(this._source, {PatientSource? pharmedCheck}) : _pharmedCheck = pharmedCheck;

  final PatientSource _source;

  /// Verilirse seçilen kaydın TC'si PharMed'de aranır (kayıtlar sekmesi).
  final PatientSource? _pharmedCheck;

  static const pageSize = 50;

  List<Patient> _patients = const [];
  List<Patient> get patients => _patients;

  int _totalCount = 0;
  int get totalCount => _totalCount;

  int _page = 0;
  int get page => _page;
  int get pageCount => _totalCount == 0 ? 1 : ((_totalCount - 1) ~/ pageSize) + 1;
  bool get hasPrev => _page > 0;
  bool get hasNext => _page + 1 < pageCount;

  String _search = '';
  String get search => _search;

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  Patient? _selected;
  Patient? get selected => _selected;

  bool _loadingDetail = false;
  bool get loadingDetail => _loadingDetail;

  String? _detailError;
  String? get detailError => _detailError;

  /// Seçili kaydın TC'siyle PharMed'de bulunan hastalar; null → henüz bakılmadı.
  List<Patient>? _pharmedMatches;
  List<Patient>? get pharmedMatches => _pharmedMatches;

  bool _checkingPharmed = false;
  bool get checkingPharmed => _checkingPharmed;

  String? _pharmedCheckError;
  String? get pharmedCheckError => _pharmedCheckError;

  /// Seçili kayıt PharMed'de var mı? (yalnızca kontrol tamamlandıysa true/false)
  bool? get inPharmed => _pharmedMatches == null ? null : _pharmedMatches!.isNotEmpty;

  bool _disposed = false;
  bool _loaded = false;

  /// İlk görünüşte bir kez yükler.
  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    await load();
  }

  Future<void> load() async {
    _loaded = true;
    _loading = true;
    _error = null;
    _notify();

    final res = await _source.list(skip: _page * pageSize, take: pageSize, search: _search.isEmpty ? null : _search);
    if (_disposed) return;

    res.when(
      ok: (r) {
        _patients = r.data ?? const [];
        _totalCount = r.totalCount ?? _patients.length;
      },
      error: (e) => _error = e.message,
    );
    _loading = false;
    _notify();
  }

  Future<void> setSearch(String value) async {
    final v = value.trim();
    if (v == _search) return;
    _search = v;
    _page = 0;
    await load();
  }

  Future<void> nextPage() async {
    if (!hasNext) return;
    _page++;
    await load();
  }

  Future<void> prevPage() async {
    if (!hasPrev) return;
    _page--;
    await load();
  }

  /// Seçer, kaynağın detay ucundan güncel kaydı çeker ve (kayıtlar sekmesinde)
  /// TC'yi PharMed'de arar.
  Future<void> select(Patient p) async {
    _selected = p;
    _detailError = null;
    _pharmedMatches = null;
    _pharmedCheckError = null;
    _loadingDetail = true;
    _notify();

    final res = await _source.detail(p);
    if (_disposed || _selected?.id != p.id) return;
    res.when(ok: (d) => _selected = d ?? p, error: (e) => _detailError = e.message);
    _loadingDetail = false;
    _notify();
    await checkPharmed();
  }

  /// Seçili kaydın TC'sini PharMed'de arar.
  Future<void> checkPharmed() async {
    final check = _pharmedCheck;
    final p = _selected;
    if (check == null || p == null) return;
    final tc = p.tcNo?.trim() ?? '';
    if (tc.isEmpty) {
      _pharmedMatches = const [];
      _notify();
      return;
    }
    _checkingPharmed = true;
    _pharmedCheckError = null;
    _notify();
    final res = await check.findByTcNo(tc);
    if (_disposed || _selected?.id != p.id) return;
    res.when(ok: (m) => _pharmedMatches = m, error: (e) => _pharmedCheckError = e.message);
    _checkingPharmed = false;
    _notify();
  }

  /// Yeni / düzenlenen kayıt: listeyi yenile ve kaydı seç.
  Future<void> onSaved(Patient saved) async {
    await load();
    if (_disposed) return;
    await select(saved);
  }

  /// Silinen kayıt: seçimi kaldır, listeyi yenile.
  Future<void> onDeleted() async {
    _selected = null;
    _pharmedMatches = null;
    await load();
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

/// Kayıtlar (`/DemoPatient`). Oturum değişince yeniden kurulur.
final recordsNotifierProvider = ChangeNotifierProvider<PatientsNotifier>((ref) {
  ref.watch(sessionProvider);
  return PatientsNotifier(
    ref.read(demoPatientRepositoryProvider),
    pharmedCheck: ref.read(pharmedPatientSourceProvider),
  );
});

/// PharMed hastaları (`/Patient`, salt okunur). Oturum değişince yeniden kurulur.
final pharmedPatientsNotifierProvider = ChangeNotifierProvider<PatientsNotifier>((ref) {
  ref.watch(sessionProvider);
  return PatientsNotifier(ref.read(pharmedPatientSourceProvider));
});
