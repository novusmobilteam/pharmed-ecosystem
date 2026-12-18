part of '../../fault_view.dart';

class MobileFaultView extends ConsumerStatefulWidget {
  const MobileFaultView({super.key, this.data});

  final CabinVisualizerData? data;

  @override
  ConsumerState<MobileFaultView> createState() => _MobileFaultViewState();
}

class _MobileFaultViewState extends ConsumerState<MobileFaultView> {
  late final TextEditingController _descriptionController;

  /// Gözlere atanmış yataklar/hastalar — orta panelde gösterilir (arıza
  /// kaydı atamalara dokunmaz, yalnızca hangi hastaların etkileneceği görülür).
  Map<MobileCellCoord, BedAssignment> _assignmentByCoord = const {};

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController();
    _initialize(widget.data);
  }

  @override
  void didUpdateWidget(MobileFaultView old) {
    super.didUpdateWidget(old);
    if (widget.data != old.data) {
      _initialize(widget.data);
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  void _initialize(CabinVisualizerData? data) {
    if (data == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(mobileFaultNotifierProvider.notifier).init(data);
      _loadAssignments(data);
    });
  }

  Future<void> _loadAssignments(CabinVisualizerData data) async {
    final result = await ref.read(getBedAssignmentsUseCaseProvider).call();
    if (!mounted) return;
    result.when(
      ok: (assignments) {
        final cellToCoord = <int, MobileCellCoord>{
          for (final slot in data.mobileSlots)
            for (final (u, unit) in slot.units.indexed)
              for (final (c, cell) in unit.cells.indexed)
                cell.id: (slot.id, u, c),
        };
        setState(() {
          _assignmentByCoord = {
            for (final a in assignments)
              if (a.cellId != null && cellToCoord[a.cellId] != null) cellToCoord[a.cellId]!: a,
          };
        });
      },
      // Atamalar yalnızca bilgi amaçlı; alınamazsa gözler boş görünür.
      error: (_) {},
    );
  }

  void _syncDescriptionController(MobileFaultState state) {
    final newText = state is MobileFaultSlotSelected ? (state.description ?? '') : '';
    if (_descriptionController.text != newText) {
      _descriptionController.text = newText;
      _descriptionController.selection = TextSelection.fromPosition(TextPosition(offset: newText.length));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(mobileFaultNotifierProvider);
    final notifier = ref.read(mobileFaultNotifierProvider.notifier);

    _syncDescriptionController(state);

    ref.listen(mobileFaultNotifierProvider, (_, next) {
      if (next is MobileFaultError) {
        MessageUtils.showErrorSnackbar(context, next.message);
        notifier.dismissError();
      } else if (next is MobileFaultSuccess) {
        final msg = next.isNewRecord
            ? context.l10n.fault_recordCreatedSuccess
            : context.l10n.fault_recordClosedSuccess;
        MessageUtils.showSuccessSnackbar(context, msg);
        notifier.dismissSuccess();
      }
    });

    if (widget.data == null || state is MobileFaultUninitialized) {
      return const EmptyStateWidget(variant: EmptyStateVariant.cabinData);
    }

    if (state is MobileFaultLoading) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    return CabinOperationScaffold(
      leftPanel: MobileCabinOverviewPanel(
        slots: state.slots,
        mode: CabinOperationMode.fault,
        selectedSlotId: state.selectedSlotId,
        onSlotTap: notifier.onSlotTap,
      ),
      centerPanel: MobileCabinDrawerPanel(
        drawerNo: mobileDrawerNo(state.slots, state.selectedSlotId),mode: CabinOperationMode.fault,
        slot: state.selectedSlot,
        assignmentByCoord: _assignmentByCoord,
      ),
      rightPanel: OperationPanelBase(
        mode: CabinOperationMode.fault,
        child: FaultPanel(
          header: _MobileFaultHeader(state: state),
          descriptionController: _descriptionController,
          isSaving: state is MobileFaultSaving,
          panelState: state is MobileFaultSlotSelected ? state : null,
          onStatusChanged: notifier.onStatusChanged,

          onSubmit: () {
            notifier.onDescriptionChanged(_descriptionController.text);
            notifier.submit();
          },
        ),
      ),
    );
  }
}

/// B10: "Ç4  Çekmece 4 · 2 göz".
class _MobileFaultHeader extends StatelessWidget {
  const _MobileFaultHeader({required this.state});

  final MobileFaultState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    if (s is! MobileFaultSlotSelected) return const SizedBox.shrink();
    final l10n = context.l10n;
    final no = mobileDrawerNo(s.slots, s.selectedSlot.slotId) ?? 0;
    return Row(
      spacing: 12,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: MedColors.blue, borderRadius: BorderRadius.circular(8)),
          child: Text(
            l10n.mobileCabin_drawerCode('$no'),
            style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 15, color: Colors.white),
          ),
        ),
        Expanded(
          child: Text(
            l10n.mobileFault_drawerTitle('$no', '${s.selectedSlot.totalCells}'),
            style: const TextStyle(
              fontFamily: MedFonts.title,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: MedColors.text,
            ),
          ),
        ),
      ],
    );
  }
}
