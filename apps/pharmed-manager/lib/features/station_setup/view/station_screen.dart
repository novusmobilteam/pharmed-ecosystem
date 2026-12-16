import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../../../widgets/side_panel.dart';
import '../../../core/core.dart';
import '../notifier/station_setup_notifier.dart';
import '../parts/branch/notifier/branch_notifier.dart';
import '../parts/branch/view/branch_form_panel.dart';
import '../parts/branch/view/branch_table_view.dart';
import '../parts/service/notifier/service_notifier.dart';
import '../parts/service/view/service_form_panel.dart';
import '../parts/service/view/service_table_view.dart';
import '../parts/station/notifier/station_notifier.dart';
import '../parts/station/view/station_form_panel.dart';
import '../parts/station/view/station_table_view.dart';
import '../parts/warehouse/notifier/warehouse_notifier.dart';
import '../parts/warehouse/view/warehouse_form_panel.dart';
import '../parts/warehouse/view/warehouse_table_view.dart';
import 'station_setup_wizard_view.dart';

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
          // Sekme sırası G16'daki gibi: Şube · Servis · Depo · İstasyon
          // (notifier indeksleri: 0 istasyon, 1 servis, 2 depo, 3 şube).
          const order = [3, 1, 2, 0];
          final titles = {
            0: context.l10n.stationSetup_screen_stationTabTitle,
            1: context.l10n.stationSetup_screen_serviceTabTitle,
            2: context.l10n.stationSetup_screen_warehouseTabTitle,
            3: context.l10n.stationSetup_screen_branchTabTitle,
          };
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
                  onPressed: () => _showStationSetupWizardView(context),
                  size: MedButtonSize.sm,
                  variant: MedButtonVariant.secondary,
                  prefixIcon: Icon(PhosphorIcons.magicWand(), size: 14),
                  label: context.l10n.stationSetup_screen_setupWizardButton,
                ),
                MedButton(
                  onPressed: () => _onAdd(context, notifier.activeIndex),
                  size: MedButtonSize.sm,
                  prefixIcon: Icon(PhosphorIcons.plus(), size: 14, color: Colors.white),
                  label: onAddLabels.elementAt(notifier.activeIndex),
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
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    //const SizedBox(width: 260, child: _OrgTree()),
                    //const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SidePanelTabs(
                            labels: [for (final i in order) titles[i]!],
                            selected: order.indexOf(notifier.activeIndex),
                            onChanged: (i) => notifier.activeIndex = order[i],
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: IndexedStack(
                              index: notifier.activeIndex,
                              children: const [
                                StationTableView(),
                                ServiceTableView(),
                                WarehouseTableView(),
                                BranchTableView(),
                              ],
                            ),
                          ),
                        ],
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

/// Organizasyon ağacı (G16): şube → servisler ve istasyonlar. Şubeye tıklamak
/// istasyon ve servis tablolarını süzer; servis/istasyona tıklamak formunu açar.
/// Depolar şubeye bağlı değildir, istasyonun altında gösterilir.
class _OrgTree extends StatelessWidget {
  const _OrgTree();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final setup = context.watch<StationSetupNotifier>();
    final branches = context.watch<BranchNotifier>().items;
    final services = context.watch<ServiceNotifier>().items;
    final stations = context.watch<StationNotifier>().items;

    return Container(
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MedColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.stationSetup_orgTitle,
                    style: const TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                  ),
                ),
                MedButton(
                  label: l10n.stationSetup_addBranch,
                  variant: MedButtonVariant.text,
                  size: MedButtonSize.sm,
                  prefixIcon: Icon(PhosphorIcons.plus(), size: 14),
                  onPressed: () => setup.openBranchPanel(),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: MedColors.border2),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(8),
              children: [
                _TreeRow(
                  icon: PhosphorIcons.buildings(),
                  label: l10n.report_allOption,
                  trailing: '${stations.length}',
                  selected: setup.branchFilterId == null,
                  onTap: () => setup.selectBranchFilter(null),
                ),
                for (final b in branches) ...[
                  _TreeRow(
                    icon: PhosphorIcons.buildingOffice(),
                    label: b.name ?? '-',
                    trailing: '${stations.where((s) => stationBranchId(s) == b.id).length}',
                    selected: setup.branchFilterId == b.id,
                    onTap: () => setup.selectBranchFilter(setup.branchFilterId == b.id ? null : b.id),
                  ),
                  // Seçili şubenin altı açılır.
                  if (setup.branchFilterId == b.id) ...[
                    for (final sv in services.where((x) => x.branch?.id == b.id))
                      _TreeRow(
                        depth: 1,
                        icon: PhosphorIcons.bed(),
                        label: sv.name ?? '-',
                        trailing: l10n.stationSetup_bedCount(
                          '${sv.rooms.fold<int>(0, (sum, r) => sum + r.beds.length)}',
                        ),
                        selected: setup.panelType == StationPanelType.service && setup.selectedService?.id == sv.id,
                        onTap: () {
                          setup.activeIndex = 1;
                          setup.openServicePanel(service: sv);
                        },
                      ),
                    for (final st in stations.where((x) => stationBranchId(x) == b.id))
                      _TreeRow(
                        depth: 1,
                        icon: PhosphorIcons.desktopTower(),
                        label: st.name ?? '-',
                        trailing: st.materialWarehouse?.name,
                        selected: setup.panelType == StationPanelType.station && setup.selectedStation?.id == st.id,
                        onTap: () {
                          setup.activeIndex = 0;
                          setup.openStationPanel(station: st);
                        },
                      ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TreeRow extends StatelessWidget {
  const _TreeRow({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailing,
    this.depth = 0,
  });

  final IconData icon;
  final String label;
  final String? trailing;
  final bool selected;
  final VoidCallback onTap;
  final int depth;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? MedColors.blueLight : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Container(
          height: 34,
          padding: EdgeInsets.only(left: 8.0 + depth * 18, right: 8),
          child: Row(
            children: [
              Icon(icon, size: 15, color: selected ? MedColors.blueText : MedColors.text3),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 13,
                    fontWeight: depth == 0 ? FontWeight.w600 : FontWeight.w400,
                    color: selected ? MedColors.blueText : MedColors.text,
                  ),
                ),
              ),
              if (trailing != null && trailing!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(
                    trailing!,
                    maxLines: 1,
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text3),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
