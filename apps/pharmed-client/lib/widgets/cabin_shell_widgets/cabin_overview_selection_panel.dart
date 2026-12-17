import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'selection/cabin_assignment_list_view.dart';

class CabinOverviewSelectionPanel extends StatelessWidget {
  const CabinOverviewSelectionPanel({
    super.key,
    required this.groups,
    this.assignments = const [],
    required this.selectedUnitIds,
    this.selectedCellIds = const {},
    this.onCellTap,
    this.onSerumTrayTap,
    this.onDrawerTap,
    this.onChangeCabin,
    this.cabin,
    this.allowFaultyTap = false,
    this.wholeDrawerTap = false,
  });

  /// true → çekmecenin herhangi bir yerine (başlık, gözler, boşluklar)
  /// basmak [onDrawerTap]'i tetikler; tek göz/avadanlık seçimi devre dışı
  /// kalır. Sayımın "Çekmece Bazlı" modu gibi yalnızca çekmece seçilen
  /// ekranlar için. [onDrawerTap] verilmezse etkisizdir.
  final bool wholeDrawerTap;

  /// true → arızalı/bakımdaki gözler de tıklanabilir (Çekmece Arıza ekranı:
  /// kaydı kapatmak için). Diğer ekranlarda arızalı göz seçilemez.
  final bool allowFaultyTap;

  final List<DrawerGroup> groups;
  final List<MedicineAssignment> assignments;

  /// Seçili unit id'lerinin kümesi. Tek seçim senaryosu için tek elemanlı
  /// (ya da boş) bir set geçilir — widget davranışı otomatik uyum sağlar.
  final Set<int> selectedUnitIds;

  final void Function(DrawerUnit)? onCellTap;

  /// Seçili serum avadanlıklarının (DrawerCell) id'leri.
  final Set<int> selectedCellIds;

  /// Verilirse serum avadanlıkları tıklanabilir olur: [shelf] rafın
  /// DrawerUnit'i, [tray] avadanlık. Verilmezse serum yalnızca gösterilir.
  final void Function(DrawerUnit shelf, SerumTray tray)? onSerumTrayTap;

  /// Verilirse, çekmece başlığına tıklanabilir hale gelir (o çekmecedeki
  /// tüm atanmış gözleri toplu seç/kaldır). Verilmezse başlık statik kalır.
  final void Function(DrawerGroup)? onDrawerTap;

  final VoidCallback? onChangeCabin;
  final Cabin? cabin;

  // Claude Design M01: başlık "{kabin} · iç yerleşim" + ipucu, lejant,
  // çekmece kartları. Dış çerçeveyi StationCabinSelectionPanel verir.
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                cabin == null ? l10n.cabinSelection_interiorTitleNoCabin : l10n.cabinSelection_interiorTitle(cabin!.name ?? '—'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
            ),
            // İstasyon geneli seçim ekranlarında kabin üstteki şeritten
            // değiştirilir — buton yalnızca callback verilince çıkar.
            if (onChangeCabin != null)
              TextButton.icon(
                onPressed: onChangeCabin,
                label: Text(l10n.cabinOperation_changeCabinButton),
                icon: Icon(PhosphorIcons.arrowLeft()),
              )
            else if (onCellTap != null || onDrawerTap != null || onSerumTrayTap != null)
              Flexible(
                child: Text(
                  wholeDrawerTap ? l10n.cabinSelection_interiorHintDrawer : l10n.cabinSelection_interiorHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text3),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        const _Legend(),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.separated(
            itemCount: groups.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (BuildContext context, int index) {
              final group = groups.elementAt(index);
              return _DrawerView(
                key: ValueKey(group.slot.id ?? index),
                group: group,
                assignments: assignments,
                selectedUnitIds: selectedUnitIds,
                selectedCellIds: selectedCellIds,
                onCellTap: onCellTap,
                onSerumTrayTap: onSerumTrayTap,
                onDrawerTap: onDrawerTap,
                allowFaultyTap: allowFaultyTap,
                wholeDrawerTap: wholeDrawerTap,
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Göz durumu — ızgara hücresi ve lejant aynı görsel dili kullanır.
enum _CellState { assigned, selected, empty, faulty }

/// Tek göz/avadanlık kutusu (M01): konum etiketi, seviye noktası.
class _Cell extends StatelessWidget {
  const _Cell({required this.label, required this.state, this.level, this.height, this.onTap, this.trailing});

  final String label;
  final _CellState state;

  /// Atanmış gözün stok seviyesi; kritik/düşük ise sağ üstte nokta.
  final MedCellStockLevel? level;
  final double? height;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg) = switch (state) {
      _CellState.selected => (MedColors.blue, MedColors.blue, Colors.white),
      _CellState.assigned => (MedColors.surface, MedColors.border, MedColors.text2),
      _CellState.empty => (MedColors.surface2, MedColors.border2, MedColors.text4),
      _CellState.faulty => (MedColors.surface3, MedColors.border, MedColors.text4),
    };
    final dot = switch (level) {
      MedCellStockLevel.critical => MedColors.red,
      MedCellStockLevel.low => MedColors.amber,
      _ => null,
    };
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: border),
        ),
        child: Stack(
          children: [
            if (state == _CellState.faulty) const Positioned.fill(child: CustomPaint(painter: _HatchPainter())),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: MedFonts.mono,
                        fontSize: 13,
                        fontWeight: state == _CellState.selected ? FontWeight.w600 : FontWeight.w400,
                        color: fg,
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
            if (dot != null && state != _CellState.faulty)
              Positioned(
                top: 3,
                right: 3,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dot,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Arızalı göz taraması (çapraz ince çizgiler).
class _HatchPainter extends CustomPainter {
  const _HatchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = MedColors.border
      ..strokeWidth = 1;
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(5)));
    for (double x = -size.height; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget box(_CellState state, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        SizedBox(width: 16, height: 12, child: _Cell(label: '', state: state)),
        Text(label, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text2)),
      ],
    );
    Widget dot(Color c, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        Text(label, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text2)),
      ],
    );
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        box(_CellState.assigned, l10n.cabinSelection_legendAssigned),
        box(_CellState.selected, l10n.cabinSelection_legendSelected),
        box(_CellState.empty, l10n.cabinSelection_legendEmpty),
        box(_CellState.faulty, l10n.cabinSelection_legendFaulty),
        dot(MedColors.red, l10n.cabinAssignmentList_levelCritical),
        dot(MedColors.amber, l10n.cabinAssignmentList_levelLow),
      ],
    );
  }
}

class _DrawerView extends StatelessWidget {
  const _DrawerView({
    super.key,
    required this.group,
    required this.assignments,
    required this.selectedUnitIds,
    required this.selectedCellIds,
    this.onCellTap,
    this.onSerumTrayTap,
    this.onDrawerTap,
    this.allowFaultyTap = false,
    this.wholeDrawerTap = false,
  });

  final bool allowFaultyTap;
  final bool wholeDrawerTap;
  final DrawerGroup group;
  final List<MedicineAssignment> assignments;
  final Set<int> selectedUnitIds;
  final Set<int> selectedCellIds;
  final void Function(DrawerUnit)? onCellTap;
  final void Function(DrawerUnit shelf, SerumTray tray)? onSerumTrayTap;
  final void Function(DrawerGroup)? onDrawerTap;

  static const double _unitCellHeight = 60;
  static const double _kubikCellHeight = 48;
  static const double _spacing = 6;
  static const int _crossAxisCount = 4;

  /// Çekmece başlığı. Birim doz çekmecede derinlik (arkaya doğru bölme)
  /// sayısı eklenir: "Birim Doz Çekmece (12 göz)". Yan yana dizilen gözler
  /// zaten grid'de görünür; derinlik ise `drawerConfig.numberOfSteps`'tir.
  String _drawerTitle(BuildContext context) {
    final steps = group.slot.drawerConfig?.numberOfSteps ?? 0;
    if (group.isSerum || group.isKubik || steps <= 0) return group.name;
    return '${group.name} (${context.l10n.cabin_cellCount(steps)})';
  }

  /// "Ç3" — çekmecenin kısa kodu (listedeki Konum ile aynı).
  String get _drawerCode {
    final slot = group.slot;
    final no = group.isKubik ? (slot.address ?? slot.orderNumber) : (slot.orderNumber ?? slot.address);
    return 'Ç${no ?? '?'}';
  }

  Map<int, MedicineAssignment> get _assignmentByUnitId {
    final map = <int, MedicineAssignment>{};
    for (final a in assignments) {
      final unitId = a.cabinDrawerId;
      if (unitId != null) map[unitId] = a;
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    // Tüm çekmece tek dokunma hedefi ise tekil göz/avadanlık seçimi kapalı.
    final bool drawerOnly = wholeDrawerTap && onDrawerTap != null;
    final cellTap = drawerOnly ? null : onCellTap;
    final trayTap = drawerOnly ? null : onSerumTrayTap;

    final double cellHeight = group.isKubik ? _kubikCellHeight : _unitCellHeight;

    Widget container(int index, DrawerUnit unit) {
      final assignment = _assignmentByUnitId[unit.id];
      final bool isEmpty = assignment?.medicine == null;
      final bool isSelected = unit.id != null && selectedUnitIds.contains(unit.id);
      final bool isFaulty = unit.workingStatus != CabinWorkingStatus.working;
      // Seçili göz her durumda seçili görünür (arıza ekranında arızalı göz seçilebilir).
      final state = isSelected
          ? _CellState.selected
          : isFaulty
          ? _CellState.faulty
          : isEmpty
          ? _CellState.empty
          : _CellState.assigned;
      return Tooltip(
        message: assignment?.medicine?.name ?? context.l10n.drawerStatus_empty,
        waitDuration: const Duration(milliseconds: 600),
        child: _Cell(
          label: compactUnitLabel(unit, kubik: group.isKubik),
          state: state,
          height: cellHeight,
          level: assignment == null || isEmpty ? null : assignmentStockLevel(assignment),
          onTap: ((isFaulty && !allowFaultyTap) || cellTap == null) ? null : () => cellTap(unit),
        ),
      );
    }

    bool isKubik = group.isKubik;

    // Kübikte, ham unit sırası fiziksel/görsel sırayla EŞLEŞMİYOR —
    // CabinOverviewPanel'in kullandığı aynı dönüşüm burada da uygulanmalı,
    // aksi halde grid sol-sağ/üst-alt ayna görünür (bkz. kubik grid
    // transpozisyon bug'ı, hardware-services skill).
    // #275: kübik sütun = sıra kartı (16 göz → 4, 20 göz → 5; iade kutulu → 4).
    final int cols = isKubik ? kubikGroupColumnCount(group) : _crossAxisCount;
    final visualUnits = isKubik ? kubikUnitsInVisualOrder(group.units, columnCount: cols) : group.units;

    // İade çekmecesi: son sütun fiziksel olarak TEK bir kutuya birleşiyor
    // (bkz. MasterCabinDeviceVisual._KubikPreviewGrid ile aynı fiziksel
    // model — GetCabinVisualizerDataUseCase/CabinSummaryView/
    // MasterCabinDrawerPanel/location guide'da da uygulanan return-drawer
    // hibrit modeli). Bu yüzden o hücrelerde seçim/tıklama YAPILAMAZ —
    // sadece görsel bir "İade" bloğu olarak gösterilir.
    final bool isReturnDrawer = isKubik && group.isReturnDrawer;
    final int normalColumnCount = isReturnDrawer ? (cols - 1).clamp(1, cols) : cols;

    List<DrawerUnit> normalUnits = visualUnits;
    Set<int> returnUnitIds = const {};

    if (isReturnDrawer) {
      final normal = <DrawerUnit>[];
      final returned = <DrawerUnit>[];
      for (var i = 0; i < visualUnits.length; i++) {
        final unit = visualUnits.elementAt(i);
        final isLastColumn = (i % cols) == cols - 1;
        if (isLastColumn) {
          returned.add(unit);
        } else {
          normal.add(unit);
        }
      }
      normalUnits = normal;
      returnUnitIds = returned.map((u) => u.id).whereType<int>().toSet();
    }

    // Bu çekmecedeki atanmış (assignment'ı olan) unit id'leri — iade
    // kutusuna birleşen unit'ler toplu-seç (onDrawerTap) hesabına dahil
    // EDİLMEZ, çünkü tek tek seçilemezler.
    final assignedUnitIdsInGroup = group.units
        .map((u) => u.id)
        .whereType<int>()
        .where((unitId) => !returnUnitIds.contains(unitId))
        .where((unitId) => assignments.any((a) => (a.cabinDrawerId ?? a.drawerUnit?.id) == unitId))
        .toSet();

    // Serumda seçim avadanlık (göz) bazında — atanmış avadanlıklara bakılır.
    final serumTrayIds = group.serumTrayIds;
    final assignedSerumCellIds = group.isSerum
        ? assignments.map((a) => a.cabinDrawerDetailId).whereType<int>().where(serumTrayIds.contains).toSet()
        : const <int>{};

    final bool isDrawerFullySelected = group.isSerum
        ? assignedSerumCellIds.isNotEmpty && assignedSerumCellIds.every(selectedCellIds.contains)
        : assignedUnitIdsInGroup.isNotEmpty && assignedUnitIdsInGroup.every(selectedUnitIds.contains);

    final int selectedInGroup = group.isSerum
        ? assignedSerumCellIds.where(selectedCellIds.contains).length
        : assignedUnitIdsInGroup.where(selectedUnitIds.contains).length;

    final drawer = Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      decoration: BoxDecoration(
        color: MedColors.surface2,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDrawerFullySelected ? MedColors.blue : MedColors.border2),
      ),
      child: Column(
        spacing: 6.0,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            // opaque: başlık satırının boş alanına basmak da çekmeceyi seçer.
            behavior: HitTestBehavior.opaque,
            onTap: onDrawerTap != null ? () => onDrawerTap!(group) : null,
            child: SizedBox(
              height: 28,
              child: Row(
                spacing: 8,
                children: [
                  Text(
                    _drawerCode,
                    style: const TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: MedColors.text,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _drawerTitle(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text3),
                    ),
                  ),
                  if (selectedInGroup > 0)
                    Container(
                      constraints: const BoxConstraints(minWidth: 22),
                      height: 22,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: MedColors.blue, borderRadius: BorderRadius.circular(11)),
                      child: Text(
                        '$selectedInGroup',
                        style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: Colors.white),
                      ),
                    )
                  else if (onDrawerTap != null)
                    Icon(PhosphorIcons.circle(), size: 20, color: MedColors.text4),
                ],
              ),
            ),
          ),
          Builder(
            builder: (context) {
              if (group.isSerum) {
                return _SerumShelvesView(
                  group: group,
                  assignments: assignments,
                  selectedCellIds: selectedCellIds,
                  onTrayTap: trayTap,
                  allowFaultyTap: allowFaultyTap,
                  selectedShelfIds: allowFaultyTap ? selectedUnitIds : const {},
                );
              }

              if (!isKubik) {
                return Row(
                  spacing: _spacing,
                  children: List.generate(group.compartmentCount, (index) {
                    final unit = group.units.elementAt(index);
                    return Expanded(child: container(index, unit));
                  }),
                );
              }

              final normalGrid = GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: normalColumnCount,
                  crossAxisSpacing: _spacing,
                  mainAxisSpacing: _spacing,
                  mainAxisExtent: cellHeight,
                ),
                itemCount: normalUnits.length,
                itemBuilder: (context, index) => container(index, normalUnits.elementAt(index)),
              );

              if (!isReturnDrawer) return normalGrid;

              final rowCount = (group.compartmentCount / cols).ceil();
              final gridHeight = rowCount * cellHeight + (rowCount - 1) * _spacing;

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: normalColumnCount, child: normalGrid),
                  SizedBox(width: _spacing),
                  Expanded(
                    flex: 1,
                    child: SizedBox(
                      height: gridHeight,
                      // Bilinçli olarak GestureDetector/onTap YOK — bu bölge
                      // fiziksel olarak tek parça ve HMI'da tek tek
                      // seçilemez, sadece bilgi amaçlı gösterilir.
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: MedColors.amberLight,
                          border: Border.all(color: MedColors.amber, width: 1.5),
                          borderRadius: MedRadius.smAll,
                        ),
                        child: Text(
                          context.l10n.cabinDesign_returnBadge,
                          style: MedTextStyles.monoSm(color: MedColors.amberText),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );

    if (!drawerOnly) return drawer;

    // Çekmecenin herhangi bir yerine (gözler, boşluklar, kenar boşlukları)
    // basmak çekmeceyi seçer/seçimi kaldırır.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onDrawerTap!(group),
      child: drawer,
    );
  }
}

/// Serum çekmecesi: 3 raf alt alta (Raf 1 en üst), her rafta avadanlıklar
/// kapladıkları alan oranında (1/2/4 / 8) ve SOLDAN SAĞA dizilir — ilk
/// avadanlık en solda. [onTrayTap] verilirse avadanlıklar seçilebilir.
class _SerumShelvesView extends StatelessWidget {
  const _SerumShelvesView({
    required this.group,
    required this.assignments,
    required this.selectedCellIds,
    this.onTrayTap,
    this.allowFaultyTap = false,
    this.selectedShelfIds = const {},
  });

  /// Arıza ekranı: arızalı/bakımdaki raflar da tıklanabilir.
  final bool allowFaultyTap;

  /// Arıza ekranı: arıza kaydı raf (DrawerUnit) bazında tutulur — seçili rafın
  /// tüm avadanlıkları seçili görünür.
  final Set<int> selectedShelfIds;

  final DrawerGroup group;
  final List<MedicineAssignment> assignments;
  final Set<int> selectedCellIds;
  final void Function(DrawerUnit shelf, SerumTray tray)? onTrayTap;

  static const double _shelfHeight = 52;
  static const double _spacing = 4;

  /// Avadanlık (DrawerCell) id → atamalar. Normal avadanlıkta tek atama,
  /// Açık Raf'ta birden çok ilaç olabilir.
  Map<int, List<MedicineAssignment>> get _assignmentsByCellId {
    final map = <int, List<MedicineAssignment>>{};
    for (final a in assignments) {
      final cellIds = <int>{
        for (final cell in a.cabinDrawerDetail ?? const <DrawerCell>[]) ?cell.id,
        ?a.cabinDrawerDetailId,
      };
      for (final id in cellIds) {
        map.putIfAbsent(id, () => []).add(a);
      }
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final shelves = group.serumShelves ?? SerumShelfLayout.emptyShelves();
    final byCellId = _assignmentsByCellId;

    return Column(
      spacing: _spacing,
      children: [
        for (final (i, shelf) in shelves.indexed)
          SizedBox(
            height: _shelfHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 30,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'R${i + 1}',
                      style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 11, color: MedColors.text3),
                    ),
                  ),
                ),
                Expanded(child: _shelfRow(context, shelf, byCellId)),
              ],
            ),
          ),
      ],
    );
  }

  /// Raf, grubun DrawerUnit'leri arasında id ile bulunur (raf = DrawerUnit).
  /// Raf ya da avadanlık kayıtsızsa (id yok) ya da arızalıysa tıklanamaz.
  VoidCallback? _tapHandler(SerumShelfLayout shelf, SerumTray tray) {
    final onTap = onTrayTap;
    if (onTap == null || tray.id == null || shelf.id == null) return null;
    final unit = group.units.firstWhereOrNull((u) => u.id == shelf.id);
    if (unit == null) return null;
    if (unit.workingStatus != CabinWorkingStatus.working && !allowFaultyTap) return null;
    return () => onTap(unit, tray);
  }

  /// Rafın çalışma durumu (arıza/bakım kaydı raf bazında).
  CabinWorkingStatus _shelfStatus(SerumShelfLayout shelf) =>
      group.units.firstWhereOrNull((u) => u.id == shelf.id)?.workingStatus ?? CabinWorkingStatus.working;

  Widget _shelfRow(BuildContext context, SerumShelfLayout shelf, Map<int, List<MedicineAssignment>> byCellId) {
    if (shelf.trays.isEmpty) {
      return Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: MedColors.surface3,
          borderRadius: MedRadius.smAll,
          border: Border.all(color: MedColors.border),
        ),
        child: Text(
          context.l10n.cabinOperation_serumShelfNoTrays,
          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 11, color: MedColors.text4),
        ),
      );
    }

    // trays[0] en soldadır → sırayla çizilir, boş alan sağda kalır.
    final emptyArea = shelf.remainingArea > 0
        ? Expanded(
            flex: shelf.remainingArea,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: MedColors.surface2,
                borderRadius: MedRadius.smAll,
                border: Border.all(color: MedColors.border2),
              ),
            ),
          )
        : null;
    return Row(
      spacing: _spacing,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, tray) in shelf.trays.indexed)
          Expanded(
            flex: tray.size.areaSize,
            child: _SerumTrayCell(
              stepNo: i + 1,
              isOpenShelf: tray.size.isOpenShelf,
              // Atamalar gözlere (#309) ya da avadanlığın kendisine bağlı olabilir.
              assignments: [
                for (final id in tray.cellIds) ...?byCellId[id],
              ].toSet().toList(),
              compartmentCount: tray.compartmentCount,
              filledCompartments: {
                for (final no in tray.compartmentNos)
                  if (tray.cellIdOf(no) case final id? when (byCellId[id] ?? const []).any((a) => a.medicine != null)) no,
              },
              isSelected:
                  tray.cellIds.any(selectedCellIds.contains) ||
                  (shelf.id != null && selectedShelfIds.contains(shelf.id)),
              status: _shelfStatus(shelf),
              onTap: _tapHandler(shelf, tray),
            ),
          ),
        if (emptyArea != null) emptyArea,
      ],
    );
  }
}

class _SerumTrayCell extends StatelessWidget {
  const _SerumTrayCell({
    required this.stepNo,
    required this.assignments,
    required this.isSelected,
    this.isOpenShelf = false,
    this.compartmentCount = 1,
    this.filledCompartments = const {},
    this.status = CabinWorkingStatus.working,
    this.onTap,
  });

  /// [#309] Avadanlığın göz sayısı (önden arkaya) ve ilaç atanmış gözler.
  final int compartmentCount;
  final Set<int> filledCompartments;

  /// Rafın arıza/bakım durumu — normal gözlerle aynı renk diliyle gösterilir.
  final CabinWorkingStatus status;
  final int stepNo;

  /// Avadanlığın atamaları — tek gözlü avadanlıkta en fazla bir; gözlere
  /// bölünmüş avadanlıkta göz başına bir; Açık Raf'ta birden çok ilaç olabilir.
  final List<MedicineAssignment> assignments;
  final bool isOpenShelf;
  final bool isSelected;
  final VoidCallback? onTap;

  /// Hücrede gösterilecek metin: tek ilaçta adı, birden çoksa ilaç sayısı.
  String _label(BuildContext context) {
    final named = assignments.where((a) => a.medicine != null).toList();
    if (compartmentCount > 1) {
      if (named.length == 1) return named.single.medicine!.name.toString();
      return context.l10n.cabinOperation_trayCompartmentFill('${filledCompartments.length}', '$compartmentCount');
    }
    if (named.isEmpty) return context.l10n.drawerStatus_empty;
    if (named.length == 1) return named.single.medicine!.name.toString();
    return context.l10n.cabinOperation_openShelfMedicineCount(named.length);
  }

  @override
  Widget build(BuildContext context) {
    final isEmpty = !assignments.any((a) => a.medicine != null);
    // Normal gözlerle aynı durum dili: seçili > arızalı/bakımda > dolu > boş.
    final isFaulty = status != CabinWorkingStatus.working;
    final state = isSelected
        ? _CellState.selected
        : isFaulty
        ? _CellState.faulty
        : (isEmpty ? _CellState.empty : _CellState.assigned);
    final named = assignments.where((a) => a.medicine != null).toList();
    final level = named.length == 1 ? assignmentStockLevel(named.single) : null;
    final label = isOpenShelf
        ? '${context.l10n.cabinDesign_serum_traySizeOpenShelfLabel} · ${_label(context)}'
        : 'A-$stepNo';
    return Tooltip(
      message: _label(context),
      waitDuration: const Duration(milliseconds: 600),
      child: _Cell(
        label: label,
        state: state,
        level: level,
        onTap: onTap,
        trailing: compartmentCount > 1 && state != _CellState.faulty
            ? _CompartmentStrip(
                count: compartmentCount,
                filled: filledCompartments,
                color: state == _CellState.selected ? Colors.white : MedColors.blue,
              )
            : null,
      ),
    );
  }
}

/// [#309] Gözlere bölünmüş avadanlığın göz şeridi: önden (sol) arkaya her
/// göz bir çubuk; ilaç atanmış gözler dolu.
class _CompartmentStrip extends StatelessWidget {
  const _CompartmentStrip({required this.count, required this.filled, this.color});

  final int count;
  final Set<int> filled;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? MedColors.blue;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 2,
      children: [
        for (var no = 1; no <= count; no++)
          Container(
            width: 5,
            height: 10,
            decoration: BoxDecoration(
              color: filled.contains(no) ? c : Colors.transparent,
              border: Border.all(color: c.withAlpha(160)),
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
      ],
    );
  }
}
