import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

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

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: MedDecoration.panelDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (cabin != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(cabin!.name.toString(), style: MedTextStyles.titleMd()),
                  // İstasyon geneli seçim ekranlarında kabin üstteki şeritten
                  // değiştirilir — buton yalnızca callback verilince çıkar.
                  if (onChangeCabin != null)
                    TextButton.icon(
                      onPressed: onChangeCabin,
                      label: Text(context.l10n.cabinOperation_changeCabinButton),
                      icon: Icon(PhosphorIcons.arrowLeft()),
                    )
                  else
                    const SizedBox(height: 40),
                ],
              ),
            ),
          Expanded(
            child: ListView.separated(
              itemCount: groups.length,
              separatorBuilder: (BuildContext context, int index) {
                return Divider(height: 2, thickness: 1, color: MedColors.border);
              },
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
      ),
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

  static const double _cellHeight = 100;
  static const double _spacing = 4;
  static const int _crossAxisCount = 4;

  /// Çekmece başlığı. Birim doz çekmecede derinlik (arkaya doğru bölme)
  /// sayısı eklenir: "Birim Doz Çekmece (12 göz)". Yan yana dizilen gözler
  /// zaten grid'de görünür; derinlik ise `drawerConfig.numberOfSteps`'tir.
  String _drawerTitle(BuildContext context) {
    final steps = group.slot.drawerConfig?.numberOfSteps ?? 0;
    if (group.isSerum || group.isKubik || steps <= 0) return group.name;
    return '${group.name} (${context.l10n.cabin_cellCount(steps)})';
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

    Widget container(int index, DrawerUnit unit) {
      final assignment = _assignmentByUnitId[unit.id];
      final medicine = assignment?.medicine;
      final label = medicine != null ? medicine.name.toString() : context.l10n.drawerStatus_empty;
      final bool isEmpty = medicine == null;
      final bool isSelected = unit.id != null && selectedUnitIds.contains(unit.id);
      final status = unit.workingStatus;
      final bool isFaulty = status != CabinWorkingStatus.working;

      // Seçili göz her durumda seçili görünür (arıza ekranında arızalı göz seçilebilir).
      final Color cellcolor = isSelected
          ? MedColors.blue
          : isFaulty
          ? status.color.withAlpha(30)
          : isEmpty
          ? MedColors.surface3
          : MedColors.blueLight;
      final Color? textColor = isSelected
          ? Colors.white
          : isFaulty
          ? status.color
          : isEmpty
          ? null
          : MedColors.text;
      final Color borderColor = isSelected
          ? Colors.transparent
          : isFaulty
          ? status.color
          : isEmpty
          ? MedColors.border
          : MedColors.blue;

      return GestureDetector(
        onTap: ((isFaulty && !allowFaultyTap) || cellTap == null) ? null : () => cellTap(unit),
        child: Container(
          height: _cellHeight,
          padding: MedSpacing.insetMd,
          decoration: BoxDecoration(
            color: cellcolor,
            borderRadius: MedRadius.smAll,
            border: Border.all(width: 2, color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('G-${index + 1}', style: MedTextStyles.monoSm(color: textColor)),
                  if (isSelected)
                    Icon(PhosphorIcons.checkCircle(), size: 16, color: textColor)
                  else if (isFaulty)
                    Icon(PhosphorIcons.wrench(), size: 16, color: textColor),
                ],
              ),
              Text(
                label,
                style: MedTextStyles.monoSm(color: textColor).copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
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

    final drawer = Container(
      padding: MedSpacing.insetLg,
      child: Column(
        spacing: 4.0,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            // opaque: başlık satırının boş alanına basmak da çekmeceyi seçer.
            behavior: HitTestBehavior.opaque,
            onTap: onDrawerTap != null ? () => onDrawerTap!(group) : null,
            child: SizedBox(
              height: 40,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_drawerTitle(context), style: MedTextStyles.titleSm()),
                  if (onDrawerTap != null)
                    Icon(
                      isDrawerFullySelected ? PhosphorIconsFill.checkCircle : PhosphorIcons.circle(),
                      size: 26,
                      color: isDrawerFullySelected ? MedColors.blue : MedColors.text3,
                    ),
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
                  mainAxisExtent: _cellHeight,
                ),
                itemCount: normalUnits.length,
                itemBuilder: (context, index) => container(index, normalUnits.elementAt(index)),
              );

              if (!isReturnDrawer) return normalGrid;

              final rowCount = (group.compartmentCount / cols).ceil();
              final gridHeight = rowCount * _cellHeight + (rowCount - 1) * _spacing;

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

  static const double _shelfHeight = 72;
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
        for (final shelf in shelves) SizedBox(height: _shelfHeight, child: _shelfRow(context, shelf, byCellId)),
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
        child: Text(context.l10n.cabinOperation_serumShelfNoTrays, style: MedTextStyles.bodySm(color: MedColors.text4)),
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

    // Normal gözlerle aynı renk mantığı: seçili > arızalı/bakımda > dolu > boş.
    final isFaulty = status != CabinWorkingStatus.working;
    final Color cellColor = isSelected
        ? MedColors.blue
        : isFaulty
        ? status.color.withAlpha(30)
        : (isEmpty ? MedColors.surface3 : MedColors.blueLight);
    final Color? textColor = isSelected
        ? Colors.white
        : isFaulty
        ? status.color
        : (isEmpty ? null : MedColors.text);
    final Color borderColor = isSelected
        ? Colors.transparent
        : isFaulty
        ? status.color
        : (isEmpty ? MedColors.border : MedColors.blue);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: MedSpacing.insetSm,
        decoration: BoxDecoration(
          color: cellColor,
          borderRadius: MedRadius.smAll,
          border: Border.all(width: 2, color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isOpenShelf ? context.l10n.cabinDesign_serum_traySizeOpenShelfLabel : 'A-$stepNo',
                  style: MedTextStyles.monoSm(color: textColor),
                ),
                if (isSelected)
                  Icon(PhosphorIcons.checkCircle(), size: 14, color: textColor)
                else if (isFaulty)
                  Icon(PhosphorIcons.wrench(), size: 14, color: textColor)
                else if (compartmentCount > 1)
                  _CompartmentStrip(count: compartmentCount, filled: filledCompartments, color: textColor),
              ],
            ),
            Text(
              _label(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: MedTextStyles.monoSm(color: textColor).copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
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
            height: 12,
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
