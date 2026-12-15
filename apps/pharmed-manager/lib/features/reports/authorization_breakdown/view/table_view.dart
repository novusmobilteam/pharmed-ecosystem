part of 'authorization_breakdown_report_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key, required this.notifier, required this.menu});

  final AuthorizationBreakdownReportNotifier notifier;
  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return ReportView<AuthorizationBreakdown>(
      menu: menu,
      columnDefs: _buildColumnDefs(context),
      rows: notifier.items,
      rowKey: identityHashCode,
      filters: [
        ReportStationSelect(stations: notifier.stations, value: notifier.selectedStation, onChanged: notifier.selectStation),
        MedDateRangeField(value: notifier.activeDateRange, onChanged: notifier.setDateRange, now: ServerClock.now),
      ],
      onSearch: notifier.search,
      needsSelection: notifier.selectedStation == null,
      totalCount: notifier.totalCount,
      hasMore: notifier.hasMore,
      isLoading: notifier.isFetching,
      isLoadingMore: notifier.isLoadingMore,
      onLoadMore: notifier.loadMore,
      hasError: notifier.hasLoadError,
      onRetry: notifier.fetch,
    );
  }
}


List<TableColumnDef<AuthorizationBreakdown>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(
    title: context.l10n.tableCore_authorizationBreakdownDateColumn,
    displayValue: (item) => item.applicationDate?.formattedDateTime,
    sortValue: (item) => item.applicationDate,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_authorizationBreakdownPatientColumn,
    displayValue: (item) => item.patientFullName,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_authorizationBreakdownMaterialColumn,
    flex: 2,
    displayValue: (item) => item.medicine?.name ?? item.materialName,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_authorizationBreakdownQuantityColumn,
    numeric: true,
    displayValue: (item) => item.medicine?.backendQuantityLabel(item.quantity) ?? item.quantity.formatFractional,
    sortValue: (item) => item.quantity,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_authorizationBreakdownTypeColumn,
    displayValue: (item) => _typeLabel(context, item),
  ),
  TableColumnDef(
    title: context.l10n.tableCore_authorizationBreakdownUserColumn,
    displayValue: (item) => item.userFullName,
  ),
  TableColumnDef(
    title: context.l10n.tableCore_authorizationBreakdownStationColumn,
    displayValue: (item) => item.stationName,
  ),
];

/// Kırım tipi: serbest erişim önceliklidir (bir alım ikisini birden taşırsa).
String? _typeLabel(BuildContext context, AuthorizationBreakdown item) {
  if (item.isFreeAccessCollect) return context.l10n.report_authorizationBreakdown_freeAccessType;
  if (item.isOrderlessCollect) return context.l10n.report_authorizationBreakdown_orderlessType;
  return null;
}
