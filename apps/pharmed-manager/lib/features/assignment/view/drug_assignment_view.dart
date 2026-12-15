part of 'assignment_screen.dart';

class DrugAssignmentView extends StatelessWidget {
  const DrugAssignmentView({super.key, required this.menu});

  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return MedResponsiveLayout(
      mobile: MedMobileLayout(),
      tablet: MedTabletLayout(),
      desktop: MedDesktopLayout(
        menu: menu,
        child: ChangeNotifierProvider(
          create: (context) => DrugAssignmentNotifier(
            getStationsUseCase: context.read(),
            getCabinsByStationUseCase: context.read(),
            getAssignmentsUseCase: context.read(),
            getCabinVisualizerDataUseCase: context.read(),
            deleteAssignmentUseCase: context.read(),
          )..init(),
          child: Consumer<DrugAssignmentNotifier>(
            builder: (context, notifier, _) {
              return Row(
                spacing: 12.0,
                children: [
                  // G21: kabin görünümü solda, atama tablosu sağda.
                  Expanded(
                    flex: 3,
                    child: CabinAssignmentMiniPanel(
                      groups: notifier.groups,
                      assignments: notifier.assignments,
                      selectedUnitId: notifier.selectedUnitId,
                      onCellTap: (unit, {required isEmpty}) => _onEditAssignment(context, notifier, unitId: unit.id!),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: ManagerTableView<MedicineAssignment>(
                      columnDefs: _buildColumnDefs(context, notifier.assignments),
                      rows: notifier.assignments,
                      rowKey: (a) => a.id ?? identityHashCode(a),
                      filters: [
                        ManagerTreeSelect(
                          title: context.l10n.stationStock_table_cabinNameColumn,
                          categories: notifier.sideCategories,
                          selectedId: notifier.selectedCategoryId,
                          onChanged: notifier.selectCategory,
                        ),
                      ],
                      isLoading: notifier.isFetching,
                      totalCount: notifier.assignments.length,
                      // Seçili göz (mini panel) satırı vurgulu; çift tık düzenler.
                      activeRowKey: notifier.assignments
                          .where((a) => a.cabinDrawerId != null && a.cabinDrawerId == notifier.selectedUnitId)
                          .map((a) => a.id ?? identityHashCode(a))
                          .firstOrNull,
                      onOpenDetail: (assignment) => _onEditAssignment(
                        context,
                        notifier,
                        unitId: assignment.cabinDrawerId!,
                        assignment: assignment,
                      ),
                      rowActions: [
                        TableActionItem<MedicineAssignment>(
                          icon: PhosphorIcons.pen(),
                          tooltip: context.l10n.common_editTooltip,
                          onPressed: (assignment) => _onEditAssignment(
                            context,
                            notifier,
                            unitId: assignment.cabinDrawerId!,
                            assignment: assignment,
                          ),
                        ),

                        TableActionItem<MedicineAssignment>(
                          icon: PhosphorIcons.trash(),
                          tooltip: context.l10n.common_deleteTooltip,
                          color: MedColors.red,
                          onPressed: (assignment) => MessageUtils.showConfirmDeleteDialog(
                            context: context,
                            onConfirm: () {
                              notifier.deleteAssignment(
                                assignment,
                                onSuccess: () {
                                  MessageUtils.showSuccessSnackbar(
                                    context,
                                    context.l10n.common_operationSuccessMessage,
                                  );
                                },
                                onFailed: (msg) => MessageUtils.showErrorDialog(context, msg),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

void _onEditAssignment(
  BuildContext context,
  DrugAssignmentNotifier notifier, {
  required int unitId,
  MedicineAssignment? assignment,
}) {
  final unit = notifier.findUnit(unitId);
  if (unit == null) return;

  notifier.selectUnit(unitId);
  final existing = assignment ?? notifier.assignments.firstWhereOrNull((a) => a.cabinDrawerId == unitId);

  showDialog(
    context: context,
    builder: (_) => DrugAssignmentFormDialog(
      cabinId: notifier.selectedCabinId!,
      unit: unit,
      existingAssignment: existing,
      onSuccess: () => notifier.refreshAssignments(),
    ),
  );
}

List<TableColumnDef<MedicineAssignment>> _buildColumnDefs(BuildContext context, List<MedicineAssignment> assignments) {
  return [
    // G21: göz konumu (Ç<sıra> · <göz>) ilk sütun.
    TableColumnDef(
      title: context.l10n.assignment_columnCell,
      flex: 0.7,
      displayValue: (item) => _cellLabel(item),
      sortValue: (item) => (item.drawerUnit?.drawerSlot?.orderNumber ?? 0) * 1000 + (item.drawerUnit?.orderNo ?? 0),
      cellBuilder: (item) => MedTableCell.mono(_cellLabel(item)),
    ),
    TableColumnDef(
      title: context.l10n.assignment_idle_columnDrug,
      flex: 2,
      displayValue: (item) => item.medicine?.name,
    ),
    // Min / Kritik / Maks tek sütunda.
    TableColumnDef(
      title: context.l10n.assignment_columnThresholds,
      displayValue: (item) => [
        _quantityLabel(context, item.minQuantity, item),
        _quantityLabel(context, item.criticalQuantity, item),
        _quantityLabel(context, item.maxQuantity, item),
      ].join(' / '),
      cellBuilder: (item) => MedTableCell.mono(
        [
          _quantityLabel(context, item.minQuantity, item),
          _quantityLabel(context, item.criticalQuantity, item),
          _quantityLabel(context, item.maxQuantity, item),
        ].join(' / '),
      ),
    ),
  ];
}

String _cellLabel(MedicineAssignment a) {
  final slot = a.drawerUnit?.drawerSlot?.orderNumber;
  final cell = a.drawerUnit?.compartmentNo;
  if (slot == null && cell == null) return '—';
  return [if (slot != null) 'Ç$slot', if (cell != null) '$cell'].join(' · ');
}

String _quantityLabel(BuildContext context, num? quantity, MedicineAssignment assignment) {
  return assignment.quantityLabel(quantity);
}
