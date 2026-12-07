import 'package:flutter/material.dart';
import 'package:pharmed_manager/core/core.dart';

/// [#418] Mobil kabinin salt-okunur genel bakış paneli.
///
/// Master paneldeki ([CabinAssignmentMiniPanel]) karşılığı; farkları:
/// - Mobil çekmecelerin tek tipi olduğu ve adı olmadığı için çekmece başlığı
///   yoktur; çekmeceler yalnızca çerçeveyle ayrılır.
/// - Çekmece, gerçek satır × göz yapısıyla çizilir (`drawCabinMobile`; sıralama
///   mapper'da yapılır).
/// - Gözde ilaç adı yerine atanan hastanın baş harfleri yazar (bir göz = bir
///   hasta); tam ad tooltip'te. Yatakta hasta yoksa atanmış oda/yatak yazar.
class MobileCabinMiniPanel extends StatelessWidget {
  const MobileCabinMiniPanel({
    super.key,
    required this.slots,
    required this.assignments,
    required this.onCellTap,
    this.slotStatus = const {},
    this.selectedCellId,
  });

  final List<MobileDrawerSlot> slots;
  final List<BedAssignment> assignments;

  /// Çekmece (slot) id → arıza durumu. Yoksa çalışıyor kabul edilir.
  final Map<int, CabinWorkingStatus> slotStatus;
  final int? selectedCellId;

  /// isEmpty=true → hasta atanmamış göze tıklandı.
  final void Function(MobileDrawerCell cell, {required bool isEmpty}) onCellTap;

  Map<int, BedAssignment> get _assignmentByCellId => {
    for (final a in assignments)
      if (a.cellId != null) a.cellId!: a,
  };

  @override
  Widget build(BuildContext context) {
    final byCell = _assignmentByCellId;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: MedColors.border),
        color: MedColors.surface,
        borderRadius: MedRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: MedSpacing.insetLg,
            child: Text(context.l10n.cabinOverview_panelTitle, style: MedTextStyles.titleSm()),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              padding: MedSpacing.insetLg,
              itemCount: slots.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final slot = slots[index];
                return _MobileMiniDrawer(
                  slot: slot,
                  status: slotStatus[slot.id] ?? CabinWorkingStatus.working,
                  assignmentByCellId: byCell,
                  selectedCellId: selectedCellId,
                  onCellTap: onCellTap,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileMiniDrawer extends StatelessWidget {
  const _MobileMiniDrawer({
    required this.slot,
    required this.status,
    required this.assignmentByCellId,
    required this.selectedCellId,
    required this.onCellTap,
  });

  final MobileDrawerSlot slot;
  final CabinWorkingStatus status;
  final Map<int, BedAssignment> assignmentByCellId;
  final int? selectedCellId;
  final void Function(MobileDrawerCell cell, {required bool isEmpty}) onCellTap;

  static const double _cellHeight = 48;
  static const double _spacing = 4;

  @override
  Widget build(BuildContext context) {
    final isFaulty = status != CabinWorkingStatus.working;

    // Başlık yok: çekmeceyi çevreleyen çerçeve ayırıcı görevi görür.
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isFaulty ? status.color.withAlpha(20) : MedColors.bg,
        border: Border.all(color: isFaulty ? status.color : MedColors.border),
        borderRadius: MedRadius.mdAll,
      ),
      child: Column(
        spacing: _spacing,
        children: [
          for (final row in slot.units)
            Row(
              spacing: _spacing,
              children: [
                for (final cell in row.cells)
                  Expanded(
                    child: _MobileMiniCell(
                      height: _cellHeight,
                      cell: cell,
                      assignment: assignmentByCellId[cell.id],
                      isSelected: cell.id == selectedCellId,
                      faultStatus: isFaulty ? status : null,
                      onTap: onCellTap,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _MobileMiniCell extends StatelessWidget {
  const _MobileMiniCell({
    required this.height,
    required this.cell,
    required this.assignment,
    required this.isSelected,
    required this.faultStatus,
    required this.onTap,
  });

  final double height;
  final MobileDrawerCell cell;
  final BedAssignment? assignment;
  final bool isSelected;
  final CabinWorkingStatus? faultStatus;
  final void Function(MobileDrawerCell cell, {required bool isEmpty}) onTap;

  @override
  Widget build(BuildContext context) {
    final patient = assignment?.hospitalization?.patient;
    final room = assignment?.bed?.room?.name;
    final bed = assignment?.bed?.name;
    // Atama var ama yatış/hasta bilgisi eksikse yine dolu sayılır.
    final bool isEmpty = assignment == null;
    final fault = faultStatus;

    // Renkler master paneldeki _MiniCell ile aynı mantıkta.
    final Color bg = fault != null
        ? fault.color.withAlpha(30)
        : isSelected
        ? MedColors.blue
        : isEmpty
        ? MedColors.surface
        : MedColors.blueLight;
    final Color border = fault != null
        ? fault.color
        : isSelected || !isEmpty
        ? MedColors.blue
        : MedColors.border;
    final Color textColor = fault != null
        ? fault.color
        : isSelected
        ? Colors.white
        : isEmpty
        ? MedColors.text3
        : MedColors.text;

    // Hasta yoksa (yatak boş) gözde atanmış oda/yatak gösterilir; o da yoksa '?'.
    final String label;
    if (isEmpty) {
      label = '–';
    } else if (patient != null) {
      label = patient.initials;
    } else if (room != null || bed != null) {
      label = [?room, ?bed].join('\n');
    } else {
      label = '?';
    }
    final tooltip = isEmpty ? context.l10n.drawerStatus_empty : [?patient?.fullName, ?room, ?bed].join(' · ');

    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 300),
      child: MouseRegion(
        cursor: fault == null ? SystemMouseCursors.click : MouseCursor.defer,
        child: GestureDetector(
          onTap: fault != null ? null : () => onTap(cell, isEmpty: isEmpty),
          child: Container(
            height: height,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: bg,
              border: Border.all(color: border),
              borderRadius: MedRadius.smAll,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: patient == null ? 2 : 1,
                textAlign: TextAlign.center,
                style: MedTextStyles.monoSm(
                  color: textColor,
                ).copyWith(fontWeight: patient == null ? FontWeight.w500 : FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
