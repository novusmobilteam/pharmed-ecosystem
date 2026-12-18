// [SWREQ-UI-CAB-007]
// Hasta bazlı mobil kabin ekranları (İade, Fire/İmha) için üç panelli
// yerleşim — Claude Design B07/B08: solda çekmeceler, ortada seçili
// çekmecenin gözleri (yatak + hasta), sağda hasta seçimi ya da seçili
// hastanın kalemleri. Göze dokunmak o gözdeki hastayı seçer.
//
// Atamalar burada yüklenir; ekran notifier'ı yalnızca hasta seçimini ve
// kalem işlemlerini yönetir.
//
// Sınıf: Class B

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../core/providers/providers.dart';
import 'cabin_active_patient_card.dart';
import 'cabin_patient_picker_list.dart';
import 'mobile_operation_widgets.dart';

class MobileBedCabinLayout extends ConsumerStatefulWidget {
  const MobileBedCabinLayout({
    super.key,
    required this.data,
    required this.mode,
    required this.selectedPatient,
    required this.onPatientSelected,
    required this.patientContent,
  });

  final CabinVisualizerData data;
  final CabinOperationMode mode;
  final Hospitalization? selectedPatient;
  final ValueChanged<Hospitalization> onPatientSelected;

  /// Hasta seçiliyken sağ panelde, hasta kartının altında gösterilir.
  final Widget patientContent;

  @override
  ConsumerState<MobileBedCabinLayout> createState() => _MobileBedCabinLayoutState();
}

class _MobileBedCabinLayoutState extends ConsumerState<MobileBedCabinLayout> {
  List<BedAssignment> _assignments = const [];
  Map<MobileCellCoord, BedAssignment> _byCoord = const {};
  int? _selectedSlotId;
  bool _picking = false;

  List<MobileSlotVisual> get _slots => widget.data.slots.whereType<MobileSlotVisual>().toList();

  @override
  void initState() {
    super.initState();
    _selectedSlotId = _slots.firstOrNull?.slotId;
    _load();
  }

  @override
  void didUpdateWidget(MobileBedCabinLayout old) {
    super.didUpdateWidget(old);
    if (old.data != widget.data) _load();
    if (old.selectedPatient?.id != widget.selectedPatient?.id) {
      // Dışarıdan seçilen hastanın çekmecesi ortada açılsın.
      final coord = _coordOf(widget.selectedPatient);
      if (coord != null) _selectedSlotId = coord.$1;
    }
  }

  Future<void> _load() async {
    final result = await ref.read(getBedAssignmentsUseCaseProvider).call();
    if (!mounted) return;
    result.when(
      ok: (assignments) {
        final cellToCoord = <int, MobileCellCoord>{
          for (final slot in widget.data.mobileSlots)
            for (final (u, unit) in slot.units.indexed)
              for (final (c, cell) in unit.cells.indexed) cell.id: (slot.id, u, c),
        };
        setState(() {
          _byCoord = {
            for (final a in assignments)
              if (a.cellId != null && cellToCoord[a.cellId] != null) cellToCoord[a.cellId]!: a,
          };
          // Yalnızca bu kabinin gözlerine atanmış hastalar.
          _assignments = _byCoord.values.where((a) => a.hospitalization != null).toList();
        });
      },
      error: (e) => MessageUtils.showErrorSnackbar(context, e.message),
    );
  }

  MobileCellCoord? _coordOf(Hospitalization? h) {
    if (h == null) return null;
    return _byCoord.entries.firstWhereOrNull((e) => e.value.hospitalization?.id == h.id)?.key;
  }

  void _select(BedAssignment a) {
    final h = a.hospitalization;
    if (h == null) return;
    setState(() => _picking = false);
    widget.onPatientSelected(h);
  }

  @override
  Widget build(BuildContext context) {
    final slots = _slots;
    final selectedSlot = slots.firstWhereOrNull((s) => s.slotId == _selectedSlotId);
    final selectedCoord = _coordOf(widget.selectedPatient);
    final activeAssignment = selectedCoord == null ? null : _byCoord[selectedCoord];
    final patient = widget.selectedPatient?.patient;
    final showPicker = widget.selectedPatient == null || _picking || patient == null;

    return CabinOperationScaffold(
      leftPanel: MobileCabinOverviewPanel(
        slots: slots,
        mode: widget.mode,
        selectedSlotId: _selectedSlotId,
        onSlotTap: (slot) => setState(() => _selectedSlotId = slot.slotId),
      ),
      centerPanel: MobileCabinDrawerPanel(
        drawerNo: mobileDrawerNo(slots, _selectedSlotId),
        mode: widget.mode,
        slot: selectedSlot,
        assignmentByCoord: _byCoord,
        selectedCell: selectedCoord,
        onCellTap: (coord) {
          final a = _byCoord[coord];
          if (a != null) _select(a);
        },
      ),
      rightPanel: OperationPanelBase(
        mode: widget.mode,
        child: showPicker
            ? CabinPatientPickerList(assignments: _assignments, onSelected: _select)
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CabinActivePatientCard(
                    patient: patient,
                    bed: activeAssignment?.bed,
                    room: activeAssignment?.bed?.room,
                    onChange: () => setState(() => _picking = true),
                  ),
                  const SizedBox(height: 16),
                  Expanded(child: widget.patientContent),
                ],
              ),
      ),
    );
  }
}

/// İade / Fire-İmha kalemi (B07/B08): ad, saat · doz, miktar ve eylemler.
/// Kart seçili değilken miktara ya da eyleme dokunmak önce kartı seçer.
class MobileActionItemCard extends StatelessWidget {
  const MobileActionItemCard({
    super.key,
    required this.item,
    required this.isSelected,
    required this.quantity,
    required this.maxQuantity,
    required this.onSelect,
    required this.onQuantityChanged,
    required this.actions,
    this.subtitle,
    this.locked = false,
  });

  final PrescriptionItem item;
  final bool isSelected;
  final double quantity;
  final double maxQuantity;
  final VoidCallback onSelect;
  final ValueChanged<double> onQuantityChanged;
  final List<Widget> actions;
  final String? subtitle;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final time = item.time;
    String two(int v) => v.toString().padLeft(2, '0');
    final when = time == null ? null : '${two(time.day)}.${two(time.month)} · ${two(time.hour)}:${two(time.minute)}';

    return Material(
      color: isSelected ? MedColors.blueLight : MedColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: locked || isSelected ? null : onSelect,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? MedColors.blue : MedColors.border, width: isSelected ? 1.5 : 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                item.medicine?.name ?? '—',
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (when != null)
                    Text(when, style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: MedColors.text2)),
                  if (subtitle != null) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text),
                      ),
                    ),
                  ] else
                    const Spacer(),
                  SizedBox(
                    width: 170,
                    child: IgnorePointer(
                      ignoring: locked,
                      child: MedDoseStepper(
                        type: DoseStepperType.compact,
                        value: isSelected ? quantity : (maxQuantity > 0 ? 1 : 0),
                        min: 0,
                        max: maxQuantity,
                        onChanged: (v) {
                          if (!isSelected) onSelect();
                          onQuantityChanged(v);
                        },
                        unit: item.medicine?.operationUnitLocalized(context) ?? '',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(mainAxisAlignment: MainAxisAlignment.end, spacing: 10, children: actions),
            ],
          ),
        ),
      ),
    );
  }
}
