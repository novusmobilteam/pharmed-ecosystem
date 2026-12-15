import 'package:flutter/material.dart';
import 'package:pharmed_manager/features/station_setup/notifier/station_setup_notifier.dart';

import 'package:provider/provider.dart';

import '../../../../../core/core.dart';

import '../notifier/station_notifier.dart';
import 'station_form_panel.dart' show stationBranchId, stationBranchName;

class StationTableView extends StatelessWidget {
  const StationTableView({super.key});

  @override
  Widget build(BuildContext context) {
    final setup = context.watch<StationSetupNotifier>();
    return Consumer<StationNotifier>(
      builder: (context, notifier, _) {
        final branchId = setup.branchFilterId;
        return ManagerTableView<Station>(
          columnDefs: _buildColumnDefs(context),
          // Ağaçta şube seçiliyse yalnız o şubenin istasyonları.
          rows: branchId == null ? notifier.items : notifier.items.where((s) => stationBranchId(s) == branchId).toList(),
          activeRowKey: setup.panelType == StationPanelType.station ? setup.selectedStation?.id : null,
          rowKey: (station) => station.id ?? identityHashCode(station),
          onSearch: notifier.search,
          isLoading: notifier.isLoading(notifier.fetchOp) || notifier.isLoading(notifier.deleteOp),
          totalCount: branchId == null ? notifier.totalCount : null,
          hasMore: notifier.hasMore,
          isLoadingMore: notifier.isLoadingMore,
          onLoadMore: notifier.loadMore,
          hasError: notifier.hasLoadError,
          onRetry: notifier.fetch,
          onOpenDetail: (station) => context.read<StationSetupNotifier>().openStationPanel(station: station),
          rowActions: [
            TableActionItem.edit(
              context: context,
              onPressed: (station) => context.read<StationSetupNotifier>().openStationPanel(station: station),
            ),
            TableActionItem.delete(context: context, onPressed: (station) => _onDelete(context, notifier, station)),
          ],
        );
      },
    );
  }
}

void _onDelete(BuildContext context, StationNotifier notifier, Station station) {
  MessageUtils.showConfirmDeleteDialog(
    context: context,
    onConfirm: () async {
      await notifier.deleteStation(
        station,
        onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
        onSuccess: (msg) =>
            MessageUtils.showSuccessSnackbar(context, msg ?? context.l10n.common_operationSuccessMessage),
      );
    },
  );
}

/// G16 sütunları: istasyon · şube · depo · servisler · client kurulumu; ardından
/// izin ve çalışma tipi sütunları.
List<TableColumnDef<Station>> _buildColumnDefs(BuildContext context) => [
  TableColumnDef(title: context.l10n.tableCore_stationNameColumn, flex: 1.6, displayValue: (item) => item.title),
  TableColumnDef(title: context.l10n.stationSetup_station_branchColumn, displayValue: stationBranchName),
  TableColumnDef(
    title: context.l10n.tableCore_stationDrugWarehouseColumn,
    displayValue: (item) => item.materialWarehouse?.name,
  ),
  TableColumnDef(
    title: context.l10n.stationSetup_station_servicesColumn,
    flex: 1.6,
    displayValue: (item) {
      final names = {item.service?.name, ...item.services.map((e) => e.name)}.whereType<String>().toList();
      return names.isEmpty ? '-' : names.join(', ');
    },
  ),
  TableColumnDef(
    title: context.l10n.stationSetup_station_clientSetupColumn,
    displayValue: (item) => _clientSetupLabel(context, item),
    cellBuilder: (item) => MedTableCell.badge(
      _clientSetupLabel(context, item),
      tone: _isInstalled(item) ? MedTone.success : MedTone.neutral,
    ),
  ),
  TableColumnDef(title: context.l10n.tableCore_stationDrugColumn, displayValue: (item) => item.drugStatus.label),
  TableColumnDef(
    title: context.l10n.tableCore_stationConsumableWarehouseColumn,
    displayValue: (item) => item.medicalConsumableWarehouse?.name,
  ),
  TableColumnDef(title: context.l10n.tableCore_stationWorkingTypeColumn, displayValue: (item) => item.type?.label),
];

/// Client kurulumu: istasyona bir cihaz (mac) bağlandıysa kurulmuştur.
bool _isInstalled(Station s) => (s.macAddress ?? '').isNotEmpty;

String _clientSetupLabel(BuildContext context, Station s) => _isInstalled(s)
    ? context.l10n.stationSetup_station_installed('${s.cabins.length}')
    : context.l10n.stationSetup_station_notInstalled;
