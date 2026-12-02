/// Kamera kurulumu (ağda bulma, aktivasyon, kayıt hesabı, IP) neden başarısız
/// oldu. UI kullanıcıya gösterilecek mesajı bu değere göre seçer. [SWREQ-CAM-060]
enum CameraSetupFailureReason {
  /// Ağda arama yapılamadı (UDP soketi açılamadı, güvenlik duvarı vb.).
  discoveryFailed,

  /// Kameranın HTTP (ISAPI) arayüzüne ulaşılamadı: adres/port yanlış, kamera
  /// kapalı ya da PC ile farklı alt ağda.
  unreachable,

  /// Adreste cevap veren cihaz Hikvision ISAPI'yi desteklemiyor.
  notSupported,

  /// Etkinleştirme istendi ama kamera zaten etkin.
  alreadyActivated,

  /// İşlem etkin kamera gerektiriyor ama kamera henüz etkinleştirilmemiş.
  notActivated,

  /// Kamera şifreyi kabul etmedi (zayıf / kurala uymayan şifre).
  passwordRejected,

  /// Kullanıcı adı veya şifre yanlış (HTTP 401).
  authenticationFailed,

  /// Çok sayıda hatalı deneme yüzünden kamera girişleri geçici olarak kilitli.
  accountLocked,

  /// Girilen hesabın kullanıcı yönetimi yetkisi yok (yönetici değil).
  userManagementDenied,

  /// Yeni IP adresi ağda başka bir cihazda kullanılıyor.
  ipAddressInUse,

  /// IP değiştirildi ama kamera yeni adreste belirlenen sürede cevap vermedi.
  ipChangeTimeout,

  /// Kamera beklenmeyen bir cevap döndü.
  unexpected,
}
