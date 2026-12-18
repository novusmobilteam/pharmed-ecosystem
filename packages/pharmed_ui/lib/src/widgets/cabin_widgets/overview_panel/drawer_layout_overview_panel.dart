part of 'overview_panel.dart';

// [SWREQ-UI-CABINOVERVIEW-002] [IEC 62304 §5.5]
//
// Yürütmedeki aktif çekmecenin içi — Claude Design M04 (birim doz), M05
// (kübik), M06 (serum). Hücre durumları _drawer_queue_visual.dart'taki
// modelden gelir; mavi = açık/aktif, yeşil = tamamlandı.
//
// Sınıf: Class B

class DrawerLayoutOverviewPanel extends StatelessWidget {
  const DrawerLayoutOverviewPanel({super.key, required this.item, this.embedded = false});

  final DrawerQueueItem item;

  /// true → dış çerçeve çizilmez; çağıran kendi kartına yerleştirir.
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Widget body = item.isSerum
        ? _SerumDetail(item: item)
        : item.isKubik
        ? _KubikDetail(model: _KubikModel(item))
        : _UnitDoseDetail(model: _UnitDoseModel(item));

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: body),
        if (item.isKubik) ...[
          const SizedBox(height: 14),
          _Legend(
            entries: [
              (_QCell.active, l10n.drawerDetail_legendOpenLid),
              (_QCell.completed, l10n.drawerDetail_legendDone),
              (_QCell.idle, l10n.drawerDetail_legendQueued),
            ],
          ),
          const SizedBox(height: 12),
          _InfoNote(text: l10n.drawerDetail_kubikInfo),
        ],
        if (item.isSerum) ...[const SizedBox(height: 12), _InfoNote(text: l10n.drawerDetail_serumInfo)],
      ],
    );

    if (embedded) return content;
    return Container(
      padding: MedSpacing.insetXl,
      decoration: MedDecoration.panelDecoration.copyWith(border: Border.all(color: MedColors.border)),
      child: content,
    );
  }
}

class _Well extends StatelessWidget {
  const _Well({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MedColors.surface2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MedColors.border2),
      ),
      child: child,
    );
  }
}

const _axisStyle = TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: MedColors.text2);

// ── Kübik (M05) ──────────────────────────────────────────────────────────

class _KubikDetail extends StatelessWidget {
  const _KubikDetail({required this.model});

  final _KubikModel model;

  @override
  Widget build(BuildContext context) {
    const gap = 6.0;
    final m = model;
    Widget cell((String, _QCell) c) {
      final (bg, border, text) = _qColors(c.$2);
      return Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border, width: c.$2 == _QCell.active ? 2.5 : (c.$2 == _QCell.completed ? 1.5 : 1)),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            c.$1,
            style: TextStyle(fontFamily: MedFonts.mono, fontSize: 18, fontWeight: FontWeight.w500, color: text),
          ),
        ),
      );
    }

    return _Well(
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      for (var r = 0; r < m.rows.length; r++) ...[
                        if (r > 0) const SizedBox(height: gap),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(
                                width: 24,
                                child: Center(child: Text(m.rowLetters[r], style: _axisStyle)),
                              ),
                              for (var c = 0; c < m.rows[r].length; c++) ...[
                                if (c > 0) const SizedBox(width: gap),
                                Expanded(child: cell(m.rows[r][c])),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (m.isReturnDrawer) ...[
                  const SizedBox(width: gap),
                  SizedBox(width: 72, child: _ReturnBlock(state: m.returnState)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(width: 24),
              for (var c = 0; c < m.columnNumbers.length; c++) ...[
                if (c > 0) const SizedBox(width: gap),
                Expanded(child: Center(child: Text(m.columnNumbers[c], style: _axisStyle))),
              ],
              if (m.isReturnDrawer) const SizedBox(width: gap + 72),
            ],
          ),
        ],
      ),
    );
  }
}

/// İade çekmecesinin birleşik son sütunu — fiziksel olarak tek kutu.
class _ReturnBlock extends StatelessWidget {
  const _ReturnBlock({required this.state});

  final _QCell state;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color border, Color text) = state == _QCell.idle
        ? (MedColors.amberLight, MedColors.amber, MedColors.amberText)
        : _qColors(state);
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: border, width: state == _QCell.active ? 2.5 : 1.5)),
      child: RotatedBox(
        quarterTurns: 3,
        child: Text(
          context.l10n.cabinDesign_returnBadge,
          style: TextStyle(fontFamily: MedFonts.mono, fontSize: 12, letterSpacing: 1.5, color: text),
        ),
      ),
    );
  }
}

// ── Birim doz (M04) ──────────────────────────────────────────────────────

class _UnitDoseDetail extends StatelessWidget {
  const _UnitDoseDetail({required this.model});

  final _UnitDoseModel model;

  @override
  Widget build(BuildContext context) {
    const gap = 6.0;
    final m = model;
    final l10n = context.l10n;
    final closedRows = m.steps - m.openDepth;

    Widget cell(int r, int c) {
      final stepNo = m.steps - r;
      final closed = r < closedRows;
      final s = m.grid[r][c];
      final (bg, border, text) = closed && s == _QCell.idle
          ? (MedColors.surface3, MedColors.surface3, MedColors.text4)
          : _qColors(s);
      return Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
        ),
        foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: border, width: s == _QCell.active ? 2 : 1)),
        child: Text('$stepNo', style: TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: s == _QCell.idle ? MedColors.text3 : text)),
      );
    }

    return _Well(
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 34),
              for (var c = 0; c < m.unitCount; c++) ...[
                if (c > 0) const SizedBox(width: gap),
                Expanded(
                  child: Center(
                    child: Text(
                      l10n.drawerDetail_unitCode(m.labels[c]),
                      style: _axisStyle.copyWith(
                        color: m.activeUnits.contains(c) ? MedColors.blue : MedColors.text2,
                        fontWeight: m.activeUnits.contains(c) ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Açık derinlik — solda dikey "AÇIK" köşeli parantezi.
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      if (closedRows > 0) Expanded(flex: closedRows, child: const SizedBox()),
                      Expanded(
                        flex: m.openDepth,
                        child: Container(
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: MedColors.blueLight,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: MedColors.blue),
                          ),
                          alignment: Alignment.center,
                          child: RotatedBox(
                            quarterTurns: 3,
                            child: Text(
                              l10n.drawerDetail_open,
                              style: const TextStyle(
                                fontFamily: MedFonts.mono,
                                fontSize: 10,
                                letterSpacing: 1.2,
                                color: MedColors.blue,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    children: [
                      for (var r = 0; r < m.steps; r++) ...[
                        if (r > 0) const SizedBox(height: gap),
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var c = 0; c < m.unitCount; c++) ...[
                                if (c > 0) const SizedBox(width: gap),
                                Expanded(child: cell(r, c)),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.drawerDetail_frontSide,
            style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 11, letterSpacing: 1.5, color: MedColors.text3),
          ),
        ],
      ),
    );
  }
}

// ── Serum (M06) ──────────────────────────────────────────────────────────

class _SerumDetail extends StatelessWidget {
  const _SerumDetail({required this.item});

  final DrawerQueueItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shelves = item.group.serumShelves ?? SerumShelfLayout.emptyShelves();
    return _Well(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.drawerDetail_serumEyebrow,
            style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, letterSpacing: 1.5, color: MedColors.text2),
          ),
          const SizedBox(height: 10),
          for (final (i, shelf) in shelves.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            Expanded(child: _SerumShelfCard(shelf: shelf, item: item)),
          ],
        ],
      ),
    );
  }
}

class _SerumShelfCard extends StatelessWidget {
  const _SerumShelfCard({required this.shelf, required this.item});

  final SerumShelfLayout shelf;
  final DrawerQueueItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget tag(String text, {Color color = MedColors.text2, Color bg = MedColors.surface3}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(fontFamily: MedFonts.sans, fontSize: 12, fontWeight: FontWeight.w600, color: color)),
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MedColors.border2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 8,
            children: [
              Text(
                l10n.drawerDetail_shelf('${shelf.orderNo}'),
                style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 14, color: MedColors.text),
              ),
              if (shelf.isOpenShelf)
                tag(l10n.drawerDetail_openShelf)
              else if (shelf.isLocked)
                tag(l10n.drawerDetail_lockedShelf),
              if (shelf.isTakeGiveVerified) tag(l10n.drawerDetail_takeGive, color: MedColors.blue, bg: MedColors.blueLight),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (final (i, tray) in shelf.trays.indexed)
                  Expanded(
                    flex: tray.size.areaSize,
                    child: _SerumTrayBox(
                      label: tray.size.isOpenShelf ? l10n.drawerDetail_openShelf : l10n.drawerDetail_trayLabel('${i + 1}'),
                      locked: shelf.isLocked,
                      state: _serumTrayState(tray, item),
                    ),
                  ),
                if (shelf.remainingArea > 0) Expanded(flex: shelf.remainingArea, child: const SizedBox()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SerumTrayBox extends StatelessWidget {
  const _SerumTrayBox({required this.label, required this.locked, required this.state});

  final String label;
  final bool locked;
  final _QCell state;

  @override
  Widget build(BuildContext context) {
    final (bg, border, text) = _qColors(state);
    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border, width: state == _QCell.active ? 2 : 1),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: state == _QCell.idle ? MedColors.text2 : text)),
            if (locked) Icon(PhosphorIcons.lockSimple(), size: 13, color: state == _QCell.idle ? MedColors.text3 : text),
          ],
        ),
      ),
    );
  }
}

// ── Lejant ve bilgi notu ─────────────────────────────────────────────────

class _Legend extends StatelessWidget {
  const _Legend({required this.entries});

  final List<(_QCell, String)> entries;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: [
        for (final (state, label) in entries)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Container(
                width: 18,
                height: 14,
                decoration: BoxDecoration(
                  color: _qColors(state).$1,
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: _qColors(state).$2, width: 1.5),
                ),
              ),
              Text(label, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text2)),
            ],
          ),
      ],
    );
  }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: MedColors.blueLight, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Icon(PhosphorIcons.info(), size: 20, color: MedColors.blue),
          Expanded(
            child: Text(text, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text)),
          ),
        ],
      ),
    );
  }
}
