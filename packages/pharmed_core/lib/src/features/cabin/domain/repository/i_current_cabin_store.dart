// [SWREQ-SETUP-UC-001] [IEC 62304 §5.5]
// Cihazın bağlı olduğu kabini kalıcı saklayan depo (#350).
// Core uygulama paketlerini bilmez; client'ta AppSettingsCache uygular.
// Sınıf: Class B

abstract interface class ICurrentCabinStore {
  /// Kurulumda oluşturulan kabini (ve istasyonunu) bu cihazın kabini olarak kaydeder.
  Future<void> saveCurrentCabinId(int cabinId, {int? stationId});
}
