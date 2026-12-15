part of 'cabin_temperature_report_screen.dart';

/// İstasyon Sıcaklık Listesi (Claude Design "Rapor – Manager Sıcaklık Listesi"):
/// istasyon, tarih ve "Yalnızca limit dışı"; limit dışı değerler kırmızı,
/// Durum sütunu hangi ölçümün hangi sınırı aştığını yazar.
class TableView extends StatelessWidget {
  const TableView({super.key, required this.menu});

  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return Consumer<CabinTemperatureReportNotifier>(
      builder: (context, notifier, _) {
        final l10n = context.l10n;
        return ReportView<CabinTemperatureValue>(
          menu: menu,
          columnDefs: _buildColumnDefs(context),
          rows: notifier.items,
          rowKey: (item) => item.id ?? identityHashCode(item),
          filters: [
            ReportStationSelect(stations: notifier.stations, value: notifier.selectedStation, onChanged: notifier.selectStation),
            MedDateRangeField(value: notifier.activeDateRange, onChanged: notifier.setDateRange, now: ServerClock.now),
            MedToggle(
              value: notifier.showOutOfRange,
              onChanged: (_) => notifier.toggleOutOfRange(),
              label: l10n.cabinTemperature_onlyOutOfRange,
            ),
            Text(
              l10n.cabinTemperature_limitsHint,
              style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12.5, color: MedColors.text3),
            ),
          ],
          onSearch: notifier.search,
          needsSelection: notifier.selectedStation == null,
          totalCount: notifier.totalCount,
          hasMore: notifier.hasMore,
          isLoading: notifier.isFetching,
          isLoadingMore: notifier.isLoadingMore,
          onLoadMore: notifier.loadMore,
          // Servis/parse hatası boş tablo gibi görünmesin. [#416]
          hasError: notifier.hasLoadError || notifier.isFetchFailed,
          errorMessage: notifier.statusMessage,
          onRetry: notifier.fetch,
        );
      },
    );
  }
}

/// Değer yoksa `null°C` yerine `-` gösterir. [#416]
String _formatMeasure(double? value, String unit) =>
    value == null ? '-' : (unit == '%' ? '%${value.toStringAsFixed(0)}' : '${value.toStringAsFixed(1)} $unit');

/// Limit dışı değer kırmızı, diğerleri normal.
Widget _measureCell(double? value, String unit, bool? outOfRange) =>
    MedTableCell.number(_formatMeasure(value, unit), tone: outOfRange == true ? MedTone.error : null);

/// Durum: limit dışı ölçümler ("İç sıcaklık > 25 °C"); birden fazlaysa adları.
List<(String, String)> _reasons(BuildContext context, CabinTemperatureValue item) {
  final l10n = context.l10n;
  /// (ölçüm adı, ayrıntı) — ayrıntı ör. "İç sıcaklık > 25 °C".
  (String, String) detail(String measure, double? v, int? low, int? high, String unit) {
    String lim(int x) => unit == '%' ? '%$x' : '$x $unit';
    if (v != null && high != null && v > high) return (measure, l10n.cabinTemperature_statusAbove(measure, lim(high)));
    if (v != null && low != null && v < low) return (measure, l10n.cabinTemperature_statusBelow(measure, lim(low)));
    return (measure, measure);
  }

  return [
    if (item.isInsideTemperatureOutOfRange == true)
      detail(l10n.cabinTemperature_header_inside, item.insideTemperature, item.bottomTemperatureInside, item.topTemperatureInside, '°C'),
    if (item.isOutsideTemperatureOutOfRange == true)
      detail(l10n.cabinTemperature_header_outside, item.outsideTemperature, item.bottomTemperatureOutside, item.topTemperatureOutside, '°C'),
    if (item.isHumidityOutOfRange == true)
      detail(l10n.cabinTemperature_header_humidity, item.humidity, item.bottomLimitHumidity, item.topLimitHumidity, '%'),
  ];
}

String _statusText(BuildContext context, CabinTemperatureValue item) {
  final reasons = _reasons(context, item);
  if (reasons.isEmpty) {
    return item.isOutOfRange == true ? context.l10n.cabinTemperature_header_status : context.l10n.cabinTemperature_statusNormal;
  }
  return reasons.length == 1 ? reasons.single.$2 : reasons.map((r) => r.$1).join(', ');
}

List<TableColumnDef<CabinTemperatureValue>> _buildColumnDefs(BuildContext context) {
  final l10n = context.l10n;
  return [
    TableColumnDef(
      title: l10n.cabinTemperature_header_dateTime,
      displayValue: (item) => item.createdDate?.formattedDateTime,
      sortValue: (item) => item.createdDate,
      cellBuilder: (item) => MedTableCell.mono(item.createdDate?.formattedDateTime),
    ),
    TableColumnDef(title: l10n.cabinTemperature_table_cabinColumn, displayValue: (item) => item.cabinName),
    TableColumnDef(
      title: l10n.cabinTemperature_header_inside,
      numeric: true,
      displayValue: (item) => _formatMeasure(item.insideTemperature, '°C'),
      sortValue: (item) => item.insideTemperature,
      cellBuilder: (item) => _measureCell(item.insideTemperature, '°C', item.isInsideTemperatureOutOfRange),
    ),
    TableColumnDef(
      title: l10n.cabinTemperature_header_outside,
      numeric: true,
      displayValue: (item) => _formatMeasure(item.outsideTemperature, '°C'),
      sortValue: (item) => item.outsideTemperature,
      cellBuilder: (item) => _measureCell(item.outsideTemperature, '°C', item.isOutsideTemperatureOutOfRange),
    ),
    TableColumnDef(
      title: l10n.cabinTemperature_header_humidity,
      numeric: true,
      displayValue: (item) => _formatMeasure(item.humidity, '%'),
      sortValue: (item) => item.humidity,
      cellBuilder: (item) => _measureCell(item.humidity, '%', item.isHumidityOutOfRange),
    ),
    TableColumnDef(
      title: l10n.cabinTemperature_header_status,
      flex: 1.6,
      displayValue: (item) => _statusText(context, item),
      cellBuilder: (item) => MedTableCell.badge(
        _statusText(context, item),
        tone: item.isOutOfRange == true || _reasons(context, item).isNotEmpty ? MedTone.error : MedTone.success,
      ),
    ),
  ];
}
