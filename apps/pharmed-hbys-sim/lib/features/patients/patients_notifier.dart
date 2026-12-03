import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/providers.dart';

/// HBYS hasta listesi: `GET /Patient` (sayfalı, isim araması), seçim ve
/// bu oturumda PharMed'e gönderilen hastalar.
class PatientsNotifier extends ChangeNotifier {
  PatientsNotifier(this._repository);

  final IPatientRepository _repository;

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

  /// Bu oturumda PharMed'e yatışı gönderilen hasta id'leri.
  final Set<int> _sentIds = {};
  bool isSent(Patient p) => p.id != null && _sentIds.contains(p.id);

  bool _disposed = false;

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();

    final res = await _repository.getPatients(
      skip: _page * pageSize,
      take: pageSize,
      search: _search.isEmpty ? null : _search,
    );
    if (_disposed) return;

    res.when(
      ok: (r) {
        _patients = r.data ?? const [];
        _totalCount = r.totalCount ?? _patients.length;
        if (_selected != null) {
          _selected = _patients.where((p) => p.id == _selected!.id).firstOrNull ?? _selected;
        }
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

  void select(Patient? p) {
    _selected = p;
    _notify();
  }

  /// Yeni oluşturulan hasta: listeyi yenile ve hastayı seç.
  Future<void> onCreated(Patient? created) async {
    if (created != null) _selected = created;
    await load();
  }

  void markSent(Patient p) {
    if (p.id != null) _sentIds.add(p.id!);
    _notify();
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

final patientsNotifierProvider = ChangeNotifierProvider.autoDispose<PatientsNotifier>((ref) {
  return PatientsNotifier(ref.read(patientRepositoryProvider))..load();
});
