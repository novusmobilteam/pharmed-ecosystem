import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../../../core/core.dart';
import '../../assignment/view/assignment_screen.dart';
import '../../auth/notifier/auth_notifier.dart';
import '../../auth/notifier/auth_state.dart';
import '../../auth/view/session_expired_dialog.dart';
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
  /// Bu oturumda menüler çekildi mi. Logout'ta sıfırlanır, tekrar login'de
  /// yeniden çekilir. Kalıcı token (Loading→LoggedIn) ve modal login
  /// (LoggedOut→LoggedIn) geçişlerini tek noktadan kapsar.
  bool _menusFetchedForSession = false;
  bool _isLoginModalOpen = false; // ardışık dokunuşlarda çift modal açılmasın

  late final AuthNotifier _authNotifier;
  bool _wasLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _authNotifier = context.read<AuthNotifier>();
    _wasLoggedIn = _authNotifier.isLoggedIn;
    _authNotifier.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    _authNotifier.removeListener(_onAuthChanged);
    super.dispose();
  }

  /// [SWREQ-DATA-AUTH-005] Açık oturum sunucu tarafında sona erdiyse
  /// (401 + başarısız refresh) kullanıcı dialog ile bilgilendirilir ve
  /// girişe yönlendirilir. Manuel çıkışta/zaman aşımında dialog çıkmaz.
  void _onAuthChanged() {
    final state = _authNotifier.state;
    final loggedIn = _authNotifier.isLoggedIn;
    final expired = _wasLoggedIn && state is AuthLoggedOut && state.sessionExpired;
    _wasLoggedIn = loggedIn;
    if (!expired) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Oturum kapandı: açık kalan dialog/panel'ler (form, ayarlar vb.)
      // artık geçersiz — kapatılıp dialog ana ekranın üstünde açılır.
      Navigator.of(context).popUntil((route) => route.isFirst);
      unawaited(showSessionExpiredDialog(context, onLogin: () => _onLoginTap(context)));
    });
  }

  @override
  Widget build(BuildContext context) {
    // GestureDetector'ın onTap kararı için Consumer2'nin dışında,
    // build başında hesaplanıyor — içerideki hesaplama da kalabilir
    // (aynı provider'ı izliyor), tekrar aynı sonucu üretir, zararsız.
    final isLoggedInForTap = context.watch<AuthNotifier>().state is AuthLoggedIn;

    return Scaffold(
      body: GestureDetector(
        // Giriş yapılmışken davranış değişmiyor (null → child kendi
        // gesture'larını normal işler). Çıkış yapılmışken herhangi bir
        // yere tıklamak giriş modalını açar.
        onTap: isLoggedInForTap ? null : () => _onLoginTap(context),
        child: Consumer2<HomeNotifier, AuthNotifier>(
          builder: (context, notifier, authNotifier, _) {
            final isLoggedIn = authNotifier.state is AuthLoggedIn;

            // Login'e geçiş yakalandı + bu oturumda henüz çekilmedi → menüleri çek
            if (isLoggedIn && !_menusFetchedForSession) {
              _menusFetchedForSession = true;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) context.read<HomeNotifier>().fetchMenus();
              });
            } else if (!isLoggedIn && _menusFetchedForSession) {
              // Logout → bayrağı sıfırla (sonraki login'de yeniden çekilsin)
              _menusFetchedForSession = false;
            }

            // Login olduğunda menü yükleniyorsa (ya da istek henüz başlamadıysa) spinner
            if (isLoggedIn && notifier.isEmpty && (notifier.isFetching || !notifier.menusResolved)) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }

            // Login olmuş ama yetkili menü yok → mevcut boş durum ekranı
            if (isLoggedIn && notifier.isEmpty) {
              return _NoMenuContent();
            }

            // Kabuk (G02/G12): solda tam yükseklik koyu menü; sağda üst bar ve içerik.
            final shell = Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isLoggedIn) const HomeSidebar(),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HomeAppBar(
                        isLoggedIn: isLoggedIn,
                        user: notifier.currentUser,
                        onLogoutTap: () => context.read<AuthNotifier>().logout(),
                        onLoginTap: () => _onLoginTap(context),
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
            if (!isLoggedIn) return shell;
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

  Future<void> _onLoginTap(BuildContext context) async {
    if (_isLoginModalOpen) return;
    _isLoginModalOpen = true;

    final authNotifier = context.read<AuthNotifier>();

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (dialogContext) {
        // AuthNotifier'ı dinleyerek isLoading ve başarı durumunu yönet
        return Consumer<AuthNotifier>(
          builder: (ctx, auth, _) {
            // Login başarılı olunca modal'ı kapat
            if (auth.state is AuthLoggedIn) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (Navigator.of(ctx).canPop()) Navigator.of(ctx).pop();
              });
            }
            return Dialog(
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: LoginModal(
                isLoading: auth.state is AuthLoading,
                // Menüler login sonrası HomeScreen build'inde
                // (_menusFetchedForSession) çekilir; burada tekrar çekilmez.
                onLogin: (email, password, onError) =>
                    authNotifier.login(email: email, password: password, onError: onError),
                currentLanguage: ctx.watch<SettingsNotifier>().language,
                onLanguageChanged: (lang) => context.read<SettingsNotifier>().setLanguage(lang),
              ),
            );
          },
        );
      },
    );
    _isLoginModalOpen = false;
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthNotifier>().state is AuthLoggedIn;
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
