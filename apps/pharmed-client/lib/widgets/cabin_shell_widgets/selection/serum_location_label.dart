// [SWREQ-CLI-CABIN-SERUM-COMPARTMENT-002] [IEC 62304 §5.5]
// [#309] Serum atamasının konumu kabin yerleşiminden çözülür: atama göz
// id'sine bağlı olduğu için atamanın kendi cabinDrawerDetail[].stepNo'su
// avadanlığın raftaki sırası değil, gözün sırasıdır.
// Sınıf: Class B

import 'package:flutter/widgets.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// Serum atamasının yerleşimdeki yeri ([groups] içinde). Serum ataması
/// değilse ya da yerleşimde bulunamazsa null.
SerumTrayLocation? serumAssignmentLocation(Iterable<DrawerGroup> groups, MedicineAssignment assignment) {
  final cellIds = <int>{
    ?assignment.cabinDrawerDetailId,
    for (final c in assignment.cabinDrawerDetail ?? const <DrawerCell>[]) ?c.id,
  };
  for (final cellId in cellIds) {
    final location = groups.serumTrayLocation(cellId);
    if (location != null) return location;
  }
  return null;
}

/// "Serum — Raf N, A-n" ya da gözlere bölünmüş avadanlıkta
/// "Serum — Raf N, A-n, Göz k". Konum çözülemezse null.
String? serumAssignmentLocationLabel(
  BuildContext context,
  Iterable<DrawerGroup> groups,
  MedicineAssignment assignment,
) {
  final location = serumAssignmentLocation(groups, assignment);
  if (location == null) return null;
  final compartmentNo = location.compartmentNo;
  if (location.tray.hasCompartments && compartmentNo != null) {
    return context.l10n.assignment_idle_serumCompartmentLocationLabel(
      '${location.shelf.orderNo}',
      '${location.stepNo}',
      '$compartmentNo',
    );
  }
  return context.l10n.assignment_idle_serumLocationLabel(location.shelf.orderNo, location.stepNo);
}

/// Kısa hedef başlığı: "Raf N · A-n", gözlere bölünmüş avadanlıkta
/// "Raf N · A-n · Göz k", Açık Raf'ta "Raf N · Açık Raf".
String serumTargetTitle(BuildContext context, SerumTrayLocation location) {
  final l10n = context.l10n;
  if (location.tray.size.isOpenShelf) return l10n.cabinOperation_openShelfTitle(location.shelf.orderNo);
  final compartmentNo = location.compartmentNo;
  if (location.tray.hasCompartments && compartmentNo != null) {
    return l10n.assignment_serumCompartmentTargetLabel(
      '${location.shelf.orderNo}',
      '${location.stepNo}',
      '$compartmentNo',
    );
  }
  return l10n.cabinOperation_serumTrayTitle(location.shelf.orderNo, location.stepNo);
}
