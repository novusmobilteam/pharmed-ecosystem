part of '../../fault_view.dart';

// [SWREQ-UI-CAB-006]
// Master kabin Çekmece Arıza ekranı — dolum/sayım ekranlarıyla aynı şema:
//   Sol  : kabin şeridi + görüntülenen kabinin iç yerleşimi (gözlerde atanmış
//          ilaç adları; arızalı/bakımdaki gözler renkli ve seçilebilir).
//   Sağ  : başlık + iki sütun —
//          • Arızalı / bakımdaki gözler (görüntülenen kabin) — dokununca seçer
//          • Seçili göz: konum, atanmış ilaç ve stok, arıza formu, geçmiş
// Mobil kabin (MobileFaultView) bu değişiklikten etkilenmez.
//
// Sınıf: Class B

class MasterFaultView extends ConsumerStatefulWidget {
  const MasterFaultView({super.key, required this.stationContext, this.menu});

  final StationCabinsContext stationContext;
  final MenuItem? menu;

  @override
  ConsumerState<MasterFaultView> createState() => _MasterFaultViewState();
}

class _MasterFaultViewState extends ConsumerState<MasterFaultView> {
  late final TextEditingController _descriptionController;

  /// Arıza kayıtları kabin bazlı — görüntülenen kabin burada tutulur.
  final StationCabinScope _scope = StationCabinScope();

  /// İstasyondaki tüm atamalar (gözlerdeki ilaç adları ve stok bilgisi için).
  List<MedicineAssignment> _assignments = const [];

  CabinVisualizerData? get _data => widget.stationContext.dataFor(_scope.viewedCabinId);

  @override
  void initState() {
    super.initState();
    _descriptionController = TextEditingController();
    _scope.attach(widget.stationContext);
    _initialize(_data);
    _loadAssignments();
  }

  @override
  void didUpdateWidget(MasterFaultView old) {
    super.didUpdateWidget(old);
    // Kayıt sonrası kabin görsel verisi yenilenince (refreshCabinVisualizer)
    // görüntülenen kabin korunarak yeniden yüklenir.
    final previous = old.stationContext.dataFor(_scope.viewedCabinId);
    _scope.attach(widget.stationContext);
    if (_data != previous) {
      _initialize(_data);
    }
  }

  Future<void> _loadAssignments() async {
    final result = await ref.read(getStationAssignmentsUseCaseProvider).call();
    if (!mounted) return;
    result.when(
      ok: (list) => setState(() => _assignments = _scope.stationAssignments(list)),
      error: (_) {}, // atama yoksa gözler "boş" görünür; arıza işlemi etkilenmez
    );
  }

  void _onCabinTap(int cabinId) {
    if (ref.read(masterFaultNotifierProvider) is MasterFaultSaving) return;
    if (!_scope.view(cabinId)) return;
    setState(() {});
    _initialize(_data);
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
      ref.read(masterFaultNotifierProvider.notifier).init(data);
    });
  }

  // Göz değişiminde controller'ı state ile eşitle.
  void _syncDescriptionController(MasterFaultState state) {
    if (state is MasterFaultCellSelected) {
      final newText = state.description ?? '';
      if (_descriptionController.text != newText) {
        _descriptionController.text = newText;
        _descriptionController.selection = TextSelection.fromPosition(TextPosition(offset: newText.length));
      }
    } else if (_descriptionController.text.isNotEmpty) {
      _descriptionController.clear();
    }
  }

  /// Gözün bulunduğu çekmece.
  DrawerGroup? _groupOf(List<DrawerGroup> groups, int? unitId) =>
      groups.firstWhereOrNull((g) => g.units.any((u) => u.id == unitId));

  /// Göze atanmış ilaç (kübik/birim doz: cabinDrawerId; serum: raf).
  MedicineAssignment? _assignmentOf(int? unitId) {
    if (unitId == null) return null;
    return _assignments.firstWhereOrNull((a) => (a.cabinDrawerId ?? a.drawerUnit?.id) == unitId);
  }

  void _selectUnit(List<DrawerGroup> groups, DrawerUnit unit) {
    final group = _groupOf(groups, unit.id);
    if (group == null) return;
    ref.read(masterFaultNotifierProvider.notifier).selectUnit(group, unit);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(masterFaultNotifierProvider);
    final notifier = ref.read(masterFaultNotifierProvider.notifier);

    _syncDescriptionController(state);

    ref.listen(masterFaultNotifierProvider, (_, next) {
      if (next is MasterFaultError) {
        MessageUtils.showErrorSnackbar(context, next.message);
        notifier.dismissError();
      } else if (next is MasterFaultSuccess) {
        final msg = next.isNewRecord ? context.l10n.fault_recordCreatedSuccess : context.l10n.fault_recordClosedSuccess;
        MessageUtils.showSuccessSnackbar(context, msg);
        notifier.dismissSuccess();
      }
    });

    final isLoading = _data == null || state is MasterFaultUninitialized || state is MasterFaultLoading;
    final groups = state.groups;
    final selectedUnitId = state.selectedUnitId;
    final viewedAssignments = _scope.ofCabin(_assignments, _scope.viewedCabinId);

    return CabinOperationSelectionLayout(
      menu: widget.menu,
      left: StationCabinSelectionPanel(
        subtitleOf: (cabin) => context.l10n.cabinSelection_drawerCount('${_scope.groupsOf(cabin.id).length}'),
        cabins: _scope.cabins,
        viewedCabinId: _scope.viewedCabinId,
        onCabinTap: _onCabinTap,
        selectedCountByCabin: const {},
        interior: isLoading
            ? Container(
                decoration: MedDecoration.panelDecoration,
                child: _data == null
                    ? const EmptyStateWidget(variant: EmptyStateVariant.cabinData)
                    : const Center(child: MedLoadingIndicator()),
              )
            : CabinOverviewSelectionPanel(
                key: ValueKey(_scope.viewedCabinId),
                cabin: _scope.viewedCabin,
                groups: groups,
                assignments: viewedAssignments,
                selectedUnitIds: {?selectedUnitId},
                allowFaultyTap: true,
                onCellTap: (unit) => _selectUnit(groups, unit),
                onSerumTrayTap: (shelf, _) => _selectUnit(groups, shelf),
              ),
      ),
      right: CabinSelectionContentShell(
        showSearch: false,
        searchQuery: '',
        onSearchQueryChanged: (_) {},
        isLoading: isLoading,
        // M15: göz seçiliyse sağ panelin tamamı seçili göz formu; değilse
        // görüntülenen kabindeki açık arıza / bakım kayıtları.
        content: isLoading
            ? null
            : (state is MasterFaultCellSelected || state is MasterFaultSaving)
            ? _SelectedCellPanel(
                state: state,
                assignment: _assignmentOf(selectedUnitId),
                descriptionController: _descriptionController,
                onStatusChanged: notifier.onStatusChanged,
                onSubmit: () {
                  notifier.onDescriptionChanged(_descriptionController.text);
                  notifier.submit();
                },
              )
            : _ActiveFaultList(
                groups: groups,
                faults: state.faults,
                selectedUnitId: selectedUnitId,
                assignmentOf: _assignmentOf,
                onSelect: (unit) => _selectUnit(groups, unit),
              ),
      ),
    );
  }
}

/// Göz etiketi: "Çekmece adı · G-3". Numara, iç yerleşim panelindeki
/// numarayla aynı sırayı izler (kübikte görsel sıra, iade sütunu hariç).
String _cellLocationLabel(DrawerGroup group, DrawerUnit unit) {
  // #275: sütun = sıra kartı (16 göz → 4, 20 göz → 5; iade kutulu → 4).
  final columns = kubikGroupColumnCount(group);
  var units = group.isKubik ? kubikUnitsInVisualOrder(group.units, columnCount: columns) : group.units;
  if (group.isKubik && group.isReturnDrawer) {
    units = [
      for (var i = 0; i < units.length; i++)
        if (i % columns != columns - 1) units[i],
    ];
  }
  final index = units.indexWhere((u) => u.id == unit.id);
  return index < 0 ? group.name : '${group.name} · G-${index + 1}';
}

String _formatDateTime(DateTime? date) {
  if (date == null) return '—';
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(date.day)}.${two(date.month)}.${date.year} ${two(date.hour)}:${two(date.minute)}';
}

// ── Sol sütun: aktif arızalar ──────────────────────────────────────────────

class _ActiveFaultList extends StatelessWidget {
  const _ActiveFaultList({
    required this.groups,
    required this.faults,
    required this.selectedUnitId,
    required this.assignmentOf,
    required this.onSelect,
  });

  final List<DrawerGroup> groups;
  final List<MasterFault> faults;
  final int? selectedUnitId;
  final MedicineAssignment? Function(int? unitId) assignmentOf;
  final ValueChanged<DrawerUnit> onSelect;

  @override
  Widget build(BuildContext context) {
    // Açık kayıtlar (endDate yok), kabin görselindeki gözlerle eşleşenler.
    final entries = <({DrawerGroup group, DrawerUnit unit, MasterFault fault})>[
      for (final f in faults)
        if (f.endDate == null)
          for (final g in groups)
            for (final u in g.units)
              if (u.id != null && u.id == f.slotId) (group: g, unit: u, fault: f),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: MedSpacing.md,
      children: [
        Row(
          children: [
            Expanded(
              child: MedLabel(text: context.l10n.fault_activeListTitle, variant: MedLabelVariant.monoDetail),
            ),
            MedChip(label: '${entries.length}', size: MedChipSize.sm, shape: MedChipShape.pill),
          ],
        ),
        Expanded(
          child: entries.isEmpty
              ? Center(
                  child: EmptyStateWidget(
                    size: EmptyStateSize.compact,
                    icon: PhosphorIcons.checkCircle(),
                    title: context.l10n.fault_activeListEmpty,
                  ),
                )
              : ListView.separated(
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: MedSpacing.sm),
                  itemBuilder: (context, i) {
                    final e = entries[i];
                    return _ActiveFaultTile(
                      location: _cellLocationLabel(e.group, e.unit),
                      fault: e.fault,
                      medicineName: assignmentOf(e.unit.id)?.medicine?.name,
                      isSelected: e.unit.id == selectedUnitId,
                      onTap: () => onSelect(e.unit),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ActiveFaultTile extends StatelessWidget {
  const _ActiveFaultTile({
    required this.location,
    required this.fault,
    required this.medicineName,
    required this.isSelected,
    required this.onTap,
  });

  final String location;
  final MasterFault fault;
  final String? medicineName;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isMaintenance = fault.workingStatus == CabinWorkingStatus.maintenance;
    final accent = isMaintenance ? MedColors.amber : MedColors.red;
    final label = isMaintenance ? context.l10n.fault_historyStatusMaintenance : context.l10n.fault_historyStatusFault;

    return InkWell(
      onTap: onTap,
      borderRadius: MedRadius.mdAll,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? MedColors.blueLight : MedColors.surface,
          borderRadius: MedRadius.mdAll,
        ),
        foregroundDecoration: BoxDecoration(borderRadius: MedRadius.mdAll, border: Border.all(color: isSelected ? MedColors.blue : MedColors.border, width: isSelected ? 1.5 : 1)),
        child: Row(
          spacing: 10,
          children: [
            MedStatusBar(color: accent, height: 52, width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: MedTextStyles.titleMd(color: MedColors.text),
                  ),
                  Text(
                    medicineName ?? context.l10n.drawerStatus_empty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: MedTextStyles.bodyLg(
                      color: medicineName != null ? MedColors.text2 : MedColors.text4,
                      weight: FontWeight.w500,
                    ),
                  ),
                  Row(
                    spacing: 4,
                    children: [
                      Icon(PhosphorIcons.clock(), size: 13, color: MedColors.text3),
                      Text(_formatDateTime(fault.startDate), style: MedTextStyles.monoSm(color: MedColors.text3)),
                    ],
                  ),
                ],
              ),
            ),
            MedChip(label: label, mono: false, style: isMaintenance ? MedChipStyle.warning : MedChipStyle.danger),
          ],
        ),
      ),
    );
  }
}

// ── Seçili göz (M15) ───────────────────────────────────────────────────────

/// "Ç4 · B4" — iç yerleşimdeki göz kodu.
String _cellCode(DrawerGroup group, DrawerUnit unit) {
  final slot = group.slot;
  final no = group.isKubik ? (slot.address ?? slot.orderNumber) : (slot.orderNumber ?? slot.address);
  return 'Ç${no ?? '?'} · ${compactUnitLabel(unit, kubik: group.isKubik)}';
}

Text _eyebrow(String text) => Text(
  text,
  style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, letterSpacing: 1.2, color: MedColors.text3),
);

class _SelectedCellPanel extends StatelessWidget {
  const _SelectedCellPanel({
    required this.state,
    required this.assignment,
    required this.descriptionController,
    required this.onStatusChanged,
    required this.onSubmit,
  });

  final MasterFaultState state;
  final MedicineAssignment? assignment;
  final TextEditingController descriptionController;
  final ValueChanged<int> onStatusChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = state;
    if (s is MasterFaultSaving) return const Center(child: MedLoadingIndicator());
    if (s is! MasterFaultCellSelected) return const SizedBox.shrink();
    final a = assignment;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              Row(
                spacing: 14,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: MedColors.blue, borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      _cellCode(s.selectedGroup, s.selectedUnit),
                      style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 16, color: Colors.white),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      a?.medicine?.name ?? l10n.fault_noAssignedMedicine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: MedFonts.title,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: a?.medicine == null ? MedColors.text3 : MedColors.text,
                      ),
                    ),
                  ),
                ],
              ),
              if (a?.medicine != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StatChip(label: l10n.cabinAssignmentList_stockColumn, value: a!.totalQuantity.formatFractional),
                    _StatChip(
                      label: l10n.cabinAssignmentList_limitsColumn,
                      value:
                          '${a.minQuantity.formatFractional} / ${a.criticalQuantity.formatFractional} / ${a.maxQuantity.formatFractional}',
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              if (!s.isNewRecord) ...[
                _ActiveRecordBanner(fault: s.activeFault!, onClose: s.canSubmit ? onSubmit : null),
                const SizedBox(height: 16),
              ] else ...[
                _eyebrow(l10n.fault_newRecordEyebrow),
                const SizedBox(height: 8),
                _RecordTypeSelector(selectedStatus: s.selectedStatus, onChanged: onStatusChanged),
                const SizedBox(height: 16),
              ],
              Text(
                l10n.fault_descriptionSectionLabel,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: descriptionController,
                minLines: 3,
                maxLines: 4,
                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text),
                decoration: InputDecoration(
                  hintText: l10n.fault_descriptionHint,
                  hintStyle: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text4),
                  filled: true,
                  fillColor: MedColors.surface2,
                  contentPadding: const EdgeInsets.all(16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: MedColors.border, width: 1.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: MedColors.border, width: 1.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: MedColors.blue, width: 1.5),
                  ),
                ),
              ),
              if (s.faultHistory.isNotEmpty) ...[
                const SizedBox(height: 20),
                _eyebrow(l10n.fault_historyEyebrow),
                const SizedBox(height: 8),
                _History(history: s.faultHistory),
              ],
            ],
          ),
        ),
        if (s.isNewRecord) ...[
          const SizedBox(height: 16),
          const Divider(height: 1, thickness: 1, color: MedColors.border2),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: MedButton(
              label: l10n.fault_createRecordButton,
              size: MedButtonSize.lg,
              variant: s.selectedStatus == CabinWorkingStatus.maintenance
                  ? MedButtonVariant.primary
                  : MedButtonVariant.danger,
              onPressed: s.canSubmit ? onSubmit : null,
            ),
          ),
        ],
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Text(label, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text2)),
          Text(
            value,
            style: const TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: MedColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Açık kayıt şeridi: arıza kırmızı, bakım sarı; sağda "Kaydı Sonlandır".
class _ActiveRecordBanner extends StatelessWidget {
  const _ActiveRecordBanner({required this.fault, required this.onClose});

  final IFaultRecord fault;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isMaintenance = fault.workingStatus == CabinWorkingStatus.maintenance;
    final tone = isMaintenance ? MedTone.warning : MedTone.error;
    final c = MedSemanticColors.of(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(color: c.background, borderRadius: BorderRadius.circular(12)),
      child: Row(
        spacing: 14,
        children: [
          Icon(isMaintenance ? PhosphorIcons.wrench() : PhosphorIcons.xCircle(), size: 26, color: c.foreground),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  isMaintenance ? l10n.fault_activeMaintenanceTitle : l10n.fault_activeFaultTitle,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                Text(
                  l10n.fault_activeRecordHint,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text2),
                ),
              ],
            ),
          ),
          MedButton(
            label: l10n.fault_closeFaultButton,
            variant: isMaintenance ? MedButtonVariant.primary : MedButtonVariant.danger,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.history});

  final List<IFaultRecord> history;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      foregroundDecoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: MedColors.border)),
      child: Column(
        children: [
          for (var i = 0; i < history.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                border: i == history.length - 1 ? null : const Border(bottom: BorderSide(color: MedColors.border2)),
              ),
              child: Row(
                spacing: 12,
                children: [
                  SizedBox(
                    width: 80,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: history[i].workingStatus == CabinWorkingStatus.maintenance
                          ? DsStatusPill.tone(label: l10n.fault_historyStatusMaintenance, tone: MedTone.warning)
                          : DsStatusPill.tone(label: l10n.fault_historyStatusFault, tone: MedTone.error),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          (history[i].description ?? '').isEmpty ? '—' : history[i].description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: MedFonts.sans,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: MedColors.text,
                          ),
                        ),
                        Text(
                          _formatDateTime(history[i].startDate),
                          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                        ),
                      ],
                    ),
                  ),
                  history[i].endDate == null
                      ? DsStatusPill.tone(label: l10n.fault_historyActiveBadge, tone: MedTone.error)
                      : DsStatusPill.tone(label: l10n.fault_historyStatusCompleted, tone: MedTone.success),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ── Kayıt tipi seçimi (Arıza / Bakım) ──────────────────────────────────────

/// İki büyük seçenek (M15): seçili olan kendi renginde (arıza kırmızı,
/// bakım sarı) zemin + 2 px çerçeve.
class _RecordTypeSelector extends StatelessWidget {
  const _RecordTypeSelector({required this.selectedStatus, required this.onChanged});

  final CabinWorkingStatus selectedStatus;

  /// 0 → arıza, 1 → bakım (notifier.onStatusChanged ile aynı sözleşme).
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget option(String label, MedTone tone, bool selected, VoidCallback onTap) {
      final c = MedSemanticColors.of(tone);
      return Expanded(
        child: Material(
          color: selected ? c.background : MedColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: selected ? c.foreground : MedColors.border, width: selected ? 2 : 1.5),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: SizedBox(
              height: 56,
              child: Center(
                child: Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: selected ? c.foreground : MedColors.text2,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      spacing: 12,
      children: [
        option(
          context.l10n.fault_faultSegmentLabel,
          MedTone.error,
          selectedStatus == CabinWorkingStatus.faulty,
          () => onChanged(0),
        ),
        option(
          context.l10n.fault_maintenanceSegmentLabel,
          MedTone.warning,
          selectedStatus == CabinWorkingStatus.maintenance,
          () => onChanged(1),
        ),
      ],
    );
  }
}
