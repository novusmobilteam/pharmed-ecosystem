// [SWREQ-CLI-CABINSTOCK-002]
// Mobil Kabin Stok — Claude Design B11. Bilgi amaçlı: solda çekmeceler,
// ortada seçili çekmecenin gözleri (yatak + hasta), sağda seçili çekmecedeki
// (ya da tüm kabindeki) hastaların kabindeki ilaçları, hasta başlığı altında.
// Gözdeki ilaçlar hastanın alınmayı bekleyen (purchasePending) kalemleridir.
//
// Sınıf: Class B

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../core/providers/providers.dart';
import '../../../../widgets/design_atoms.dart';
import '../../../../widgets/widgets.dart';
import '../../../dashboard/dashboard.dart';

class MobileCabinStockScreen extends ConsumerStatefulWidget {
  const MobileCabinStockScreen({super.key, this.cabinRouteContext});

  final CabinRouteContext? cabinRouteContext;

  @override
  ConsumerState<MobileCabinStockScreen> createState() => MobileCabinStockScreenState();
}

class MobileCabinStockScreenState extends ConsumerState<MobileCabinStockScreen> {
  bool _loading = true;
  Map<MobileCellCoord, BedAssignment> _byCoord = const {};

  /// Yatış id → kabindeki kalemler.
  final Map<int, List<PrescriptionItem>> _items = {};
  int? _selectedSlotId;
  bool _allCabin = false;
  String _search = '';

  CabinVisualizerData? get _data => widget.cabinRouteContext?.cabinData;
  List<MobileSlotVisual> get _slots => _data?.slots.whereType<MobileSlotVisual>().toList() ?? const [];

  @override
  void initState() {
    super.initState();
    _selectedSlotId = _slots.firstOrNull?.slotId;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final data = _data;
    if (data == null) {
      setState(() => _loading = false);
      return;
    }
    final result = await ref.read(getBedAssignmentsUseCaseProvider).call();
    if (!mounted) return;
    final assignments = result.when(
      ok: (a) => a,
      error: (e) {
        MessageUtils.showErrorSnackbar(context, e.message);
        return <BedAssignment>[];
      },
    );
    final cellToCoord = <int, MobileCellCoord>{
      for (final slot in data.mobileSlots)
        for (final (u, unit) in slot.units.indexed)
          for (final (c, cell) in unit.cells.indexed) cell.id: (slot.id, u, c),
    };
    final byCoord = {
      for (final a in assignments)
        if (a.cellId != null && cellToCoord[a.cellId] != null) cellToCoord[a.cellId]!: a,
    };
    setState(() => _byCoord = byCoord);

    // Hastaların kabindeki kalemleri — hepsi birlikte yüklenir.
    final history = ref.read(getPatientPrescriptionHistoryUseCaseProvider);
    await Future.wait([
      for (final a in byCoord.values)
        if (a.hospitalization?.id case final hId?)
          if (a.hospitalization?.patient?.id case final pId?)
            history.call(pId).then((r) {
              r.when(
                ok: (items) => _items[hId] = items
                    .where((i) => i.status == PrescriptionMovementType.purchasePending)
                    .toList(),
                error: (_) => _items[hId] = const [],
              );
            }),
    ]);
    if (mounted) setState(() => _loading = false);
  }

  int _cellNo(MobileSlotVisual slot, MobileCellCoord coord) =>
      slot.rowColumns.take(coord.$2).fold<int>(0, (a, b) => a + b) + coord.$3 + 1;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final data = _data;
    if (data == null) return const EmptyStateWidget(variant: EmptyStateVariant.cabinData);

    final slots = _slots;
    final selectedSlot = slots.firstWhereOrNull((s) => s.slotId == _selectedSlotId);
    final drawerNo = mobileDrawerNo(slots, _selectedSlotId);
    final drawerCode = drawerNo == null ? '' : l10n.mobileCabin_drawerCode('$drawerNo');

    // Sağ liste: kapsam (çekmece / kabin) ve aramaya göre hastalar.
    final q = _search.trim().toLowerCase();
    final entries = _byCoord.entries
        .where((e) => e.value.hospitalization != null && (_allCabin || e.key.$1 == _selectedSlotId))
        .sortedBy<num>((e) {
          final slotIdx = slots.indexWhere((s) => s.slotId == e.key.$1);
          return slotIdx * 1000 + (slotIdx < 0 ? 0 : _cellNo(slots[slotIdx], e.key));
        })
        .where((e) {
          if (q.isEmpty) return true;
          final name = e.value.hospitalization?.patient?.fullName.toLowerCase() ?? '';
          final meds = _items[e.value.hospitalization?.id] ?? const [];
          return name.contains(q) || meds.any((i) => (i.medicine?.name ?? '').toLowerCase().contains(q));
        })
        .toList();
    final drawerPatients = _byCoord.entries.where((e) => e.value.hospitalization != null && e.key.$1 == _selectedSlotId).length;
    final allPatients = _byCoord.values.where((a) => a.hospitalization != null).length;
    final shownItems = entries.expand((e) => _items[e.value.hospitalization?.id] ?? const <PrescriptionItem>[]).toList();
    final noRfid = shownItems.where((i) => !_isRfid(i)).length;

    return MobileOperationPage(
      menu: widget.cabinRouteContext?.menu,
      child: CabinOperationScaffold(
        leftPanel: MobileCabinOverviewPanel(
          slots: slots,
          mode: CabinOperationMode.assign,
          selectedSlotId: _selectedSlotId,
          onSlotTap: (slot) => setState(() => _selectedSlotId = slot.slotId),
        ),
        centerPanel: MobileCabinDrawerPanel(
          drawerNo: drawerNo,
          subtitle: l10n.mobileStock_cellsSubtitle,
          mode: CabinOperationMode.assign,
          slot: selectedSlot,
          assignmentByCoord: _byCoord,
          cellBadgeOf: (coord) {
            final h = _byCoord[coord]?.hospitalization?.id;
            final n = h == null ? 0 : (_items[h]?.length ?? 0);
            return n == 0 ? null : l10n.mobileStock_medicineCount('$n');
          },
        ),
        rightPanel: OperationPanelBase(
          mode: CabinOperationMode.assign,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  DsSegment(
                    labels: [drawerCode, l10n.mobileStock_allCabin],
                    counts: [drawerPatients, allPatients],
                    selectedIndex: _allCabin ? 1 : 0,
                    onChanged: (i) => setState(() => _allCabin = i == 1),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 240,
                    child: MedSearchField(
                      hintText: l10n.mobileStock_searchHint,
                      onChanged: (v) => setState(() => _search = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: _loading
                    ? const Center(child: MedLoadingIndicator())
                    : entries.isEmpty
                    ? EmptyStateWidget(
                        icon: PhosphorIcons.package(),
                        title: l10n.cabinStock_emptyTitle,
                        description: l10n.cabinStock_emptyDescription,
                      )
                    : ListView.separated(
                        itemCount: entries.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final e = entries[i];
                          final slotIdx = slots.indexWhere((s) => s.slotId == e.key.$1);
                          final location = [
                            if (slotIdx >= 0) l10n.mobileCabin_drawerCode('${slotIdx + 1}'),
                            if (slotIdx >= 0) l10n.mobileCabin_cellCode('${_cellNo(slots[slotIdx], e.key)}'),
                          ].join(' · ');
                          return _PatientStockCard(
                            assignment: e.value,
                            location: location,
                            items: _items[e.value.hospitalization?.id] ?? const [],
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 1, color: MedColors.border2),
              const SizedBox(height: 12),
              Text(
                l10n.mobileStock_summary(
                      _allCabin ? l10n.mobileStock_allCabin : drawerCode,
                      '${entries.length}',
                      '${shownItems.length}',
                    ) +
                    (noRfid > 0 ? l10n.mobileStock_summaryNoRfid('$noRfid') : ''),
                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool _isRfid(PrescriptionItem item) {
  final m = item.medicine;
  return m is Drug && m.isRfidEnable;
}

/// Hasta başlığı + kabindeki ilaçları (ad, adet, etiket / RFID yok).
class _PatientStockCard extends StatelessWidget {
  const _PatientStockCard({required this.assignment, required this.location, required this.items});

  final BedAssignment assignment;
  final String location;
  final List<PrescriptionItem> items;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final patient = assignment.hospitalization?.patient;
    final details = [
      patient?.protocolNo,
      if (location.isNotEmpty) location,
      assignment.bed?.name,
    ].whereType<String>().join(' · ');
    final groups = groupBy(items, (PrescriptionItem i) => i.medicine?.name ?? '—');

    Widget pill(String text, {IconData? icon, Color color = MedColors.text2, Color bg = MedColors.surface3}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (icon != null) Icon(icon, size: 13, color: color),
          Text(text, style: TextStyle(fontFamily: MedFonts.sans, fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: MedColors.surface, borderRadius: BorderRadius.circular(12)),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MedColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: MedColors.surface2,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                MedAvatar(initials: patient?.initials ?? '?', palette: AvatarPalette.blue, size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        patient?.fullName ?? '—',
                        style: const TextStyle(
                          fontFamily: MedFonts.sans,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: MedColors.text,
                        ),
                      ),
                      if (details.isNotEmpty)
                        Text(details, style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: MedColors.text3)),
                    ],
                  ),
                ),
                pill(l10n.mobileStock_medicineCount('${groups.length}')),
              ],
            ),
          ),
          if (groups.isEmpty)
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text(l10n.cabinStock_emptyTitle, style: MedTextStyles.bodySm(color: MedColors.text3)),
            ),
          for (final (i, entry) in groups.entries.indexed) ...[
            if (i > 0) const Divider(height: 1, thickness: 1, color: MedColors.border2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.key,
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text),
                    ),
                  ),
                  Text(
                    '${entry.value.length}',
                    style: const TextStyle(
                      fontFamily: MedFonts.title,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (_isRfid(entry.value.first))
                    pill(
                      l10n.mobileStock_tagCount('${entry.value.where((i) => i.rfidTag != null).length}'),
                      icon: PhosphorIcons.wifiHigh(),
                    )
                  else
                    pill(
                      l10n.rxCard_noRfid,
                      icon: PhosphorIcons.warning(),
                      color: MedColors.amberText,
                      bg: MedColors.amberLight,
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
