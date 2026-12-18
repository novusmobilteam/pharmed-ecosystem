part of 'cabin_design_dialog.dart';

// [SWREQ-UI-CABIN-DESIGN-001] [IEC 62304 §5.5]
// [#408, #410] Kabin Dizayn — mobil kabin görseli, çekmece sayısı ve seçili
// çekmecenin satır/göz düzeni. Mobil kabinde kart taraması yoktur; düzen
// kullanıcı tanımlıdır ve sihirbazdaki sınırlarla (1–5 çekmece, en fazla 8
// satır, satır başına 1–8 göz) düzenlenir. Çekmeceler sondan eklenir/kaldırılır.
// Sınıf: Class B

/// Mobil kabinin fiziksel görünümü: üstten alta çekmece kartları, her kartta
/// satır başına göz sayısı kadar hücre. Bekleyen düzen değişikliği uygulanmış
/// halde çizilir.
class _MobileCabinDeviceVisual extends StatelessWidget {
  const _MobileCabinDeviceVisual({required this.notifier});

  final CabinDesignNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final layout = notifier.mobileLayout;

    return Container(
      padding: MedSpacing.insetXl,
      decoration: BoxDecoration(
        color: MedColors.surface3,
        borderRadius: MedRadius.mdAll,
        border: Border.all(color: MedColors.border),
        boxShadow: MedShadows.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, rows) in layout.indexed) ...[
            _MobileDrawerFaceCard(
              index: i + 1,
              rowColumns: rows,
              workingStatus: notifier.mobileWorkingStatusAt(i),
              isSelected: i == notifier.selectedMobileIndex,
              isChanged: notifier.isMobileDrawerChanged(i),
              isNew: notifier.isNewMobileDrawer(i),
              onTap: () => notifier.selectMobileDrawer(i),
            ),
            if (i < layout.length - 1) const SizedBox(height: MedSpacing.md),
          ],
        ],
      ),
    );
  }
}

class _MobileDrawerFaceCard extends StatelessWidget {
  const _MobileDrawerFaceCard({
    required this.index,
    required this.rowColumns,
    required this.workingStatus,
    required this.isSelected,
    required this.isChanged,
    required this.isNew,
    required this.onTap,
  });

  final int index;
  final List<int> rowColumns;
  final CabinWorkingStatus? workingStatus;
  final bool isSelected;
  final bool isChanged;
  final bool isNew;
  final VoidCallback onTap;

  static const double _cellHeight = 26;
  static const double _spacing = 4;

  bool get _hasFault => workingStatus != null && workingStatus != CabinWorkingStatus.working;

  Color get _faultColor => workingStatus == CabinWorkingStatus.maintenance ? MedColors.amber : MedColors.red;

  @override
  Widget build(BuildContext context) {
    final borderColor = isSelected ? MedColors.blue : (_hasFault ? _faultColor : MedColors.border2);
    final totalCells = rowColumns.fold<int>(0, (sum, c) => sum + c);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: MedSpacing.insetMd,
        decoration: BoxDecoration(
          color: MedColors.surface,
          borderRadius: MedRadius.mdAll,
          boxShadow: MedShadows.sm,
        ),
        foregroundDecoration: BoxDecoration(borderRadius: MedRadius.mdAll, border: Border.all(color: borderColor, width: isSelected ? 2 : 1)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  context.l10n.wizard_summaryLabelDrawerIndexed(index),
                  style: MedTextStyles.bodyMd(color: MedColors.text3, weight: FontWeight.bold),
                ),
                const SizedBox(width: MedSpacing.sm),
                if (isNew)
                  _MobileChangedBadge(label: context.l10n.cabinDesign_mobile_newBadge, color: MedColors.green)
                else if (isChanged)
                  _MobileChangedBadge(label: context.l10n.cabinDesign_mobile_changedBadge, color: MedColors.blue),
                const Spacer(),
                if (_hasFault) ...[
                  Icon(
                    workingStatus == CabinWorkingStatus.maintenance
                        ? Icons.build_circle_outlined
                        : Icons.error_outline_rounded,
                    size: 14,
                    color: _faultColor,
                  ),
                  const SizedBox(width: MedSpacing.xs),
                ],
                Text(context.l10n.cabin_cellCount(totalCells), style: MedTextStyles.monoXs(color: MedColors.text4)),
              ],
            ),
            const SizedBox(height: MedSpacing.sm),
            for (final (r, columns) in rowColumns.indexed) ...[
              SizedBox(
                height: _cellHeight,
                child: Row(
                  spacing: _spacing,
                  children: List.generate(
                    columns,
                    (_) => Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: isChanged ? MedColors.blueLight : MedColors.surface2,
                          border: Border.all(color: isChanged ? MedColors.blue.withAlpha(102) : MedColors.border2),
                          borderRadius: MedRadius.smAll,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (r < rowColumns.length - 1) const SizedBox(height: _spacing),
            ],
            const SizedBox(height: MedSpacing.sm),
            Center(
              child: Container(
                height: 3,
                width: 40,
                decoration: BoxDecoration(color: MedColors.border, borderRadius: BorderRadius.circular(2)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileChangedBadge extends StatelessWidget {
  const _MobileChangedBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(26),
        border: Border.all(color: color.withAlpha(102)),
        borderRadius: MedRadius.smAll,
      ),
      child: Text(label, style: MedTextStyles.monoXs(color: color)),
    );
  }
}

/// Mobil kabinin çekmece sayısı (1–5, sondan ekle/kaldır) + tüm mobil
/// değişiklikleri geri alma.
class _MobileDrawerCountSection extends StatelessWidget {
  const _MobileDrawerCountSection({required this.notifier});

  final CabinDesignNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final removed = notifier.mobileRemovedDrawerCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(l10n.cabinDesign_mobile_drawerCountLabel, style: MedTextStyles.titleSm(color: MedColors.text3)),
            const Spacer(),
            if (notifier.pending.hasMobileLayoutChange)
              MedButton(
                label: l10n.cabinDesign_mobile_resetButton,
                onPressed: notifier.canEditMobileLayout ? notifier.resetMobileLayout : null,
                size: MedButtonSize.sm,
                variant: MedButtonVariant.ghost,
              ),
          ],
        ),
        const SizedBox(height: MedSpacing.md),
        Row(
          children: [
            MedCounter(
              value: notifier.mobileDrawerCount,
              min: notifier.canRemoveMobileDrawer ? 0 : notifier.mobileDrawerCount,
              max: notifier.canAddMobileDrawer ? UpdateMobileCabinLayoutUseCase.maxDrawers : notifier.mobileDrawerCount,
              onDecrement: notifier.removeLastMobileDrawer,
              onIncrement: notifier.addMobileDrawer,
            ),
            const SizedBox(width: MedSpacing.lg),
            Expanded(
              child: Text(l10n.cabinDesign_mobile_drawerCountHint, style: MedTextStyles.bodySm(color: MedColors.text3)),
            ),
          ],
        ),
        if (removed > 0) ...[
          const SizedBox(height: MedSpacing.sm),
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, size: 14, color: MedColors.amberText),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.cabinDesign_mobile_removedInfo(removed),
                  style: MedTextStyles.bodySm(color: MedColors.amberText),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Seçili mobil çekmecenin bilgileri + satır/göz düzeni editörü.
class _MobileDrawerDetailPanel extends StatelessWidget {
  const _MobileDrawerDetailPanel({required this.index, required this.notifier});

  final int index;
  final CabinDesignNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = notifier.mobileLayout[index];
    final totalCells = rows.fold<int>(0, (sum, c) => sum + c);
    final canEdit = notifier.canEditMobileLayout;
    final status = notifier.mobileWorkingStatusAt(index);
    const maxRows = UpdateMobileCabinLayoutUseCase.maxRows;
    const maxColumns = UpdateMobileCabinLayoutUseCase.maxColumns;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(l10n.cabinDesign_detail_sectionTitle, style: MedTextStyles.titleSm(color: MedColors.text3)),
            const SizedBox(width: MedSpacing.sm),
            Text(l10n.wizard_summaryLabelDrawerIndexed(index + 1), style: MedTextStyles.bodySm(color: MedColors.text3)),
            const SizedBox(width: MedSpacing.sm),
            if (notifier.isNewMobileDrawer(index))
              _MobileChangedBadge(label: l10n.cabinDesign_mobile_newBadge, color: MedColors.green),
          ],
        ),
        const SizedBox(height: MedSpacing.lg),
        Row(
          children: [
            Expanded(
              child: _InfoField(label: l10n.cabinDesign_detail_addressLabel, value: notifier.mobileAddressAt(index)),
            ),
            const SizedBox(width: MedSpacing.sm),
            Expanded(
              child: _InfoField(label: l10n.cabinDesign_mobile_rowCountLabel, value: '${rows.length}'),
            ),
            const SizedBox(width: MedSpacing.sm),
            Expanded(
              child: _InfoField(label: l10n.cabinDesign_detail_cellCountLabel, value: '$totalCells'),
            ),
          ],
        ),
        if (status != null && status != CabinWorkingStatus.working) ...[
          const SizedBox(height: MedSpacing.sm),
          _InfoField(label: l10n.cabinDesign_mobile_statusLabel, value: status.label),
        ],
        const SizedBox(height: MedSpacing.xl),
        Text(l10n.cabinDesign_mobile_layoutSectionTitle, style: MedTextStyles.titleSm(color: MedColors.text3)),
        const SizedBox(height: MedSpacing.md),
        for (final (r, columns) in rows.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                SizedBox(
                  width: 64,
                  child: Text(
                    l10n.wizard_rowLabel(r + 1),
                    style: MedTextStyles.monoXs(color: MedColors.text3).copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                MedCounter(
                  value: columns,
                  min: 1,
                  max: maxColumns,
                  onDecrement: () => notifier.setMobileRowColumnCount(index, r, columns - 1),
                  onIncrement: () => notifier.setMobileRowColumnCount(index, r, columns + 1),
                ),
                const SizedBox(width: MedSpacing.lg),
                Expanded(child: _MobileRowBar(columns: columns, maxColumns: maxColumns)),
              ],
            ),
          ),
        const SizedBox(height: MedSpacing.md),
        Row(
          children: [
            MedButton(
              label: l10n.wizard_addRowButton,
              prefixIcon: const Icon(Icons.add_rounded, size: 16),
              onPressed: canEdit && rows.length < maxRows ? () => notifier.addMobileRow(index) : null,
              size: MedButtonSize.sm,
              variant: MedButtonVariant.secondary,
            ),
            const SizedBox(width: MedSpacing.sm),
            MedButton(
              label: l10n.wizard_removeLastRowButton,
              prefixIcon: const Icon(Icons.remove_rounded, size: 16),
              onPressed: canEdit && rows.length > 1 ? () => notifier.removeLastMobileRow(index) : null,
              size: MedButtonSize.sm,
              variant: MedButtonVariant.ghost,
            ),
          ],
        ),
        const SizedBox(height: MedSpacing.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, size: 14, color: MedColors.text4),
            const SizedBox(width: 6),
            Expanded(
              child: Text(l10n.cabinDesign_mobile_layoutInfo, style: MedTextStyles.bodySm(color: MedColors.text4)),
            ),
          ],
        ),
      ],
    );
  }
}

class _MobileRowBar extends StatelessWidget {
  const _MobileRowBar({required this.columns, required this.maxColumns});

  final int columns;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Row(
        children: List.generate(maxColumns, (i) {
          final active = i < columns;
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              decoration: BoxDecoration(
                color: active ? MedColors.blue.withAlpha(51) : MedColors.surface2,
                border: Border.all(color: active ? MedColors.blue.withAlpha(102) : MedColors.border2),
                borderRadius: MedRadius.smAll,
              ),
            ),
          );
        }),
      ),
    );
  }
}
