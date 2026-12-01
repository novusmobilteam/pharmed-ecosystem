import 'package:flutter/material.dart';
import '../../../core/core.dart';
import '../../../../widgets/side_panel.dart';
import '../parts/branch/notifier/branch_notifier.dart';
import '../parts/branch/view/branch_form_panel.dart';
import '../parts/branch/view/branch_table_view.dart';
import '../parts/service/view/service_form_panel.dart';
import '../notifier/station_setup_notifier.dart';
import '../parts/station/view/station_form_panel.dart';
import '../parts/warehouse/view/warehouse_form_panel.dart';
import 'station_setup_wizard_view.dart';
import 'package:provider/provider.dart';

import '../parts/service/notifier/service_notifier.dart';
import '../parts/service/view/service_table_view.dart';
import '../parts/station/notifier/station_notifier.dart';
import '../parts/station/view/station_table_view.dart';
import '../parts/warehouse/notifier/warehouse_notifier.dart';
import '../parts/warehouse/view/warehouse_table_view.dart';

class StationSetupScreen extends StatelessWidget {
  const StationSetupScreen({super.key, required this.menu});

  final MenuItem menu;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StationSetupNotifier()),
        ChangeNotifierProvider(
          create: (_) =>
              StationNotifier(getStationsUseCase: context.read(), deleteStationUseCase: context.read())..fetch(),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              WarehouseNotifier(getWarehousesUseCase: context.read(), deleteWarehouseUseCase: context.read())..fetch(),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              ServiceNotifier(getServicesUseCase: context.read(), deleteServiceUseCase: context.read())..fetch(),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              BranchNotifier(getBranchesUseCase: context.read(), deleteBranchUseCase: context.read())..fetch(),
        ),
      ],
      child: Consumer<StationSetupNotifier>(
        builder: (context, notifier, _) {
          final titles = [
            context.l10n.stationSetup_screen_stationTabTitle,
            context.l10n.stationSetup_screen_serviceTabTitle,
            context.l10n.stationSetup_screen_warehouseTabTitle,
            context.l10n.stationSetup_screen_branchTabTitle,
          ];
          final onAddLabels = [
            context.l10n.stationSetup_station_formTitleNew,
            context.l10n.stationSetup_service_formTitleNew,
            context.l10n.stationSetup_warehouse_formTitleNew,
            context.l10n.stationSetup_branch_formTitleNew,
          ];
          return MedResponsiveLayout(
            mobile: const MedMobileLayout(),
            tablet: const MedTabletLayout(),
            desktop: MedDesktopLayout(
              menu: menu,
              actions: [
                MedButton(
                  onPressed: () => _onAdd(context, notifier.activeIndex),
                  label: onAddLabels.elementAt(notifier.activeIndex),
                ),
                MedButton(
                  onPressed: () => _showStationSetupWizardView(context),
                  label: context.l10n.stationSetup_screen_setupWizardButton,
                ),
              ],
              child: SidePanelWrapper(
                isOpen: notifier.isPanelOpen,
                width: 480,
                panel: switch (notifier.panelType) {
                  StationPanelType.station => StationFormPanel(),
                  StationPanelType.service => ServiceFormPanel(),
                  StationPanelType.warehouse => WarehouseFormPanel(),
                  StationPanelType.branch => BranchFormPanel(),
                  null => const SizedBox.shrink(),
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 660,
                      child: MedSegmentedButton(
                        selectedIndex: notifier.activeIndex,
                        onChanged: (index) => notifier.activeIndex = index,
                        labels: titles,
                      ),
                    ),
                    SizedBox(height: 10),
                    Expanded(
                      child: IndexedStack(
                        index: notifier.activeIndex,
                        children: [StationTableView(), ServiceTableView(), WarehouseTableView(), BranchTableView()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

void _onAdd(BuildContext context, int index) {
  final notifier = context.read<StationSetupNotifier>();
  switch (index) {
    case 0:
      notifier.openStationPanel();
    case 1:
      notifier.openServicePanel();
    case 2:
      notifier.openWarehousePanel();
    case 3:
      notifier.openBranchPanel();
  }
}

Future<void> _showStationSetupWizardView(BuildContext context) async {
  final result = await showDialog<bool?>(context: context, builder: (context) => StationSetupWizardView());

  if (context.mounted && result == true) {
    context.read<StationNotifier>().fetch();
  }
}
