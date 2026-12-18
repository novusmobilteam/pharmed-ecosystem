part of 'cabin_design_dialog.dart';

/// Serum kabininin 3 rafının yapılandırma paneli.
///
/// Durum notifier'dadır ([CabinDesignNotifier.serumShelvesFor]); değişiklikler
/// bekleyen değişiklik olarak tutulur ve alt bardaki "Kaydet" ile gönderilir.
class _SerumManualLayoutPanel extends StatelessWidget {
  const _SerumManualLayoutPanel({required this.group, required this.notifier});

  final DrawerGroup group;
  final CabinDesignNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final slotId = group.slot.id;
    if (slotId == null) return const SizedBox.shrink();

    final shelves = notifier.serumShelvesFor(slotId);
    final errorText = notifier.inlineError;
    final loadError = notifier.serumLoadError;
    final isLoading = notifier.isLoadingSerumLayout;
    final enabled = notifier.canEditSerumLayout(slotId);

    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(context.l10n.cabinDesign_serum_sectionTitle, style: MedTextStyles.titleSm(color: MedColors.text3)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: MedColors.surface3, borderRadius: MedRadius.smAll),
                  child: Text(
                    context.l10n.cabinDesign_serum_manualBadge,
                    style: TextStyle(
                      fontFamily: MedFonts.mono,
                      fontSize: 9,
                      color: MedColors.text3,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: MedSpacing.md),
            Container(
              padding: MedSpacing.insetMd,
              decoration: BoxDecoration(
                color: MedColors.blueLight,
                border: Border.all(color: MedColors.border2),
                borderRadius: MedRadius.mdAll,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: MedColors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      context.l10n.cabinDesign_serum_infoBanner,
                      style: MedTextStyles.bodySm(color: MedColors.text2),
                    ),
                  ),
                ],
              ),
            ),
            if (notifier.isStandaloneSerumCabin) ...[
              const SizedBox(height: MedSpacing.md),
              _SerumLidsBar(group: group, notifier: notifier),
            ],
            if (errorText != null) ...[
              const SizedBox(height: MedSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline_rounded, size: 14, color: MedColors.red),
                  const SizedBox(width: 6),
                  Expanded(child: Text(errorText, style: MedTextStyles.bodySm(color: MedColors.red))),
                ],
              ),
            ],
            const SizedBox(height: MedSpacing.xl2),
            if (isLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: MedSpacing.xl3),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (loadError != null)
              _SerumLoadErrorBox(message: loadError, onRetry: () => notifier.loadSerumLayout(slotId))
            else
              for (final shelf in shelves)
                ExpandableIndexedConfigCard(
                  index: shelf.orderNo - 1,
                  title: context.l10n.cabinDesign_serum_shelfCardTitle(shelf.orderNo),
                  summary: shelf.isOpenShelf
                      ? context.l10n.cabinDesign_serum_traySizeOpenShelfLabel
                      : context.l10n.cabinDesign_serum_shelfCardSummary(
                          shelf.usedArea,
                          SerumShelfLayout.totalArea,
                          shelf.trays.length,
                        ),
                  initiallyExpanded: shelf.orderNo == 1,
                  body: _SerumShelfBody(
                    shelf: shelf,
                    enabled: enabled,
                    onChanged: (updated) => notifier.updateSerumShelf(slotId, updated),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _SerumShelfBody extends StatelessWidget {
  const _SerumShelfBody({required this.shelf, required this.enabled, required this.onChanged});

  final SerumShelfLayout shelf;
  final bool enabled;
  final ValueChanged<SerumShelfLayout> onChanged;

  void _addTray(SerumTraySize size) {
    if (!enabled || !shelf.canAdd(size)) return;
    onChanged(shelf.copyWith(trays: [...shelf.trays, SerumTray(size: size)]));
  }

  void _removeTrayAt(int index) {
    if (!enabled) return;
    final updated = [...shelf.trays]..removeAt(index);
    onChanged(shelf.copyWith(trays: updated));
  }

  void _setCompartments(int index, int count) {
    if (!enabled) return;
    onChanged(shelf.withTrayCompartments(index, count));
  }

  /// Raf tipi değişimi: avadanlıklar ↔ tek açık raf kaydı. Kayıtlı rafta
  /// değişim kayıtta güncelleme servisine gider; atama/stok varsa API reddeder.
  void _setOpenShelf(bool open) {
    if (!enabled || open == shelf.isOpenShelf) return;
    onChanged(open ? shelf.toOpenShelf() : shelf.toTrayShelf());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final open = shelf.isOpenShelf;
    final hasCompartments = shelf.trays.any((t) => t.hasCompartments);
    final maxCompartments = shelf.trays.fold(1, (m, t) => t.compartmentCount > m ? t.compartmentCount : m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Raf tipi: avadanlıklı / açık raf ─────────────────────────
        Text(l10n.cabinDesign_serum_shelfTypeLabel, style: MedTextStyles.titleSm(color: MedColors.text3)),
        const SizedBox(height: MedSpacing.sm),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _ShelfTypeChip(
              label: l10n.cabinDesign_serum_shelfTypeTraysOption,
              icon: Icons.view_week_outlined,
              selected: !open,
              onTap: enabled ? () => _setOpenShelf(false) : null,
            ),
            _ShelfTypeChip(
              label: l10n.cabinDesign_serum_shelfTypeOpenOption,
              icon: Icons.crop_landscape_rounded,
              selected: open,
              onTap: enabled ? () => _setOpenShelf(true) : null,
            ),
          ],
        ),
        const SizedBox(height: MedSpacing.lg),
        if (open) ...[
          Container(
            padding: MedSpacing.insetMd,
            decoration: BoxDecoration(
              color: MedColors.surface2,
              border: Border.all(color: MedColors.border2),
              borderRadius: MedRadius.mdAll,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 16, color: MedColors.text3),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l10n.cabinDesign_serum_openShelfInfo, style: MedTextStyles.bodySm(color: MedColors.text2)),
                ),
              ],
            ),
          ),
          const SizedBox(height: MedSpacing.xl),
        ] else ...[
        // ── Elektromanyetik kilit toggle'ı ──────────────────────────
        Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.cabinDesign_serum_lockToggleLabel,
                style: MedTextStyles.bodyMd(color: MedColors.text),
              ),
            ),
            _MedToggleSwitch(
              value: shelf.isLocked,
              onChanged: enabled
                  // Kilitlenince bölmeler kalkar, kilit kalkınca Al-Ver kapanır.
                  ? (v) => onChanged(shelf.withLock(v))
                  : null,
            ),
          ],
        ),
        const SizedBox(height: MedSpacing.md),

        // ── Al-Ver butonu toggle'ı (yalnızca kilitli rafta) ─────────
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.cabinDesign_serum_takeGiveToggleLabel,
                    style: MedTextStyles.bodyMd(color: shelf.isLocked ? MedColors.text : MedColors.text4),
                  ),
                  if (!shelf.isLocked)
                    Text(
                      context.l10n.cabinDesign_serum_takeGiveRequiresLockHint,
                      style: MedTextStyles.bodySm(color: MedColors.text4),
                    ),
                ],
              ),
            ),
            _MedToggleSwitch(
              value: shelf.isTakeGiveVerified,
              onChanged: enabled && shelf.isLocked ? (v) => onChanged(shelf.copyWith(isTakeGiveEnabled: v)) : null,
            ),
          ],
        ),
        const SizedBox(height: MedSpacing.lg),

        // ── Avadanlık ekleme butonları ───────────────────────────────
        Text(context.l10n.cabinDesign_serum_equipmentLayoutTitle, style: MedTextStyles.titleSm(color: MedColors.text3)),
        const SizedBox(height: MedSpacing.sm),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _ActionChip(
              icon: Icons.add_rounded,
              label: context.l10n.cabinDesign_serum_addSmallButton,
              onTap: enabled && shelf.canAdd(SerumTraySize.small) ? () => _addTray(SerumTraySize.small) : null,
            ),
            _ActionChip(
              icon: Icons.add_rounded,
              label: context.l10n.cabinDesign_serum_addMediumButton,
              onTap: enabled && shelf.canAdd(SerumTraySize.medium) ? () => _addTray(SerumTraySize.medium) : null,
            ),
            _ActionChip(
              icon: Icons.add_rounded,
              label: context.l10n.cabinDesign_serum_addLargeButton,
              onTap: enabled && shelf.canAdd(SerumTraySize.large) ? () => _addTray(SerumTraySize.large) : null,
            ),
          ],
        ),
        if (shelf.remainingArea == 0) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 13, color: MedColors.amberText),
              const SizedBox(width: 5),
              Text(
                context.l10n.cabinDesign_serum_capacityFullWarning,
                style: MedTextStyles.bodySm(color: MedColors.text3),
              ),
            ],
          ),
        ],
        const SizedBox(height: MedSpacing.xl),
        ],

        // ── Üstten görünüm (soldan sağa dolum) ───────────────────────
        Container(
          padding: MedSpacing.insetMd,
          decoration: BoxDecoration(
            color: MedColors.surface2,
            border: Border.all(color: MedColors.border2),
            borderRadius: MedRadius.mdAll,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    context.l10n.cabinDesign_serum_topViewLabel,
                    style: TextStyle(
                      fontFamily: MedFonts.mono,
                      fontSize: 10,
                      color: MedColors.text4,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const Spacer(),
                  if (!open)
                  Text(
                    context.l10n.cabinDesign_serum_areaUsedLabel(shelf.usedArea, SerumShelfLayout.totalArea),
                    style: TextStyle(fontFamily: MedFonts.mono, fontSize: 10, color: MedColors.text4),
                  ),
                ],
              ),
              const SizedBox(height: MedSpacing.sm),
              if (hasCompartments)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(l10n.cabinDesign_serum_backLabel, style: MedTextStyles.bodySm(color: MedColors.text4)),
                ),
              SizedBox(
                height: hasCompartments ? 40 + maxCompartments * 12.0 : 56,
                child: Row(
                  children: [
                    // soldan sağa: ilk eklenen en solda, boş alan sağda kalır.
                    for (final tray in shelf.trays)
                      Expanded(
                        flex: tray.size.areaSize,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 3),
                          child: _TrayBlock(tray: tray),
                        ),
                      ),
                    if (shelf.remainingArea > 0)
                      Expanded(
                        flex: shelf.remainingArea,
                        child: Padding(padding: const EdgeInsets.only(right: 3), child: _EmptyAreaBlock()),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(context.l10n.cabinDesign_serum_leftLabel, style: MedTextStyles.bodySm(color: MedColors.text4)),
                  Expanded(
                    child: hasCompartments
                        ? Text(
                            l10n.cabinDesign_serum_frontLabel,
                            textAlign: TextAlign.center,
                            style: MedTextStyles.bodySm(color: MedColors.text4),
                          )
                        : const SizedBox.shrink(),
                  ),
                  Text(context.l10n.cabinDesign_serum_rightLabel, style: MedTextStyles.bodySm(color: MedColors.text4)),
                ],
              ),
            ],
          ),
        ),

        // ── Eklenen avadanlıklar listesi (kaldırma) ──────────────────
        if (!open && shelf.trays.isNotEmpty) ...[
          const SizedBox(height: MedSpacing.lg),
          _CompartmentsHint(supported: shelf.supportsCompartments),
          const SizedBox(height: MedSpacing.sm),
          for (var i = 0; i < shelf.trays.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: MedColors.surface,
                  border: Border.all(color: MedColors.border2),
                  borderRadius: MedRadius.smAll,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.cabinDesign_serum_trayListItemLabel(i + 1, shelf.trays[i].size.label(context)),
                        style: MedTextStyles.bodySm(color: MedColors.text2),
                      ),
                    ),
                    if (shelf.supportsCompartments) ...[
                      _CompartmentStepper(
                        count: shelf.trays[i].compartmentCount,
                        enabled: enabled,
                        onChanged: (count) => _setCompartments(i, count),
                      ),
                      const SizedBox(width: MedSpacing.md),
                    ],
                    GestureDetector(
                      onTap: () => _removeTrayAt(i),
                      child: Icon(Icons.close_rounded, size: 16, color: MedColors.text4),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// Kayıtlı yerleşim okunamadı — düzenleme kapalı, tekrar denenebilir.
class _SerumLoadErrorBox extends StatelessWidget {
  const _SerumLoadErrorBox({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: MedSpacing.insetMd,
      decoration: BoxDecoration(
        color: MedColors.redLight,
        border: Border.all(color: MedColors.border2),
        borderRadius: MedRadius.mdAll,
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, size: 16, color: MedColors.red),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: MedTextStyles.bodySm(color: MedColors.text2))),
          const SizedBox(width: 8),
          _ActionChip(icon: Icons.refresh_rounded, label: context.l10n.common_retryButton, onTap: onRetry),
        ],
      ),
    );
  }
}

class _TrayBlock extends StatelessWidget {
  const _TrayBlock({required this.tray});
  final SerumTray tray;

  @override
  Widget build(BuildContext context) {
    final size = tray.size;
    if (size.isOpenShelf) {
      return Container(
        decoration: BoxDecoration(
          color: MedColors.surface,
          border: Border.all(color: MedColors.blue.withAlpha(120)),
          borderRadius: MedRadius.smAll,
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.medication_liquid_outlined, size: 18, color: MedColors.blue),
            const SizedBox(width: 6),
            Text(size.label(context), style: MedTextStyles.bodySm(color: MedColors.blue, weight: FontWeight.w600)),
          ],
        ),
      );
    }
    if (!tray.hasCompartments) {
      return Container(
        decoration: BoxDecoration(
          color: MedColors.blueLight,
          border: Border.all(color: MedColors.border2),
          borderRadius: MedRadius.smAll,
        ),
        alignment: Alignment.center,
        child: Icon(Icons.medication_liquid_outlined, size: 18, color: MedColors.blue),
      );
    }
    // Üstten görünüm: arka üstte, ön altta — bölme 1 en öndedir.
    return Container(
      decoration: BoxDecoration(
        color: MedColors.blueLight,
        border: Border.all(color: MedColors.blue.withAlpha(90)),
        borderRadius: MedRadius.smAll,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final no in tray.compartmentNos.toList().reversed) ...[
            Expanded(
              child: Center(
                child: Text(
                  '$no',
                  style: TextStyle(fontFamily: MedFonts.mono, fontSize: 9, color: MedColors.blue),
                ),
              ),
            ),
            if (no != 1) Container(height: 1, color: MedColors.blue.withAlpha(90)),
          ],
        ],
      ),
    );
  }
}

/// Bölme kuralını anlatan bilgi satırı — kilitli rafta neden bölme
/// olmadığını, kilitsiz rafta kuralı söyler.
class _CompartmentsHint extends StatelessWidget {
  const _CompartmentsHint({required this.supported});
  final bool supported;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lines = [
      supported ? l10n.cabinDesign_serum_compartmentsHint : l10n.cabinDesign_serum_compartmentsRequireUnlockHint,
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.view_agenda_outlined, size: 14, color: MedColors.text3),
        const SizedBox(width: 6),
        Expanded(child: Text(lines.join('\n'), style: MedTextStyles.bodySm(color: MedColors.text3))),
      ],
    );
  }
}

/// Avadanlığın önden arkaya bölme sayısı: −  n  +
class _CompartmentStepper extends StatelessWidget {
  const _CompartmentStepper({required this.count, required this.enabled, required this.onChanged});

  final int count;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canDecrease = enabled && count > SerumTray.minCompartments;
    final canIncrease = enabled && count < SerumTray.maxCompartments;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.cabinDesign_serum_compartmentLabel, style: MedTextStyles.bodySm(color: MedColors.text3)),
        const SizedBox(width: MedSpacing.sm),
        _StepButton(
          icon: Icons.remove_rounded,
          tooltip: l10n.cabinDesign_serum_compartmentDecreaseTooltip,
          onTap: canDecrease ? () => onChanged(count - 1) : null,
        ),
        SizedBox(
          width: 28,
          child: Text(
            '$count',
            textAlign: TextAlign.center,
            style: MedTextStyles.monoSm(color: enabled ? MedColors.text : MedColors.text4),
          ),
        ),
        _StepButton(
          icon: Icons.add_rounded,
          tooltip: l10n.cabinDesign_serum_compartmentIncreaseTooltip,
          onTap: canIncrease ? () => onChanged(count + 1) : null,
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.tooltip, required this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: enabled ? MedColors.blueLight : MedColors.surface3,
            border: Border.all(color: enabled ? MedColors.blue.withAlpha(77) : MedColors.border2),
            borderRadius: MedRadius.smAll,
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 16, color: enabled ? MedColors.blue : MedColors.text4),
        ),
      ),
    );
  }
}

/// Raf tipi seçeneği (avadanlıklı / açık raf).
class _ShelfTypeChip extends StatelessWidget {
  const _ShelfTypeChip({required this.label, required this.icon, required this.selected, required this.onTap});

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? MedColors.blue : (onTap == null ? MedColors.text4 : MedColors.text2);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? MedColors.blueLight : MedColors.surface,
          borderRadius: MedRadius.mdAll,
        ),
        foregroundDecoration: BoxDecoration(borderRadius: MedRadius.mdAll, border: Border.all(color: selected ? MedColors.blue : MedColors.border, width: selected ? 2 : 1)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(label, style: MedTextStyles.bodyMd(color: color, weight: selected ? FontWeight.w600 : null)),
          ],
        ),
      ),
    );
  }
}

class _EmptyAreaBlock extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: MedColors.surface3,
        border: Border.all(color: MedColors.border2, style: BorderStyle.solid),
        borderRadius: MedRadius.smAll,
      ),
    );
  }
}

/// Basit toggle switch — mock'taki 48x26px / --blue spesifikasyonuna göre.
/// Projede hazır bir MedSwitch varsa onunla değiştirilmeli.
class _MedToggleSwitch extends StatelessWidget {
  const _MedToggleSwitch({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: 48,
        height: 26,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? MedColors.blue : MedColors.border,
          borderRadius: BorderRadius.circular(13),
        ),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

// mobil wizard'daki _ActionChip'in birebir kopyası — private olduğu için
// paylaşılamadı, ileride pharmed_ui'ye taşınabilir.
// (Bu widget zaten dosyada tanımlıydı — onTap artık nullable, disabled
// durumda soluk render ediliyor.)
class _ActionChip extends StatelessWidget {
  const _ActionChip({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  bool get _enabled => onTap != null;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: _enabled ? MedColors.blueLight : MedColors.surface3,
          border: Border.all(color: _enabled ? MedColors.blue.withAlpha(77) : MedColors.border2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: _enabled ? MedColors.blue : MedColors.text4),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontFamily: MedFonts.sans,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: _enabled ? MedColors.blue : MedColors.text4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// [#199/#203] Bağımsız serum kabini: seçili kapağın adı, kapak sayısı ve
/// "Kapağı Sil". Kapak ekleme sol paneldedir. Son kapak silinirse kabin de
/// silinir — ayrıca onay istenir.
class _SerumLidsBar extends StatelessWidget {
  const _SerumLidsBar({required this.group, required this.notifier});

  final DrawerGroup group;
  final CabinDesignNotifier notifier;

  void _confirmRemove(BuildContext context) {
    final l10n = context.l10n;
    final last = notifier.isLastSerumLid;
    MessageUtils.showConfirmDialog(
      context: context,
      action: ConfirmAction.delete,
      customMessage: last
          ? l10n.cabinDesign_serum_removeLastLidConfirm(notifier.cabin?.name ?? '—')
          : l10n.cabinDesign_serum_removeLidConfirm(group.name),
      confirmButtonText: l10n.common_deleteTooltip,
      onConfirm: () => notifier.removeSerumLid(group.slot),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = notifier.serumLidError;
    return Container(
      padding: MedSpacing.insetMd,
      decoration: BoxDecoration(
        color: MedColors.surface,
        border: Border.all(color: MedColors.border),
        borderRadius: MedRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: MedSpacing.sm,
        children: [
          Row(
            children: [
              Expanded(child: Text(group.name, style: MedTextStyles.titleSm())),
              const SizedBox(width: MedSpacing.md),
              MedButton(
                label: l10n.cabinDesign_serum_removeLidButton,
                prefixIcon: Icon(PhosphorIcons.trash()),
                size: MedButtonSize.sm,
                variant: MedButtonVariant.error,
                isLoading: notifier.isRemovingSerumLid,
                onPressed: notifier.canRemoveSerumLid && group.slot.id != null ? () => _confirmRemove(context) : null,
              ),
            ],
          ),
          if (error != null) Text(error, style: MedTextStyles.bodySm(color: MedColors.red)),
        ],
      ),
    );
  }
}
