/// Demo (simülatör tarafı) backend uçları. Sözleşmeler PharMed'deki karşılıklarıyla
/// birebir aynıdır (PatientDto / HospitalizationDto / PrescriptionDto /
/// PrescriptionItemDto). Listeler DevExtreme grid parametreleri (skip/take/filter)
/// + aşağıdaki query parametreleriyle çalışır ve `{data, totalCount}` döner.
abstract final class DemoEndpoints {
  // ── Hasta (karşılığı: /Patient) ───────────────────────────────────
  /// GET liste, POST; `/{id}` GET/PUT/DELETE.
  static const patient = '/DemoPatient';

  // ── Yatış (karşılığı: /Patient/hospitalization) ───────────────────
  /// GET liste (`patientId`, `isDischarged` query), POST yatış aç; `/{id}` GET/PUT
  /// (servis/oda/yatak değişikliği), DELETE.
  static const hospitalization = '/DemoPatientHospitalization';
  static const hospitalizationPatientIdParam = 'patientId';

  // ── Reçete (karşılığı: /Prescription) ─────────────────────────────
  /// GET liste (`patientHospitalizationId` query), POST reçete başlığı.
  static const prescription = '/DemoPrescription';
  static const prescriptionHospitalizationIdParam = 'patientHospitalizationId';

  // ── Reçete kalemi (karşılığı: /Prescription/detail) ───────────────
  /// GET liste (`prescriptionId` query).
  static const prescriptionDetail = '/DemoPrescriptionDetail';
  static const prescriptionDetailPrescriptionIdParam = 'prescriptionId';

  /// POST: `{ "prescriptionDetails": [...] }`.
  static const prescriptionDetailBulk = '/DemoPrescriptionDetail/bulk';
}
