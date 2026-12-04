import '../../core/core.dart';

/// [SWREQ-MGR-AUTHZ-001] Menü yetkisi yalnızca sayfa (yaprak) menüler için kaydedilir.
///
/// Alt menüsü olan menüler (ör. "Kat Stokları") yalnızca gruplama içindir,
/// sayfa açmaz. Grup menü ID'si yetki olarak kaydedilirse `/Menu/user/{id}`
/// o grubun TÜM alt menülerini döndürür; kullanıcı yetki verilmemiş alt
/// menüleri de görür. Bu yüzden kullanıcı/rol menü yetkisinde grup ID'leri
/// seçime dahil edilmez ve servise gönderilmez. Navbar'daki grup başlıkları
/// veri katmanında tamamlanır (SWREQ-DATA-DASH-007).
extension MenuAuthTree on List<MenuItem> {
  /// Ağaçtaki tüm grup (alt menüsü olan) menülerin ID'leri.
  Set<int> get groupMenuIds {
    final ids = <int>{};
    for (final node in this) {
      if (node.children.isEmpty) continue;
      if (node.id != null) ids.add(node.id!);
      ids.addAll(node.children.groupMenuIds);
    }
    return ids;
  }
}

extension MenuAuthNode on MenuItem {
  /// Bu düğümün altındaki yetki verilebilir (yaprak) menü ID'leri.
  /// Düğümün kendisi yapraksa yalnızca kendi ID'si döner.
  Set<int> get leafMenuIds {
    if (children.isEmpty) return {if (id != null) id!};
    return {for (final child in children) ...child.leafMenuIds};
  }
}
