import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

// [SWREQ-CLI-CABIN-OP-010] [IEC 62304 §5.5]
// Reçete bazlı kabin işlem kartı.
//
// Dolum, alım, iade ve fire gibi reçete item'ı içeren tüm kabin
// işlemlerinde ortak kullanılır. RFID durum gösterimi [RxOperationCardMode]
// ile işlem tipine, [RfidPresenceStatus] ile fiziksel etiket durumuna göre
// özelleştirilir.
//
// Sınıf: Class B

// ---------------------------------------------------------------------------
// Enum — RFID fiziksel varlık durumu
// ---------------------------------------------------------------------------

/// RFID etiketinin fiziksel varlık durumu.
///
/// İşlem semantiğinden bağımsız olarak etiketin kabindeki durumunu tanımlar.
/// Görsel label ve renk [RxOperationCardMode] ile birlikte belirlenir.
///
/// ## Dolum modunda ([RxOperationCardMode.refill])
/// - [absent]  → 🟡 Bekleniyor (ilaç henüz kabine konulmadı)
/// - [present] → 🟢 Okundu (ilaç kabine yerleştirildi)
///
/// ## Alım modunda ([RxOperationCardMode.intake])
/// - [present] → 🔵 Kabinde (EPC okunuyor, ilaç henüz alınmadı)
/// - [absent]  → 🔴 Kabinde değil (EPC okunmuyor, ilaç bulunamadı)
/// - [removed] → 🟢 Alındı (EPC kayboldu, ilaç kasıtlı çıkarıldı)
enum RfidPresenceStatus {
  /// EPC okunuyor — ilaç fiziksel olarak kapsama alanında.
  present,

  /// EPC okunmuyor — ilaç kapsama alanında değil.
  /// Dolumda: henüz konulmadı. Alımda: bulunamadı (uyarı).
  absent,

  /// EPC kayboldu — ilaç kasıtlı olarak çıkarıldı.
  /// Alımda: alındı. Boşaltmada: boşaltıldı.
  removed,
}

// ---------------------------------------------------------------------------
// Enum — Kart modu
// ---------------------------------------------------------------------------

/// [RxOperationCard] için işlem modu.
///
/// [RfidPresenceStatus] ile birlikte RFID durum gösteriminin
/// görsel ve metinsel içeriğini belirler.
enum RxOperationCardMode {
  /// Dolum modu.
  ///
  /// - [RfidPresenceStatus.absent]  → 🟡 Bekleniyor
  /// - [RfidPresenceStatus.present] → 🟢 Okundu
  refill,

  /// Alım modu.
  ///
  /// - [RfidPresenceStatus.present] → 🔵 Kabinde
  /// - [RfidPresenceStatus.absent]  → 🔴 Kabinde değil
  /// - [RfidPresenceStatus.removed] → 🟢 Alındı
  intake,

  unload,

  census,
}

class RxOperationCard extends StatelessWidget {
  const RxOperationCard({
    super.key,
    required this.item,
    required this.isSelected,
    this.rfidStatus,
    required this.isEligible,
    required this.mode,
    required this.onTap,
    this.onReportMissing,
    this.isReportingMissing = false,
  });

  final PrescriptionItem item;
  final bool isSelected;

  /// RFID etiketinin fiziksel varlık durumu.
  ///
  /// `null` verilirse RFID session başlamamış demektir;
  /// satır gösterilir ama live status gizlenir.
  final RfidPresenceStatus? rfidStatus;

  final bool isEligible;

  /// RFID durum gösteriminin semantiğini belirler.
  final RxOperationCardMode mode;

  /// `null` ise kart tıklanamaz (süreç aktif veya item.id yok).
  final VoidCallback? onTap;

  /// "Eksik Stok Bildir" — yalnızca intake modunda, eligible item'da gösterilir.
  /// `null` ise buton gizlenir (süreç aktif vb.).
  final VoidCallback? onReportMissing;
  final bool isReportingMissing;

  bool get _needsRfid {
    if (item.medicine == null || !item.medicine!.isDrug) return false;
    return (item.medicine as Drug).isRfidEnable;
  }

  bool get _hasRfidTag => item.rfidTag != null;
  bool get _isLocked => onTap == null;
  bool get _showRfidLiveStatus => _isLocked && isSelected && _needsRfid && _hasRfidTag;
  bool get _isActive => isSelected && _isLocked;
  bool get _showReportMissing =>
      mode == RxOperationCardMode.intake && isEligible && isSelected && onReportMissing != null;

  Color get _borderColor {
    if (mode == RxOperationCardMode.intake && isSelected && _hasRfidTag && rfidStatus == RfidPresenceStatus.absent) {
      return MedColors.red;
    }
    return isSelected ? MedColors.blue : MedColors.border;
  }

  String _doseText(BuildContext context) =>
      item.medicine?.prescriptionDoseText(context, item.dosePiece) ??
      '${item.dosePiece?.formatFractional ?? '-'} ${context.l10n.common_defaultUnitFallback}';

  // Claude Design B02: tek satır kart — onay kutusu, ad + doz/doktor,
  // sağda saat ve RFID rozeti. Seçili kart mavi zeminli.
  @override
  Widget build(BuildContext context) {
    final doctor = item.doctor?.fullName.trim();
    final subtitle = [_doseText(context), if (doctor != null && doctor.isNotEmpty) doctor].join(' · ');
    final time = item.time;
    final hh = time == null ? null : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Opacity(
        opacity: isEligible ? 1 : 0.6,
        child: Material(
          color: isSelected ? MedColors.blueLight : MedColors.surface,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            onTap: isEligible ? onTap : null,
            borderRadius: BorderRadius.circular(10),
            child: AnimatedContainer(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              duration: const Duration(milliseconds: 150),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
              ),
              foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: _borderColor, width: isSelected ? 1.5 : 1)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (isEligible) ...[
                        _CheckBox(checked: isSelected),
                        const SizedBox(width: 14),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.medicine?.name ?? context.l10n.common_unknownName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: MedFonts.sans,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: MedColors.text,
                              ),
                            ),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (!isEligible && item.status != null) ...[
                        MedRxMovementChip(status: item.status!),
                        const SizedBox(width: 8),
                      ],
                      if (hh != null) ...[
                        _Pill(
                          text: hh,
                          mono: true,
                          color: isSelected ? MedColors.blue : MedColors.text2,
                          background: isSelected ? Colors.transparent : MedColors.surface3,
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (_needsRfid && _hasRfidTag)
                        _Pill(
                          icon: PhosphorIcons.wifiHigh(),
                          text: item.rfidTag!,
                          mono: true,
                          color: MedColors.text2,
                          background: MedColors.surface3,
                        )
                      else if (!_needsRfid)
                        _Pill(
                          icon: PhosphorIcons.warning(),
                          text: context.l10n.rxCard_noRfid,
                          color: MedColors.amberText,
                          background: MedColors.amberLight,
                        ),
                    ],
                  ),
                  if (_needsRfid && _hasRfidTag && _showRfidLiveStatus) ...[
                    const SizedBox(height: 10),
                    _RfidRow(
                      rfidStatus: rfidStatus,
                      showLiveStatus: _showRfidLiveStatus,
                      tag: item.rfidTag!,
                      mode: mode,
                      isActive: _isActive,
                    ),
                  ],
                  if (_showReportMissing) ...[
                    const SizedBox(height: 10),
                    MedButton(
                      label: context.l10n.intake_action_reportMissingStock,
                      size: MedButtonSize.sm,
                      variant: MedButtonVariant.danger,
                      fullWidth: true,
                      isLoading: isReportingMissing,
                      onPressed: isReportingMissing ? null : onReportMissing,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckBox extends StatelessWidget {
  const _CheckBox({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: checked ? MedColors.blue : MedColors.surface,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: checked ? MedColors.blue : MedColors.text4, width: 1.5),
      ),
      child: checked ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color, required this.background, this.icon, this.mono = false});

  final String text;
  final Color color;
  final Color background;
  final IconData? icon;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (icon != null) Icon(icon, size: 13, color: color),
          Text(
            text,
            style: TextStyle(
              fontFamily: mono ? MedFonts.mono : MedFonts.sans,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _RfidRow extends StatelessWidget {
  const _RfidRow({
    required this.rfidStatus,
    required this.showLiveStatus,
    required this.tag,
    required this.mode,
    required this.isActive, // 🆕
  });

  final RfidPresenceStatus? rfidStatus;
  final bool showLiveStatus;
  final String tag;
  final RxOperationCardMode mode;

  /// Çekmece açık ve RFID session aktif mi?
  ///
  /// `false` → kart seçili değil veya çekmece kapandı → her zaman gri.
  /// `true` + `rfidStatus == null` → session henüz başlamadı → gri placeholder.
  /// `true` + `rfidStatus != null` → normal renk matrisi.
  final bool isActive;

  Color get _tagColor {
    if (!isActive || rfidStatus == null) return MedColors.text3;
    return switch ((mode, rfidStatus!)) {
      // Dolum: okundu → yeşil, bekleniyor → mavi
      (RxOperationCardMode.refill, RfidPresenceStatus.present) => MedColors.green,
      (RxOperationCardMode.refill, _) => MedColors.blue,
      // Alım: kabinde → mavi, kabinde değil → kırmızı, alındı → yeşil
      (RxOperationCardMode.intake, RfidPresenceStatus.present) => MedColors.blue,
      (RxOperationCardMode.intake, RfidPresenceStatus.absent) => MedColors.red,
      (RxOperationCardMode.intake, RfidPresenceStatus.removed) => MedColors.green,
      // Sayım: kabinde → yeşil, eksik → kırmızı
      (RxOperationCardMode.census, RfidPresenceStatus.present) => MedColors.green,
      (RxOperationCardMode.census, _) => MedColors.red,

      (RxOperationCardMode.unload, _) => MedColors.blue,
    };
  }

  Color get _rowBg {
    if (!isActive || rfidStatus == null) return MedColors.surface2;
    return switch ((mode, rfidStatus!)) {
      // Dolum
      (RxOperationCardMode.refill, RfidPresenceStatus.present) => MedColors.greenLight,
      (RxOperationCardMode.refill, _) => MedColors.blueLight,
      // Alım
      (RxOperationCardMode.intake, RfidPresenceStatus.present) => MedColors.blueLight,
      (RxOperationCardMode.intake, RfidPresenceStatus.absent) => MedColors.redLight,
      (RxOperationCardMode.intake, RfidPresenceStatus.removed) => MedColors.greenLight,
      // Sayım
      (RxOperationCardMode.census, RfidPresenceStatus.present) => MedColors.greenLight,
      (RxOperationCardMode.census, _) => MedColors.redLight,

      (RxOperationCardMode.unload, _) => MedColors.blueLight,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: _rowBg, borderRadius: BorderRadius.circular(6.0)),
      child: Row(
        children: [
          Icon(PhosphorIcons.tag(), size: 14, color: _tagColor),
          const SizedBox(width: 5),
          Text(tag, style: MedTextStyles.monoXs(color: _tagColor)),
          const Spacer(),
          if (showLiveStatus && isActive && rfidStatus != null) _RfidInlineStatus(status: rfidStatus!, mode: mode),
        ],
      ),
    );
  }
}

class _RfidInlineStatus extends StatelessWidget {
  const _RfidInlineStatus({required this.status, required this.mode});

  final RfidPresenceStatus status;
  final RxOperationCardMode mode;

  @override
  Widget build(BuildContext context) {
    return switch (mode) {
      RxOperationCardMode.refill => _buildRefillStatus(context),
      RxOperationCardMode.intake => _buildIntakeStatus(context),
      RxOperationCardMode.census => _buildCensusStatus(context),
      RxOperationCardMode.unload => _buildCensusStatus(context),
    };
  }

  Widget _buildRefillStatus(BuildContext context) => switch (status) {
    RfidPresenceStatus.present => _StatusChip.check(label: context.l10n.rfidStatus_read, color: MedColors.green),
    _ => _StatusChip.spinner(label: context.l10n.rfidStatus_waiting, color: MedColors.blue),
  };

  Widget _buildIntakeStatus(BuildContext context) => switch (status) {
    RfidPresenceStatus.present => _StatusChip.spinner(label: context.l10n.rfidStatus_inCabin, color: MedColors.blue),
    RfidPresenceStatus.absent => _StatusChip.warning(label: context.l10n.rfidStatus_notInCabin, color: MedColors.red),
    RfidPresenceStatus.removed => _StatusChip.check(label: context.l10n.rfidStatus_taken, color: MedColors.green),
  };

  /// Sayım semantiği:
  /// - present → ilaç kabinde fiziksel olarak mevcut → sayım geçerli
  /// - absent  → ilaç okunmuyor → eksik
  /// - removed → sayım ekranında bu durum oluşmaz (alım semantiğine özgü)
  Widget _buildCensusStatus(BuildContext context) => switch (status) {
    RfidPresenceStatus.present => _StatusChip.check(label: context.l10n.rfidStatus_inCabin, color: MedColors.green),
    RfidPresenceStatus.absent => _StatusChip.warning(label: context.l10n.rfidStatus_missing, color: MedColors.red),
    RfidPresenceStatus.removed => _StatusChip.warning(label: context.l10n.rfidStatus_missing, color: MedColors.red),
  };
}

class _StatusChip extends StatelessWidget {
  const _StatusChip.check({required this.label, required this.color}) : _type = _ChipType.check;
  const _StatusChip.spinner({required this.label, required this.color}) : _type = _ChipType.spinner;
  const _StatusChip.warning({required this.label, required this.color}) : _type = _ChipType.warning;

  final String label;
  final Color color;
  final _ChipType _type;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildLeading(),
        const SizedBox(width: 4),
        Text(label, style: MedTextStyles.monoSm(color: color)),
      ],
    );
  }

  Widget _buildLeading() => switch (_type) {
    _ChipType.check => Icon(PhosphorIcons.checkCircle(PhosphorIconsStyle.fill), size: 14, color: color),
    _ChipType.warning => Icon(PhosphorIcons.warningCircle(PhosphorIconsStyle.fill), size: 14, color: color),
    _ChipType.spinner => SizedBox(
      width: 10,
      height: 10,
      child: CircularProgressIndicator(strokeWidth: 1.5, color: color),
    ),
  };
}

enum _ChipType { check, warning, spinner }
