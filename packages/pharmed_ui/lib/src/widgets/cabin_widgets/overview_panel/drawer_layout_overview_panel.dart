part of 'overview_panel.dart';

// [SWREQ-UI-CABINOVERVIEW-002] [IEC 62304 §5.5]
//
// Bir DrawerQueueItem'ın (aktif çekmece/göz) fiziksel konumunu ve o anki
// doldurma/alım durumunu şematik bir grid olarak çizen panel — kübik
// (4 sütunlu göz grid'i, opsiyonel birleşik iade gözü) ve birim doz
// (derinlik/step bazlı grid) ve serum (3 raf, avadanlıklar soldan sağa)
// olmak üzere üç farklı çizim moduna sahiptir.
//
// Önceden CabinOverviewExecutionPanel'in İÇİNDE (_LocationSection) yaşıyordu
// — bağımsız bir widget'a çıkarıldı ki tek bir aktif item'ın konum rehberi,
// üstteki satır listesine (hangi çekmecelerin kuyrukta olduğu) bağımlı
// olmadan, farklı bağlamlarda (örn. çoklu kabin şeridinin altında) tek
// başına kullanılabilsin.
//
// Sınıf: Class B

// Aktif çekmecenin/gözün göz grid'ini (kübik) ya da derinlik grid'ini
// (birim doz) çizer. Artık TEK BAŞINA görüneceği için önceki versiyondan
// daha kompakt: küçük hücreler, legend yok (renk anlamı diğer panellerle
// zaten tutarlı: mavi=aktif, yeşil=tamam, gri=boş).
class DrawerLayoutOverviewPanel extends StatelessWidget {
  const DrawerLayoutOverviewPanel({super.key, required this.item, this.embedded = false});

  /// true → dış çerçeve çizilmez; çağıran kendi kartına yerleştirir (M04
  /// "Çekmece detayı" kartı).
  final bool embedded;

  final DrawerQueueItem item;

  static const double _spacing = 4;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: embedded ? const EdgeInsets.all(12) : MedSpacing.insetXl,
      decoration: embedded
          ? BoxDecoration(
              color: MedColors.surface2,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: MedColors.border2),
            )
          : MedDecoration.panelDecoration.copyWith(border: Border.all(color: MedColors.border)),
      // Expanded/SizedBox olmadan Container kendi içeriğine göre büzülür —
      // grid'in mevcut alanı DOLDURMASI için sınırlı bir yükseklik/genişlik
      // vermemiz gerekiyor. Bu widget'ı çağıran taraf zaten Expanded içine
      // koyuyorsa (execution view'daki flex:3 gibi) bu SizedBox.expand
      // o kısıtı aşağı, LayoutBuilder'a taşıyor.
      child: SizedBox.expand(
        child: item.isSerum
            ? _serumShelves(context)
            : item.isKubik
            ? _kubikGrid(context)
            : _unitDoseGrid(context),
      ),
    );
  }

  /// Serum: yalnızca işlem yapılan raf — avadanlıklar kapladıkları alan
  /// oranında, SOLDAN SAĞA (ilk avadanlık en solda — port 1, #436), seçim
  /// paneliyle aynı. Boş alan sağda kalır.
  /// Aktif avadanlık yoksa (geçiş anı) son tamamlananın rafı gösterilir.
  Widget _serumShelves(BuildContext context) {
    final shelves = item.group.serumShelves ?? SerumShelfLayout.emptyShelves();
    // Atamalar avadanlığa ya da gözüne (#309) bağlı olabilir.
    bool contains(SerumShelfLayout shelf, Set<int> ids) => shelf.trays.any((t) => t.cellIds.any(ids.contains));

    final shelf =
        shelves.firstWhereOrNull((s) => contains(s, item.activeSerumCellIds)) ??
        shelves.lastWhereOrNull((s) => contains(s, item.completedSerumCellIds)) ??
        shelves.first;

    return Row(
      children: [
        SizedBox(
          width: 18,
          child: Text('${shelf.orderNo}', style: MedTextStyles.monoXs(color: MedColors.text3)),
        ),
        const SizedBox(width: 6),
        Expanded(child: _serumShelfRow(shelf)),
      ],
    );
  }

  Widget _serumShelfRow(SerumShelfLayout shelf) {
    return Row(
      spacing: _spacing,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final tray in shelf.trays)
          Expanded(
            flex: tray.size.areaSize,
            child: _SerumTrayCell(
              tray: tray,
              activeCellIds: item.activeSerumCellIds,
              completedCellIds: item.completedSerumCellIds,
            ),
          ),
        if (shelf.remainingArea > 0)
          Expanded(
            flex: shelf.remainingArea,
            child: Container(
              decoration: BoxDecoration(
                color: MedColors.surface2,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
      ],
    );
  }

  Widget _kubikGrid(BuildContext context) {
    // #275: sütun = sıra kartı (16 göz → 4, 20 göz → 5; iade kutulu → 4).
    final columnCount = kubikGroupColumnCount(item.group);

    // Seçim paneliyle AYNI görsel sıra — ham unit sırası fiziksel düzenle
    // eşleşmiyor (bkz. CabinOverviewSelectionPanel / kübik transpozisyon).
    final visualUnits = kubikUnitsInVisualOrder(item.units, columnCount: columnCount);

    // İade çekmecesinde son sütun fiziksel olarak tek kutu — tek tek
    // çizilmez, tek bir blok olarak gösterilir.
    final isReturnDrawer = item.group.isReturnDrawer;
    final normalColumnCount = isReturnDrawer ? columnCount - 1 : columnCount;

    // Her görsel hücre için item.units'teki HAM indeks — aktif/tamamlanan
    // işaretleri bu indekslere göre tutuluyor.
    final normalIndices = <int>[
      for (var i = 0; i < visualUnits.length; i++)
        if (!isReturnDrawer || i % columnCount != columnCount - 1) item.units.indexOf(visualUnits[i]),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final rowCount = (visualUnits.length / columnCount).ceil();
        final cellHeight = rowCount > 0
            ? (constraints.maxHeight - _spacing * (rowCount - 1)) / rowCount
            : constraints.maxHeight;

        final grid = GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: normalColumnCount,
            crossAxisSpacing: _spacing,
            mainAxisSpacing: _spacing,
            mainAxisExtent: cellHeight,
          ),
          itemCount: normalIndices.length,
          itemBuilder: (context, i) {
            final rawIndex = normalIndices[i];
            return _Cell(
              isCompleted: item.completedTargetIndexes.contains(rawIndex),
              isActive: item.activeTargetIndex == rawIndex,
            );
          },
        );

        if (!isReturnDrawer) return grid;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: normalColumnCount, child: grid),
            const SizedBox(width: _spacing),
            Expanded(
              child: _ReturnBlock(
                isActive: item.isReturnDrawerTarget && item.status == DrawerQueueStatus.active,
                isCompleted: item.isReturnDrawerTarget && item.status == DrawerQueueStatus.completed,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _unitDoseGrid(BuildContext context) {
    final unitCount = item.units.length;
    final steps = item.numberOfSteps > 0 ? item.numberOfSteps : 1;

    final grid = List.generate(steps, (_) => List<_CellState>.filled(unitCount, _CellState.idle, growable: false));

    final hasPreciseData = item.completedCells.isNotEmpty || item.activeStepNo != null || item.activeCells.isNotEmpty;

    for (final (unitIdx, stepNo) in item.completedCells) {
      final r = steps - stepNo;
      if (r >= 0 && r < steps && unitIdx >= 0 && unitIdx < unitCount) {
        grid[r][unitIdx] = _CellState.completed;
      }
    }

    if (!hasPreciseData) {
      for (final unitIdx in item.completedTargetIndexes) {
        if (unitIdx < 0 || unitIdx >= unitCount) continue;
        for (final row in grid) {
          row[unitIdx] = _CellState.completed;
        }
      }
    }

    if (item.activeCells.isNotEmpty) {
      for (final (unitIdx, stepNo) in item.activeCells) {
        final r = steps - stepNo;
        if (r >= 0 && r < steps && unitIdx >= 0 && unitIdx < unitCount) {
          grid[r][unitIdx] = _CellState.active;
        }
      }
    } else {
      final activeUnit = item.activeTargetIndex;
      if (activeUnit != null && activeUnit >= 0 && activeUnit < unitCount) {
        if (item.activeStepNo != null) {
          final r = steps - item.activeStepNo!;
          if (r >= 0 && r < steps) grid[r][activeUnit] = _CellState.active;
        } else {
          for (final row in grid) {
            row[activeUnit] = _CellState.active;
          }
        }
      }
    }

    return Column(
      // mainAxisSize: min KALDIRILDI — Column artık SizedBox.expand'in
      // verdiği tüm yüksekliği dolduruyor, Expanded'lar bu alanı satırlar
      // arasında eşit bölüşüyor.
      children: [
        for (var r = 0; r < steps; r++) ...[
          if (r > 0) const SizedBox(height: _spacing),
          Expanded(
            child: Row(
              children: [
                SizedBox(
                  width: 18,
                  child: Text('${steps - r}', style: MedTextStyles.monoXs(color: MedColors.text3)),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Row(
                    children: [
                      for (var c = 0; c < unitCount; c++) ...[
                        if (c > 0) const SizedBox(width: _spacing),
                        Expanded(
                          child: _Cell(
                            isCompleted: grid[r][c] == _CellState.completed,
                            isActive: grid[r][c] == _CellState.active,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

enum _CellState { idle, active, completed }

/// Yürütme görselinde serum avadanlığı. Gözlere bölünmüş avadanlıkta
/// (#309) gözler avadanlığın içinde bölüm bölüm çizilir: en arka göz üstte,
/// 1. göz (en ön) altta. İşlem yapılan göz mavi, tamamlanan yeşil.
class _SerumTrayCell extends StatelessWidget {
  const _SerumTrayCell({required this.tray, required this.activeCellIds, required this.completedCellIds});

  final SerumTray tray;
  final Set<int> activeCellIds;
  final Set<int> completedCellIds;

  @override
  Widget build(BuildContext context) {
    final ids = tray.cellIds;
    final isActive = ids.any(activeCellIds.contains);
    final isCompleted = !isActive && ids.any(completedCellIds.contains);
    if (!tray.hasCompartments) return _Cell(isCompleted: isCompleted, isActive: isActive);

    final border = isActive
        ? MedColors.blue
        : isCompleted
        ? MedColors.green
        : MedColors.border;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: MedColors.surface,
        border: Border.all(color: border, width: isActive ? 2 : 1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        spacing: 3,
        children: [
          for (final no in tray.compartmentNos.toList().reversed)
            Expanded(child: _compartment(no, tray.cellIdOf(no))),
        ],
      ),
    );
  }

  Widget _compartment(int no, int? cellId) {
    final active = cellId != null && activeCellIds.contains(cellId);
    final done = !active && cellId != null && completedCellIds.contains(cellId);
    final (Color bg, Color border, Color text) = active
        ? (MedColors.blue, MedColors.blue, Colors.white)
        : done
        ? (MedColors.greenLight, MedColors.green, MedColors.green)
        : (MedColors.surface2, MedColors.border2, MedColors.text4);
    return Container(
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(5),
      ),
      child: done
          ? Icon(PhosphorIcons.check(PhosphorIconsStyle.bold), size: 12, color: text)
          : Text('$no', style: MedTextStyles.monoXs(color: text).copyWith(fontWeight: active ? FontWeight.w700 : null)),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.isCompleted, required this.isActive});
  final bool isCompleted;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border) = isCompleted
        ? (MedColors.greenLight, MedColors.green)
        : isActive
        ? (MedColors.blueLight, MedColors.blue)
        : (MedColors.surface, MedColors.border);

    return SizedBox.expand(
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: border, width: isActive ? 2 : 1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: isCompleted
            ? Center(child: Icon(PhosphorIcons.check(PhosphorIconsStyle.bold), size: 12, color: MedColors.green))
            : null,
      ),
    );
  }
}

/// İade çekmecesinin birleşik son sütunu — fiziksel olarak tek kutu.
class _ReturnBlock extends StatelessWidget {
  const _ReturnBlock({required this.isActive, required this.isCompleted});

  final bool isActive;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border, Color text) = isCompleted
        ? (MedColors.greenLight, MedColors.green, MedColors.green)
        : isActive
        ? (MedColors.blueLight, MedColors.blue, MedColors.blue)
        : (MedColors.amberLight, MedColors.amber, MedColors.amberText);

    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border, width: isActive ? 2 : 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        context.l10n.cabinDesign_returnBadge,
        style: MedTextStyles.monoXs(color: text),
        textAlign: TextAlign.center,
      ),
    );
  }
}
