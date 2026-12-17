part of 'overview_panel.dart';

// [SWREQ-UI-CABINOVERVIEW-002] [IEC 62304 §5.5]
// DrawerQueueItem'dan çekmece içi görsel model: hangi göz/hücre/avadanlık
// aktif, hangisi tamamlandı. Hem "Çekmece detayı" (büyük) hem "Konum"
// listesindeki mini çekmece kartları bu modeli çizer — iki görünüm aynı
// kurala bakar (Claude Design M04–M06).
//
// Sınıf: Class B

enum _QCell { idle, active, completed }

/// Çekmecenin kısa kodu: kübikte adres, diğerlerinde sıra numarası ("Ç3").
String drawerGroupCode(BuildContext context, DrawerGroup group) {
  final slot = group.slot;
  final Object? no = group.isKubik
      ? (int.tryParse(slot.address ?? '') ?? slot.address ?? slot.orderNumber)
      : (slot.orderNumber ?? int.tryParse(slot.address ?? '') ?? slot.address);
  return context.l10n.drawerDetail_drawerCode('${no ?? '?'}');
}

String _kubikLabel(DrawerUnit unit) {
  final row = unit.orderNo;
  final letter = row == null || row < 1 ? '?' : String.fromCharCode(64 + row);
  return '$letter${unit.compartmentNo ?? '?'}';
}

/// Kübik: görsel sıradaki satırlar (üstte en büyük harf), iade kutusu ayrı.
class _KubikModel {
  _KubikModel(DrawerQueueItem item) {
    final columnCount = kubikGroupColumnCount(item.group);
    final visual = kubikUnitsInVisualOrder(item.units, columnCount: columnCount);
    isReturnDrawer = item.group.isReturnDrawer;
    final normalColumns = isReturnDrawer ? columnCount - 1 : columnCount;
    for (var start = 0; start < visual.length; start += columnCount) {
      final rowUnits = visual.skip(start).take(columnCount).toList();
      final cells = <(String, _QCell)>[];
      for (var c = 0; c < rowUnits.length && c < normalColumns; c++) {
        final raw = item.units.indexOf(rowUnits[c]);
        final state = item.activeTargetIndex == raw
            ? _QCell.active
            : item.completedTargetIndexes.contains(raw)
            ? _QCell.completed
            : _QCell.idle;
        cells.add((_kubikLabel(rowUnits[c]), state));
      }
      rows.add(cells);
      final first = rowUnits.firstOrNull;
      rowLetters.add(first == null ? '' : _kubikLabel(first).replaceAll(RegExp(r'[0-9?]'), ''));
    }
    final last = visual.skip(rows.isEmpty ? 0 : (rows.length - 1) * columnCount).take(normalColumns);
    columnNumbers = [for (final u in last) '${u.compartmentNo ?? ''}'];
    returnState = !item.isReturnDrawerTarget
        ? _QCell.idle
        : item.status == DrawerQueueStatus.active
        ? _QCell.active
        : item.status == DrawerQueueStatus.completed
        ? _QCell.completed
        : _QCell.idle;
  }

  final List<List<(String label, _QCell state)>> rows = [];
  final List<String> rowLetters = [];
  late final List<String> columnNumbers;
  late final bool isReturnDrawer;
  late final _QCell returnState;
}

/// Birim doz: sütun = ön göz, satır = derinlik (üstte en derin).
class _UnitDoseModel {
  _UnitDoseModel(DrawerQueueItem item) {
    unitCount = item.units.length;
    steps = item.numberOfSteps > 0 ? item.numberOfSteps : 1;
    grid = List.generate(steps, (_) => List<_QCell>.filled(unitCount, _QCell.idle));
    labels = [for (var i = 0; i < unitCount; i++) '${item.units[i].compartmentNo ?? i + 1}'];

    void mark(int unitIdx, int stepNo, _QCell s) {
      final r = steps - stepNo;
      if (r >= 0 && r < steps && unitIdx >= 0 && unitIdx < unitCount) grid[r][unitIdx] = s;
    }

    final precise = item.completedCells.isNotEmpty || item.activeStepNo != null || item.activeCells.isNotEmpty;
    for (final (u, st) in item.completedCells) {
      mark(u, st, _QCell.completed);
    }
    if (!precise) {
      for (final u in item.completedTargetIndexes) {
        for (var st = 1; st <= steps; st++) {
          mark(u, st, _QCell.completed);
        }
      }
    }
    var depth = 0;
    if (item.activeCells.isNotEmpty) {
      for (final (u, st) in item.activeCells) {
        mark(u, st, _QCell.active);
        activeUnits.add(u);
        if (st > depth) depth = st;
      }
    } else if (item.activeTargetIndex case final u?) {
      activeUnits.add(u);
      if (item.activeStepNo case final st?) {
        mark(u, st, _QCell.active);
        depth = st;
      } else {
        for (var st = 1; st <= steps; st++) {
          mark(u, st, _QCell.active);
        }
        depth = steps;
      }
    }
    // Çekmece en derin aktif hücreye kadar açılır; bilinmiyorsa tamamı.
    openDepth = depth == 0 ? steps : depth;
  }

  late final int unitCount;
  late final int steps;
  late final List<List<_QCell>> grid;
  late final List<String> labels;
  late final int openDepth;
  final Set<int> activeUnits = {};
}

_QCell _serumTrayState(SerumTray tray, DrawerQueueItem item) {
  final ids = tray.cellIds;
  if (ids.any(item.activeSerumCellIds.contains)) return _QCell.active;
  if (ids.any(item.completedSerumCellIds.contains)) return _QCell.completed;
  return _QCell.idle;
}

(Color bg, Color border, Color text) _qColors(_QCell s) => switch (s) {
  _QCell.active => (MedColors.blueLight, MedColors.blue, MedColors.blue),
  _QCell.completed => (MedColors.greenLight, MedColors.green, MedColors.green),
  _QCell.idle => (MedColors.surface, MedColors.border, MedColors.text),
};
