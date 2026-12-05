part of 'cabin_temperature_report_screen.dart';

class TableView extends StatelessWidget {
  const TableView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CabinTemperatureReportNotifier>(
      builder: (context, notifier, _) {
        return MedTable(
          data: notifier.items,
          isLoading: notifier.isFetching,
          // Servis/parse hatası boş tablo gibi görünmesin. [#416]
          emptyWidget: notifier.isFetchFailed
              ? EmptyStateWidget(
                  variant: EmptyStateVariant.custom,
                  icon: PhosphorIcons.warningCircle(),
                  title: context.l10n.emptyState_errorTitle,
                  description: notifier.statusMessage ?? context.l10n.emptyState_errorDescription,
                  onRetry: notifier.fetch,
                  retryLabel: context.l10n.common_retryButton,
                )
              : null,
          enableExcel: true,
          enableSearch: true,
          enablePDF: true,
          enableDateFilter: true,

          // Pagination
          enablePagination: true,
          pageSize: notifier.pageSize,
          currentPage: notifier.currentPage,
          serverTotalCount: notifier.totalCount,
          onPageChanged: notifier.setPage,

          // Filter & Search
          initialDateRange: notifier.dateRange,
          onDateRangeChanged: notifier.setDateRange,
          onSearchChanged: notifier.search,

          // Kategori
          categories: notifier.tableCategories,
          selectedCategoryId: notifier.selectedCategoryId,
          onCategoryChanged: (id) => notifier.selectStation(notifier.stations.firstWhere((s) => s.id.toString() == id)),
          categoryTitle: context.l10n.report_stationsCategoryTitle,
          toolbarActions: [
            MedRectangleIconButton(
              tooltip: !notifier.showOutOfRange
                  ? context.l10n.cabinTemperature_action_showOutOfRange
                  : context.l10n.cabinTemperature_action_showAll,
              iconData: !notifier.showOutOfRange ? PhosphorIcons.bellRinging() : PhosphorIcons.bell(),
              color: MedColors.amberLight,
              iconColor: MedColors.amber,
              onPressed: notifier.toggleOutOfRange,
            ),
          ],

          columnDefs: _buildColumnDefs(context),
        );
      },
    );
  }
}

List<TableColumnDef<CabinTemperatureValue>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(
    title: context.l10n.cabinTemperature_table_dateColumn,
    displayValue: (item) => item.createdDate?.formattedDateTime,
  ),
  TableColumnDef(title: context.l10n.cabinTemperature_table_cabinColumn, displayValue: (item) => item.cabinName),
  TableColumnDef(
    title: context.l10n.cabinTemperature_table_insideTempColumn,
    displayValue: (item) => _formatMeasure(item.insideTemperature, '°C'),
  ),
  TableColumnDef(
    title: context.l10n.cabinTemperature_table_outsideTempColumn,
    displayValue: (item) => _formatMeasure(item.outsideTemperature, '°C'),
  ),
  TableColumnDef(
    title: context.l10n.cabinTemperature_table_humidityColumn,
    displayValue: (item) => _formatMeasure(item.humidity, '%'),
  ),
];

/// Değer yoksa `null°C` yerine `-` gösterir. [#416]
String _formatMeasure(double? value, String unit) => value == null ? '-' : '${value.toStringAsFixed(2)}$unit';
