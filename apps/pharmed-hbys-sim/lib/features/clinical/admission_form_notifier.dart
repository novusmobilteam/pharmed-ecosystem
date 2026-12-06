import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/clinical_sources.dart';

/// Demo yatış formu (simülatör tarafı). Manager'daki yatış formuyla aynı alanlar;
/// servis/oda/yatak/doktor PharMed tanımlarından seçilir, oda/yatak seçilen
/// servise göre yüklenir. Yatış kodu, PharMed'e aktarımda eşleştirme anahtarıdır.
///
/// [existing] verilirse düzenleme modudur (servis / oda / yatak değişikliği):
/// alanlar mevcut yatışla dolar, oda/yatak listeleri yüklenip seçim geri yüklenir
/// (manager'daki `_loadRoomsAndRestoreBed` gibi); kaydetme `PUT` ile yapılır,
/// yatış kodu değişmez. Kayıt varsayılan olarak simülatöre yapılır; [updater]
/// verilirse ona (PharMed sekmesinde PharMed yatış servisi).
class AdmissionFormNotifier extends ChangeNotifier {
  AdmissionFormNotifier({
    required this.patient,
    required IServiceRepository serviceRepository,
    required DemoClinicalRepository demoRepository,
    this.existing,
    Future<Result<void>> Function(Hospitalization)? updater,
  }) : _services = serviceRepository,
       _demo = demoRepository,
       _updater = updater {
    final h = existing;
    if (h != null) {
      physicalService = h.physicalService ?? (h.physicalServiceId != null ? HospitalService(id: h.physicalServiceId) : null);
      inpatientService = h.inpatientService ?? (h.inpatientServiceId != null ? HospitalService(id: h.inpatientServiceId) : null);
      doctor = h.doctor;
      admissionDate = h.admissionDate ?? DateTime.now();
      description = h.description;
      isBaby = h.isBaby ?? false;
    }
  }

  final Patient patient;
  final IServiceRepository _services;
  final DemoClinicalRepository _demo;
  final Future<Result<void>> Function(Hospitalization)? _updater;

  /// Düzenlenen yatış; null → yeni yatış.
  final Hospitalization? existing;
  bool get isEdit => existing != null;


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

  /// Düzenleme modunda mevcut oda/yatak listelerini yükleyip seçimi geri yükler.
  /// Dialog açıldıktan sonra bir kez çağrılır.
  Future<void> restoreSelection() async {
    final h = existing;
    final serviceId = physicalService?.id;
    if (h == null || serviceId == null) return;

    loadingRooms = true;
    _notify();
    final rr = await _services.getRooms(serviceId);
    if (_disposed || physicalService?.id != serviceId) return;
    rr.when(ok: (r) => rooms = r ?? const [], error: (e) => error = e.message);
    loadingRooms = false;
    room = rooms.where((r) => r.id == (h.roomId ?? h.room?.id)).firstOrNull;
    _notify();

    final roomId = room?.id;
    if (roomId == null) return;
    loadingBeds = true;
    _notify();
    final rb = await _services.getBeds(roomId);
    if (_disposed || room?.id != roomId) return;
    rb.when(ok: (b) => beds = b ?? const [], error: (e) => error = e.message);
    loadingBeds = false;
    bed = beds.where((b) => b.id == (h.bedId ?? h.bed?.id)).firstOrNull;
    _notify();
  }

  Future<void> selectPhysicalService(HospitalService? s) async {
    final previous = physicalService;
    physicalService = s;
    // Yatan servis boşsa ya da önceki fiziksel servisle aynıysa onu da izler
    // (çoğu yatışta ikisi aynıdır; servis değişikliğinde ikisi birlikte değişir).
    if (inpatientService == null || inpatientService?.id == previous?.id) inpatientService = s;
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

    final old = existing;
    if (old != null) return _update(old);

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

    final res = await _demo.createHospitalization(hosp);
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

  Future<Hospitalization?> _update(Hospitalization old) async {
    final desc = description?.trim() ?? '';
    // copyWith servis id alanlarını taşımadığı için yatış yeniden kurulur; kod,
    // çıkış tarihi ve PharMed'e özgü alanlar (renk, acil, bekleyen adet) korunur.
    // Hasta formun hastasıdır (tam kayıt; listeden gelen yatışta yalnızca id olabilir).
    final hosp = Hospitalization(
      id: old.id,
      code: old.code,
      patient: patient,
      physicalService: physicalService,
      physicalServiceId: physicalService?.id,
      inpatientService: inpatientService,
      inpatientServiceId: inpatientService?.id,
      doctor: doctor,
      room: room,
      roomId: room?.id,
      bed: bed,
      bedId: bed?.id,
      admissionDate: admissionDate,
      exitDate: old.exitDate,
      waitingQuantity: old.waitingQuantity,
      lastApproveDate: old.lastApproveDate,
      colorId: old.colorId,
      isUrgent: old.isUrgent,
      // Boş açıklama da gönderilir ki silinebilsin.
      description: desc.isEmpty && (old.description?.isNotEmpty ?? false) ? '' : (desc.isEmpty ? null : desc),
      isBaby: isBaby,
    );

    final res = await (_updater ?? _demo.updateHospitalization)(hosp);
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
