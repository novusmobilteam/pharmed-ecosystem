// [SWREQ-CLI-RX-002] [IEC 62304 §5.5]
// Hasta İstem İncele (Claude Design C07) sağ içerik listesi: kalemler güne
// göre gruplanır; her gün çerçeveli bir kart, başlıkta "Bugün · 8 Aralık 2026,
// Salı" ve kalem sayısı. Satır: saat | ilaç + doz | order eden doktor |
// uygulayan | durum. Satıra dokununca hareket geçmişi açılır.
// Sınıf: Class A (yalnızca gösterim)

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_client/core/providers/usecase_providers.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

import 'design_atoms.dart';
import 'rx_movement_block.dart';

/// Kalemin listedeki zamanı: order saati, yoksa reçete tarihi.
DateTime? rxItemWhen(PrescriptionItem i) => i.time ?? i.prescription?.prescriptionDate ?? i.prescriptionDate;

/// Bekleyen = henüz uygulanmamış/kapanmamış kalem.
bool rxItemIsPending(PrescriptionItem i) => switch (i.status) {
  null ||
  PrescriptionMovementType.pendingApproval ||
  PrescriptionMovementType.purchasePending ||
  PrescriptionMovementType.filledWaiting ||
  PrescriptionMovementType.shortageReported ||
  PrescriptionMovementType.replenishmentPending => true,
  _ => false,
};

/// Gecikmiş = bekleyen ve order saati geçmiş.
bool rxItemIsOverdue(PrescriptionItem i) => rxItemIsPending(i) && (i.time?.isBefore(DateTime.now()) ?? false);

class RxDayTable extends StatelessWidget {
  const RxDayTable({super.key, required this.items});

  final List<PrescriptionItem> items;

  @override
  Widget build(BuildContext context) {
    final groups = <DateTime?, List<PrescriptionItem>>{};
    for (final i in items) {
      final t = rxItemWhen(i);
      groups.putIfAbsent(t == null ? null : DateTime(t.year, t.month, t.day), () => []).add(i);
    }
    final days = groups.keys.toList()
      ..sort((a, b) {
        if (a == null) return 1;
        if (b == null) return -1;
        return b.compareTo(a);
      });
    for (final list in groups.values) {
      list.sort((a, b) {
        final ta = rxItemWhen(a), tb = rxItemWhen(b);
        if (ta == null || tb == null) return 0;
        return ta.compareTo(tb);
      });
    }

    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: days.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, i) => _DayCard(day: days[i], items: groups[days[i]]!),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.items});

  final DateTime? day;
  final List<PrescriptionItem> items;

  String _title(BuildContext context) {
    final d = day;
    if (d == null) return '—';
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateFormat('d MMMM y, EEEE', locale).format(d);
    final diff = today.difference(d).inDays;
    if (diff == 0) return '${l10n.dateRange_today} · $date';
    if (diff == 1) return '${l10n.dateFilter_yesterday} · $date';
    return date;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: MedColors.border)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: MedColors.surface2,
              border: Border(bottom: BorderSide(color: MedColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _title(context),
                    style: const TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                  ),
                ),
                Text(
                  context.l10n.rxReview_dayCount('${items.length}'),
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                ),
              ],
            ),
          ),
          for (var i = 0; i < items.length; i++) _RxTableRow(item: items[i], isLast: i == items.length - 1),
        ],
      ),
    );
  }
}

class _RxTableRow extends ConsumerStatefulWidget {
  const _RxTableRow({required this.item, required this.isLast});

  final PrescriptionItem item;
  final bool isLast;

  @override
  ConsumerState<_RxTableRow> createState() => _RxTableRowState();
}

class _RxTableRowState extends ConsumerState<_RxTableRow> {
  bool _expanded = false;
  bool _isLoading = false;
  bool _hasLoaded = false;
  List<PrescriptionItemMovement>? _movements;

  Future<void> _loadMovements() async {
    if (_hasLoaded || _isLoading) return;
    final itemId = widget.item.id;
    if (itemId == null) return;
    setState(() => _isLoading = true);
    final result = await ref.read(getPrescriptionItemMovementsUseCaseProvider).call(itemId);
    if (!mounted) return;
    result.when(
      ok: (movements) => setState(() {
        _movements = movements;
        _isLoading = false;
        _hasLoaded = true;
      }),
      error: (_) => setState(() => _isLoading = false),
    );
  }

  Widget _status(BuildContext context) {
    final item = widget.item;
    final status = item.status;
    if (status == null) {
      return rxItemIsOverdue(item)
          ? DsStatusPill.tone(label: context.l10n.rxReview_statusOverdue, tone: MedTone.error, expand: true)
          : DsStatusPill.tone(label: context.l10n.rxReview_statusPlanned, tone: MedTone.neutral, expand: true);
    }
    return DsStatusPill(
      label: status.label(context),
      background: status.backgroundColor,
      foreground: status.foregroundColor,
      expand: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final t = item.time;
    final dose = item.medicine?.prescriptionDoseText(context, item.dosePiece) ?? item.dosePiece.formatFractional;
    const cell = TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text2);

    return Container(
      decoration: BoxDecoration(
        border: widget.isLast ? null : const Border(bottom: BorderSide(color: MedColors.border2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  spacing: 14,
                  children: [
                    SizedBox(
                      width: 90,
                      child: Text(
                        t == null ? '—' : DateFormat('HH:mm').format(t),
                        style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 16, color: MedColors.text),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            item.medicine?.name ?? '—',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: MedFonts.sans,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: MedColors.text,
                            ),
                          ),
                          if (dose.isNotEmpty)
                            Text(
                              dose,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 160,
                      child: Text(
                        item.doctor?.fullName ?? '—',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: cell,
                      ),
                    ),
                    SizedBox(
                      width: 170,
                      child: Text(
                        item.applicationUser?.fullName ?? '—',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: cell,
                      ),
                    ),
                    SizedBox(width: 150, child: _status(context)),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.topCenter,
            child: _expanded
                ? Container(
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    padding: MedSpacing.insetLg,
                    decoration: BoxDecoration(
                      color: MedColors.surface2,
                      borderRadius: MedRadius.mdAll,
                      border: Border.all(color: MedColors.border2),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: MedSpacing.md,
                      children: [
                        RxMovementBlock(
                          lastMovement: item.lastMovement,
                          medicine: item.medicine,
                          movements: _movements,
                          isLoading: _isLoading,
                        ),
                        if (!_hasLoaded)
                          TextButton(
                            onPressed: _loadMovements,
                            child: Text(
                              context.l10n.movement_showAll,
                              style: MedTextStyles.bodyMd(color: MedColors.blue),
                            ),
                          ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}
