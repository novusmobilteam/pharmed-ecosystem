import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/features/assignment/assignment_view.dart';
import 'package:pharmed_client/features/cabin_design/view/cabin_design_dialog.dart';
import 'package:pharmed_client/features/cabin_stock/cabin_stock.dart';
import 'package:pharmed_client/features/fault/fault_view.dart';
import 'package:pharmed_client/features/job_list/view/job_list_screen.dart';
import 'package:pharmed_client/features/my_patients/view/my_patients_screen.dart';
import 'package:pharmed_client/features/refill/refill_view.dart';
import 'package:pharmed_client/features/refund/refund_view.dart';
import 'package:pharmed_client/features/stock_movement/view/stock_movement_screen.dart';
import 'package:pharmed_client/features/unapplied_prescription/unapplied_prescription.dart';
import 'package:pharmed_client/features/unload/unload_view.dart';
import 'package:pharmed_client/features/unscanned_barcodes/view/unscanned_barcodes_screen.dart';
import 'package:pharmed_client/widgets/empty_widgets/no_data_view.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../../../core/hardware/hardware.dart';
import '../../../../core/router/navigation_lock_notifier.dart';
import '../../../../widgets/widgets.dart';
import '../../../auth/auth.dart';
import '../../../census/census.dart';
import '../../../destruction/view/destruction_view.dart';
import '../../../drug_activity/drug_activity.dart';
import '../../../expiring_items/view/expiring_items_screen.dart';
import '../../../fingerprint_login/fingerprint_login.dart';
import '../../../intake/intake.dart';
import '../../../inventory/view/inventory_screen.dart';
import '../../../prescription/view/prescription_screen.dart';
import '../../../redirected_orders/view/redirected_orders_screen.dart';
import '../../../refill_list/view/refill_list_view.dart';
import '../../../service_selection/service_selection.dart';
import '../../../settings/notifier/settings_notifier.dart';
import '../../../settings/view/settings_view.dart';
import '../../../unload_drawer/view/unload_drawer_screen.dart';
import '../../../urgent_patient/urgent_patient.dart';
import '../../../waste/waste.dart';

import '../../dashboard.dart';
import '../notifier/dashboard_notifier.dart';
import '../widgets/dashboard_app_bar.dart';
import '../widgets/stock_alert_dialogs.dart';
import '../widgets/unread_qr_codes_dialog.dart';
import '../../../excess_stock/view/excess_stock_resolve_dialog.dart';

part 'dashboard_route_content.dart';
part '../widgets/cabin_telemetry_panel.dart';
part '../widgets/upcoming_treatment_panel.dart';
part '../widgets/drug_activity_panel.dart';
part '../widgets/cabin_selection_view.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _isLoginModalOpen = false; // aynı anda birden fazla modal açılmasın

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(dashboardNotifierProvider.notifier).initialize());
  }

  @override
  Widget build(BuildContext context) {
    final notifier = ref.watch(dashboardNotifierProvider);
    final authNotif = ref.read(authNotifierProvider.notifier);

    // Yalnızca kullanıcıyı dinle — oturum açık/kapalı ve kullanıcı değişimi
    // bundan türer; geri sayım burayı hiç rebuild etmez.
    final currentUser = ref.watch(authNotifierProvider.select((s) => s is AuthLoggedIn ? s.user : null));
    final isLoggedIn = currentUser != null;

    // [SWREQ-UI-NAV-001] Kabin işlemi yürütülürken app bar kilitli.
    final isNavigationLocked = ref.watch(navigationLockProvider.select((l) => l.isLocked));

    final menuTree = notifier.menuTree ?? const <MenuItem>[];
    final flattenedMenus = notifier.flattenedMenus ?? const <MenuItem>[];
    final currentRoute = notifier.activeRoute;

    ref.listen(authNotifierProvider.select((s) => s is AuthLoggedIn ? s.user.id : null), (previousUserId, nextUserId) {
      final dashboard = ref.read(dashboardNotifierProvider.notifier);

      // Oturum kapandı (manuel, timeout, 401) — açık ekran ve içindeki
      // hasta verisi kilitli dashboard'da kalmasın. Sistem kaynaklı zorunlu
      // geçiş olduğu için navigasyon kilidi bypass edilir (force).
      if (previousUserId != null && nextUserId == null) {
        dashboard.navigateTo('dashboard', force: true);
        dashboard.clearUnreadQrCodes();
        dashboard.clearMobileExcessStocks();
        dashboard.clearStockAlerts();
        return;
      }

      // Giriş yapıldı ve kullanıcı farklı — menü yetkileri ve kullanıcıya
      // özgü okutulmayan karekod uyarıları yeniden çekilir.
      if (nextUserId != null && nextUserId != previousUserId) {
        dashboard.reloadMenus();
        dashboard.refreshUnreadQrCodes();
        dashboard.refreshMobileExcessStocks();
        dashboard.refreshStockAlerts();
      }
    });

    // Bir mobil kabin işlemi bitince (çekmece oturumu boşa döner) fazla stok
    // tutarsızlıkları hemen yenilenir; periyodik yenilemeyi beklemez (#470).
    ref.listen(mobileDrawerSessionProvider.select((s) => s.stage is MobileDrawerIdle), (wasIdle, isIdle) {
      if (wasIdle == false && isIdle) ref.read(dashboardNotifierProvider.notifier).refreshMobileExcessStocks();
    });

    if (notifier.isMainDataLoading) {
      return const Scaffold(body: Center(child: MedLoadingIndicator()));
    }

    /// Kilitliyken aksiyonu çalıştırmaz, kullanıcıya nedenini söyler.
    void guarded(VoidCallback action) {
      if (isNavigationLocked) {
        _showNavigationLockedWarning(context);
        return;
      }
      action();
    }

    return Scaffold(
      body: Listener(
        // Gesture arena'ya girmez — butonlar, menüler, kartlar dahil HER
        // dokunuş oturum aktivitesi sayılır. Tek aktivite kaynağı burası.
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) {
          if (isLoggedIn) authNotif.onUserActivity();
        },
        child: GestureDetector(
          // Çıkış yapılmışken boş alana dokunmak giriş formunu açar.
          onTap: isLoggedIn ? null : () => _showLoginModal(context, ref),
          child: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      top: MedSpacing.insetXl.top,
                      right: MedSpacing.insetXl.right,
                      left: MedSpacing.insetXl.left,
                    ),
                    child: DashboardAppBar(
                      menuTree: menuTree,
                      flattenedMenus: flattenedMenus,
                      currentRoute: currentRoute,
                      isLoggedIn: isLoggedIn,
                      isNavigationLocked: isNavigationLocked,
                      user: currentUser,
                      unreadQrCount: notifier.unreadQrCodes.length,
                      onUnreadQrTap: () => guarded(() => showUnreadQrCodesDialog(context)),
                      excessStockCount: notifier.mobileExcessStocks.length,
                      onExcessStockTap: () => guarded(
                        () => showExcessStockResolveDialog(
                          context,
                          cabin: notifier.mobileCabinVisualizerData,
                          onClosed: notifier.refreshMobileExcessStocks,
                        ),
                      ),
                      expiringCount: notifier.expiringStocks.length,
                      onExpiringTap: () => guarded(() => showExpiringStocksAlertDialog(context)),
                      orderedNotLoadedCount: notifier.orderedNotLoadedMaterials.length,
                      onOrderedNotLoadedTap: () => guarded(() => showOrderedNotLoadedAlertDialog(context)),
                      onHomeTap: () => guarded(() {
                        notifier.navigateTo('dashboard');
                        notifier.refresh(forceRefresh: false);
                      }),
                      onLoginTap: () => _showLoginModal(context, ref),
                      onLockedTap: () => _showNavigationLockedWarning(context),
                      onLogoutTap: () => guarded(authNotif.logout),
                      onSettingsTap: () => guarded(() => _showSettingsPopup(context)),
                      onMenuItemTap: (id) {
                        if (!isLoggedIn) return;
                        guarded(() => notifier.navigateTo(id));
                      },
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: MedSpacing.insetXl,
                      child: _DashboardBody(isLoggedIn: isLoggedIn),
                    ),
                  ),
                ],
              ),

              // HER ZAMAN ağaçta — görünürlüğü sessionCountdownProvider'a göre
              // kendisi yönetir.
              const Positioned(bottom: 20, right: 20, child: SessionTimeoutBanner()),
            ],
          ),
        ),
      ),
    );
  }

  void _showNavigationLockedWarning(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l10n.dashboard_navigationLockedWarning),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
  }

  void _showLoginModal(BuildContext context, WidgetRef ref) {
    if (_isLoginModalOpen) return; // ardışık hızlı dokunuşlarda çift dialog açılmasın
    _isLoginModalOpen = true;

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final isLoading = ref.watch(authNotifierProvider) is AuthLoading;
          return LoginModal(
            isLoading: isLoading,
            onLogin: (username, password, onError) async {
              await ref
                  .read(authNotifierProvider.notifier)
                  .login(email: username, password: password, onError: onError);
              if (ref.read(authNotifierProvider) is AuthLoggedIn && ctx.mounted) {
                Navigator.of(ctx).pop();
              }
            },
            onLoginWithBadge: (cardData, onError) async {
              await ref.read(authNotifierProvider.notifier).loginWithBadge(cardData: cardData, onError: onError);
              if (ref.read(authNotifierProvider) is AuthLoggedIn && ctx.mounted) {
                Navigator.of(ctx).pop();
              }
            },
            currentLanguage: ref.watch(settingsNotifierProvider.select((s) => s.language)),
            onLanguageChanged: (lang) => ref.read(settingsNotifierProvider.notifier).setLanguage(lang),
            // [SWREQ-FP-103]
            footer: FingerprintLoginPanel(
              onLoggedIn: () {
                if (ctx.mounted) Navigator.of(ctx).pop();
              },
            ),
          );
        },
      ),
    ).whenComplete(() => _isLoginModalOpen = false);
  }

  void _showSettingsPopup(BuildContext context) => SettingsView.show(context);
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.isLoggedIn});

  final bool isLoggedIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(dashboardNotifierProvider);

    final cabinDataByCabinId = <int, CabinVisualizerData>{
      for (final entry in notifier.cabinVisualizerDataByCabin.entries)
        if (entry.key.id != null) entry.key.id!: entry.value,
    };

    if (notifier.pendingCabinRoute != null) {
      return CabinSelectionView(
        cabins: notifier.cabins,
        cabinDataByCabinId: cabinDataByCabinId,
        onCabinSelected: notifier.selectCabinForPendingRoute,
      );
    }

    if (notifier.isActiveRouteDashboard) {
      return Row(
        spacing: MedSpacing.lg,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: UpcomingTreatmentPanel(
              section: DashboardSection(data: notifier.upcomingTreatments),
              maskPatientData: !isLoggedIn,
            ),
          ),
          Expanded(
            flex: 2,
            child: DrugActivityPanel(
              section: DashboardSection(data: notifier.drugActivities),
              maskPatientData: !isLoggedIn,
            ),
          ),
          Expanded(
            child: Column(
              children: [
                ActiveStationServiceCard(),
                if (notifier.primaryCabinData() case final cabinData?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: CabinStatusPanel(cabin: cabinData),
                  ),
                CabinTelemetryPanel(),
              ],
            ),
          ),
        ],
      );
    }

    return DashboardRouteContent();
  }
}
