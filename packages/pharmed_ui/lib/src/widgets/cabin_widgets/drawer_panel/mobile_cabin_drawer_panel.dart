// [SWREQ-UI-CAB-007]
// Mobil kabin işlemleri ekranının orta paneli.
// Seçili MobileSlotVisual'ın rowColumns grid'ini gösterir.
//
// Her hücre tıklanabilir — tıklamada (slotId, rowIndex, colIndex) üretilir.
// Göz içeriği assignmentByCoord listesinden gelir (yatak + hasta).
// Arıza modunda slot.workingStatus'e göre tüm gözler renklendirilir.
//
// Görsel kaynak: Claude Design B01 ("Ç2 · gözler" kartı).
//
// Sınıf: Class B

part of 'drawer_panel.dart';

// Hücre koordinatı — (slotId, rowIndex, colIndex)
typedef MobileCellCoord = (int slotId, int rowIndex, int colIndex);

class MobileCabinDrawerPanel extends StatelessWidget {
  const MobileCabinDrawerPanel({
    super.key,
    required this.mode,
    this.slot,
    this.assignmentByCoord = const {},
    this.selectedCell,
    this.onCellTap,
    this.drawerNo,
    this.subtitle,
    this.cellBadgeOf,
  });

  final CabinOperationMode mode;
  final MobileSlotVisual? slot;
  final Map<MobileCellCoord, BedAssignment> assignmentByCoord;
  final MobileCellCoord? selectedCell;
  final void Function(MobileCellCoord coord)? onCellTap;

  /// Çekmecenin sırası (1'den başlar) — başlıkta "Ç2 · gözler".
  final int? drawerNo;

  /// Başlık altı açıklama — verilmezse "Gözlere dokunun veya sağdan hasta seçin".
  final String? subtitle;

  /// Gözün sağ üstündeki küçük rozet (örn. "3 ilaç").
  final String? Function(MobileCellCoord coord)? cellBadgeOf;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = slot;
    final drawerCode = drawerNo == null ? null : l10n.mobileCabin_drawerCode('$drawerNo');

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            drawerCode == null ? l10n.mobileCabin_cellsTitlePlain : l10n.mobileCabin_cellsTitle(drawerCode),
            style: const TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: MedColors.text,
            ),
          ),
          Text(
            subtitle ?? l10n.mobileCabin_cellsSubtitle,
            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: s == null
                ? CabinDrawerEmptyState(subtitle: l10n.cabin_mobileGridPlaceholder)
                : _MobileDrawerBody(
                    slot: s,
                    mode: mode,
                    assignmentByCoord: assignmentByCoord,
                    selectedCell: selectedCell,
                    onCellTap: onCellTap,
                    cellBadgeOf: cellBadgeOf,
                  ),
          ),
          if (s != null && drawerCode != null) ...[
            const SizedBox(height: 10),
            Text(
              l10n.mobileCabin_drawerFooter(drawerCode),
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 11, letterSpacing: 1.2, color: MedColors.text3),
            ),
          ],
        ],
      ),
    );
  }
}

class _MobileDrawerBody extends StatelessWidget {
  const _MobileDrawerBody({
    required this.slot,
    required this.mode,
    required this.assignmentByCoord,
    this.selectedCell,
    this.onCellTap,
    this.cellBadgeOf,
  });

  final MobileSlotVisual slot;
  final CabinOperationMode mode;
  final Map<MobileCellCoord, BedAssignment> assignmentByCoord;
  final MobileCellCoord? selectedCell;
  final void Function(MobileCellCoord coord)? onCellTap;
  final String? Function(MobileCellCoord coord)? cellBadgeOf;

  // slot.workingStatus'ten fault durumu türet
  CabinCellStatus? get _faultStatus => switch (slot.workingStatus) {
    CabinWorkingStatus.faulty => CabinCellStatus.fault,
    CabinWorkingStatus.maintenance => CabinCellStatus.maintenance,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final faultStatus = _faultStatus;
    // Gözler satır satır G1..Gn numaralanır.
    int cellNoOf(int row, int col) => slot.rowColumns.take(row).fold(0, (a, b) => a + b) + col + 1;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: MedColors.surface2,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MedColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 8.0;
          final rows = slot.rowColumns.length;
          // Satırlar alanı doldurur; çok satırda en az 110 px, kaydırılır.
          final fit = rows == 0 ? 0.0 : (constraints.maxHeight - gap * (rows - 1)) / rows;
          final rowHeight = fit < 110 ? 110.0 : fit;
          return SingleChildScrollView(
            physics: fit < 110 ? null : const NeverScrollableScrollPhysics(),
            child: Column(
              children: [
                for (int rowIdx = 0; rowIdx < rows; rowIdx++) ...[
                  if (rowIdx > 0) const SizedBox(height: gap),
                  SizedBox(
                    height: rowHeight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (int colIdx = 0; colIdx < slot.rowColumns[rowIdx]; colIdx++) ...[
                          if (colIdx > 0) const SizedBox(width: gap),
                          Expanded(
                            child: Builder(
                              builder: (context) {
                                final coord = (slot.slotId, rowIdx, colIdx);
                                return _MobileCabinCell(
                                  cellNo: cellNoOf(rowIdx, colIdx),
                                  isSelected: selectedCell == coord,
                                  assignment: assignmentByCoord[coord],
                                  faultStatus: faultStatus,
                                  badge: cellBadgeOf?.call(coord),
                                  onTap: faultStatus != null || onCellTap == null ? null : () => onCellTap!(coord),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MobileCabinCell extends StatelessWidget {
  const _MobileCabinCell({
    required this.cellNo,
    required this.isSelected,
    this.assignment,
    this.faultStatus,
    this.badge,
    this.onTap,
  });

  final int cellNo;
  final bool isSelected;
  final BedAssignment? assignment;
  final CabinCellStatus? faultStatus;
  final String? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final code = l10n.mobileCabin_cellCode('$cellNo');
    final fault = faultStatus;

    if (fault != null) {
      final isMaintenance = fault == CabinCellStatus.maintenance;
      final color = isMaintenance ? MedColors.amberText : MedColors.red;
      return Container(
        decoration: BoxDecoration(
          color: isMaintenance ? MedColors.amberLight : MedColors.redLight,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            Icon(isMaintenance ? PhosphorIcons.warningCircle() : PhosphorIcons.wrench(), size: 22, color: color),
            Text(
              '$code · ${isMaintenance ? l10n.cabin_legendAssignMaintenance : l10n.cabin_legendAssignFault}',
              style: TextStyle(fontFamily: MedFonts.sans, fontSize: 13, fontWeight: FontWeight.w600, color: color),
            ),
          ],
        ),
      );
    }

    final a = assignment;
    if (a == null) {
      return GestureDetector(
        onTap: onTap,
        child: CustomPaint(
          // Kesikli çizgi önde: zeminin köşeleri çizgiyi kesmez.
          foregroundPainter: _DashedBorderPainter(color: isSelected ? MedColors.blue : MedColors.text4),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? MedColors.blueLight : MedColors.surface2,
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(8),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Text(code, style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: MedColors.text3)),
                Text(
                  l10n.mobileCabin_cellUnassigned,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text2,
                  ),
                ),
                Text(
                  l10n.mobileCabin_cellUnassignedHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text3),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final patient = a.hospitalization?.patient;
    return Material(
      color: isSelected ? MedColors.blueLight : MedColors.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
          ),
          foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: isSelected ? MedColors.blue : MedColors.border, width: isSelected ? 2 : 1)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: 6,
                children: [
                  Text(code, style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: MedColors.blue)),
                  Icon(PhosphorIcons.bed(), size: 14, color: MedColors.text3),
                  Expanded(
                    child: Text(
                      a.bed?.name ?? '—',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: MedColors.text2),
                    ),
                  ),
                  if (badge case final text?)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(6)),
                      child: Text(
                        text,
                        style: const TextStyle(
                          fontFamily: MedFonts.sans,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: MedColors.text2,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                patient?.fullName ?? a.bed?.room?.name ?? '—',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              if (patient?.protocolNo case final protocol?)
                Text(protocol, style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: MedColors.text3)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Boş göz için kesikli çerçeve.
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10)).deflate(0.75));
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + 6), paint);
        distance += 11;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) => oldDelegate.color != color;
}
