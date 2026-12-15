import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../../../core/core.dart';
import '../../assignment/view/assignment_screen.dart';
import '../../auth/notifier/auth_notifier.dart';
import '../../auth/notifier/auth_state.dart';
import '../../auth/view/manager_login.dart';
import '../../auth/view/session_warning_dialog.dart';
import '../../authorization/authorization_screen.dart';
import '../../cabin_temperature/view/cabin_temperature_screen.dart';
import '../../change_password/view/change_password_view.dart';
import '../../dashboard/notifier/out_of_cabin_alert_notifier.dart';
import '../../dashboard/view/dashboard_view.dart';
import '../../dashboard/view/out_of_cabin_dialog.dart';
import '../../firm/view/firm_screen.dart';
import '../../hospitalization/view/hospitalization_screen.dart';
import '../../inconsistency/view/inconsistency_screen.dart';
import '../../mail_preference/view/mail_preference_screen.dart';
import '../../medicine/view/medicine_screen.dart';
import '../../prescription/view/prescription_screen.dart';
import '../../refill_list/view/refill_list_screen.dart';
import '../../refund/view/drawer_refund_screen.dart';
import '../../refund/view/pharmacy_refund_screen.dart';
import '../../reports/auth_summary/view/auth_summary_report_screen.dart';
import '../../reports/authorization_breakdown/view/authorization_breakdown_report_screen.dart';
import '../../reports/refund_report/view/refund_report_screen.dart';
import '../../reports/cabin_temperature/view/cabin_temperature_report_screen.dart';
import '../../reports/expired_items/view/expired_items_report_screen.dart';
import '../../reports/expiry_date_materials/view/expiry_date_materials_report_screen.dart';
import '../../reports/hospital_stocks/view/hospital_stocks_report_screen.dart';
import '../../reports/inert_materials/view/inert_materials_report_screen.dart';
import '../../reports/material_usage/view/material_usage_report_screen.dart';
import '../../reports/ordered_loaded_materials/view/ordered_loaded_materials_report_screen.dart';
import '../../reports/ordered_not_loaded_materials/view/ordered_not_loaded_materials_report_screen.dart';
import '../../reports/patient_inventory/view/patient_inventory_report_screen.dart';
import '../../reports/station_empty_compartments/view/station_empty_compartments_report_screen.dart';
import '../../reports/station_transaction/view/station_transaction_report_screen.dart';
import '../../reports/unordered_loaded_materials/view/unordered_loaded_materials_report_screen.dart';
import '../../role/view/role_screen.dart';
import '../../settings/notifier/settings_notifier.dart';
import '../../settings/view/settings_view.dart';
import '../../station_setup/view/station_screen.dart';
import '../../station_stock_data/view/station_stock_data_screen.dart';
import '../../station_stock_list/view/station_stock_list_screen.dart';
import '../../unapplied_prescriptions/view/unapplied_prescriptions_screen.dart';
import '../../unscanned_barcodes/view/unscanned_barcodes_screen.dart';
import '../../user/view/user_screen.dart';
import '../../warning/view/warning_screen.dart';
import '../notifier/home_notifier.dart';

part 'home_appbar.dart';
part 'home_menu_search.dart';
part 'home_sidebar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Bu oturumda menüler çekildi mi. Çıkışta/kilitte sıfırlanır, tekrar
  /// girişte yeniden çekilir. Kalıcı token (Loading→LoggedIn) ve modal login
  /// (LoggedOut→LoggedIn) geçişlerini tek noktadan kapsar.
  bool _menusFetchedForSession = false;

  bool _warningOpen = false;
  bool _lockDialogOpen = false;

  late final AuthNotifier _authNotifier;

  @override
  void initState() {
    super.initState();
    _authNotifier = context.read<AuthNotifier>();
    _authNotifier.addListener(_onAuthChanged);
    // Klavye de hareket sayılır (form doldururken oturum kapanmasın).
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _authNotifier.removeListener(_onAuthChanged);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent) _authNotifier.onUserActivity();
    return false; // olayı tüketme
  }

  /// [SWREQ-MGR-AUTH-001] [HAZ-009] Oturum durumuna göre dialoglar:
  /// - Süre bitiyor → "Oturumunuz kapanmak üzere" (geri sayım, Devam Et).
  /// - Oturum kilitlendi (hareketsizlik / sunucu 401) → açık dialog ve
  ///   paneller kapanır; ekran bulanık arkada kalır, üstünde yeniden giriş.
  void _onAuthChanged() {
    final state = _authNotifier.state;

    if (state is AuthSessionExpiring && !_warningOpen) {
      _warningOpen = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await showSessionWarningDialog(context);
        _warningOpen = false;
      });
    }

    final locked = _authNotifier.lockedUser;
    if (locked != null && state is AuthLoggedOut && !_lockDialogOpen) {
      _lockDialogOpen = true;
      final reason = state.reason;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        // Oturum kapandı: açık kalan dialog/panel'ler (form, ayarlar, uyarı)
        // artık geçersiz — kapatılıp giriş dialogu ana ekranın üstünde açılır.
        Navigator.of(context).popUntil((route) => route.isFirst);
        await showLockedSessionDialog(context, user: locked, reason: reason);
        _lockDialogOpen = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Fare tıklaması ve tekerlek de hareket sayılır; olaylar tüketilmez.
      body: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _authNotifier.onUserActivity(),
        onPointerSignal: (_) => _authNotifier.onUserActivity(),
        child: Consumer2<HomeNotifier, AuthNotifier>(
          builder: (context, notifier, authNotifier, _) {
            final isLoggedIn = authNotifier.isLoggedIn; // uyarı süresi de dahil
            final lockedUser = authNotifier.lockedUser;
            final isLocked = lockedUser != null;

            if (authNotifier.isRestoring) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }

            // Oturum yok (açılış ya da manuel çıkış): tam sayfa giriş (G04).
            if (!isLoggedIn && !isLocked) {
              _menusFetchedForSession = false;
              return const ManagerLoginPage();
            }

            // Girişe geçiş yakalandı + bu oturumda henüz çekilmedi → menüleri çek
            if (isLoggedIn && !_menusFetchedForSession) {
              _menusFetchedForSession = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) context.read<HomeNotifier>().fetchMenus();
              });
            } else if (!isLoggedIn) {
              _menusFetchedForSession = false;
            }

            // Menü yükleniyor: ilk giriş ya da kilitli oturuma başka kullanıcı girdi
            // (önceki kullanıcının ekranı yeni kullanıcıya gösterilmez).
            final waitingMenus = notifier.isFetching || !notifier.menusResolved;
            if (isLoggedIn && (notifier.isEmpty || notifier.isSwitchingUserAfterLock) && waitingMenus) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }

            // Giriş yapılmış ama yetkili menü yok → boş durum ekranı
            if (isLoggedIn && notifier.isEmpty) {
              return const _NoMenuContent();
            }

            // Kabuk (G02/G12): solda tam yükseklik koyu menü; sağda üst bar ve içerik.
            final shell = Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const HomeSidebar(),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HomeAppBar(
                        user: authNotifier.currentUser ?? lockedUser,
                        onLogoutTap: () => context.read<AuthNotifier>().logout(),
                        onSettingsTap: () => SettingsView.show(context),
                      ),
                      Expanded(
                        child: ColoredBox(
                          color: MedColors.bg,
                          child: Padding(padding: AppDimensions.pagePadding, child: const _HomeContent()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );

            // Kilitli oturum (G13): açık ekran korunur ama okunamaz ve
            // etkileşime kapalıdır — üstünde yeniden giriş dialogu açık.
            if (isLocked) {
              return ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: IgnorePointer(child: ExcludeFocus(child: shell)),
              );
            }

            // Ctrl K: menü arama — odak içerikte (tablo, form) olsa da çalışır.
            return CallbackShortcuts(
              bindings: {
                const SingleActivator(LogicalKeyboardKey.keyK, control: true): () => showMenuSearch(context),
              },
              child: Focus(autofocus: true, child: shell),
            );
          },
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    // Kilitli oturumda da açık ekran (bulanık) korunur.
    final isLoggedIn = auth.isLoggedIn || auth.lockedUser != null;
    final notifier = context.watch<HomeNotifier>();
    final activeMenu = isLoggedIn ? notifier.activeChildMenu : null;
    final contentKey = isLoggedIn ? (activeMenu?.route ?? 'dashboard') : 'dashboard';

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: KeyedSubtree(key: ValueKey(contentKey), child: _buildContent(context, activeMenu)),
    );
  }

  Widget _buildContent(BuildContext context, MenuItem? menu) {
    return switch (menu?.route) {
      'dashboard' || null => DashboardView(),
      'station' => StationSetupScreen(menu: menu!),
      'firm' => FirmScreen(menu: menu!),
      'drug' => MedicineScreen(menu: menu!),
      'warning' => WarningScreen(menu: menu!),
      'patientRegistration' => HospitalizationScreen(menu: menu!),
      'prescription' => PrescriptionScreen(menu: menu!),
      'refund' => PharmacyRefundScreen(menu: menu!),
      //'refundDrawer' => DrawerRefundScreen(menu: menu!),
      'role' => RoleScreen(menu: menu!),
      'authorization' => AuthorizationScreen(menu: menu!),
      'user' => UserScreen(menu: menu!),
      'unappliedPrescriptions' => UnappliedPrescriptionsScreen(menu: menu!),
      'inconsistency' => InconsistencyScreen(menu: menu!),
      'expiring-materials-report' => ExpiredItemsReportScreen(menu: menu!),
      'expiry-date-material-list' => ExpiryDateMaterialsReportScreen(menu: menu!),
      'cabin-transaction-report' => StationTransactionReportScreen(menu: menu!),
      'unordered-loaded-materials' => UnorderedLoadedMaterialsReportScreen(menu: menu!),
      'ordered-unloaded-materials' => OrderedNotLoadedMaterialsReportScreen(menu: menu!),
      'ordered-loaded-materials' => OrderedLoadedMaterialsReportScreen(menu: menu!),
      'station-empty-compartments' => StationEmptyCompartmentsReportScreen(menu: menu!),
      'inert-material' => InertMaterialsReportScreen(menu: menu!),
      'hospital-material-list' => HospitalStocksReportScreen(menu: menu!),
      //'refill' => RefillListScreen(menu: menu!),
      'tray' => AssignmentScreen(menu: menu!),
      'patient-inventory-list' => PatientInventoryReportScreen(menu: menu!),
      'material-usage-list' => MaterialUsageReportScreen(menu: menu!),
      'authorization-list' => AuthSummaryReportScreen(menu: menu!),
      'list-of-delegated-authorities' => AuthorizationBreakdownReportScreen(menu: menu!),
      'return-reports' => RefundReportScreen(menu: menu!),
      'heatControl' => CabinTemperatureScreen(menu: menu!),
      'station-temperature-list' => CabinTemperatureReportScreen(menu: menu!),
      'stationStock' => StationStockListScreen(menu: menu!),
      'refill' => RefillListScreen(menu: menu!),
      'refundDrawer' => DrawerRefundScreen(menu: menu!),
      'unReadQrCode' => UnscannedBarcodesScreen(menu: menu!),
      'mailPreference' => MailPreferenceScreen(menu: menu!),
      'station-stock-data' => StationStockDataScreen(menu: menu!),

      _ => const _NotFoundView(),
    };
  }
}

class _NotFoundView extends StatelessWidget {
  const _NotFoundView();

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(context.l10n.common_pageNotFound));
  }
}

class _NoMenuContent extends StatelessWidget {
  const _NoMenuContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        EmptyStateWidget(
          icon: PhosphorIcons.fingerprint(),
          variant: EmptyStateVariant.custom,
          title: context.l10n.home_noAuthorizedMenuTitle,
          description: context.l10n.home_noAuthorizedMenuDescription,
        ),
        SizedBox(
          width: 200,
          child: MedButton(
            onPressed: () {
              context.read<AuthNotifier>().logout();
            },
            label: context.l10n.dashboard_logoutTooltip,
          ),
        ),
      ],
    );
  }
}
