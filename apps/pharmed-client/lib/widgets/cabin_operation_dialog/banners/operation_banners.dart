import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../../core/hardware/rfid/rfid_closed_scan.dart';
import 'banner_shell.dart';

/// Plan dışı çıkış — kırmızı tema, "warning" ikonu. Mesaj override edilebilir.
class UnplannedMovementBanner extends StatelessWidget {
  const UnplannedMovementBanner({super.key, required this.epcs, this.message, this.title});

  final Set<String> epcs;
  final String? message;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return OperationBanner(
      tone: BannerTone.error,
      icon: PhosphorIcons.warning(),
      title: title ?? context.l10n.operationBanner_unplannedMovementTitle,
      message: message ?? context.l10n.operationBanner_unplannedMovementMessage(epcs.length),
      epcs: epcs,
    );
  }
}

/// İşlem hatası — complete fail. Mesaj zorunlu (her zaman bağlama özel).
class OperationErrorBanner extends StatelessWidget {
  const OperationErrorBanner({super.key, required this.message, this.title});

  final String message;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return OperationBanner(
      tone: BannerTone.error,
      icon: PhosphorIcons.warningCircle(),
      title: title ?? context.l10n.refill_error_queueTitle,
      message: message,
    );
  }
}

/// Beklenmeyen ilaç (kabine ait olmayan tag okundu). Amber tema (uyarı) veya
/// kırmızı tema (dolum blokajı). Mesaj override edilebilir.
class UnexpectedTagBanner extends StatelessWidget {
  const UnexpectedTagBanner({super.key, required this.epcs, this.blocking = false, this.message, this.title});

  final Set<String> epcs;
  final bool blocking;
  final String? message;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return OperationBanner(
      tone: blocking ? BannerTone.error : BannerTone.warning,
      icon: blocking ? PhosphorIcons.prohibit() : PhosphorIcons.package(),
      title: title ??
          (blocking
              ? context.l10n.operationBanner_unexpectedTagBlockingTitle
              : context.l10n.operationBanner_unexpectedTagWarningTitle),
      message:
          message ??
          (blocking
              ? context.l10n.operationBanner_unexpectedTagBlockingMessage(epcs.length)
              : context.l10n.operationBanner_unexpectedTagWarningMessage(epcs.length)),
      epcs: epcs,
    );
  }
}

/// Eksik stok — beklenen ama okunmayan ilaçlar. Amber tema, başlıklı.
class MissingStockBanner extends StatelessWidget {
  const MissingStockBanner({super.key, this.epcs, required this.count, this.message, this.title});

  final Set<String>? epcs;
  final int count;
  final String? message;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return OperationBanner(
      tone: BannerTone.warning,
      icon: PhosphorIcons.minusCircle(),
      title: title ?? context.l10n.operationBanner_missingStockTitle,
      message: message ?? context.l10n.operationBanner_missingStockMessage(count),
      epcs: epcs,
    );
  }
}

/// Rollback — kullanıcı fiziksel bir eylemi geri almalı. Hata değil,
/// yönlendirme → info (mavi). Daha önce OperationErrorBanner (kırmızı)
/// ile karışıyordu, bilinçli olarak ayrıldı.
class RollbackBanner extends StatelessWidget {
  const RollbackBanner({super.key, required this.message, this.title});

  final String message;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return OperationBanner(
      tone: BannerTone.info,
      icon: PhosphorIcons.arrowCounterClockwise(),
      title: title ?? context.l10n.operationStatus_rollingBackLabel,
      message: message,
    );
  }
}

/// Kapanış sonrası taramada bulunan olağan dışı hareketler (#420, #467).
///
/// Kabine işlem dışı ilaç konması / kabinden işlem dışı ilaç alınması
/// tamamlamayı engeller: kullanıcıdan düzeltmesi istenir. [autoCompleteAt]
/// verilirse, düzeltmeye başlamazsa işlemin ne zaman tamamlanacağı geri
/// sayımla gösterilir. Kabine konan etiketler [foreign] ile ilaca / hastaya
/// çözülmüş olarak listelenir.
class RfidAnomalyBanners extends StatelessWidget {
  const RfidAnomalyBanners({
    super.key,
    required this.anomalies,
    this.foreign = ForeignTagResolution.empty,
    this.autoCompleteAt,
  });

  final List<RfidAnomaly> anomalies;
  final ForeignTagResolution foreign;
  final DateTime? autoCompleteAt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final a in anomalies)
          Padding(
            padding: const EdgeInsets.only(bottom: MedSpacing.sm),
            child: switch (a.kind) {
              RfidAnomalyKind.notPlaced => OperationBanner(
                tone: BannerTone.warning,
                icon: PhosphorIcons.arrowDown(),
                title: l10n.operationBanner_notPlacedTitle,
                message: l10n.operationBanner_notPlacedMessage(a.epcs.length),
                epcs: a.epcs,
                blocking: false,
              ),
              RfidAnomalyKind.notRemoved => OperationBanner(
                tone: BannerTone.warning,
                icon: PhosphorIcons.arrowUp(),
                title: l10n.operationBanner_notRemovedTitle,
                message: l10n.operationBanner_notRemovedMessage(a.epcs.length),
                epcs: a.epcs,
                blocking: false,
              ),
              RfidAnomalyKind.unplannedRemoval => OperationBanner(
                tone: BannerTone.error,
                icon: PhosphorIcons.warning(),
                title: l10n.operationBanner_unplannedRemovalTitle,
                message: l10n.operationBanner_unplannedRemovalMessage(a.epcs.length),
                epcs: a.epcs,
                blocking: true,
              ),
              RfidAnomalyKind.foreignTag => OperationBanner(
                tone: BannerTone.error,
                icon: PhosphorIcons.tag(),
                title: l10n.operationBanner_foreignTagTitle,
                message: [
                  l10n.operationBanner_foreignTagMessage(a.epcs.length),
                  if (foreign.unresolved.isNotEmpty) l10n.operationBanner_foreignTagUnresolved(foreign.unresolved.length),
                ].join(' '),
                child: _ForeignTagList(epcs: a.epcs, foreign: foreign),
                blocking: true,
              ),
            },
          ),
        // B04: geri sayım bantların altında.
        if (autoCompleteAt case final at?)
          Padding(
            padding: const EdgeInsets.only(bottom: MedSpacing.sm),
            child: RfidAutoCompleteCountdownBanner(autoCompleteAt: at),
          ),
      ],
    );
  }
}

/// Kabine konan etiketler: ilaca çözülenler ilaç adı ve hastasıyla, diğerleri
/// etiket numarasıyla (#467).
class _ForeignTagList extends StatelessWidget {
  const _ForeignTagList({required this.epcs, required this.foreign});

  final Set<String> epcs;
  final ForeignTagResolution foreign;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // B04: beyaz satırlar — solda ilaç (ya da "atanmamış etiket"), sağda hasta / EPC.
    return Column(
      children: [
        for (final epc in epcs)
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(color: MedColors.surface, borderRadius: BorderRadius.circular(6)),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    switch (foreign.resolved[epc]) {
                      final item? => item.medicine?.name ?? formatEpc(epc),
                      null when foreign.unregistered.contains(epc) => l10n.operationBanner_foreignTagUnregistered('').replaceFirst(RegExp(r'\s*·\s*$'), ''),
                      null => formatEpc(epc),
                    },
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  switch (foreign.resolved[epc]) {
                    final item? =>
                      item.prescription?.hospitalization?.patient?.fullName ??
                          item.hospitalization?.patient?.fullName ??
                          '',
                    _ => 'EPC ${formatEpc(epc)}',
                  },
                  style: TextStyle(
                    fontFamily: foreign.resolved.containsKey(epc) ? MedFonts.sans : MedFonts.mono,
                    fontSize: 12,
                    color: MedColors.text2,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Engelleyen harekette "düzeltmezseniz N sn sonra tamamlanacak" geri sayımı (#467).
class RfidAutoCompleteCountdownBanner extends StatefulWidget {
  const RfidAutoCompleteCountdownBanner({super.key, required this.autoCompleteAt});

  final DateTime autoCompleteAt;

  @override
  State<RfidAutoCompleteCountdownBanner> createState() => _RfidAutoCompleteCountdownBannerState();
}

class _RfidAutoCompleteCountdownBannerState extends State<RfidAutoCompleteCountdownBanner> {
  Timer? _ticker;
  final DateTime _startedAt = DateTime.now();

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  int get _remainingSeconds {
    final ms = widget.autoCompleteAt.difference(DateTime.now()).inMilliseconds;
    return ms <= 0 ? 0 : (ms / 1000).ceil();
  }

  // B04: amber kart, solda halka içinde kalan saniye.
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final total = widget.autoCompleteAt.difference(_startedAt).inMilliseconds;
    final left = widget.autoCompleteAt.difference(DateTime.now()).inMilliseconds;
    final fraction = total <= 0 ? 0.0 : (left / total).clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: MedColors.amberLight, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.square(
                  dimension: 44,
                  child: CircularProgressIndicator(
                    value: fraction,
                    strokeWidth: 4,
                    color: MedColors.amber,
                    backgroundColor: MedColors.amber.withValues(alpha: 0.2),
                  ),
                ),
                Text(
                  '$_remainingSeconds',
                  style: const TextStyle(
                    fontFamily: MedFonts.title,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: MedColors.amberText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.operationBanner_autoCompleteTitle,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                Text(
                  l10n.operationBanner_autoCompleteMessage(_remainingSeconds),
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
