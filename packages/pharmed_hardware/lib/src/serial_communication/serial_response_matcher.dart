// [SWREQ-HW-SER-004] [IEC 62304 §5.5]
// Yanıtın gönderilen komutun ailesine ait olup olmadığını denetler.
//
// RS485 kartları yanıtta adres taşımaz (bkz. docs/hardware/rs485-protokol.md),
// ama her komut ailesinin yanıt çerçevesi farklıdır:
//
//   Komut            Yanıt çerçevesi
//   :Y… (yönetim)    +…-      (ör. +ok-, +(23.4,45)-)
//   :T… (çekmece)    .…,      (ör. .ok,  .h3,  .v05,)
//   <i… (tepsi kilit) /…\
//   :Z… (kübik)      belgelenmemiş — denetlenmez
//
// Zaman aşımına düşmüş bir komutun geç gelen yanıtı bir sonraki komutun yanıtı
// sanılmasın diye, aileleri kesin bilinen ve birbirini tutmayan yanıtlar
// atılır. Emin olunamayan her durumda yanıt kabul edilir (eski davranış).
//
// Sınıf: Class B

enum SerialFrameFamily { management, control, trayLock }

abstract final class SerialResponseMatcher {
  /// Komutun beklenen yanıt ailesi; bilinmiyorsa null (denetim yapılmaz).
  static SerialFrameFamily? expectedFor(String command) {
    final c = command.trimLeft();
    if (c.startsWith(':Y')) return SerialFrameFamily.management;
    if (c.startsWith(':T')) return SerialFrameFamily.control;
    if (c.startsWith('<')) return SerialFrameFamily.trayLock;
    return null;
  }

  /// Tamamlanmış yanıt çerçevesinin ailesi; çıkarılamıyorsa null.
  static SerialFrameFamily? familyOf(String response) {
    final r = response.trim();
    if (r.isEmpty) return null;
    if (r.endsWith(r'\') && r.contains('/')) return SerialFrameFamily.trayLock;
    if (r.endsWith('-') && r.contains('+')) return SerialFrameFamily.management;
    if (r.endsWith(',') && r.contains('.')) return SerialFrameFamily.control;
    return null;
  }

  /// Yanıt bu komuta ait olabilir mi? Yalnızca iki aile de kesin bilinip
  /// farklıysa false döner.
  static bool matches(String command, String response) {
    final expected = expectedFor(command);
    if (expected == null) return true;
    final actual = familyOf(response);
    if (actual == null) return true;
    return expected == actual;
  }
}
