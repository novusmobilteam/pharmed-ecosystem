import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:pharmed_core/pharmed_core.dart';

/// HBYS → PharMed yatış formu: `POST /Patient/hospitalization`.
/// Manager'daki yatış formuyla aynı alanlar; oda/yatak seçilen servise göre yüklenir.
class AdmissionFormNotifier extends ChangeNotifier {
  AdmissionFormNotifier({
    required this.patient,
    required IServiceRepository serviceRepository,
    required IHospitalizationRepository hospitalizationRepository,
  }) : _services = serviceRepository,
       _hospitalizations = hospitalizationRepository;

  final Patient patient;
  final IServiceRepository _services;
  final IHospitalizationRepository _hospitalizations;

  HospitalService? physicalService;
  HospitalService? inpatientService;
  Room? room;
  Bed? bed;
  User? doctor;
  DateTime admissionDate = DateTime.now();
  String? description;
  bool isBaby = false;

  List<Room> rooms = const [];
  List<Bed> beds = const [];
  bool loadingRooms = false;
  bool loadingBeds = false;

  bool submitting = false;
  String? error;

  bool _disposed = false;

  Future<void> selectPhysicalService(HospitalService? s) async {
    physicalService = s;
    // Yatan servis seçilmemişse fiziksel servisle aynı kabul edilir (çoğu yatışta aynıdır).
    inpatientService ??= s;
    room = null;
    bed = null;
    rooms = const [];
    beds = const [];
    _notify();
    if (s?.id == null) return;

    loadingRooms = true;
    _notify();
    final res = await _services.getRooms(s!.id!);
    if (_disposed || physicalService?.id != s.id) return;
    res.when(ok: (r) => rooms = r ?? const [], error: (e) => error = e.message);
    loadingRooms = false;
    _notify();
  }

  void selectInpatientService(HospitalService? s) {
    inpatientService = s;
    _notify();
  }

  Future<void> selectRoom(Room? r) async {
    room = r;
    bed = null;
    beds = const [];
    _notify();
    if (r?.id == null) return;

    loadingBeds = true;
    _notify();
    final res = await _services.getBeds(r!.id!);
    if (_disposed || room?.id != r.id) return;
    res.when(ok: (b) => beds = b ?? const [], error: (e) => error = e.message);
    loadingBeds = false;
    _notify();
  }

  void selectBed(Bed? b) {
    bed = b;
    _notify();
  }

  void selectDoctor(User? u) {
    doctor = u;
    _notify();
  }

  void setAdmissionDate(DateTime d) {
    admissionDate = d;
    _notify();
  }

  void toggleBaby() {
    isBaby = !isBaby;
    _notify();
  }

  /// Başarılıysa gönderilen yatışı döndürür.
  Future<Hospitalization?> submit() async {
    submitting = true;
    error = null;
    _notify();

    final hosp = Hospitalization(
      code: 100000000 + Random().nextInt(900000000),
      patient: patient,
      physicalService: physicalService,
      physicalServiceId: physicalService?.id,
      inpatientService: inpatientService,
      inpatientServiceId: inpatientService?.id,
      doctor: doctor,
      roomId: room?.id,
      bedId: bed?.id,
      admissionDate: admissionDate,
      description: (description?.trim().isEmpty ?? true) ? null : description!.trim(),
      isBaby: isBaby,
    );

    final res = await _hospitalizations.createHospitalization(hosp);
    if (_disposed) return null;
    submitting = false;
    final ok = res.when(
      ok: (_) => true,
      error: (e) {
        error = e.message;
        return false;
      },
    );
    _notify();
    return ok ? hosp : null;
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
