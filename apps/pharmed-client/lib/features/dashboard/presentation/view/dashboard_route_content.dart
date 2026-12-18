part of 'dashboard_screen.dart';

class DashboardRouteContent extends ConsumerWidget {
  const DashboardRouteContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(dashboardNotifierProvider);
    final currentRoute = notifier.activeRoute;
    final activeMenu = notifier.flattenedMenus?.firstWhereOrNull((m) => m.slug == currentRoute);
    final activeCabin = notifier.activeCabin;
    final cabinData = activeCabin != null ? notifier.cabinVisualizerDataByCabin[activeCabin] : null;
    final deviceMode = notifier.deviceMode;

    final cabinDataByCabinId = <int, CabinVisualizerData>{
      for (final entry in notifier.cabinVisualizerDataByCabin.entries)
        if (entry.key.id != null) entry.key.id!: entry.value,
    };

    final cabinRouteContext = activeMenu != null
        ? CabinRouteContext(menu: activeMenu, cabinData: cabinData, deviceMode: deviceMode, station: notifier.station)
        : null;

    final stationCabinsContext = activeMenu != null
        ? StationCabinsContext(
            menu: activeMenu,
            cabinDataByCabinId: cabinDataByCabinId,
            cabins: notifier.cabins,
            station: notifier.station,
            deviceMode: deviceMode,
          )
        : null;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => ref.read(authNotifierProvider.notifier).onUserActivity(),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        reverseDuration: Duration.zero,
        child: KeyedSubtree(
          key: ValueKey(currentRoute),
          child: switch (currentRoute) {
            'dashboard' => SizedBox.shrink(),
            'drug-assignment' =>
              cabinRouteContext != null
                  ? AssignmentView(cabinRouteContext: cabinRouteContext, stationContext: stationCabinsContext!)
                  : SizedBox.shrink(),
            'drug-refill' =>
              cabinRouteContext != null
                  ? RefillView(cabinRouteContext: cabinRouteContext, stationContext: stationCabinsContext!)
                  : const SizedBox.shrink(),
            'drug-intake' =>
              stationCabinsContext != null ? IntakeView(stationContext: stationCabinsContext) : SizedBox.shrink(),
            'drug-activity' => DrugActivityScreen(menu: activeMenu!),
            'drug-unload' =>
              cabinRouteContext != null
                  ? UnloadView(cabinRouteContext: cabinRouteContext, stationContext: stationCabinsContext!)
                  : SizedBox.shrink(),
            'drug-census' =>
              cabinRouteContext != null
                  ? CensusView(cabinRouteContext: cabinRouteContext, stationContext: stationCabinsContext!)
                  : SizedBox.shrink(),
            'drawer-malfunction' =>
              cabinRouteContext != null
                  ? FaultView(cabinRouteContext: cabinRouteContext, stationContext: stationCabinsContext)
                  : SizedBox.shrink(),
            'drug-return' =>
              stationCabinsContext != null ? RefundView(stationContext: stationCabinsContext) : SizedBox.shrink(),
            'drug-waste' =>
              stationCabinsContext != null ? WasteView(stationContext: stationCabinsContext) : SizedBox.shrink(),
            'cabin-stock' =>
              cabinRouteContext != null
                  ? CabinStockView(cabinRouteContext: cabinRouteContext, stationContext: stationCabinsContext!)
                  : SizedBox.shrink(),
            'patient-request-review' =>
              cabinRouteContext != null
                  ? PrescriptionScreen(cabinRouteContext: cabinRouteContext)
                  : const SizedBox.shrink(),
            'unapplied-prescriptions' =>
              cabinRouteContext != null
                  ? UnappliedPrescriptionScreen(cabinRouteContext: cabinRouteContext)
                  : const SizedBox.shrink(),
            'my-patients' =>
              cabinRouteContext != null
                  ? MyPatientsScreen(cabinRouteContext: cabinRouteContext)
                  : const SizedBox.shrink(),
            'drug-destruction' =>
              cabinRouteContext != null
                  ? DestructionView(cabinRouteContext: cabinRouteContext, stationContext: stationCabinsContext!)
                  : const SizedBox.shrink(),
            'daily-job-list' =>
              cabinRouteContext != null ? JobListScreen(cabinRouteContext: cabinRouteContext) : const SizedBox.shrink(),
            'expiring-materials' => ExpiringItemsScreen(menu: activeMenu!),
            'unscanned-barcodes' => UnscannedBarcodesScreen(menu: activeMenu!),
            'cabin-design' => _CabinDesignRouteHandler(notifier: notifier),
            'return-box-unload' =>
              stationCabinsContext != null
                  ? UnloadDrawerScreen(stationContext: stationCabinsContext)
                  : const SizedBox.shrink(),
            'station-inventory' => InventoryScreen(menu: activeMenu!),
            'directed-orders' => RedirectedOrdersScreen(menu: activeMenu!),
            'emergency-patient-end' =>
              stationCabinsContext != null
                  ? UrgentPatientScreen(stationContext: stationCabinsContext)
                  : const SizedBox.shrink(),
            'drug-refill-list' =>
              stationCabinsContext != null
                  ? RefillListView(stationContext: stationCabinsContext)
                  : const SizedBox.shrink(),
            'stock-movements' => StockMovementScreen(menu: activeMenu!),
            // Tanımsız rota (C19): boş durum + ana sayfaya dönüş.
            _ => NoDataView(
              title: context.l10n.common_pageNotFound,
              subtitle: context.l10n.common_pageNotFoundDescription,
              iconData: PhosphorIcons.compass(),
              action: MedButton(
                label: context.l10n.common_backToHomeButton,
                variant: MedButtonVariant.secondary,
                prefixIcon: Icon(PhosphorIcons.house()),
                onPressed: () => notifier.navigateTo('dashboard'),
              ),
            ),
          },
        ),
      ),
    );
  }
}

class _CabinDesignRouteHandler extends StatefulWidget {
  const _CabinDesignRouteHandler({required this.notifier});

  final DashboardNotifier notifier;

  @override
  State<_CabinDesignRouteHandler> createState() => _CabinDesignRouteHandlerState();
}

class _CabinDesignRouteHandlerState extends State<_CabinDesignRouteHandler> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final notifier = widget.notifier;
      final persisted = await CabinDesignDialog.show(context);
      if (mounted) notifier.navigateTo('dashboard');
      // Kabin dizaynında kaydedilen değişiklikler dashboard'daki kabin
      // verisine (ve ondan türeyen tüm route context'lerine) yansısın.
      if (persisted) await notifier.reloadStationCabins();
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
