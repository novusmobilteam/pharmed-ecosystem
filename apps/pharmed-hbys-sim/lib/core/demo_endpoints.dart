/// Demo (simülatör tarafı) backend uçları. Sözleşmeler PharMed'deki karşılıklarıyla
/// birebir aynıdır (PatientDto / HospitalizationDto / PrescriptionDto /
/// PrescriptionItemDto). Yollar backend ekibiyle netleşince yalnızca burası değişir.
abstract final class DemoEndpoints {
  // ── Hasta (yayında) ───────────────────────────────────────────────
  static const patient = '/DemoPatient';

  // ── Yatış (karşılığı: /Patient/hospitalization) ───────────────────
  /// GET: liste (`patientId =` filtresiyle hastanın yatışları).
  static const hospitalizationList = '/DemoPatient/hospitalization/all';

  /// POST: yatış aç.
  static const hospitalization = '/DemoPatient/hospitalization';

  // ── Reçete (karşılığı: /Prescription) ─────────────────────────────
  /// POST: reçete başlığı.
  static const prescription = '/DemoPrescription';

  /// GET: yatışın reçeteleri.
  static String prescriptionsOfHospitalization(int hospitalizationId) =>
      '/DemoPrescription/prescription/$hospitalizationId';

  // ── Reçete kalemi (karşılığı: /Prescription/detail) ───────────────
  /// POST: `{ "prescriptionDetails": [...] }`.
  static const prescriptionDetailBulk = '/DemoPrescriptionDetail/bulk';

  /// GET: reçetenin kalemleri.
  static String itemsOfPrescription(int prescriptionId) => '/DemoPrescriptionDetail/prescription/$prescriptionId';
}
