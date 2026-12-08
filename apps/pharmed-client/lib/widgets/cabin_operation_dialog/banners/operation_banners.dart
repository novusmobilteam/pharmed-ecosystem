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
        if (autoCompleteAt case final at?)
          Padding(
            padding: const EdgeInsets.only(bottom: MedSpacing.sm),
            child: RfidAutoCompleteCountdownBanner(autoCompleteAt: at),
          ),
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
              ),
              RfidAnomalyKind.notRemoved => OperationBanner(
                tone: BannerTone.warning,
                icon: PhosphorIcons.arrowUp(),
                title: l10n.operationBanner_notRemovedTitle,
                message: l10n.operationBanner_notRemovedMessage(a.epcs.length),
                epcs: a.epcs,
              ),
              RfidAnomalyKind.unplannedRemoval => OperationBanner(
                tone: BannerTone.error,
                icon: PhosphorIcons.warning(),
                title: l10n.operationBanner_unplannedRemovalTitle,
                message: l10n.operationBanner_unplannedRemovalMessage(a.epcs.length),
                epcs: a.epcs,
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
              ),
            },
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
    return Column(
      children: [
        for (final epc in epcs)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: MedChip(
              label: switch (foreign.resolved[epc]) {
                final item? => _itemLabel(l10n, item, epc),
                null when foreign.unregistered.contains(epc) => l10n.operationBanner_foreignTagUnregistered(formatEpc(epc)),
                null => formatEpc(epc),
              },
              icon: foreign.resolved.containsKey(epc) ? PhosphorIcons.pill() : PhosphorIcons.tag(),
              background: MedColors.surface,
              foreground: MedColors.text3,
              showBorder: false,
              fullWidth: true,
            ),
          ),
      ],
    );
  }

  static String _itemLabel(AppLocalizations l10n, PrescriptionItem item, String epc) {
    final medicine = item.medicine?.name ?? formatEpc(epc);
    final patient = item.prescription?.hospitalization?.patient?.fullName ?? item.hospitalization?.patient?.fullName;
    return patient == null || patient.isEmpty ? medicine : l10n.operationBanner_foreignTagItem(medicine, patient);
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return OperationBanner(
      tone: BannerTone.warning,
      icon: PhosphorIcons.timer(),
      title: l10n.operationBanner_autoCompleteTitle,
      message: l10n.operationBanner_autoCompleteMessage(_remainingSeconds),
    );
  }
}
