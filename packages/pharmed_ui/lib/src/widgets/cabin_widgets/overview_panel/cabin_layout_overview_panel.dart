part of 'overview_panel.dart';

// Aktif kabinin çekmece/bölüm listesini gösterir — her satır bir
// DrawerQueueItem'ın durumunu (dolu/düşük/kritik/boş) ve kuyruktaki
// konumunu taşır. Altta, o an işlem gören çekmecenin/gözün konum
// breadcrumb'ı gösterilir.
class CabinLayoutOverviewPanel extends StatelessWidget {
  const CabinLayoutOverviewPanel({super.key, required this.cabin, required this.items, this.embedded = false});

  /// true → dış çerçeve, başlık ve alttaki konum rehberi çizilmez; çağıran
  /// kendi kartının içine yerleştirir (Claude Design M04 "Konum" kartı).
  final bool embedded;

  final Cabin cabin;
  final List<DrawerQueueItem> items;

  @override
  Widget build(BuildContext context) {
    final activeItem = items.firstWhereOrNull((i) => i.status == DrawerQueueStatus.active);

    if (embedded) return _QueueMiniList(items: items);

    return Container(
      padding: MedSpacing.insetXl,
      decoration: MedDecoration.panelDecoration.copyWith(border: Border.all(color: MedColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(cabin.name ?? '', style: MedTextStyles.titleMd())),
              MedChip(
                label: context.l10n.cabinOverview_workingCabinBadge,
                background: MedColors.blueLight,
                foreground: MedColors.blue,
                size: MedChipSize.md,
                showBorder: false,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    _DrawerRow(item: items[i]),
                    if (i < items.length - 1) const SizedBox(height: 6),
                  ],
                ],
              ),
            ),
          ),
          if (activeItem != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: MedSpacing.insetMd,
              decoration: BoxDecoration(
                color: MedColors.surface2,
                borderRadius: MedRadius.mdAll,
                border: Border.all(color: MedColors.border),
              ),
              child: Row(
                children: [
                  Text(
                    context.l10n.cabinOverview_locationGuideLabel,
                    style: MedTextStyles.monoXs(color: MedColors.text3),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${cabin.name} › ${activeItem.address}',
                      style: MedTextStyles.monoXs(),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DrawerRow extends StatelessWidget {
  const _DrawerRow({required this.item});
  final DrawerQueueItem item;

  @override
  Widget build(BuildContext context) {
    final (Color border, Color bg, Color text) = switch (item.status) {
      DrawerQueueStatus.active => (MedColors.blue, MedColors.blueLight, MedColors.blue),
      DrawerQueueStatus.completed => (MedColors.green, MedColors.greenLight, MedColors.text),
      DrawerQueueStatus.failed => (MedColors.red, MedColors.redLight, MedColors.text),
      DrawerQueueStatus.pending => (MedColors.border, MedColors.surface, MedColors.text),
      DrawerQueueStatus.notInQueue => (MedColors.border, MedColors.surface2, MedColors.text3),
    };

    final Widget trailing = switch (item.status) {
      DrawerQueueStatus.completed => Icon(
        PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
        size: 16,
        color: MedColors.green,
      ),
      DrawerQueueStatus.failed => Icon(PhosphorIcons.xCircle(PhosphorIconsStyle.fill), size: 16, color: MedColors.red),
      DrawerQueueStatus.active => MedChip(
        label: context.l10n.cabinOverview_activeDrawerBadge,
        background: MedColors.blue,
        foreground: Colors.white,
        size: MedChipSize.sm,
        showBorder: false,
      ),
      _ => const SizedBox.shrink(),
    };

    return Container(
      padding: MedSpacing.insetXl,
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border, width: item.status == DrawerQueueStatus.active ? 1.5 : 1),
        borderRadius: MedRadius.mdAll,
      ),
      child: Row(
        children: [
          _MiniDrawerShape(item: item, accentColor: border),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.address, style: MedTextStyles.titleSm(color: text)),
                Text(
                  item.isSerum
                      ? context.l10n.enumCore_cabinTypeSerum
                      : item.isKubik
                      ? context.l10n.cabinOverview_cubicDrawerSubtitle
                      : context.l10n.cabinOverview_unitDoseDrawerSubtitle,
                  style: MedTextStyles.monoXs(color: MedColors.text3),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

/// Satırın solunda, çekmecenin fiziksel tipini şematik olarak özetleyen
/// çok küçük bir görsel — kübikte bir grid, birim dozda göz sayısı kadar
/// yan yana dikdörtgen. DrawerLayoutOverviewPanel'in (aktif göz odaklı,
/// büyük) aksine burada TEK amaç "bu ne tip çekmece, kaç gözü var"
/// bilgisini satır seviyesinde vermek — hangi hücrenin aktif olduğunu
/// göstermez, o bilgi zaten büyük panelde var.
class _MiniDrawerShape extends StatelessWidget {
  const _MiniDrawerShape({required this.item, required this.accentColor});

  final DrawerQueueItem item;
  final Color accentColor;

  static const double _boxSize = 32;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _boxSize,
      height: _boxSize,
      child: item.isSerum
          ? _serumShelves()
          : item.isKubik
          ? _kubikGrid()
          : _unitDoseRow(),
    );
  }

  /// Serum: 3 raf alt alta.
  Widget _serumShelves() {
    return Column(
      spacing: 2,
      children: List.generate(
        SerumShelfLayout.shelfCount,
        (_) => Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: accentColor.withAlpha(60),
              border: Border.all(color: accentColor, width: 0.5),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ),
      ),
    );
  }

  Widget _kubikGrid() {
    final cellCount = item.units.length > 0 ? item.units.length : 16;
    // #275: 16 göz → 4 sütun, 20 göz → 5.
    final columns = item.units.isNotEmpty ? kubikColumnCount(item.units) : 4;
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: cellCount,
      itemBuilder: (context, i) => Container(
        decoration: BoxDecoration(
          color: accentColor.withAlpha(60),
          border: Border.all(color: accentColor, width: 0.5),
          borderRadius: BorderRadius.circular(1),
        ),
      ),
    );
  }

  Widget _unitDoseRow() {
    final unitCount = item.units.isNotEmpty ? item.units.length : 1;
    return Row(
      spacing: 2,
      children: List.generate(
        unitCount,
        (i) => Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: accentColor.withAlpha(60),
              border: Border.all(color: accentColor, width: 0.5),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ),
      ),
    );
  }
}


// ── Konum: mini çekmece kartları (Claude Design M04) ──────────────────────
//
// Kuyruktaki her çekmece, içiyle birlikte küçük bir kart olarak çizilir —
// aktif çekmecede hangi göz açık, hangileri tamamlandı görülür. Liste
// kaydırılabilir; aktif çekmece her değiştiğinde görünür alana getirilir.

class _QueueMiniList extends StatefulWidget {
  const _QueueMiniList({required this.items});

  final List<DrawerQueueItem> items;

  @override
  State<_QueueMiniList> createState() => _QueueMiniListState();
}

class _QueueMiniListState extends State<_QueueMiniList> {
  final _activeKey = GlobalKey();
  int? _scrolledTo;

  int? get _activeId => widget.items.firstWhereOrNull((i) => i.status == DrawerQueueStatus.active)?.cabinDrawerId;

  void _ensureActiveVisible() {
    final id = _activeId;
    if (id == null || id == _scrolledTo) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _activeKey.currentContext;
      if (ctx == null || !mounted) return;
      _scrolledTo = id;
      Scrollable.ensureVisible(ctx, alignment: 0.3, duration: const Duration(milliseconds: 250));
    });
  }

  @override
  Widget build(BuildContext context) {
    _ensureActiveVisible();
    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: widget.items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final item = widget.items[i];
        return _MiniDrawerCard(key: item.status == DrawerQueueStatus.active ? _activeKey : null, item: item);
      },
    );
  }
}

class _MiniDrawerCard extends StatelessWidget {
  const _MiniDrawerCard({super.key, required this.item});

  final DrawerQueueItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = item.status;
    final (Color bg, Color border, Color fg, String label) = switch (status) {
      DrawerQueueStatus.active => (MedColors.blueLight, MedColors.blue, MedColors.blue, l10n.cabinExecution_legendActive),
      DrawerQueueStatus.completed => (MedColors.greenLight, MedColors.green, MedColors.green, l10n.cabinExecution_legendCompleted),
      DrawerQueueStatus.failed => (MedColors.redLight, MedColors.red, MedColors.red, l10n.cabinExecution_legendFailed),
      DrawerQueueStatus.pending => (MedColors.surface, MedColors.blue, MedColors.text2, l10n.cabinExecution_legendPending),
      DrawerQueueStatus.notInQueue => (MedColors.surface2, MedColors.border2, MedColors.text4, l10n.cabinExecution_legendNotInQueue),
    };
    final faded = status == DrawerQueueStatus.notInQueue;
    final dashed = status == DrawerQueueStatus.pending;

    final content = Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                drawerGroupCode(context, item.group),
                style: TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: faded ? MedColors.text4 : MedColors.text,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item.group.drawerType?.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: MedFonts.sans, fontSize: 11, color: faded ? MedColors.text4 : MedColors.text3),
                ),
              ),
              if (status == DrawerQueueStatus.active || status == DrawerQueueStatus.completed || status == DrawerQueueStatus.failed)
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
                ),
              Text(
                label,
                style: TextStyle(fontFamily: MedFonts.sans, fontSize: 11, fontWeight: FontWeight.w600, color: fg),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Opacity(opacity: faded ? 0.6 : 1, child: _MiniBody(item: item)),
        ],
      ),
    );

    return CustomPaint(
      foregroundPainter: dashed ? _MiniDashedBorder(color: border) : null,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: dashed ? null : Border.all(color: border, width: status == DrawerQueueStatus.active ? 2 : 1),
        ),
        child: content,
      ),
    );
  }
}

class _MiniBody extends StatelessWidget {
  const _MiniBody({required this.item});

  final DrawerQueueItem item;

  Widget _cell(String label, _QCell state, {double height = 18, bool idleMuted = false}) {
    final (bg, border, text) = _qColors(state);
    return Container(
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(4), border: Border.all(color: border, width: state == _QCell.active ? 1.5 : 1)),
      child: Text(
        label,
        maxLines: 1,
        style: TextStyle(
          fontFamily: MedFonts.mono,
          fontSize: 9,
          color: state == _QCell.idle ? (idleMuted ? MedColors.text4 : MedColors.text2) : text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (item.isSerum) {
      final shelves = item.group.serumShelves ?? SerumShelfLayout.emptyShelves();
      return Column(
        spacing: 4,
        children: [
          for (final shelf in shelves)
            Row(
              children: [
                SizedBox(
                  width: 34,
                  child: Row(
                    spacing: 2,
                    children: [
                      Text('R${shelf.orderNo}', style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 9, color: MedColors.text3)),
                      if (shelf.isLocked) Icon(PhosphorIcons.lockSimple(), size: 9, color: MedColors.text3),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    spacing: 4,
                    children: [
                      for (final (i, tray) in shelf.trays.indexed)
                        Expanded(
                          flex: tray.size.areaSize,
                          child: _cell(
                            tray.size.isOpenShelf ? l10n.drawerDetail_openShelf : l10n.drawerDetail_trayLabel('${i + 1}'),
                            _serumTrayState(tray, item),
                          ),
                        ),
                      if (shelf.remainingArea > 0) Expanded(flex: shelf.remainingArea, child: const SizedBox()),
                    ],
                  ),
                ),
              ],
            ),
        ],
      );
    }

    if (item.isKubik) {
      final m = _KubikModel(item);
      return Column(
        spacing: 3,
        children: [
          for (final row in m.rows)
            Row(
              spacing: 3,
              children: [for (final c in row) Expanded(child: _cell(c.$1, c.$2, height: 16))],
            ),
        ],
      );
    }

    // Birim doz: ön gözler; gözün herhangi bir hücresi aktif/tamamsa göz öyle görünür.
    final m = _UnitDoseModel(item);
    _QCell unitState(int c) {
      final col = [for (final row in m.grid) row[c]];
      if (col.contains(_QCell.active)) return _QCell.active;
      if (col.contains(_QCell.completed)) return _QCell.completed;
      return _QCell.idle;
    }

    return Row(
      spacing: 4,
      children: [
        for (var c = 0; c < m.unitCount; c++)
          Expanded(child: _cell(l10n.drawerDetail_unitCode(m.labels[c]), unitState(c), height: 22)),
      ],
    );
  }
}

class _MiniDashedBorder extends CustomPainter {
  const _MiniDashedBorder({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10)).deflate(0.6));
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
        d += 7;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MiniDashedBorder oldDelegate) => oldDelegate.color != color;
}
