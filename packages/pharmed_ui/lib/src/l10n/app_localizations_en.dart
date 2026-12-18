// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get common_selectCellTitle => 'Select a Cell';

  @override
  String get common_noAssignmentBadge => 'Unassigned';

  @override
  String get common_drugAssignedBadge => 'Drug Assigned';

  @override
  String get common_patientAssignedBadge => 'Patient Assigned';

  @override
  String get common_noCabinDataTitle => 'No Cabinet Data Found';

  @override
  String get common_noCabinDataDescription =>
      'The cabinet may not be configured yet\nor the connection could not be established.';

  @override
  String get common_noResultsTitle => 'No Results Found';

  @override
  String get common_noResultsDescription => 'Try changing your search criteria.';

  @override
  String get common_retryButton => 'Retry';

  @override
  String get common_completeButton => 'Complete';

  @override
  String get common_cancelButton => 'Cancel';

  @override
  String get common_barcodeLabel => 'Barcode';

  @override
  String get common_pageNotFound => 'Page Not Found';

  @override
  String get common_pageNotFoundDescription => 'This screen is not in this version or you do not have access.';

  @override
  String get common_backToHomeButton => 'Back to home';

  @override
  String get common_minLabel => 'Min';

  @override
  String get common_maxLabel => 'Max';

  @override
  String get common_criticalLabel => 'Critical';

  @override
  String get common_boolYes => 'Yes';

  @override
  String get common_boolNo => 'No';

  @override
  String get common_action_discharge => 'Discharge';

  @override
  String get auth_loginSubtitle => 'Sign in to the system';

  @override
  String get auth_loginTitle => 'Sign in';

  @override
  String get auth_loggingIn => 'Signing in…';

  @override
  String get auth_orDivider => 'or';

  @override
  String get auth_badgeTileTitle => 'Manager card';

  @override
  String get auth_badgeTileHint => 'Hold the card near the reader';

  @override
  String get auth_badgeWaitingTitle => 'Hold your card near the reader';

  @override
  String get auth_badgeWaitingHint => 'You will be signed in when the card is read.';

  @override
  String get auth_badgeFieldLabel => 'Card number';

  @override
  String get auth_errorHint => 'Check your details and try again.';

  @override
  String get auth_emailLabel => 'Email / Username';

  @override
  String get auth_passwordLabel => 'Password';

  @override
  String get auth_loginButton => 'Log In';

  @override
  String get auth_genericError => 'An error occurred';

  @override
  String get dashboard_appBarTitle => 'MEDICINE CABINET MANAGEMENT';

  @override
  String get topBar_systemNormal => 'System normal';

  @override
  String get topBar_serverUnreachable => 'Cannot reach server';

  @override
  String get topBar_homeTab => 'Home';

  @override
  String get topBar_menuTab => 'Menu';

  @override
  String get menuPage_searchHint => 'Search the menu (e.g. refill, return)';

  @override
  String get menuPage_lockedHint => 'Menus not available on this cabinet appear locked';

  @override
  String get menuPage_frequent => 'Frequently used';

  @override
  String get menuPage_noAccess => 'No access';

  @override
  String get topBar_menuLocked => 'Menu locked · operation in progress';

  @override
  String get topBar_alertQr => 'QR code';

  @override
  String get topBar_alertInconsistency => 'Inconsistency';

  @override
  String get topBar_alertExpiry => 'Expiry';

  @override
  String get topBar_alertOutOfCabin => 'Not in cabinet';

  @override
  String home_qrBannerTitle(String count) {
    return 'You have $count unscanned QR codes';
  }

  @override
  String get home_qrBannerHint => 'Scan the QR codes of boxes not scanned during intake.';

  @override
  String get home_qrBannerAction => 'Scan now';

  @override
  String get home_activeStationService => 'Active station and service';

  @override
  String home_cabinCount(String count) {
    return '$count cabinets';
  }

  @override
  String home_criticalCount(String count) {
    return '$count critical';
  }

  @override
  String home_upcomingSummary(String patients, String items) {
    return '$patients patients · $items drugs';
  }

  @override
  String get home_showAll => 'All';

  @override
  String get home_delayed => 'Overdue';

  @override
  String home_minutesLeft(String minutes) {
    return '$minutes min left';
  }

  @override
  String get home_queued => 'Queued';

  @override
  String home_drugCount(String count) {
    return '$count drugs';
  }

  @override
  String get home_takeAction => 'Take';

  @override
  String get home_unappliedTitle => 'Unapplied prescriptions';

  @override
  String home_moreItems(String count) {
    return '+$count more';
  }

  @override
  String get screenSaver_tagline => 'Smart medication management system';

  @override
  String get screenSaver_systemsNormal => 'All systems normal';

  @override
  String get screenSaver_systemsAttention => 'Attention needed';

  @override
  String get screenSaver_networkOnline => 'Network connected';

  @override
  String get screenSaver_networkOffline => 'Server unreachable';

  @override
  String get screenSaver_networkUnknown => 'Waiting for connection';

  @override
  String get screenSaver_upcomingTitle => 'Upcoming treatments';

  @override
  String get screenSaver_patientsUnit => 'patients';

  @override
  String screenSaver_itemsSuffix(String count) {
    return '· $count items';
  }

  @override
  String get screenSaver_upcomingEmpty => 'No upcoming treatments';

  @override
  String get screenSaver_upcomingEmptyHint => 'There are no scheduled treatments.';

  @override
  String get screenSaver_next => 'NEXT';

  @override
  String get screenSaver_delayed => 'DELAYED';

  @override
  String get screenSaver_activityTitle => 'Medication activity';

  @override
  String get screenSaver_activityEmpty => 'No records yet';

  @override
  String get screenSaver_activityEmptyHint => 'There are no medication movements to show.';

  @override
  String screenSaver_activityCount(String count) {
    return '$count movements';
  }

  @override
  String screenSaver_activityLast(String time) {
    return 'Last movement $time';
  }

  @override
  String get screenSaver_cabinTitle => 'Cabinet status';

  @override
  String get screenSaver_envTitle => 'Environment';

  @override
  String get screenSaver_envAllInRange => 'All within range';

  @override
  String get screenSaver_envOutOfRange => 'Value out of range';

  @override
  String get screenSaver_noData => 'No data';

  @override
  String screenSaver_range(String range) {
    return 'Range $range';
  }

  @override
  String screenSaver_batteryCharge(String percent) {
    return 'Charge $percent%';
  }

  @override
  String get screenSaver_tapToStart => 'Touch the screen to start';

  @override
  String get dashboard_logoutTooltip => 'Log Out';

  @override
  String get dashboard_loginBarButton => 'Log In';

  @override
  String get dashboard_kpiActivePatients => 'Active Patients';

  @override
  String get dashboard_kpiCompletedOps => 'Completed Operations';

  @override
  String get dashboard_kpiPendingPrescriptions => 'Pending Prescriptions';

  @override
  String get dashboard_kpiCriticalAlerts => 'Critical Alerts';

  @override
  String get dashboard_cabinStatusHeader => 'CABINET STATUS';

  @override
  String get dashboard_cabinStatusLabel => 'Cabinet Status';

  @override
  String get dashboard_kpiLoadError => 'Failed to load KPI data';

  @override
  String get dashboard_cabinLoadError => 'Failed to load cabinet data';

  @override
  String get dashboard_treatmentsLoadError => 'Upcoming treatments could not be loaded';

  @override
  String get dashboard_sktLoadError => 'Failed to load expiry data';

  @override
  String get assignment_assignBedPlaceholder => 'Select a cell from the center\npanel to assign a bed.';

  @override
  String get assignment_assignDrugPlaceholder => 'Select a cell from the center\npanel to make an assignment.';

  @override
  String get assignment_hospitalizationSectionLabel => 'PATIENT / ADMISSION';

  @override
  String get assignment_hospitalizationSelectorHint => 'Select admission...';

  @override
  String get assignment_selectHospitalizationDialogTitle => 'Select Admission';

  @override
  String get assignment_drugSectionLabel => 'DRUG';

  @override
  String get assignment_drugSelectorHint => 'Select drug...';

  @override
  String get assignment_selectDrugDialogTitle => 'Select Drug';

  @override
  String get assignment_quantitySectionLabel => 'QUANTITY';

  @override
  String get assignment_saveAssignmentButton => 'Save Assignment';

  @override
  String get assignment_removeAssignmentButton => 'Remove Assignment';

  @override
  String get assignment_changeAssignmentButton => 'Change Assignment';

  @override
  String get assignment_roomBedLabel => 'Room / Bed';

  @override
  String get assignment_serviceLabel => 'Ward';

  @override
  String get assignment_cellNotFoundError => 'Selected cell not found';

  @override
  String get assignment_patientSavedSuccess => 'Patient assignment saved successfully';

  @override
  String get assignment_patientRemovedSuccess => 'Patient assignment removed';

  @override
  String get fault_selectCellPlaceholder => 'Select a cell from the center\npanel to report a fault.';

  @override
  String get fault_descriptionSectionLabel => 'DESCRIPTION';

  @override
  String get fault_descriptionHint => 'Describe the fault...';

  @override
  String get fault_faultSegmentLabel => 'FAULT';

  @override
  String get fault_maintenanceSegmentLabel => 'MAINTENANCE';

  @override
  String get fault_historySectionLabel => 'HISTORY';

  @override
  String get fault_historyStatusCompleted => 'Resolved';

  @override
  String get fault_historyStatusMaintenance => 'Maintenance';

  @override
  String get fault_historyStatusFault => 'Fault';

  @override
  String get fault_historyActiveBadge => 'Active';

  @override
  String fault_activeFaultBanner(String label) {
    return 'This cell has an active $label record. Confirming will close this record.';
  }

  @override
  String get fault_reportFaultButton => 'Report Fault';

  @override
  String get fault_closeFaultButton => 'Close Record';

  @override
  String get fault_newRecordEyebrow => 'NEW RECORD';

  @override
  String get fault_historyEyebrow => 'HISTORY';

  @override
  String get fault_activeFaultTitle => 'This cell has an open fault record';

  @override
  String get fault_activeMaintenanceTitle => 'This cell has an open maintenance record';

  @override
  String get fault_activeRecordHint => 'Refill, intake and other operations are blocked on this cell.';

  @override
  String get fault_recordCreatedSuccess => 'Fault record created.';

  @override
  String get fault_recordClosedSuccess => 'Fault record closed.';

  @override
  String get cabin_mobileTypeLabel => 'MOBILE';

  @override
  String get cabin_mobileDrawerTitle => 'Mobile Drawer';

  @override
  String cabin_cellCountLabel(int count) {
    return '$count cells';
  }

  @override
  String get cabin_drawerStatsLabel => 'Drawers';

  @override
  String cabin_statsFullEmpty(int full, int empty) {
    return '$full full · $empty empty';
  }

  @override
  String get cabin_touchDrawerHint => 'Tap a drawer';

  @override
  String get cabin_mobileGridPlaceholder => 'Mobile cabinet cell grid will be displayed';

  @override
  String get cabin_masterGridPlaceholder => 'Cubic · Unit Dose · Serum internal structures will be displayed';

  @override
  String get cabin_kubikTypeLabel => 'CUBIC';

  @override
  String get cabin_serumDrawerName => 'Serum Drawer';

  @override
  String get cabin_kubikDrawerName => 'Cubic Drawer';

  @override
  String get cabin_unitDoseDrawerName => 'Unit Dose Drawer';

  @override
  String get cabin_closetDrawerName => 'Closet';

  @override
  String get cabin_mobileDrawerName => 'Mobile Drawer';

  @override
  String get cabin_serumRackView => 'Rack view';

  @override
  String get cabin_serumViewTitle => 'Serum view';

  @override
  String get cabin_serumViewTodo => 'TODO: Will be completed when serum internal structure is finalized';

  @override
  String get cabin_openButton => 'Open';

  @override
  String get cabin_assignDrugButton => 'Assign Drug';

  @override
  String get cabin_bannerPatientAssign => 'Patient Assignment — assign a patient / admission to cells.';

  @override
  String get cabin_bannerDrugAssign => 'Drug Assignment — assign drugs to cells, set min/max/critical values.';

  @override
  String get cabin_bannerDrugFill => 'Drug Filling — tap the cell to fill, enter the quantity.';

  @override
  String get cabin_bannerDrugCount =>
      'Stock Count — enter the actual quantity, the system will calculate the difference.';

  @override
  String get cabin_bannerFault => 'Fault — mark the faulty cell and enter a description.';

  @override
  String get cabin_statusWorking => 'Operational';

  @override
  String get cabin_statusFaultRecord => 'Fault Record';

  @override
  String get cabin_statusMaintenanceRecord => 'Maintenance Record';

  @override
  String get cabin_modeAssignLabel => 'Drug Assignment';

  @override
  String get cabin_modeFillLabel => 'Drug Filling';

  @override
  String get cabin_modeCountLabel => 'Drug Count';

  @override
  String get cabin_modeFaultLabel => 'Drawer Fault';

  @override
  String get cabin_operationPanelAssign => 'DRUG ASSIGNMENT';

  @override
  String get cabin_operationPanelFill => 'DRUG FILLING';

  @override
  String get cabin_operationPanelCount => 'DRUG COUNT';

  @override
  String get cabin_operationPanelFault => 'REPORT FAULT';

  @override
  String get cabin_legendAssignEmpty => 'Empty cell (assign)';

  @override
  String get cabin_legendAssignAssigned => 'Drug assigned';

  @override
  String get cabin_legendAssignFault => 'Faulty';

  @override
  String get cabin_legendAssignMaintenance => 'Under maintenance';

  @override
  String get cabin_legendPatientAssigned => 'Patient assigned';

  @override
  String get cabin_legendFilled => 'Filled';

  @override
  String get cabin_legendFillEmpty => 'Empty (no fill needed)';

  @override
  String get cabin_legendCountAssigned => 'To count (has drug)';

  @override
  String get cabin_legendCountLow => 'Low stock';

  @override
  String get cabin_legendCountEmpty => 'Empty (skip)';

  @override
  String get cabin_legendFaultNormal => 'Operating normally';

  @override
  String get cabin_legendFaultReported => 'Fault reported';

  @override
  String get cabin_legendFaultEmpty => 'Empty cell';

  @override
  String get wizard_sidebarTitle => 'Cabinet Setup';

  @override
  String get wizard_sidebarSubtitle => 'New device configuration';

  @override
  String get wizard_step1SidebarTitle => 'Cabinet Type';

  @override
  String get wizard_step1SidebarDesc => 'Standard or Mobile';

  @override
  String get wizard_step2SidebarTitle => 'Basic Information';

  @override
  String get wizard_step2SidebarDesc => 'Name, location, connection';

  @override
  String get wizard_step3SidebarTitle => 'Service Scope';

  @override
  String get wizard_step3SidebarDesc => 'Ward or room definitions';

  @override
  String get wizard_step4SidebarTitle => 'Drawer Structure';

  @override
  String get wizard_step4SidebarDesc => 'Scan or manual entry';

  @override
  String get wizard_step5SidebarTitle => 'Summary';

  @override
  String get wizard_step5SidebarDesc => 'Review and complete';

  @override
  String get wizard_step1Header => 'Select Cabinet Type';

  @override
  String get wizard_step1Subtitle =>
      'Specify the type of cabinet you want to manage. This choice will shape the subsequent steps.';

  @override
  String get wizard_cabinTypeNote => 'Cabinet type cannot be changed later.';

  @override
  String get wizard_masterCabinSpec1 => 'Cubic / Unit Dose';

  @override
  String get wizard_masterCabinSpec2 => 'Ward-Based';

  @override
  String get wizard_masterCabinDescription =>
      'Wall-mounted or freestanding cabinet with a combination of cubic and unit-dose drawers.';

  @override
  String get wizard_mobileCabinSpec1 => 'On Wheels';

  @override
  String get wizard_mobileCabinSpec2 => 'Room-Based';

  @override
  String get wizard_mobileCabinDescription => 'Wheeled, portable 4-row medication unit designed for ward rounds.';

  @override
  String get wizard_step2Header => 'Basic Information';

  @override
  String get wizard_step2Subtitle => 'Enter the cabinet name, location, and device connection settings.';

  @override
  String get wizard_cabinNameLabel => 'Cabinet Name';

  @override
  String get wizard_cabinNameHint => 'e.g. CB-304';

  @override
  String get wizard_connectionSettingsLabel => 'CONNECTION SETTINGS';

  @override
  String get wizard_noComPortWarning => 'No active COM Port found. Make sure the drivers are installed.';

  @override
  String get wizard_antennaSettingsLabel => 'ANTENNA SETTINGS';

  @override
  String get wizard_ipAddressLabel => 'IP Address';

  @override
  String get wizard_testConnectionButton => 'Test Connection';

  @override
  String get wizard_step3Header => 'Service Scope';

  @override
  String get wizard_step3Subtitle => 'Ward or room definitions.';

  @override
  String get wizard_roomBedSelectionLabel => 'ROOM & BED SELECTION';

  @override
  String get wizard_scanTitle => 'Scan Device';

  @override
  String get wizard_scanDescription =>
      'The drawer structure of the connected cabinet will be read automatically via the serial port.';

  @override
  String get wizard_startScanButton => 'Start Scan';

  @override
  String get wizard_scanningStatus => 'Scanning Cabinet..';

  @override
  String wizard_scanSuccessBanner(int count) {
    return 'Scan Successful — $count drawers found';
  }

  @override
  String get wizard_scanSuccessDescription =>
      'The cabinet\'s internal layout was read from the device successfully. Confirm the structure below.';

  @override
  String get wizard_scanWrongStructure => 'If the structure is incorrect, go back and check the connection details.';

  @override
  String get wizard_rescanButton => 'Re-Scan';

  @override
  String get wizard_scanErrorBanner => 'Scan failed. Check the COM port connection and try again.';

  @override
  String get wizard_scanLogConnecting => 'Connecting to serial port…';

  @override
  String get wizard_scanLogFetchingMetadata => 'Loading drawer definitions…';

  @override
  String get wizard_scanLogSearchingManager => 'Searching for management card…';

  @override
  String get wizard_scanLogScanningCards => 'Scanning control cards…';

  @override
  String get wizard_scanLogDrawerFound => 'Drawer found';

  @override
  String wizard_drawerLabel(int index) {
    return 'DRAWER $index';
  }

  @override
  String wizard_cellCountLabel(int count) {
    return '$count cells';
  }

  @override
  String wizard_rowCountLabel(int count) {
    return '$count rows';
  }

  @override
  String get wizard_drawerCountLabel => 'Drawer Count';

  @override
  String get wizard_addRowButton => 'Add Row';

  @override
  String get wizard_removeLastRowButton => 'Remove Last Row';

  @override
  String get wizard_step5Header => 'Summary & Complete';

  @override
  String get wizard_step5Subtitle =>
      'Confirm the information you have entered. The setup will be completed after confirmation.';

  @override
  String get wizard_summaryCabinInfoTitle => 'CABINET INFORMATION';

  @override
  String get wizard_summaryServiceScopeTitle => 'SERVICE SCOPE';

  @override
  String get wizard_summaryDrawerStructureTitle => 'DRAWER STRUCTURE';

  @override
  String get wizard_summaryCabinPreviewTitle => 'CABINET PREVIEW';

  @override
  String get wizard_summaryLabelType => 'Type';

  @override
  String get wizard_summaryLabelName => 'Name';

  @override
  String get wizard_summaryLabelStation => 'Station';

  @override
  String get wizard_summaryLabelRoomCount => 'Room count';

  @override
  String get wizard_summaryLabelRooms => 'Rooms';

  @override
  String get wizard_summaryLabelBeds => 'Beds';

  @override
  String get wizard_summaryLabelDrawerCount => 'Drawer count';

  @override
  String get wizard_summaryLabelTotalDrawers => 'Total drawers';

  @override
  String wizard_summaryLabelDrawerIndexed(int index) {
    return 'Drawer $index';
  }

  @override
  String get wizard_summaryTypeMobile => 'Mobile Cabinet';

  @override
  String get wizard_summaryTypeStandard => 'Standard Cabinet';

  @override
  String get wizard_summaryLabelComPort => 'COM Port';

  @override
  String get wizard_summaryLabelDvrIp => 'DVR IP';

  @override
  String get wizard_summaryLabelRfidAddress => 'RFID Address';

  @override
  String get wizard_summaryLabelRfidPort => 'RFID Port';

  @override
  String get wizard_savingMessage => 'Saving cabinet…';

  @override
  String get wizard_successTitle => 'Setup Complete!';

  @override
  String wizard_successMessage(String cabinName) {
    return '$cabinName has been successfully added to the system.';
  }

  @override
  String wizard_successCabinId(int id) {
    return 'Cabinet ID: #$id';
  }

  @override
  String get wizard_successReloginPrompt => 'You must log in to continue.';

  @override
  String get wizard_successLoginButton => 'Log In';

  @override
  String get wizard_successDashboardButton => 'Go to Dashboard';

  @override
  String get wizard_errorTitle => 'Save Failed';

  @override
  String get wizard_retryButton => 'Go Back and Retry';

  @override
  String get wizard_restore_checkingMessage => 'Checking for an existing setup on this device…';

  @override
  String get wizard_restore_foundTitle => 'Existing Setup Found';

  @override
  String wizard_restore_foundDescription(String stationName, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count cabins', one: '1 cabin');
    return 'This computer is registered to the $stationName station with $_temp0. You can continue with this setup without running the wizard again.';
  }

  @override
  String get wizard_restore_primaryBadge => 'Main cabin';

  @override
  String get wizard_restore_passiveBadge => 'Passive';

  @override
  String get wizard_restore_noDesignWarning =>
      'The drawer layout of the main cabin was not saved; the previous setup may have been interrupted.';

  @override
  String get wizard_restore_passiveWarning => 'The main cabin is passive in the system.';

  @override
  String get wizard_restore_continueButton => 'Continue with This Setup';

  @override
  String get wizard_restore_newSetupButton => 'Start New Setup';

  @override
  String get wizard_restore_newSetupHint => 'A new setup creates an additional cabin record for this station.';

  @override
  String get wizard_restore_checkErrorTitle => 'Could Not Check Existing Setup';

  @override
  String get wizard_restore_proceedToSetupButton => 'Go to Setup';

  @override
  String get settings_title => 'Settings';

  @override
  String get settings_systemConfigTitle => 'SYSTEM CONFIGURATION';

  @override
  String get settings_appearanceLabel => 'Appearance';

  @override
  String get settings_generalLabel => 'General';

  @override
  String get assignment_patientUpdatedSuccess => 'Patient assignment updated successfully';

  @override
  String get fault_selectSlotPlaceholder => 'Select a drawer from the\nleft panel to report a fault.';

  @override
  String get assignment_bedSectionLabel => 'Bed Selection';

  @override
  String get assignment_serviceSelectorHint => 'Select a service';

  @override
  String get assignment_roomSelectorHint => 'Select a room';

  @override
  String get assignment_bedSelectorHint => 'Select a bed';

  @override
  String get assignment_patientLabel => 'PATIENT';

  @override
  String get settings_languageTitle => 'LANGUAGE';

  @override
  String get settings_languageSubtitle => 'Interface language';

  @override
  String get emptyState_cabinDataTitle => 'Cabinet data not found';

  @override
  String get emptyState_cabinDataDescription =>
      'The cabinet may not be configured yet\nor connection could not be established.';

  @override
  String get emptyState_noResultsTitle => 'No results found';

  @override
  String get emptyState_noResultsDescription => 'Try changing your search criteria.';

  @override
  String get emptyState_noCellSelectedTitle => 'No cell selected';

  @override
  String get emptyState_noCellSelectedDescription => 'Select a cell to start filling.';

  @override
  String get emptyState_noPatientTitle => 'No patient assigned';

  @override
  String get emptyState_noPatientDescription => 'No patient has been assigned to this cell yet.';

  @override
  String get emptyState_noPrescriptionTitle => 'No prescription found';

  @override
  String get emptyState_noPrescriptionDescription => 'There are no active prescriptions for this patient.';

  @override
  String get emptyState_noOrderlessMedicineTitle => 'No orderless medicines found';

  @override
  String get emptyState_noOrderlessMedicineDescription =>
      'No medicine is defined in the cabin under the orderless status.';

  @override
  String get emptyState_noFreeMedicineTitle => 'No free-use medicines found';

  @override
  String get emptyState_noFreeMedicineDescription =>
      'No medicine is defined in the cabin under the free/independent status.';

  @override
  String get emptyState_noUrgentMedicineTitle => 'No emergency medicines found';

  @override
  String get emptyState_noUrgentMedicineDescription => 'No medicine is defined in the cabin for emergency use.';

  @override
  String get emptyState_noCabinTitle => 'No Cabinet Found';

  @override
  String get emptyState_noCabinDescription => 'No cabinet has been defined yet. Please define a cabinet to continue.';

  @override
  String get emptyState_networkErrorTitle => 'No Internet Connection';

  @override
  String get emptyState_networkErrorDescription => 'Please check your network connection and try again.';

  @override
  String get emptyState_serverErrorTitle => 'Server Unreachable';

  @override
  String get emptyState_serverErrorDescription => 'The server could not be reached. Please try again later.';

  @override
  String get emptyState_errorTitle => 'Something Went Wrong';

  @override
  String get emptyState_errorDescription =>
      'An unexpected error occurred. Please try again or contact your system administrator.';

  @override
  String get emptyState_noDataTitle => 'No Data';

  @override
  String get emptyState_noDataDescription => 'There is no data to display yet.';

  @override
  String get refund_noRefundableDrugs => 'No refundable medications found for this patient.';

  @override
  String get refund_selectPatient => 'Select a patient from the list on the left to start a refund.';

  @override
  String get waste_noWastableDrugs => 'No disposable drugs found.';

  @override
  String get waste_selectPatient => 'Select a patient to proceed.';

  @override
  String get common_confirmCancelButton => 'Cancel';

  @override
  String get common_dismissButton => 'Dismiss';

  @override
  String get common_action_saving => 'Saving';

  @override
  String get common_action_drawerOpening => 'Opening drawer';

  @override
  String get common_action_connecting => 'Connecting';

  @override
  String get common_action_processing => 'Processing...';

  @override
  String get common_cancelInfo_drawerClose => 'To cancel the operation, close the drawer.';

  @override
  String get common_patientListTitle => 'Patient List';

  @override
  String common_patientCountSubtitle(int count) {
    return 'Total $count patients';
  }

  @override
  String get assignment_error_stationLoadFailed => 'Could not load cabin station information';

  @override
  String get cabinStock_panel_title => 'Medications in Cabin Assigned to Patient';

  @override
  String get census_cancelDialog_title => 'Cancel Census';

  @override
  String get census_cancelDialog_message => 'Cancel the census operation?';

  @override
  String get census_action_start => 'Start Census';

  @override
  String get census_action_drawerOpen => 'Count medications';

  @override
  String get census_action_complete => 'Complete census';

  @override
  String get census_action_continue => 'Continue census';

  @override
  String get census_success_completed => 'Census completed successfully.';

  @override
  String get drugActivity_column_date => 'Date';

  @override
  String get drugActivity_column_time => 'Time';

  @override
  String get drugActivity_column_patient => 'Patient';

  @override
  String get drugActivity_column_user => 'User';

  @override
  String get drugActivity_column_material => 'Material';

  @override
  String get drugActivity_column_quantity => 'Quantity';

  @override
  String get drugActivity_column_movement => 'Movement';

  @override
  String get intake_cancelDialog_title => 'Cancel Intake';

  @override
  String get intake_cancelDialog_message => 'No medication taken yet. Cancel the intake?';

  @override
  String get intake_action_start => 'Start intake';

  @override
  String get intake_tab_free => 'Free drug';

  @override
  String get intake_label_selectedSuffix => 'selected';

  @override
  String get intake_hint_redirected => 'Redirected';

  @override
  String get intake_action_enterWitness => 'Add witness';

  @override
  String intake_label_dailyMax(String value) {
    return 'Daily max $value';
  }

  @override
  String get intake_action_drawerOpen => 'Take medications';

  @override
  String get intake_action_complete => 'Complete intake';

  @override
  String get intake_action_continue => 'Continue intake';

  @override
  String get intake_success_completed => 'Intake completed successfully.';

  @override
  String get intake_action_reportMissingStock => 'Report Missing Stock';

  @override
  String get myPatients_search_hint => 'Search patient, room, service...';

  @override
  String get refill_cancelDialog_title => 'Cancel Refill';

  @override
  String get refill_cancelDialog_message => 'Medications will be assumed removed from the drawer. Cancel the refill?';

  @override
  String get refill_action_start => 'Start refill';

  @override
  String get refill_action_placeDrugs => 'Place medications';

  @override
  String get refill_action_complete => 'Complete refill';

  @override
  String get refill_action_continue => 'Continue refill';

  @override
  String get refill_success_completedMobile => 'Refill completed successfully.';

  @override
  String get refill_success_completedMaster => 'Refill completed successfully';

  @override
  String get refill_hint_selectDrawer => 'Select a drawer from the left panel to start refilling.';

  @override
  String get refill_hint_selectCell => 'Select a cell from the drawer.';

  @override
  String get refill_hint_cellError => 'Select a cell.';

  @override
  String get refill_label_countQty => 'Count';

  @override
  String get refill_label_fillQty => 'Fill quantity';

  @override
  String get refill_label_expiryDate => 'Expiry';

  @override
  String get refill_title_selectMedicines => 'Select medicines to refill';

  @override
  String get refill_title_autoRefill => 'Auto refill';

  @override
  String refill_label_selectedCount(int count) {
    return '$count selected';
  }

  @override
  String refill_label_cellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count cells', one: '$count cell');
    return '$_temp0';
  }

  @override
  String refill_label_multiMedicine(int count) {
    return '$count medicines';
  }

  @override
  String get refill_label_targetCells => 'Cells to refill';

  @override
  String refill_label_queueProgress(int done, int total) {
    return '$done / $total drawers';
  }

  @override
  String refill_label_current(String qty) {
    return 'Current: $qty';
  }

  @override
  String refill_chip_drawer(String address) {
    return 'Drawer $address';
  }

  @override
  String refill_chip_drawerCell(String address, String cell) {
    return 'Drawer $address - Cell $cell';
  }

  @override
  String refill_subtitle_kubikCells(String address, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count cells', one: '$count cell');
    return 'Drawer $address · $_temp0';
  }

  @override
  String get refill_status_done => 'Done';

  @override
  String get refill_status_open => 'Open';

  @override
  String get refill_status_queued => 'Queued';

  @override
  String get refill_status_drawerOpen => 'Drawer open';

  @override
  String get refill_status_drawerOpening => 'Opening drawer';

  @override
  String get refill_hint_searchMedicine => 'Search medicine…';

  @override
  String get refill_hint_noMedicines => 'No medicines assigned to this cabinet';

  @override
  String get refill_hint_autoQueueOrder =>
      'Selected drawers open one by one; the next opens once the current is closed.';

  @override
  String get refill_hint_confirmCloses => 'Saving will close the drawer and open the next one.';

  @override
  String get refill_action_startAuto => 'Start auto refill';

  @override
  String get refill_action_completeFilling => 'Complete refill';

  @override
  String get refill_action_stop => 'Stop';

  @override
  String get refill_label_min => 'Min';

  @override
  String get refill_label_critical => 'Critical';

  @override
  String get refill_label_max => 'Max';

  @override
  String get refill_error_queueTitle => 'Operation could not be completed';

  @override
  String get refill_error_queueMessage =>
      'This drawer’s refill could not be saved. Please take back the medicines you placed.';

  @override
  String get refill_error_continueNext => 'Next drawer';

  @override
  String get refill_error_endProcess => 'End process';

  @override
  String get refill_status_failed => 'Failed';

  @override
  String refill_label_cellProgress(int current, int total) {
    return 'Cell $current/$total';
  }

  @override
  String refill_label_cellNo(int no) {
    return 'Cell $no';
  }

  @override
  String get refill_action_nextCell => 'Next cell';

  @override
  String get refill_hint_nextCellOpens => 'Saving closes this cell and opens the next one.';

  @override
  String get refill_hint_selectionLocked => 'Refill in progress — selection locked.';

  @override
  String get refill_hint_idleExecution => 'Select medicines on the left to start refilling.';

  @override
  String get refund_success_title => 'Refund successful';

  @override
  String get refund_success_message => 'Please deliver the refunded medication to the pharmacist.';

  @override
  String get refund_panel_title => 'Refundable Medications';

  @override
  String get refund_action_checking => 'Checking...';

  @override
  String get refund_action_refunding => 'Refunding...';

  @override
  String get refund_action_refund => 'Refund';

  @override
  String get unappliedPrescription_panel_patientTitle => 'Patients';

  @override
  String get unload_cancelDialog_title => 'Cancel Unload';

  @override
  String get unload_cancelDialog_message => 'No medication removed yet. Cancel the unload?';

  @override
  String get unload_action_start => 'Start Unloading';

  @override
  String get unload_action_drawerOpen => 'Remove medications';

  @override
  String get unload_action_complete => 'Complete unload';

  @override
  String get unload_action_continue => 'Continue unload';

  @override
  String get unload_success_completed => 'Unload completed successfully.';

  @override
  String get waste_panel_title => 'Wasteable/Destructible Medications';

  @override
  String get waste_action_wastage => 'Wastage';

  @override
  String get waste_action_destruction => 'Destruction';

  @override
  String get waste_listTitle => 'Drugs that can be wasted or destroyed';

  @override
  String get waste_listHint => 'Amount cannot exceed the applied dose · fixed to the order for measured drugs';

  @override
  String get waste_hint_witnessNotRequired => 'No witness needed';

  @override
  String waste_label_applied(String dose) {
    return 'Applied $dose';
  }

  @override
  String get wastage_success_title => 'Wastage recorded';

  @override
  String get wastage_success_message => 'Please place the wasted medication in the wastage bin.';

  @override
  String get destruction_success_title => 'Destruction recorded';

  @override
  String get destruction_success_message =>
      'Please dispose of the medication in accordance with the destruction procedure.';

  @override
  String get assignment_success_created => 'Bed assignment saved successfully.';

  @override
  String get assignment_success_deleted => 'Bed assignment removed.';

  @override
  String get cabin_bannerCensus =>
      'After the drawer opens, select the medications in the cabinet and complete the count. Medications with status \"Pending Intake\" can be counted; unselected medications are assumed to have a quantity of 0.';

  @override
  String get cabin_bannerIntake => 'Drug Intake';

  @override
  String get cabin_bannerUnload => 'Drug Unload';

  @override
  String get operationPanel_title_assign => 'DRUG ASSIGNMENT';

  @override
  String get operationPanel_badge_assign => 'ASSIGN';

  @override
  String get operationPanel_title_refill => 'DRUG REFILL';

  @override
  String get operationPanel_badge_refill => 'REFILL';

  @override
  String get operationPanel_title_census => 'DRUG COUNT';

  @override
  String get operationPanel_badge_census => 'COUNT';

  @override
  String get operationPanel_title_fault => 'REPORT FAULT';

  @override
  String get operationPanel_badge_fault => 'FAULT';

  @override
  String get operationPanel_title_intake => 'DRUG INTAKE';

  @override
  String get operationPanel_badge_intake => 'INTAKE';

  @override
  String get operationPanel_title_unload => 'DRUG UNLOAD';

  @override
  String get operationPanel_badge_unload => 'UNLOAD';

  @override
  String get drugAssignment_panel_title => 'Select Drug';

  @override
  String get session_timeout_warning => 'Your session is about to expire.';

  @override
  String get session_timeout_continueButton => 'Continue';

  @override
  String get session_timeout_prefix => 'Your session will close in ';

  @override
  String get session_timeout_suffix => ' seconds.';

  @override
  String get session_locked_prefix => 'Your session ';

  @override
  String get session_locked_reason => 'timed out';

  @override
  String get session_locked_suffix => ' and was closed. Please log in to continue.';

  @override
  String get session_expired_title => 'Session Expired';

  @override
  String get session_expired_message =>
      'Your session has expired. This account may have signed in from another location, or the session may have timed out. Please sign in again to continue.';

  @override
  String get movement_noHistory => 'No movement history found.';

  @override
  String get movement_performedBy => 'Performed by';

  @override
  String get common_search_noPatientResults => 'No patients match your search.';

  @override
  String get common_drug_noFilterResults => 'No medications match this filter.';

  @override
  String get common_unknownName => 'Unknown';

  @override
  String get rfidStatus_read => 'Read';

  @override
  String get rfidStatus_waiting => 'Waiting';

  @override
  String get rfidStatus_inCabin => 'In cabinet';

  @override
  String get rfidStatus_notInCabin => 'Not in cabinet';

  @override
  String get rfidStatus_taken => 'Taken';

  @override
  String get rfidStatus_missing => 'Missing';

  @override
  String get drawerStatus_full => 'Full';

  @override
  String get drawerStatus_low => 'Low';

  @override
  String get drawerStatus_critical => 'Critical';

  @override
  String get drawerStatus_empty => 'Empty';

  @override
  String cabin_cellCount(Object count) {
    return '$count cells';
  }

  @override
  String cabin_drawerStats(Object columns, Object rowCount, Object totalCells) {
    return '$rowCount rows · $totalCells cells · $columns columns';
  }

  @override
  String hospitalization_admissionDate(Object date) {
    return 'Admission Date | $date';
  }

  @override
  String get movement_dateLabel => 'Date';

  @override
  String get movement_quantityLabel => 'Quantity';

  @override
  String get movement_showAll => 'Show All Movements';

  @override
  String cabin_masterDrawerStats(Object groupCount, Object mult, Object steps) {
    return '$groupCount groups · $steps steps × $mult';
  }

  @override
  String get dashboard_cabinConnectionStatus_connected => 'Connected';

  @override
  String get dashboard_cabinConnectionStatus_connecting => 'Connecting…';

  @override
  String get dashboard_cabinConnectionStatus_error => 'No Connection';

  @override
  String get dashboard_cabinConnectionStatus_disconnected => 'Disconnected';

  @override
  String get dashboard_cabinConnection_reconnectButton => 'Reconnect';

  @override
  String get prescription_noPatients_title => 'No Assigned Patients';

  @override
  String get prescription_noPatients_message =>
      'No patients have been assigned to this cabinet yet. Patients must be assigned before prescriptions can be reviewed.';

  @override
  String get myPatients_empty_title => 'No Patients Selected Yet';

  @override
  String get myPatients_empty_description =>
      'Select patients from the list on the left to add them to your patient list. Your selected patients will appear here.';

  @override
  String get cabinStock_emptyTitle => 'No stock for this patient';

  @override
  String get cabinStock_emptyDescription => 'This patient has no medications stocked in this cabin yet.';

  @override
  String get prescription_unadministeredEmptyTitle => 'No pending prescriptions';

  @override
  String get prescription_unadministeredEmptyDescription =>
      'There are no prescriptions waiting to be administered for this patient.';

  @override
  String get emptyState_noPatientSelectedTitle => 'Select a patient';

  @override
  String get emptyState_noPatientSelectedDescription => 'Choose a patient from the list to view their details.';

  @override
  String get dateFilter_todayPreset => 'Today';

  @override
  String get dateFilter_tomorrowPreset => 'Tomorrow';

  @override
  String get dateFilter_last3DaysPreset => 'Last 3 days';

  @override
  String get dateFilter_last7DaysPreset => 'Last 7 days';

  @override
  String get dateFilter_allPreset => 'All';

  @override
  String get filter_all => 'All';

  @override
  String get census_action_reportExtraStock => 'Report Extra Stock';

  @override
  String get census_extraStockDialogTitle => 'Report Extra Stock';

  @override
  String get census_extraStockQuantityLabel => 'Quantity';

  @override
  String get common_action_add => 'Add';

  @override
  String get census_extraStockSummaryTitle => 'Reported Extra Stocks';

  @override
  String get core_serialPortDisconnectedLabel => 'Not Connected';

  @override
  String core_serialConnectingStatus(String portName) {
    return 'Connecting to port: $portName...';
  }

  @override
  String core_errorReferenceLabel(String reference) {
    return 'Error reference: $reference';
  }

  @override
  String core_serialConnectSuccessStatus(String portName) {
    return 'Connected successfully: $portName';
  }

  @override
  String core_serialPortFailedScanningOthersStatus(String portName) {
    return '$portName failed. Scanning other ports...';
  }

  @override
  String core_serialNoOtherPortsError(String portName) {
    return 'The default port ($portName) failed and no other port was found.';
  }

  @override
  String core_serialTryingPortStatus(String portName) {
    return 'Trying: $portName...';
  }

  @override
  String core_serialConnectionEstablishedStatus(String portName) {
    return 'Connection established: $portName';
  }

  @override
  String get core_serialNoPortConnectedError => 'Could not connect to any port. Check the cables.';

  @override
  String core_serialPortOpenFailedError(String portName) {
    return 'The port could not be opened ($portName).';
  }

  @override
  String get core_serialNoConnectionError => 'No connection.';

  @override
  String get core_serialPortBusyTimeoutError => 'Port timed out.';

  @override
  String get core_serialWriteFailedError => 'Write failed.';

  @override
  String get common_defaultSuccessMessage => 'Operation successful';

  @override
  String get common_operationSuccessMessage => 'Your operation was completed successfully.';

  @override
  String get common_loadingEllipsis => 'Loading...';

  @override
  String get common_searchHint => 'Search...';

  @override
  String get common_searchTooltip => 'Search';

  @override
  String get common_addTooltip => 'Add';

  @override
  String get common_closeTooltip => 'Close';

  @override
  String get common_saveButton => 'Save';

  @override
  String get common_editTooltip => 'Edit';

  @override
  String get common_deleteTooltip => 'Delete';

  @override
  String get common_statusLabel => 'Status';

  @override
  String get common_emptyListMessage => 'The list is currently empty';

  @override
  String get common_nameLabel => 'Name';

  @override
  String get common_requiredFieldsError => 'Please fill in the required fields.';

  @override
  String get common_descriptionLabel => 'Description';

  @override
  String get common_deselectAllButton => 'Deselect All';

  @override
  String get common_selectAllButton => 'Select All';

  @override
  String get common_defaultUnitFallback => 'Piece';

  @override
  String get common_flagFirstDoseEmergency => 'First Dose Emergency';

  @override
  String get common_flagAskDoctor => 'Ask Doctor';

  @override
  String get common_flagInCaseOfNecessity => 'As Needed';

  @override
  String common_addItemHint(String item) {
    return 'Tap the \"+\" button to add a new $item';
  }

  @override
  String get common_genericErrorMessage => 'An error occurred.';

  @override
  String get hospitalizationCard_noDoctorFallback => 'No Doctor Specified';

  @override
  String get hospitalizationCard_nationalIdLabel => 'National ID No.';

  @override
  String get hospitalizationCard_admissionDateLabel => 'Admission Date';

  @override
  String get menuBrowser_categoriesHeader => 'CATEGORIES';

  @override
  String get menuBrowser_searchHint => 'Search category...';

  @override
  String menuBrowser_selectionCountBadge(int selected, int total) {
    return '$selected/$total';
  }

  @override
  String get menuBrowser_emptyCategoryMessage => 'No menu found in this category';

  @override
  String rxGroup_headerTitle(Object id) {
    return 'Prescription #$id';
  }

  @override
  String rxGroup_headerSubtitle(String doctorName, String date) {
    return '$doctorName · $date';
  }

  @override
  String rxGroup_itemCountBadge(int count) {
    return '$count items';
  }

  @override
  String rxGroup_selectableCountLabel(int count) {
    return '$count actionable items';
  }

  @override
  String get rxGroup_unknownDoctorFallback => 'Unknown';

  @override
  String get rxGroup_rfidTagLabel => 'RFID TAG';

  @override
  String get rxGroup_rfidTagLoadingLabel => 'Waiting for tag...';

  @override
  String get rxGroup_rfidTagUnassignedLabel => 'No tag assigned yet';

  @override
  String get rxGroup_rfidChangeButton => 'Change';

  @override
  String get rxGroup_rfidAssignButton => 'Assign Tag';

  @override
  String rxGroup_selectedCountBar(int count) {
    return '$count items selected';
  }

  @override
  String get rxGroup_approveAction => 'Approve';

  @override
  String get rxGroup_rejectAction => 'Reject';

  @override
  String get changePassword_dialogTitle => 'Change Password';

  @override
  String get changePassword_currentPasswordLabel => 'Current Password';

  @override
  String get changePassword_newPasswordLabel => 'New Password';

  @override
  String get changePassword_confirmPasswordLabel => 'Confirm New Password';

  @override
  String get changePassword_submitButton => 'Change Password';

  @override
  String get changePassword_showPassword => 'Show password';

  @override
  String get changePassword_hidePassword => 'Hide password';

  @override
  String get changePassword_settingsDescription =>
      'Change the password of the account you are signed in with. Your new password takes effect from your next sign-in.';

  @override
  String get changePassword_successMessage => 'Your password has been changed successfully.';

  @override
  String get changePassword_errorFallback => 'Password could not be changed. Please try again.';

  @override
  String get settingsView_passwordNav => 'Change Password';

  @override
  String get home_appBarBadgeLabel => 'MANAGEMENT PANEL';

  @override
  String get home_devSettingsTooltip => 'Developer Settings';

  @override
  String get home_noAuthorizedMenuTitle => 'No Authorized Menu Found';

  @override
  String get home_noAuthorizedMenuDescription =>
      'Your account has no access permissions defined.\nPlease contact your system administrator to obtain access.';

  @override
  String get managerShell_appLabel => 'MANAGER';

  @override
  String get managerShell_home => 'Home';

  @override
  String get managerShell_menuSearch => 'Search menu';

  @override
  String get managerShell_menuSearchHint => 'Type a menu name';

  @override
  String get managerShell_menuSearchMatches => 'MATCHES';

  @override
  String get managerShell_menuSearchAll => 'ALL MENUS';

  @override
  String get managerShell_menuSearchEmpty => 'No matching menu';

  @override
  String get managerShell_outOfCabin => 'Out-of-cabin items';

  @override
  String get managerShell_serverUnreachable => 'Cannot reach server · retrying';

  @override
  String get managerShell_changePassword => 'Change password';

  @override
  String get managerShell_settings => 'Settings';

  @override
  String managerShell_language(String language) {
    return 'Language: $language';
  }

  @override
  String get managerShell_logout => 'Sign out';

  @override
  String get managerLogin_title => 'Sign in';

  @override
  String get managerLogin_rememberMe => 'Remember me';

  @override
  String get managerLogin_language => 'Language';

  @override
  String get managerLogin_showPassword => 'Show password';

  @override
  String get managerLogin_hidePassword => 'Hide password';

  @override
  String get session_timeoutTitle => 'Session timed out';

  @override
  String get session_lockedSubtitle => 'Sign in again to continue. The open screen is kept in the background.';

  @override
  String get session_warningTitle => 'Your session is about to close';

  @override
  String session_warningMessage(String time) {
    return 'Due to inactivity, the session will close in $time.';
  }

  @override
  String changePassword_minLengthHint(String count) {
    return 'Must be at least $count characters.';
  }

  @override
  String get managerShell_login => 'Sign in';

  @override
  String get branch_listDialogTitle => 'Branch Definition';

  @override
  String get branch_addTitle => 'Add Branch';

  @override
  String get branch_editTitle => 'Edit Branch';

  @override
  String get branch_nameLabel => 'Branch Name';

  @override
  String get firm_createSuccessMessage => 'Firm created successfully';

  @override
  String get firm_updateSuccessMessage => 'Firm updated successfully';

  @override
  String get firm_createPanelTitle => 'New Firm';

  @override
  String get firm_editPanelTitle => 'Edit Firm';

  @override
  String get firm_createPanelSubtitle => 'Fill in the firm details';

  @override
  String get firm_editPanelSubtitle => 'Update the firm details';

  @override
  String get firm_nameLabel => 'Firm Name';

  @override
  String get firm_taxNoLabel => 'Tax No.';

  @override
  String get firm_taxOfficeLabel => 'Tax Office';

  @override
  String get firm_typeLabel => 'Firm Type';

  @override
  String get firm_screenDefaultTitle => 'Firm Definition';

  @override
  String get dosageForm_deleteSuccessMessage => 'The dosage form was deleted successfully.';

  @override
  String get dosageForm_saveSuccessMessage => 'The dosage form was saved successfully.';

  @override
  String get dosageForm_createTitle => 'Create Dosage Form';

  @override
  String get dosageForm_editTitle => 'Edit Dosage Form';

  @override
  String get dosageForm_listDialogTitle => 'Dosage Form';

  @override
  String get dosageForm_emptyTitle => 'No dosage forms yet';

  @override
  String get dosageForm_emptyDescription => 'Tap the \"+\" button to create a dosage form';

  @override
  String get authorization_userTabTitle => 'User Authorization';

  @override
  String get authorization_roleTabTitle => 'Role Authorization';

  @override
  String get authorization_screenTitleFallback => 'User/Role Authorization';

  @override
  String authorization_rolePanelTitle(String roleName) {
    return 'Role Authorization - $roleName';
  }

  @override
  String get authorization_unsavedChanges => 'Unsaved changes';

  @override
  String get authorization_rolesHeader => 'Roles';

  @override
  String get authorization_selectRoleTitle => 'Select a role';

  @override
  String get authorization_selectRoleHint => 'Select a role from the list on the left to edit its permissions.';

  @override
  String get authorization_tabMenuLabel => 'Menu';

  @override
  String get authorization_tabDrugLabel => 'Drug';

  @override
  String get authorization_tabConsumableLabel => 'Medical Consumable';

  @override
  String get authorization_drugTable_pullColumn => 'Pull Drug';

  @override
  String get authorization_drugTable_fillColumn => 'Refill';

  @override
  String get authorization_drugTable_returnColumn => 'Return';

  @override
  String get authorization_drugTable_disposeColumn => 'Dispose';

  @override
  String get authorization_drugTable_allDrugsRow => 'All Drugs';

  @override
  String get authorization_drugTable_unknownDrugFallback => 'Unknown Drug';

  @override
  String get settings_updateSuccessMessage => 'Settings updated successfully.';

  @override
  String get settingsCabin_drawerOpenWaitLabel => 'Drawer Open Wait Time (seconds)';

  @override
  String get settingsCabin_drawerOpenWaitDescription =>
      'Specifies when the system will send a close command to the drawer if it is left open.';

  @override
  String get settingsDeveloper_adminDashboardActiveLabel => 'Admin Dashboard Active';

  @override
  String get settingsDeveloper_appModeLabel => 'Application Mode';

  @override
  String get settingsDeveloper_clientModeButton => 'Client Mode';

  @override
  String get settingsDeveloper_managerModeButton => 'Manager Mode';

  @override
  String get settingsGeneral_autoStandbyDurationLabel => 'Auto-Standby Duration (seconds)';

  @override
  String get settingsGeneral_expiryWarningLabel => 'Expiry Warning';

  @override
  String get settingsGeneral_hbysStockControlLabel => 'HIS Stock Control';

  @override
  String get settingsGeneral_fingerprintOnlyLabel => 'Only allow fingerprint reader use on cabinets.';

  @override
  String get settingsGeneral_allowOutOfWindowOrdersLabel => 'Orders outside the time window may be accepted.';

  @override
  String get settingsGeneral_perCellExpiryDateLabel =>
      'Allow entering a separate expiry date for each compartment in unit-dose drawers during drug refill.';

  @override
  String get settingsGeneral_collectOrderTimeLabel => 'Order Detail Listing Time Window (hours)';

  @override
  String get settingsGeneral_wasteDestructionTimeLabel => 'Waste/Destruction Time Window (hours)';

  @override
  String get settingsGeneral_wasteOrderReactivateLabel => 'Reactivate order after waste/destruction';

  @override
  String get settingsGeneral_badgeCardPasswordLabel => 'Require password on badge card login';

  @override
  String get settingsPrescription_accessDurationLabel => 'Prescription Access Duration (minutes)';

  @override
  String get settingsPrescription_accessDurationDescription =>
      'Specifies how long before and after product pickup times prescriptions remain accessible.';

  @override
  String get settingsView_cabinTabTitle => 'Cabinet Communication Settings';

  @override
  String get settingsView_prescriptionTabTitle => 'Prescription Settings';

  @override
  String get settingsView_generalTabTitle => 'General Settings';

  @override
  String get settingsView_developerTabTitle => 'Developer Settings';

  @override
  String get settingsView_refreshPermissionsButton => 'Refresh Permissions';

  @override
  String stationSetup_defaultRoomName(int index) {
    return 'Room $index';
  }

  @override
  String get stationSetup_service_createdSuccessMessage => 'Service created successfully';

  @override
  String get stationSetup_service_updatedSuccessMessage => 'Service updated successfully';

  @override
  String get stationSetup_roomsSectionTitle => 'Rooms & Beds';

  @override
  String stationSetup_roomsBedsSummary(int roomCount, int bedCount) {
    return '$roomCount rooms · $bedCount beds';
  }

  @override
  String get stationSetup_addRoomButton => 'Add Room';

  @override
  String stationSetup_bedCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count beds', one: '$count bed');
    return '$_temp0';
  }

  @override
  String get stationSetup_noBedsAddedYetMessage => 'No beds added yet';

  @override
  String get stationSetup_addBedButton => 'Add Bed';

  @override
  String get stationSetup_service_formTitleNew => 'New Service';

  @override
  String get stationSetup_service_formTitleEdit => 'Edit Service';

  @override
  String get stationSetup_service_formSubtitleNew => 'Fill in the service details';

  @override
  String get stationSetup_service_formSubtitleEdit => 'Update the service details';

  @override
  String get stationSetup_service_nameLabel => 'Service Name';

  @override
  String get stationSetup_service_branchLabel => 'Branch';

  @override
  String get stationSetup_service_branchSelectTitle => 'Select Branch';

  @override
  String get stationSetup_service_userLabel => 'User';

  @override
  String get stationSetup_common_statusLabel => 'Status';

  @override
  String get stationSetup_station_createdSuccessMessage => 'Station created successfully';

  @override
  String get stationSetup_station_updatedSuccessMessage => 'Station updated successfully';

  @override
  String get stationSetup_station_formTitleNew => 'New Station';

  @override
  String get stationSetup_station_formTitleEdit => 'Edit Station';

  @override
  String get stationSetup_station_formSubtitleNew => 'Fill in the station details';

  @override
  String get stationSetup_station_formSubtitleEdit => 'Update the station details';

  @override
  String get stationSetup_station_nameLabel => 'Station Name';

  @override
  String get stationSetup_station_drugWarehouseLabel => 'Drug Warehouse';

  @override
  String get stationSetup_station_drugWarehouseSelectTitle => 'Select Drug Warehouse';

  @override
  String get stationSetup_station_drugStatusLabel => 'Drug Status';

  @override
  String get stationSetup_station_consumableWarehouseLabel => 'Medical Consumable Warehouse';

  @override
  String get stationSetup_station_consumableWarehouseSelectTitle => 'Select Medical Consumable Warehouse';

  @override
  String get stationSetup_station_consumableStatusLabel => 'Medical Consumable Status';

  @override
  String get stationSetup_station_serviceLabel => 'Service';

  @override
  String get stationSetup_station_serviceSelectTitle => 'Select Service';

  @override
  String get stationSetup_station_providedServicesLabel => 'Services Served';

  @override
  String get stationSetup_station_typeLabel => 'Station Type';

  @override
  String get stationSetup_station_typePatientBasedLabel => 'Patient-Based';

  @override
  String get stationSetup_station_typeMedicineBasedLabel => 'Medicine-Based';

  @override
  String get stationSetup_warehouse_createdSuccessMessage => 'Warehouse created successfully';

  @override
  String get stationSetup_warehouse_updatedSuccessMessage => 'Warehouse updated successfully';

  @override
  String get stationSetup_warehouse_formTitleNew => 'New Warehouse';

  @override
  String get stationSetup_warehouse_formTitleEdit => 'Edit Warehouse';

  @override
  String get stationSetup_warehouse_formSubtitleNew => 'Fill in the warehouse details';

  @override
  String get stationSetup_warehouse_formSubtitleEdit => 'Update the warehouse details';

  @override
  String get stationSetup_warehouse_codeLabel => 'Warehouse Code';

  @override
  String get stationSetup_warehouse_nameLabel => 'Warehouse Name';

  @override
  String get stationSetup_warehouse_typeLabel => 'Warehouse Type';

  @override
  String get stationSetup_warehouse_managerLabel => 'Warehouse Manager';

  @override
  String get stationSetup_warehouse_managerSelectTitle => 'Select Warehouse Manager';

  @override
  String get stationSetup_branch_createdSuccessMessage => 'Branch created successfully';

  @override
  String get stationSetup_branch_updatedSuccessMessage => 'Branch updated successfully';

  @override
  String get stationSetup_branch_formTitleNew => 'New Branch';

  @override
  String get stationSetup_branch_formTitleEdit => 'Edit Branch';

  @override
  String get stationSetup_branch_formSubtitleNew => 'Fill in the branch details';

  @override
  String get stationSetup_branch_formSubtitleEdit => 'Update the branch details';

  @override
  String get stationSetup_branch_nameLabel => 'Branch Name';

  @override
  String get stationSetup_screen_stationTabTitle => 'Station Definition';

  @override
  String get stationSetup_screen_serviceTabTitle => 'Service Definition';

  @override
  String get stationSetup_screen_warehouseTabTitle => 'Warehouse Definition';

  @override
  String get stationSetup_screen_branchTabTitle => 'Branch Definition';

  @override
  String get stationSetup_orgTitle => 'Organisation';

  @override
  String get stationSetup_addBranch => 'Add branch';

  @override
  String stationSetup_bedCount(String count) {
    return '$count beds';
  }

  @override
  String get stationSetup_station_sectionGeneral => 'General';

  @override
  String get stationSetup_station_sectionWarehouses => 'Warehouses';

  @override
  String get stationSetup_station_sectionPermissions => 'Station permissions';

  @override
  String get stationSetup_station_permissionsHint => 'These permissions control the client intake screen: the order-less tab and “Create emergency patient”.';

  @override
  String get stationSetup_station_branchColumn => 'Branch';

  @override
  String get stationSetup_station_servicesColumn => 'Services';

  @override
  String get stationSetup_station_clientSetupColumn => 'Client setup';

  @override
  String stationSetup_station_installed(String count) {
    return 'Installed · $count cabins';
  }

  @override
  String get stationSetup_station_notInstalled => 'Not installed';

  @override
  String get stationSetup_screen_setupWizardButton => 'Setup Wizard';

  @override
  String get stationSetup_wizard_title => 'Station Setup Wizard';

  @override
  String get stationSetup_wizard_completeSetupButton => 'Complete Setup';

  @override
  String get stationSetup_wizard_continueButton => 'Continue';

  @override
  String get stationSetup_wizard_backButton => 'Go Back';

  @override
  String get unappliedPrescription_detailDialogTitle => 'Material List';

  @override
  String get unappliedPrescription_screenTitleFallback => 'Unapplied Prescriptions';

  @override
  String get unappliedPrescription_viewDetailsTooltip => 'View Details';

  @override
  String get dashboard_cabinsLoadErrorFallback => 'Cabinets could not be loaded';

  @override
  String get dashboard_cabinListStaleLabel => 'Cabinet list is out of date';

  @override
  String get managerDash_subtitle => 'Live overview of the institution';

  @override
  String get managerDash_shortageTitle => 'Missing stock reports';

  @override
  String get managerDash_shortageSubtitle => 'From mobile cabins · the only panel that needs action';

  @override
  String managerDash_pendingCount(String count) {
    return '$count awaiting approval';
  }

  @override
  String get managerDash_cabinsTitle => 'Cabins';

  @override
  String managerDash_cabinCount(String count) {
    return '$count cabins';
  }

  @override
  String get managerDash_cabinsActive => 'Active';

  @override
  String managerDash_cabinsPassive(String count) {
    return '$count inactive';
  }

  @override
  String managerDash_cabinsStale(String time) {
    return 'Cabin list is not up to date · last updated $time';
  }

  @override
  String get managerDash_unappliedTitle => 'Unapplied prescriptions';

  @override
  String managerDash_itemCount(String count) {
    return '$count items';
  }

  @override
  String get managerDash_overdue => 'Overdue';

  @override
  String get managerDash_waiting => 'Waiting';

  @override
  String get managerDash_upcomingTitle => 'Upcoming treatments';

  @override
  String managerDash_upcomingSubtitle(String hours) {
    return 'Next $hours hours';
  }

  @override
  String get managerDash_activitiesTitle => 'Drug movements';

  @override
  String get managerDash_allStations => 'All stations';

  @override
  String get managerDash_expiredTitle => 'Expired materials';

  @override
  String get managerDash_viewAll => 'View all';

  @override
  String get managerDash_refresh => 'Refresh';

  @override
  String get managerDash_empty => 'No records';

  @override
  String get defDialog_searchHint => 'Search';

  @override
  String get defDialog_nameLabel => 'Name';

  @override
  String get defDialog_activeLabel => 'Active';

  @override
  String get defDialog_new => 'New';

  @override
  String get defDialog_newItemTitle => 'New record';

  @override
  String get defDialog_selectAndClose => 'Select and close';

  @override
  String get defDialog_inactive => 'Inactive';

  @override
  String get dashboardDrugActivityPanelTitle => 'DRUG ACTIVITY';

  @override
  String get dashboardDrugActivityEmptyTitle => 'No activity';

  @override
  String get dashboard_drugActivityDateTimeLabel => 'DATE / TIME';

  @override
  String get dashboard_missingStockPanelTitle => 'MISSING STOCK REPORTS';

  @override
  String get dashboard_missingStockEmptyTitle => 'No missing stock reports';

  @override
  String get dashboard_missingStockTimeLabel => 'TIME';

  @override
  String get dashboard_missingStockApproveButton => 'Approve';

  @override
  String get dashboard_missingStockRejectButton => 'Reject';

  @override
  String get dashboard_expiredStockPanelTitle => 'EXPIRED MATERIALS';

  @override
  String get dashboard_expiredStockLocationLabel => 'CABIN / LOCATION';

  @override
  String get dashboard_expiredStockQuantityLabel => 'QUANTITY';

  @override
  String get dashboard_expiredStockExpiryDateLabel => 'EXPIRY DATE';

  @override
  String get dashboard_unappliedPrescriptionsPanelTitle => 'UNAPPLIED PRESCRIPTIONS';

  @override
  String get dashboard_unappliedPrescriptionsEmptyTitle => 'No unapplied prescriptions';

  @override
  String get dashboard_doctorLabel => 'DOCTOR';

  @override
  String get dashboard_roomBedLabel => 'ROOM / BED';

  @override
  String get dashboard_serviceLabel => 'SERVICE';

  @override
  String remainingDayChip_overdueLabel(int days) {
    return '$days days overdue';
  }

  @override
  String remainingDayChip_daysLabel(int days) {
    return '$days days';
  }

  @override
  String get dashboardUpcomingTreatmentsPanelTitle => 'UPCOMING TREATMENTS';

  @override
  String get dashboardUpcomingTreatmentsEmptyTitle => 'No upcoming treatments';

  @override
  String get dashboard_listPanelLoadErrorFallback => 'Could not load';

  @override
  String get prescription_actionCompletedSuccess => 'The operation was completed successfully.';

  @override
  String get prescription_approvedSuccess => 'The prescription was approved successfully.';

  @override
  String get prescription_detailPanelPatientFallback => 'Patient';

  @override
  String get prescription_detailPanelSubtitle => 'Prescription History';

  @override
  String get prescription_detailStartDateLabel => 'Start Date';

  @override
  String get prescription_detailEndDateLabel => 'End Date';

  @override
  String get prescription_detailStatusLabel => 'Status';

  @override
  String get prescription_checkWarningDialogTitle => 'Check Warning';

  @override
  String get prescription_approveDespiteWarnings => 'Approve despite warnings';

  @override
  String get prescription_selectPatientTitle => 'Select an admission';

  @override
  String get prescription_selectPatientHint => 'Select a patient from the list on the left to see prescriptions.';

  @override
  String get prescription_saveWithTemplateSuccess => 'The prescription and template were saved successfully.';

  @override
  String get prescription_savedTemplateFailedMessage =>
      'The prescription was saved, but the template could not be saved.';

  @override
  String get prescription_savedSuccess => 'The prescription was saved successfully.';

  @override
  String get prescription_creatingLoadingMessage => 'Creating prescription. Please wait.';

  @override
  String get prescription_templateSavingLoadingMessage => 'Saving template.';

  @override
  String get prescription_newTitle => 'New Prescription';

  @override
  String get prescription_newDialogSubtitle => 'Create a prescription or import one from history';

  @override
  String prescription_itemsToAdd(String count) {
    return 'To add to prescription · $count';
  }

  @override
  String get prescription_tabHistory => 'History';

  @override
  String get prescription_tabTemplates => 'Templates';

  @override
  String get prescription_contentEmptyTitle => 'You haven\'t added any medicine to the prescription yet.';

  @override
  String get prescription_contentEmptyDescription => 'The medicines you add will be displayed here.';

  @override
  String get prescription_itemNoTimesLabel => 'No times added';

  @override
  String get prescription_itemNoMedicineSelected => 'No medicine selected yet';

  @override
  String get prescription_patientFieldLabel => 'Patient';

  @override
  String get prescription_doctorFieldLabel => 'Doctor';

  @override
  String get prescription_saveButton => 'Save Prescription';

  @override
  String get prescription_saveAsTemplateCheckboxLabel => 'Also save as template';

  @override
  String get prescription_templateNameHint => 'Template Name';

  @override
  String get prescription_medicineFieldLabel => 'Medicine / Material';

  @override
  String get prescription_descriptionFieldLabel => 'Description';

  @override
  String get prescription_tomorrowLabel => 'Tomorrow';

  @override
  String get prescription_timesLabel => 'Times';

  @override
  String get prescription_addTimeButton => 'Add time';

  @override
  String get prescription_historySelectPatientTitle => 'Select a patient';

  @override
  String get prescription_historySelectPatientDescription =>
      'Select a patient first to view their prescription history';

  @override
  String get prescription_historyEmptyDescription => 'This patient has no prescription history';

  @override
  String prescription_addToRxButton(int count) {
    return 'Add to Prescription ($count)';
  }

  @override
  String get prescription_templateEmptyTitle => 'No template found';

  @override
  String get prescription_templateEmptyDescription => 'There is no saved prescription template';

  @override
  String get prescription_templateNoItemsMessage => 'This template has no items';

  @override
  String get prescription_screenTitleFallback => 'Prescription Operations';

  @override
  String get prescription_contentTooltip => 'Prescription Content';

  @override
  String get prescription_showActiveButton => 'Show active admissions';

  @override
  String get prescription_showDischargedButton => 'Show discharged patients';

  @override
  String get cabinTemperature_screenTitle => 'Cabinet Temperature Control';

  @override
  String get cabinTemperature_formDialogTitle => 'Edit Cabinet';

  @override
  String get cabinTemperature_insideBottomLabel => 'Inside Bottom Temperature';

  @override
  String cabinTemperature_limitsTitle(String cabin) {
    return '$cabin · sensor limits';
  }

  @override
  String get cabinTemperature_groupInsideTemp => 'Inside temperature';

  @override
  String get cabinTemperature_groupOutsideTemp => 'Outside temperature';

  @override
  String get cabinTemperature_groupHumidity => 'Humidity';

  @override
  String get cabinTemperature_rangeError => 'The lower limit cannot be greater than the upper limit.';

  @override
  String get cabinTemperature_insideTopLabel => 'Inside Top Temperature';

  @override
  String get cabinTemperature_outsideBottomLabel => 'Outside Bottom Temperature';

  @override
  String get cabinTemperature_outsideTopLabel => 'Outside Top Temperature';

  @override
  String get cabinTemperature_humidityBottomLabel => 'Humidity Lower Limit';

  @override
  String get cabinTemperature_humidityTopLabel => 'Humidity Upper Limit';

  @override
  String cabinTemperature_genericErrorMessage(String error) {
    return 'An error occurred: $error';
  }

  @override
  String get cabinTemperature_stationNotSelectedError => 'No station selected';

  @override
  String get cabinTemperature_createSuccess => 'The cabinet temperature setting was created successfully.';

  @override
  String get cabinTemperature_updateRecordNotFoundError => 'No record found to update';

  @override
  String get cabinTemperature_updateSuccess => 'The cabinet temperature setting was updated successfully.';

  @override
  String get cabinTemperature_unnamedStationFallback => 'Unnamed Station';

  @override
  String get cabinTemperature_stationsLoadingMessage => 'Loading stations...';

  @override
  String get cabinTemperature_detailsLoadingMessage => 'Loading temperature details...';

  @override
  String get cabinTemperature_columnCabin => 'Cabinet';

  @override
  String get directedOrders_screenTitle => 'Directed Order List';

  @override
  String get directedOrders_columnProtocolNo => 'Protocol No.';

  @override
  String get directedOrders_columnBed => 'Bed';

  @override
  String get directedOrders_columnRoom => 'Room';

  @override
  String get directedOrders_medicinesTooltip => 'Medicines';

  @override
  String get directedOrders_patientsLoadingMessage => 'Loading patients...';

  @override
  String get directedOrders_columnBarcode => 'Barcode';

  @override
  String get medicine_successCreated => 'Drug created';

  @override
  String get medicine_successUpdated => 'Drug updated';

  @override
  String get medicalConsumable_successCreated => 'Medical consumable created';

  @override
  String get medicalConsumable_successUpdated => 'Medical consumable updated';

  @override
  String get medicine_formTitleNew => 'New Drug';

  @override
  String get medicine_formTitleEdit => 'Edit Drug';

  @override
  String get medicine_formSubtitleNew => 'Fill in the drug details';

  @override
  String get medicine_formSubtitleEdit => 'Update the drug details';

  @override
  String get medicine_fieldDefinitionName => 'Definition Name';

  @override
  String get medicine_fieldBarcode => 'Barcode';

  @override
  String get medicine_fieldName => 'Drug Name';

  @override
  String get medicine_fieldCode => 'Drug Code';

  @override
  String get medicine_fieldPrescriptionType => 'Prescription Type';

  @override
  String get medicine_fieldDose => 'Dose';

  @override
  String get medicine_fieldUsageMeasureUnit => 'Usage Measurement Unit';

  @override
  String get medicine_fieldManufacturer => 'Manufacturer';

  @override
  String get medicine_fieldDailyMaxUsage => 'Daily Max. Usage Amount';

  @override
  String get medicine_fieldDrugType => 'Drug Type';

  @override
  String get medicine_fieldReturnType => 'Return Method';

  @override
  String get medicine_checkboxSerumMaxValue => 'Check the max value in the serum cabinet';

  @override
  String get medicine_checkboxCubicMaxValue => 'Check the max value in the cubic drawer';

  @override
  String get medicine_checkboxQrCode => 'Has QR Code';

  @override
  String get medicine_fieldPieceCountLabel => 'Piece Count';

  @override
  String get medicine_fieldDrugClass => 'Drug Class';

  @override
  String get medicine_fieldPurchaseType => 'Purchase Method';

  @override
  String get medicine_checkboxUseMeasurementUnit => 'Use Measurement Unit';

  @override
  String get medicine_fieldVolume => 'Volume';

  @override
  String get medicine_fieldDosageForm => 'Dosage Form';

  @override
  String get medicine_fieldStatus => 'Status';

  @override
  String get medicine_fieldCountType => 'Count Type';

  @override
  String get medicine_fieldAtcCode => 'ATC Code';

  @override
  String get medicine_fieldEquivalentCode => 'Equivalent Code';

  @override
  String get medicine_checkboxWitnessedPurchase => 'Witnessed Purchase';

  @override
  String get medicine_checkboxWastageWitnessed => 'Witnessed Waste/Disposal';

  @override
  String get medicine_checkboxDestroyable => 'Disposable';

  @override
  String get medicine_fieldActiveIngredient => 'Active Ingredient';

  @override
  String get medicine_fieldCollectNote => 'Purchase Note';

  @override
  String get medicine_fieldReturnNote => 'Return Note';

  @override
  String get medicine_fieldDestructionNote => 'Disposal Note';

  @override
  String get medicalConsumable_dialogTitle => 'Add/Edit Medical Consumable';

  @override
  String get medicalConsumable_fieldName => 'Material Name';

  @override
  String get medicalConsumable_fieldInstitutionCode => 'Institution Code';

  @override
  String get medicalConsumable_fieldSutCode => 'SUT Code/Annex';

  @override
  String get medicalConsumable_fieldUbbCode => 'UBB Code';

  @override
  String get medicalConsumable_fieldMaterialType => 'Material Type';

  @override
  String get medicalConsumable_fieldStatus => 'Status';

  @override
  String get medicine_screenTitleFallback => 'Drug/Medical Consumable Definition';

  @override
  String get medicine_newButtonLabel => 'New Drug';

  @override
  String get medicine_defineMedicalConsumableButton => 'Define Medical Consumable';

  @override
  String get medicine_defineActiveIngredientButton => 'Define Active Ingredient';

  @override
  String get medicine_defineDrugClassButton => 'Define Drug Class';

  @override
  String get medicine_defineDrugTypeButton => 'Define Drug Type';

  @override
  String get medicine_createKitButton => 'Create Drug Kit';

  @override
  String get medicine_defineMaterialTypeButton => 'Define Material Type';

  @override
  String get medicine_checkboxLowerDose => 'A dose lower than specified may be taken';

  @override
  String get medicine_checkboxRfid => 'RFID Available';

  @override
  String get medicine_checkboxTakeGiveButton => 'Take-Give Button Active?';

  @override
  String get medicine_checkboxMultiPatientAccess => 'Multi-Patient Access';

  @override
  String get medicine_checkboxSingleUse => 'Single Use';

  @override
  String get medicine_checkboxCameraRecording => 'Camera Recording';

  @override
  String get medicine_checkboxIndependentMaterial => 'Independent Drug';

  @override
  String get medicine_checkboxWastagePharmacyApproval => 'Require Pharmacy Approval for Waste/Disposal?';

  @override
  String get medicine_checkboxWastageOrderRenewed => 'Renew Waste Order?';

  @override
  String get medicine_fieldPersonnel => 'Personnel';

  @override
  String get medicine_fieldStation => 'Station';

  @override
  String get medicine_fieldUnit => 'Unit';

  @override
  String get medicine_section_basicInfoTitle => 'Basic Information';

  @override
  String get medicine_section_classificationTitle => 'Classification';

  @override
  String get medicine_section_doseUnitTitle => 'Dose & Unit';

  @override
  String get medicine_section_purchaseReturnTitle => 'Purchase & Return';

  @override
  String get medicine_section_witnessTitle => 'Witness & Destruction';

  @override
  String get medicine_section_cabinBehaviorTitle => 'Cabin Behavior';

  @override
  String get medicine_section_notesTitle => 'Notes';

  @override
  String get medicine_section_equivalentsTitle => 'Equivalent Medicines';

  @override
  String get medicine_tabGeneral => 'General';

  @override
  String get medicine_tabFlags => 'Safety flags';

  @override
  String get medicine_tabEquivalents => 'Equivalents and restrictions';

  @override
  String get medicine_flagsHint => 'Flags change intake, return, waste and refill behaviour on the client.';

  @override
  String get medicine_section_restrictionsTitle => 'Station / service restrictions';

  @override
  String get medicine_equivalentsAfterSaveHint => 'Equivalents are shown after the drug is saved.';

  @override
  String medicine_flagsSummary(String count) {
    return '$count safety flags on';
  }

  @override
  String get medicine_flagQrCode => 'QR code';

  @override
  String get medicine_flagWitnessedPurchase => 'Witnessed intake';

  @override
  String get medicine_flagWastageWitnessed => 'Witnessed waste';

  @override
  String get medicine_flagPharmacyApproval => 'Pharmacy approval';

  @override
  String get medicine_flagOrderRenewed => 'Order renewed after waste';

  @override
  String get medicine_flagLowerDose => 'Lower dose allowed';

  @override
  String get medicine_flagRfid => 'RFID';

  @override
  String get medicine_flagTakeGive => 'Take-Give';

  @override
  String get medicine_flagCamera => 'Camera recording';

  @override
  String get medicine_flagDestroyable => 'Destroyable';

  @override
  String get medicine_flagIndependent => 'Free drug';

  @override
  String get medicine_flagMultiPatient => 'Multi-patient access';

  @override
  String get medicine_flagSingleUse => 'Single use';

  @override
  String get medicine_table_formColumn => 'Form';

  @override
  String get medicine_table_flagsColumn => 'Flags';

  @override
  String get medicine_typeConsumable => 'Medical consumable';

  @override
  String get medicine_newConsumableButton => 'New consumable';

  @override
  String get medicine_definitionsMenu => 'Definitions';

  @override
  String get medicine_equivalents_emptyMessage => 'This medicine has no defined equivalents';

  @override
  String get medicine_equivalents_loadErrorMessage => 'Equivalent medicines could not be loaded';

  @override
  String get medicine_equivalents_inactiveBadge => 'Inactive';

  @override
  String get medicine_fieldIndependentServices => 'Allowed Services';

  @override
  String get medicine_independentServicesDialogSelectTitle => 'Select Services';

  @override
  String medicine_independentServicesSaveError(Object detail) {
    return 'The drug was saved, but its free drug services could not be saved: $detail';
  }

  @override
  String get refillList_dialogTitle => 'Drug Refill List';

  @override
  String refillList_recordNoLabel(Object id) {
    return 'Refill Record No: $id';
  }

  @override
  String refillList_createdDateLabel(String date) {
    return 'Created Date: $date';
  }

  @override
  String refillList_assignedUserNameLabel(String name) {
    return 'Assigned To: $name';
  }

  @override
  String get refillList_formTitleCreate => 'Create Refill List';

  @override
  String get refillList_formTitleUpdate => 'Update Refill List';

  @override
  String get refillList_fieldAssignedUser => 'User Assigned to Refill';

  @override
  String get refillList_screenTitleFallback => 'Refill List';

  @override
  String get refillList_newButtonLabel => 'New Refill List';

  @override
  String get report_stationsCategoryTitle => 'Stations';

  @override
  String get dateRange_title => 'Date';

  @override
  String get dateRange_today => 'Today';

  @override
  String get dateRange_last7Days => 'Last 7 days';

  @override
  String get dateRange_thisMonth => 'This month';

  @override
  String get dateRange_lastMonth => 'Last month';

  @override
  String get dateRange_custom => 'Custom range';

  @override
  String get dateRange_all => 'All dates';

  @override
  String get report_stationLabel => 'Station';

  @override
  String get report_selectPlaceholder => 'Select';

  @override
  String get report_selectStationTitle => 'Select a station';

  @override
  String get report_selectStationMessage => 'The report loads once a station is selected.';

  @override
  String get report_exportExcel => 'Export to Excel';

  @override
  String get report_exportPdf => 'PDF';

  @override
  String get report_emptyRangeTitle => 'No records in this range';

  @override
  String get report_emptyRangeMessage => 'Widen the date range or clear the filters.';

  @override
  String report_selectedCount(String count) {
    return '$count selected';
  }

  @override
  String get report_allOption => 'All';

  @override
  String get report_patientLabel => 'Patient';

  @override
  String get report_selectPatientTitle => 'Select a patient';

  @override
  String get report_selectPatientMessage => 'The report loads once a patient is selected.';

  @override
  String get refillList_cellValueYes => 'Yes';

  @override
  String get refillList_cellValueNo => 'No';

  @override
  String get refillList_updateStatusTooltip => 'Update Status';

  @override
  String get refillList_defaultUnitFallback => 'Piece';

  @override
  String get report_expiredItemsTitleFallback => 'Expired Materials';

  @override
  String get report_stationStockTitle => 'Station Cabinet Stock';

  @override
  String get report_stationTransactionTitleFallback => 'Station Transactions';

  @override
  String get report_hospitalStocksTitleFallback => 'Hospital Material List';

  @override
  String get inconsistency_screenTitleFallback => 'Inconsistency Movements';

  @override
  String get inconsistency_viewTooltip => 'View';

  @override
  String get inconsistency_photoTooltip => 'Photo';

  @override
  String get inconsistency_showUnsolvedTooltip => 'Show Unresolved Inconsistencies';

  @override
  String get inconsistency_tabUnsolved => 'Unresolved';

  @override
  String get inconsistency_locationColumn => 'Station · location';

  @override
  String get inconsistency_tabSolved => 'Resolved';

  @override
  String get inconsistency_showSolvedTooltip => 'Show Resolved Inconsistencies';

  @override
  String get inconsistency_resolvedByUserLabel => 'Resolved By';

  @override
  String get inconsistency_detailDialogTitle => 'Inconsistency Detail';

  @override
  String get inconsistency_medicineLabel => 'Medicine';

  @override
  String get inconsistency_quantityLabel => 'Actual Quantity';

  @override
  String get inconsistency_requiredQuantityLabel => 'Required Quantity';

  @override
  String get inconsistency_miadDateLabel => 'Expiry Date';

  @override
  String get inconsistency_shelfLabel => 'Shelf No';

  @override
  String get inconsistency_compartmentLabel => 'Compartment No';

  @override
  String get inconsistency_activeIngredientsLabel => 'Active Ingredient';

  @override
  String get inconsistency_reportedByUserLabel => 'Reported By';

  @override
  String get inconsistency_createdDateLabel => 'Created Date';

  @override
  String get inconsistency_resolvedDateLabel => 'Resolved Date';

  @override
  String get inconsistency_descriptionLabel => 'Description';

  @override
  String get inconsistency_statusSolvedBadge => 'Resolved';

  @override
  String get inconsistency_statusUnsolvedBadge => 'Unresolved';

  @override
  String get inconsistency_watchRecordingTooltip => 'Watch Recording';

  @override
  String get operationRecording_dialogTitle => 'Operation Recording';

  @override
  String operationRecording_dialogSubtitle(String operationType, String date) {
    return '$operationType · $date';
  }

  @override
  String get operationRecording_loadErrorMessage => 'The recording could not be loaded.';

  @override
  String get operationRecording_notFoundTitle => 'No recording for this operation';

  @override
  String get operationRecording_notFoundDescription =>
      'This operation was not recorded by a camera, or the recording has not been uploaded yet.';

  @override
  String get operationRecording_status_pending =>
      'Upload in progress — the station has not finished uploading this video yet.';

  @override
  String get operationRecording_status_purged => 'This video was deleted at the end of the retention period.';

  @override
  String get operationRecording_status_unavailable => 'There is no video for this camera.';

  @override
  String operationRecording_cameraFailedMessage(String reason) {
    return 'The camera could not start recording ($reason).';
  }

  @override
  String get operationRecording_playbackErrorMessage => 'The video could not be played.';

  @override
  String get operationRecording_eventsTitle => 'Events';

  @override
  String get operationRecording_noEventsMessage => 'No events were recorded.';

  @override
  String get operationRecording_operationIdsLabel => 'Operations';

  @override
  String get operationRecording_endReasonLabel => 'Ending';

  @override
  String get operationRecording_seekTooltip => 'Go to this moment';

  @override
  String get operationRecording_marker_drawerOpened => 'Drawer opened';

  @override
  String get operationRecording_marker_drawerClosed => 'Drawer closed';

  @override
  String get operationRecording_marker_drawerFailed => 'Drawer error';

  @override
  String get operationRecording_marker_lidOpened => 'Lid opened';

  @override
  String get operationRecording_marker_lidClosed => 'Lid closed';

  @override
  String get operationRecording_marker_lidFailed => 'Lid could not open';

  @override
  String get operationRecording_marker_recordingInterrupted => 'Recording interrupted';

  @override
  String get operationRecording_marker_unknown => 'Event';

  @override
  String get operationRecording_type_refill => 'Refill';

  @override
  String get operationRecording_type_census => 'Count';

  @override
  String get operationRecording_type_intake => 'Intake';

  @override
  String get operationRecording_type_refund => 'Return';

  @override
  String get operationRecording_type_waste => 'Destruction';

  @override
  String get operationRecording_type_unload => 'Unload';

  @override
  String get operationRecording_endReason_completed => 'Completed';

  @override
  String get operationRecording_endReason_stoppedByUser => 'Stopped by the user';

  @override
  String get operationRecording_endReason_abortedAfterError => 'Ended after an error';

  @override
  String get operationRecording_endReason_screenClosed => 'Screen closed';

  @override
  String get operationRecording_endReason_superseded => 'Interrupted by a new operation';

  @override
  String get operationRecording_endReason_recovered => 'Recovered after the app closed';

  @override
  String get operationRecording_startedAtLabel => 'Started';

  @override
  String get operationRecording_durationLabel => 'Duration';

  @override
  String get operationRecording_camerasLabel => 'Cameras';

  @override
  String get operationRecording_eventCountLabel => 'Events';

  @override
  String get operationRecording_playTooltip => 'Play';

  @override
  String get operationRecording_pauseTooltip => 'Pause';

  @override
  String get operationRecording_speedTooltip => 'Playback speed';

  @override
  String get hospitalization_formTitleNew => 'Enter New Admission';

  @override
  String get hospitalization_formTitleEdit => 'Edit Admission';

  @override
  String get hospitalization_fieldPatient => 'Patient';

  @override
  String get hospitalization_fieldCode => 'Admission Code';

  @override
  String get hospitalization_fieldDoctor => 'Doctor';

  @override
  String get hospitalization_fieldPhysicalService => 'Physical Service';

  @override
  String get hospitalization_fieldInpatientService => 'Inpatient Service';

  @override
  String get hospitalization_fieldRoom => 'Room';

  @override
  String get hospitalization_roomDialogTitle => 'Select Room';

  @override
  String get hospitalization_fieldBed => 'Bed';

  @override
  String get hospitalization_bedDialogTitle => 'Select Bed';

  @override
  String get hospitalization_fieldAdmissionDate => 'Admission Date';

  @override
  String get hospitalization_fieldExitDate => 'Discharge Date';

  @override
  String get hospitalization_checkboxBaby => 'Infant';

  @override
  String get hospitalization_screenTitleFallback => 'Patient Operations';

  @override
  String get hospitalization_editPatientTooltip => 'Edit Patient Details';

  @override
  String get hospitalization_showActiveTooltip => 'Show active admissions';

  @override
  String get hospitalization_showDischargedTooltip => 'Show discharged patients';

  @override
  String get hospitalization_tabActive => 'Active';

  @override
  String get hospitalization_tabDischarged => 'Discharged';

  @override
  String get hospitalization_dischargeEllipsis => 'Discharge…';

  @override
  String get hospitalization_chainTitle => 'Chained selection';

  @override
  String get hospitalization_chainHint => 'Changing the service clears room and bed.';

  @override
  String get hospitalization_detailsTitle => 'Admission details';

  @override
  String get hospitalization_dischargeConfirmTitle => 'Discharge the patient?';

  @override
  String hospitalization_dischargeConfirmMessage(String name) {
    return '$name will be discharged. This cannot be undone.';
  }

  @override
  String get unapplied_delayShort => '< 30 min';

  @override
  String get unapplied_delayMid => '30 min – 2 h';

  @override
  String get unapplied_delayLong => '> 2 h';

  @override
  String get hospitalization_createButton => 'Create New Admission';

  @override
  String get patient_formTitleNew => 'Create New Patient';

  @override
  String get patient_formTitleEdit => 'Edit Patient';

  @override
  String get patient_fieldIdentity => 'National ID No.';

  @override
  String get patient_fieldName => 'First Name';

  @override
  String get patient_fieldSurname => 'Last Name';

  @override
  String get patient_fieldBirthDate => 'Date of Birth';

  @override
  String get patient_fieldGender => 'Gender';

  @override
  String get patient_fieldWeight => 'Weight';

  @override
  String get patient_fieldMotherName => 'Mother\'s Name';

  @override
  String get patient_fieldFatherName => 'Father\'s Name';

  @override
  String get patient_fieldPhone => 'Phone';

  @override
  String get patient_fieldAddress => 'Address';

  @override
  String get patient_fieldProtocolNo => 'Protocol No.';

  @override
  String patientCard_room(String room) {
    return 'Room $room';
  }

  @override
  String patientCard_bed(String bed) {
    return 'Bed $bed';
  }

  @override
  String get activeIngredient_dialogSelectTitle => 'Select Active Ingredient';

  @override
  String get activeIngredient_dialogTitle => 'Active Ingredient Definition';

  @override
  String get activeIngredient_formAddTitle => 'Add Active Ingredient';

  @override
  String get activeIngredient_formEditTitle => 'Edit Active Ingredient';

  @override
  String get activeIngredient_listEmptyTitle => 'No active ingredients yet';

  @override
  String get activeIngredient_itemNameLabel => 'active ingredient';

  @override
  String get assignment_screenTitle => 'Station Material Assignment';

  @override
  String get assignment_stationSelectPlaceholder => 'Select a station';

  @override
  String get drugClass_dialogSelectTitle => 'Select Drug Class';

  @override
  String get drugClass_dialogTitle => 'Drug Class Definition';

  @override
  String get drugClass_formAddTitle => 'Add Drug Class';

  @override
  String get drugClass_formEditTitle => 'Edit Drug Class';

  @override
  String get drugClass_formNameLabel => 'Drug Class Name';

  @override
  String get drugClass_listEmptyTitle => 'No drug classes yet';

  @override
  String get drugClass_itemNameLabel => 'drug class';

  @override
  String get drugType_dialogSelectTitle => 'Select Drug Type';

  @override
  String get drugType_dialogTitle => 'Drug Type Definition';

  @override
  String get drugType_formAddTitle => 'Add Drug Type';

  @override
  String get drugType_formEditTitle => 'Edit Drug Type';

  @override
  String get drugType_formNameLabel => 'Drug Type Name';

  @override
  String get drugType_listEmptyTitle => 'No drug types yet';

  @override
  String get drugType_itemNameLabel => 'drug type';

  @override
  String get kit_formAddTitle => 'New Kit';

  @override
  String get kit_formEditTitle => 'Edit Kit';

  @override
  String get kit_formNameLabel => 'Kit Name';

  @override
  String get kit_dialogSelectTitle => 'Select Kit';

  @override
  String get kit_dialogTitle => 'Kit Definition';

  @override
  String get kit_listEmptyTitle => 'No kits yet';

  @override
  String get kit_listManageContentTooltip => 'Manage Kit Content';

  @override
  String get kit_itemNameLabel => 'kit';

  @override
  String get kitContent_formAddTitle => 'Add Kit Content';

  @override
  String get kitContent_formEditTitle => 'Edit Kit Content';

  @override
  String get kitContent_formMaterialLabel => 'Material';

  @override
  String get kitContent_formPieceLabel => 'Piece Count';

  @override
  String get kitContent_dialogTitle => 'Kit Content Definition';

  @override
  String get kitContent_listEmptyTitle => 'No kit content yet';

  @override
  String get kitContent_itemNameLabel => 'content';

  @override
  String get materialType_formAddTitle => 'New Material Type';

  @override
  String get materialType_formEditTitle => 'Edit Material Type';

  @override
  String get materialType_formNameLabel => 'Material Type Name';

  @override
  String get materialType_dialogSelectTitle => 'Select Material Type';

  @override
  String get materialType_dialogTitle => 'Material Type Definition';

  @override
  String get materialType_listEmptyTitle => 'No material types yet';

  @override
  String get materialType_itemNameLabel => 'material type';

  @override
  String get role_formEditTitle => 'Edit Role';

  @override
  String get role_formAddTitle => 'Add Role';

  @override
  String get role_formNameLabel => 'Role Name';

  @override
  String get role_screenTitle => 'Role Definition';

  @override
  String get role_screenAddButton => 'New Role';

  @override
  String get role_deleteSuccessMessage => 'Role deleted successfully';

  @override
  String get unit_formAddTitle => 'Create New Unit';

  @override
  String get unit_formEditTitle => 'Edit Unit';

  @override
  String get unit_dialogTitle => 'Unit';

  @override
  String get unit_itemNameLabel => 'unit';

  @override
  String get unit_listEmptyTitle => 'No units yet';

  @override
  String get user_categoryNormalLabel => 'Normal';

  @override
  String get user_categoryTimeBasedLabel => 'Time-Limited';

  @override
  String get user_categoryTemporaryLabel => 'Temporary';

  @override
  String get user_deleteSuccessMessage => 'User deleted successfully';

  @override
  String get user_validDateUpdateSuccessMessage => 'Expiry date updated';

  @override
  String get user_formEditTitle => 'Edit User';

  @override
  String get user_sectionIdentity => 'Identity';

  @override
  String get user_sectionAccess => 'Role and access';

  @override
  String get user_sectionSignIn => 'Sign-in';

  @override
  String get user_sectionPersonalPermissions => 'Personal permissions';

  @override
  String get user_passwordUnchangedHint => 'If left blank when editing, the password is not changed.';

  @override
  String get user_fullNameColumn => 'Full name';

  @override
  String get user_stationsColumn => 'Stations';

  @override
  String user_stationCount(String count) {
    return '$count stations';
  }

  @override
  String get user_formCreateTitle => 'Create User';

  @override
  String get user_registrationNumberLabel => 'Institution Registry No.';

  @override
  String get user_nameLabel => 'First Name';

  @override
  String get user_surnameLabel => 'Last Name';

  @override
  String get user_roleTypeLabel => 'Occupation Type';

  @override
  String get user_usageTypeLabel => 'Usage Type';

  @override
  String get user_validUntilLabel => 'Expiry Date';

  @override
  String get user_emailLabel => 'Email';

  @override
  String get user_orderPermissionLabel => 'Purchase Without Order';

  @override
  String get user_witnessedStationEntryLabel => 'Witnessed Station Entry';

  @override
  String get user_kitPurchaseLabel => 'Kit Purchase';

  @override
  String get user_badgeCardLabel => 'Badge Card';

  @override
  String get user_emergencyAccessLabel => 'Can Create Emergency Patient?';

  @override
  String get user_overdueIntakeAccessLabel => 'Can Take Overdue Medications?';

  @override
  String get user_badgeCardHint => 'Scan card';

  @override
  String get user_authorizedStationsLabel => 'Authorized Stations';

  @override
  String get user_usernameLabel => 'Username';

  @override
  String get user_screenTitle => 'User List';

  @override
  String get user_screenAddButton => 'New User';

  @override
  String get user_bulkUpdateValidDateButton => 'Update Expiry Date';

  @override
  String get user_validDateDialogTitle => 'Update Date';

  @override
  String get user_validDateDialogSaveButton => 'Update';

  @override
  String get user_newValidUntilLabel => 'New Expiry Date';

  @override
  String get user_nationalIdColumnHeader => 'National ID No.';

  @override
  String get warning_formAddTitle => 'New Warning';

  @override
  String get warning_formEditTitle => 'Edit Warning';

  @override
  String get warning_formAddSubtitle => 'Fill in the warning details';

  @override
  String get warning_formEditSubtitle => 'Update the warning details';

  @override
  String get warning_formSubjectLabel => 'Warning Subject';

  @override
  String get warning_formTextLabel => 'Warning Text';

  @override
  String get warning_screenTitle => 'Warning Definition';

  @override
  String get dashboard_allSectionsLoadError => 'The data could not be loaded. Please try again.';

  @override
  String get dashboard_sktCriticalRingLabel => 'Critical\n(<7 days)';

  @override
  String get dashboard_sktWarningRingLabel => 'Warning\n(7-30 days)';

  @override
  String get dashboard_sktExpiredRingLabel => 'Expired\nItems';

  @override
  String get dashboard_sktStatusHeader => 'EXPIRY STATUS';

  @override
  String dashboard_sktItemCountBadge(int count) {
    return '$count Items';
  }

  @override
  String get dashboard_sktExpiredTag => 'EXPIRED';

  @override
  String get dashboard_sktDestroyHint => 'destroy';

  @override
  String dashboard_sktDaysRemainingLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(days, locale: localeName, other: 'days left', one: 'day left');
    return '$_temp0';
  }

  @override
  String get dashboard_upcomingTreatmentsHeader => 'UPCOMING TREATMENTS';

  @override
  String dashboard_pendingTreatmentsBadge(int count) {
    return '$count Pending';
  }

  @override
  String get dashboard_pendingFilterLabel => 'Pending';

  @override
  String get dashboard_urgentFilterLabel => 'Urgent';

  @override
  String get dashboard_treatmentSearchHint => 'Search patient or medicine...';

  @override
  String get dashboard_newAssignButton => 'New Assignment';

  @override
  String get dashboard_noTreatmentsAllFilter => 'No treatment records found';

  @override
  String get dashboard_noTreatmentsPendingFilter => 'No pending treatments';

  @override
  String get dashboard_noTreatmentsUrgentFilter => 'No urgent treatments';

  @override
  String get dashboard_priorityUrgentLabel => 'Urgent';

  @override
  String get dashboard_priorityNormalLabel => 'Normal';

  @override
  String get dashboard_priorityRoutineLabel => 'Routine';

  @override
  String get dashboard_statusPendingLabel => 'Pending';

  @override
  String get dashboard_statusDoneLabel => 'Dispensed';

  @override
  String get dashboard_statusReturnedLabel => 'Returned';

  @override
  String settings_sectionComingSoon(String label) {
    return '$label settings coming soon';
  }

  @override
  String get refund_masterScreenNotReady => 'The master cabinet return screen isn\'t ready yet.';

  @override
  String get core_cabinConn_managerNotFoundError => 'Management card not found.';

  @override
  String get core_cabinConn_disconnectedError => 'Connection lost';

  @override
  String get common_action_pullDrawerTitle => 'Open the drawer';

  @override
  String get common_action_pullDrawerSubtitle => 'The lock is open, please pull it.';

  @override
  String get masterDrawer_openingLidTitle => 'Opening lids';

  @override
  String get masterDrawer_openingLidSubtitle => 'Preparing the cubic drawer lids.';

  @override
  String get masterDrawer_readySubtitle => 'Complete the operation and confirm.';

  @override
  String get common_action_closeDrawerTitle => 'Close the drawer';

  @override
  String get common_action_closeDrawerSubtitle => 'The operation is confirmed, please close it.';

  @override
  String get common_action_drawerClosed => 'Drawer closed';

  @override
  String get common_action_operationCompletedSubtitle => 'The operation is complete.';

  @override
  String get common_action_drawerError => 'Drawer error';

  @override
  String common_error_unexpectedWithDetail(Object error) {
    return 'Unexpected error: $error';
  }

  @override
  String masterDrawer_lidOpenFailedError(Object error) {
    return 'The lid could not be opened: $error';
  }

  @override
  String get common_action_devicePreparing => 'Preparing device...';

  @override
  String common_error_connectionErrorWithDetail(Object error) {
    return 'Connection error: $error';
  }

  @override
  String get common_action_lockOpening => 'Opening lock...';

  @override
  String common_error_lockOpenFailedWithDetail(Object error) {
    return 'The lock could not be opened: $error';
  }

  @override
  String mobileDrawer_portSubtitle(int port) {
    return 'Drawer $port';
  }

  @override
  String get mobileDrawer_openedSubtitle => 'Close the drawer to complete the operation.';

  @override
  String get mobileDrawer_closedSubtitle => 'Waiting for your confirmation';

  @override
  String common_error_managerConnectFailedWithDetail(Object error) {
    return 'Could not connect to the management card: $error';
  }

  @override
  String mobileDrawer_openCommandFailedError(Object error) {
    return 'Could not send the drawer-open command: $error';
  }

  @override
  String get mobileDrawer_statusTimeoutError => 'Timed out while reading the drawer status.';

  @override
  String get mobileDrawer_openNotConfirmedError => 'Could not confirm that the drawer opened.';

  @override
  String mobileDrawer_statusReadError(Object error) {
    return 'An error occurred while reading the drawer status: $error';
  }

  @override
  String get patientPicker_searchHint => 'Search patient';

  @override
  String get patientPicker_filterAllPrescriptions => 'All prescriptions';

  @override
  String get patientPicker_orderlessToggleLabel => 'Without Order';

  @override
  String get patientPicker_orderedToggleLabel => 'With Order';

  @override
  String get patientPicker_myPatientsToggleLabel => 'My Patients';

  @override
  String get patientPicker_otherServiceToggleLabel => 'Other Service';

  @override
  String patientPicker_inpatientServiceLabel(String name) {
    return 'Hospitalized in: $name';
  }

  @override
  String get patientPicker_urgentPatientHint => 'Create a record for an urgent patient not on the list.';

  @override
  String get patientPicker_createUrgentPatientButton => 'Create Urgent Patient';

  @override
  String get patientPicker_urgentPatientCreatedMessage => 'Urgent patient created.';

  @override
  String get patientPicker_urgentPatientCardDescription =>
      'An urgent patient record was created. If you want to return to the normal flow, you need to delete the urgent patient.';

  @override
  String get hw_cabinOps_serumSlaveModeError => 'The serum card could not be set to slave mode...';

  @override
  String hw_cabinOps_solenoidMissingError(Object port) {
    return 'Port $port has no solenoid (.no).';
  }

  @override
  String hw_cabinOps_portOpenFailedError(Object port, Object response) {
    return 'Port $port could not be opened. Response: $response';
  }

  @override
  String hw_cabinOps_masterDrawerOpenFailedError(Object row, Object port, Object drawer, Object response) {
    return 'The master drawer could not be opened (row=$row, port=$port, drawer=$drawer). Response: $response';
  }

  @override
  String hw_cabinOps_masterSerumOpenFailedError(Object row, Object response) {
    return 'The master serum drawer could not be opened (row=$row). Response: $response';
  }

  @override
  String get hw_cabinOps_sensorLostDuringCloseDetail =>
      'Communication with the hardware was lost (the sensor is not responding while monitoring closure).';

  @override
  String get hw_cabinOps_sensorLostDuringOpenDetail =>
      'Communication with the hardware was lost (the sensor is not responding).';

  @override
  String hw_cabinOps_fullyOpenTimeoutDetail(Object timeout) {
    return 'The drawer did not reach the fully open state within $timeout.';
  }

  @override
  String hw_serial_connectFailedDetailedError(String portName) {
    return 'Could not connect to port $portName. Make sure the device is connected and powered on, and that the port isn\'t in use by another application.';
  }

  @override
  String hw_serial_portConfigFailedError(String portName, Object error) {
    return 'Port configuration failed ($portName): $error';
  }

  @override
  String hw_serial_systemErrorSuffix(Object error) {
    return 'System error: $error';
  }

  @override
  String get hw_serial_portInUseSuffix => 'The port may be in use by another application.';

  @override
  String hw_serial_readErrorWithDetail(Object error) {
    return 'Port read error: $error';
  }

  @override
  String get hw_serial_reconnectingStatus => 'Restarting the connection.';

  @override
  String hw_rfid_connectFailedError(Object error) {
    return 'Could not connect to the RFID reader: $error';
  }

  @override
  String get hw_rfid_invalidResponseError => 'An invalid response was received.';

  @override
  String hw_rfid_unreachableError(Object error) {
    return 'The RFID reader could not be reached: $error';
  }

  @override
  String get hw_rfid_testTimeoutError => 'The RFID connection test timed out.';

  @override
  String get hw_rfid_powerChangeBlockedError =>
      'The power setting cannot be changed while inventory is active. Call stopInventory() first.';

  @override
  String hw_rfid_setModeRejectedError(Object status) {
    return 'SetWorkingMode was rejected (status=0x$status)';
  }

  @override
  String hw_rfid_setAntennaRejectedError(Object status) {
    return 'SetWorkingAntenna was rejected (status=0x$status)';
  }

  @override
  String get hw_rfid_antennaConnFailedHint => ' (antenna connection error — one of the enabled ports is empty)';

  @override
  String get hw_rfid_noAntennaConnectedError => 'Could not connect to any antenna (all ports are empty).';

  @override
  String get hw_rfid_notConnectedError => 'The RFID service is not connected.';

  @override
  String get hw_rfid_commandPendingError => 'The previous command is still awaiting a response.';

  @override
  String hw_rfid_commandTimeoutError(Object cmd) {
    return 'The command response timed out (cmd=0x$cmd).';
  }

  @override
  String hw_rfid_commandErrorWithDetail(Object error) {
    return 'Command error: $error';
  }

  @override
  String get hw_rfid_mockNotConnectedError => 'The mock RFID service is not connected.';

  @override
  String get operationStatus_fatalErrorLabel => 'Critical Error';

  @override
  String get operationStatus_errorLabel => 'Error';

  @override
  String get operationStatus_rollingBackLabel => 'Rolling back the operation';

  @override
  String get operationStatus_finalizingLabel => 'Finalizing the operation';

  @override
  String get operationStatus_drugsStillInCabinetLabel => 'Medicines are still in the cabinet';

  @override
  String get operationStatus_incompleteLabel => 'Incomplete / Inconsistent';

  @override
  String get operationStatus_scanningLabel => 'Scanning';

  @override
  String get operationStatus_reportedMissingLabel => 'Reported Missing';

  @override
  String get operationBanner_unplannedMovementTitle => 'Unplanned movement detected';

  @override
  String operationBanner_unplannedMovementMessage(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tags were removed from the cabinet unexpectedly.',
      one: '$countString tag was removed from the cabinet unexpectedly.',
    );
    return '$_temp0 A report will be sent to the pharmacy.';
  }

  @override
  String get operationBanner_unexpectedTagBlockingTitle => 'Tag(s) not belonging to this cabinet detected';

  @override
  String get operationBanner_unexpectedTagWarningTitle => 'Unexpected medicine';

  @override
  String operationBanner_unexpectedTagBlockingMessage(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tags',
      one: '$countString tag',
    );
    return 'Remove the following $_temp0 from the drawer to continue.';
  }

  @override
  String operationBanner_unexpectedTagWarningMessage(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tags',
      one: '$countString tag',
    );
    String _temp1 = intl.Intl.pluralLogic(count, locale: localeName, other: 'were', one: 'was');
    String _temp2 = intl.Intl.pluralLogic(count, locale: localeName, other: 'them', one: 'it');
    return '$_temp0 not belonging to this cabinet $_temp1 read. Please remove $_temp2.';
  }

  @override
  String get operationBanner_missingStockTitle => 'Missing stock';

  @override
  String operationBanner_missingStockMessage(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString medicines were',
      one: '$countString medicine was',
    );
    return '$_temp0 not found in the cabinet. It will be reported as missing stock when completed.';
  }

  @override
  String get common_okButton => 'OK';

  @override
  String get cabinPatientPicker_searchHint => 'Search patient, protocol no, room, bed, or service...';

  @override
  String get common_unknownPatientFallback => 'Unknown Patient';

  @override
  String get patientListPanel_searchHint => 'Search patient...';

  @override
  String rxItemCard_maxQuantitySuffix(String max, String unit) {
    return '/ max. $max $unit';
  }

  @override
  String get census_extraStockSummaryMessage => 'Excess stock will be reported at the end of the operation.';

  @override
  String get cabinOperation_hint_scanning => 'Scanning the cabinet, please wait';

  @override
  String get census_hint_waitingClose => 'Recorded — close the drawer to finish the census';

  @override
  String get census_hint_closedEarly => 'The drawer closed early — you can retry or cancel';

  @override
  String get cabinOperation_hint_error => 'An error occurred — you can retry';

  @override
  String get census_hint_unexpectedTag => 'There is a tag that doesn\'t belong in this cabinet — remove it to continue';

  @override
  String get census_hint_readyToComplete => 'Press the button to complete the census';

  @override
  String get cabinOperation_action_closeDrawer => 'Close the Drawer';

  @override
  String get census_label_counted => 'Counted';

  @override
  String get census_label_excess => 'Excess';

  @override
  String get cabinOperation_label_unexpectedTag => 'Foreign';

  @override
  String get intake_error_witnessRequired => 'A witness login is required.';

  @override
  String get intake_error_noValidTargets => 'The intake could not be performed for the selected medicines.';

  @override
  String get intake_error_noDrawerFound => 'No drawer was found to take from.';

  @override
  String get intake_hint_noStock => 'There is no stock in the cabinet';

  @override
  String get intake_hint_insufficientStock => 'There is not enough stock in the cabinet';

  @override
  String get intake_error_totalExceedsStock => 'The total of the selected orders exceeds the stock in the cabinet.';

  @override
  String intake_label_witnessName(String name) {
    return 'Witness: $name';
  }

  @override
  String get intake_hint_witnessRequired => 'Witness login required';

  @override
  String get intake_status_checking => 'Checking...';

  @override
  String get intake_status_readyToTake => 'Ready to take';

  @override
  String get intake_status_checkFailed => 'Check failed';

  @override
  String get intake_emptyState_selectMedicine => 'Select a medicine to start the intake.';

  @override
  String intake_label_multiMedicine(int count) {
    return '$count different medicines';
  }

  @override
  String intake_label_takenAmount(String amount, String unit) {
    return 'Taken: $amount $unit';
  }

  @override
  String intake_label_countFieldLabel(String unit) {
    return 'Count ($unit)';
  }

  @override
  String get intake_hint_nextCellOpens => 'The next cell will open once you confirm.';

  @override
  String get intake_hint_confirmCloses => 'The drawer will close once you confirm.';

  @override
  String get intake_hint_searchMedicine => 'Search medicine (name / barcode)';

  @override
  String get intake_hint_selectionLocked => 'Intake in progress — selection is locked.';

  @override
  String get intake_hint_autoQueueOrder => 'Drawers will open in the shortest-path order.';

  @override
  String intake_info_witnessAutoAssigned(String name) {
    return '$name was also assigned as the witness for this medicine.';
  }

  @override
  String get intake_error_queueTitle => 'The intake could not be completed';

  @override
  String get intake_error_queueMessage => 'Put the medicines back where you took them from.';

  @override
  String get intake_error_selfWitness => 'The user performing the operation cannot also witness it.';

  @override
  String intake_success_witnessConfirmed(String name) {
    return '$name was confirmed as the witness.';
  }

  @override
  String get intake_witnessDialog_title => 'Witness Verification';

  @override
  String get intake_witnessDialog_usernameLabel => 'Witness Username';

  @override
  String get intake_witnessDialog_usernameRequired => 'Enter a username';

  @override
  String get intake_witnessDialog_passwordLabel => 'Witness Password';

  @override
  String get intake_witnessDialog_passwordRequired => 'Enter a password';

  @override
  String get intake_witnessDialog_confirmButton => 'Confirm Witness';

  @override
  String get intake_witnessDialog_anyoneInfo => 'Any staff member can witness this operation.';

  @override
  String intake_witnessDialog_authorizedWitnesses(int count) {
    return 'Authorized Witnesses ($count)';
  }

  @override
  String cabinOperation_hint_fatalError(String message) {
    return 'A critical error occurred: $message';
  }

  @override
  String get cabinOperation_hint_completed => 'Operation completed';

  @override
  String get cabinOperation_hint_waitingCloseGeneric => 'Recorded. Close the drawer to finish the operation';

  @override
  String get operationStatus_verifyingLabel => 'Scanning cabin';

  @override
  String get cabinOperation_hint_verifying => 'Drawer closed, scanning the cabin';

  @override
  String get cabinOperation_hint_scanningBeforeOpen => 'Scanning the cabin, the drawer will open shortly';

  @override
  String get cabinOperation_hint_doThenClose =>
      'Do the operation and close the drawer. The cabin is scanned when it closes';

  @override
  String get cabinOperation_hint_anomaly =>
      'Unexpected movement detected. Complete as is, or open the drawer to fix it';

  @override
  String get cabinOperation_action_completeAsIs => 'Complete As Is';

  @override
  String get cabinOperation_action_openAndFix => 'Open Drawer and Fix';

  @override
  String get cabinOperation_action_closeDrawerMock => 'Close Drawer (Test)';

  @override
  String get cabinOperation_error_rfidScanFailed =>
      'The cabin could not be scanned with RFID. Check the reader connection and try again';

  @override
  String get operationBanner_notPlacedTitle => 'Medicine not placed';

  @override
  String operationBanner_notPlacedMessage(int count) {
    return '$count medicine(s) to refill were not placed in the cabin. If you complete as is, they will not be recorded.';
  }

  @override
  String get operationBanner_notRemovedTitle => 'Medicine not taken';

  @override
  String operationBanner_notRemovedMessage(int count) {
    return '$count medicine(s) to take were not taken from the cabin. If you complete as is, they will not be recorded and no missing-stock report is sent.';
  }

  @override
  String get operationBanner_unplannedRemovalTitle => 'Medicine removed outside the operation';

  @override
  String operationBanner_unplannedRemovalMessage(int count) {
    return '$count medicine(s) outside the operation were removed from the cabin. Open the drawer and put them back.';
  }

  @override
  String get operationBanner_foreignTagTitle => 'Different medicine placed';

  @override
  String operationBanner_foreignTagMessage(int count) {
    return '$count medicine(s) outside the operation were placed in the cabin. Open the drawer and remove them, then continue.';
  }

  @override
  String operationBanner_foreignTagUnresolved(int count) {
    return 'The medicine for $count tag(s) could not be identified.';
  }

  @override
  String get cabinOperation_hint_anomalyBlocking => 'Unexpected movement detected. Open the drawer and fix it';

  @override
  String get operationBanner_autoCompleteTitle => 'The operation will be completed if not fixed';

  @override
  String operationBanner_autoCompleteMessage(int seconds) {
    return 'If you don\'t open the drawer to fix it, the operation will be completed as is in $seconds s and an inconsistency record will be created.';
  }

  @override
  String operationBanner_foreignTagItem(String medicine, String patient) {
    return '$medicine · $patient';
  }

  @override
  String operationBanner_foreignTagUnregistered(String epc) {
    return 'Tag not assigned to any medicine · $epc';
  }

  @override
  String get cabinOperation_hint_closedEarlyGeneric =>
      'The drawer was closed. You can cancel or continue where you left off';

  @override
  String get cabinOperation_hint_ready => 'Ready — you can complete the operation';

  @override
  String get intake_hint_extraPlacement => 'A medicine that shouldn\'t be in the cabinet was loaded, please remove it.';

  @override
  String get intake_hint_takeItems => 'Take the medicines, then complete the operation';

  @override
  String get cabinOperation_action_completeGeneric => 'Complete the operation';

  @override
  String get rfidStatus_notFound => 'Not Found';

  @override
  String get rfidStatus_scanning => 'Scanning';

  @override
  String get intake_label_noRfid => 'No RFID';

  @override
  String get cabinOperation_label_selected => 'Selected';

  @override
  String get intake_label_readInCabin => 'Read in Cabinet';

  @override
  String intake_label_tagCount(int count) {
    return '$count tags';
  }

  @override
  String get intake_label_takenCount => 'Taken';

  @override
  String get intake_label_unauthorizedTake => 'Unauthorized Take';

  @override
  String get intake_error_retryOrFinish =>
      'You can retry, or finish the operation by taking back the medicines you placed.';

  @override
  String get refill_label_placed => 'Placed';

  @override
  String get refill_label_placedCount => 'Placed';

  @override
  String refill_label_placedProgress(Object done, Object total) {
    return '$done / $total';
  }

  @override
  String get cabinOperation_label_unplanned => 'Unplanned';

  @override
  String get refill_label_extraTag => 'Extra Tag';

  @override
  String get refill_error_retry => 'You can try again.';

  @override
  String get unload_hint_waitingClose => 'Recorded — close the drawer to finish unloading';

  @override
  String get unload_hint_closedEarly => 'The drawer closed early — you can retry or cancel';

  @override
  String get unload_hint_readyToComplete => 'Press the button to complete unloading';

  @override
  String get unload_label_unloaded => 'Unloaded';

  @override
  String unload_label_unloadProgress(Object done, Object total) {
    return '$done / $total';
  }

  @override
  String wizard_stepBadge(int step, int total) {
    return 'Step $step / $total';
  }

  @override
  String get wizard_step4Header => 'Drawer Configuration';

  @override
  String get wizard_step4SubtitleMobile =>
      'Define the mobile cabinet\'s drawer count, internal sections, and port connections.';

  @override
  String get wizard_step4SubtitleMaster =>
      'The cabinet\'s internal structure will be read automatically from the device.';

  @override
  String get wizard_backButton => 'Back';

  @override
  String get wizard_testCabinConnectionButton => 'Test Cabinet Connection';

  @override
  String get wizard_testingInProgress => 'Testing…';

  @override
  String get wizard_connectionSuccessLabel => 'Connection successful';

  @override
  String get wizard_retestLink => 'Test again';

  @override
  String get wizard_cabinConnectionErrorFallback => 'Could not establish a connection. Check the port settings.';

  @override
  String get wizard_testRfidConnectionButton => 'Test Antenna Connection';

  @override
  String wizard_rfidFirmwareInfo(String firmwareVersion, Object power) {
    return '· FW $firmwareVersion  $power dBm';
  }

  @override
  String get wizard_rfidConnectionErrorFallback => 'Could not establish a connection. Check the IP and port settings.';

  @override
  String get wizard_portLabel => 'Port';

  @override
  String get wizard_rfidReaderToggleLabel => 'Has RFID reader';

  @override
  String get wizard_rfidIpAddressLabel => 'RFID IP Address';

  @override
  String get wizard_rfidPortFieldLabel => 'RFID Port';

  @override
  String get wizard_drawerCountRangeHint => '1–5 drawers';

  @override
  String get wizard_sameConfigToggleLabel => 'All drawers have the same structure';

  @override
  String get wizard_sameConfigToggleOnDesc => 'All drawers use the same row/column configuration';

  @override
  String get wizard_sameConfigToggleOffDesc => 'When off, row/column can be set separately for each drawer';

  @override
  String wizard_drawerRowCellSummary(int rowCount, int totalCells) {
    return '$rowCount rows · $totalCells cells';
  }

  @override
  String wizard_drawerPortLabel(Object portNumber) {
    return 'Port $portNumber';
  }

  @override
  String wizard_rowLabel(int rowIndex) {
    return 'ROW $rowIndex';
  }

  @override
  String get wizard_serviceDetailsLoadError => 'Could not load the service details.';

  @override
  String get wizard_stationDetailsLoadError => 'Could not load the station details.';

  @override
  String get wizard_stationsLoadErrorFallback => 'Could not load the stations.';

  @override
  String get wizard_noStationsFoundMessage => 'No registered stations were found.';

  @override
  String get wizard_noRoomsDefinedMessage => 'No rooms are defined for this station.';

  @override
  String wizard_selectedRoomCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count rooms', one: '$count room');
    return '$_temp0';
  }

  @override
  String wizard_roomSelectionFraction(int selected, int total) {
    return '$selected/$total';
  }

  @override
  String get refill_hint_extraPlacement => 'A tag other than the selected medicines was placed, please remove it';

  @override
  String get refill_hint_placeItems => 'Place the medicines, then complete the operation';

  @override
  String get appException_networkUnavailable => 'Could not connect to the server. Check your network connection.';

  @override
  String get appException_timeout => 'The server did not respond. Please try again.';

  @override
  String appException_serviceError5xx(Object statusCode) {
    return 'Server error ($statusCode). Please try again.';
  }

  @override
  String appException_serviceErrorOther(Object statusCode) {
    return 'The operation could not be completed ($statusCode).';
  }

  @override
  String get appException_malformedData => 'Unexpected data was received from the server.';

  @override
  String get appException_emptyResponse => 'The server returned an empty response.';

  @override
  String appException_validationField(String field) {
    return 'The $field field is invalid.';
  }

  @override
  String get appException_validationGeneric => 'The information entered is invalid.';

  @override
  String get appException_mapping => 'An error occurred while processing the data.';

  @override
  String get appException_cache => 'Could not read local data.';

  @override
  String get appException_staleCache => 'Cannot reach up-to-date data. Please check the connection.';

  @override
  String appException_notFoundWithType(String resourceType) {
    return '$resourceType not found.';
  }

  @override
  String get appException_notFoundGeneric => 'Record not found.';

  @override
  String get appException_unexpected => 'An unexpected error occurred. Please try again.';

  @override
  String get appException_serialPort => 'Could not connect to the serial port. Please contact technical service.';

  @override
  String get appException_custom => 'An unknown error occurred. Please try again later.';

  @override
  String get dataError_emptyResponse => 'The server returned an empty response';

  @override
  String get appException_cameraRecording => 'Camera recording could not be performed.';

  @override
  String get appException_cameraSetup => 'The camera setup could not be completed.';

  @override
  String get appException_fingerprint => 'The fingerprint could not be read.';

  @override
  String get appException_printer => 'The receipt could not be printed.';

  @override
  String get dataError_malformedResponse => 'The response could not be processed';

  @override
  String get dataError_requestTimeout => 'The request timed out';

  @override
  String get dataError_networkUnavailable => 'Could not connect to the network';

  @override
  String get dataError_genericApiError => 'We encountered an error. Please try again later.';

  @override
  String get dataError_requestCancelled => 'The request was cancelled';

  @override
  String get dataError_envelopeErrorFallback => 'Error';

  @override
  String get authError_invalidTokenResponse => 'An invalid token response was received from the server';

  @override
  String get authError_userInfoFetchFailed => 'Could not retrieve user information';

  @override
  String get authError_userInfoEmpty => 'The user information returned was empty';

  @override
  String get authError_genericLoginError => 'An error occurred';

  @override
  String get authError_invalidCredentialsMock => 'Incorrect username or password.';

  @override
  String get dataGuard_deleteActiveIngredientIdEmpty => 'The ID of the active ingredient to delete cannot be empty';

  @override
  String get dataGuard_deleteBranchIdEmpty => 'The ID of the branch to delete cannot be empty';

  @override
  String get dataGuard_deleteCabinIdEmpty => 'The ID of the cabinet to delete cannot be empty';

  @override
  String get dataGuard_deleteDosageFormIdEmpty => 'The ID of the dosage form to delete cannot be empty';

  @override
  String get dataGuard_deleteDrugClassIdEmpty => 'The ID of the drug class to delete cannot be empty';

  @override
  String get dataGuard_deleteFirmIdEmpty => 'The ID of the firm to delete cannot be empty';

  @override
  String get dataGuard_deleteDrugTypeIdEmpty => 'The ID of the drug type to delete cannot be empty';

  @override
  String get dataGuard_deleteHospitalizationIdEmpty => 'The ID of the admission to delete cannot be empty';

  @override
  String get dataGuard_deleteKitIdEmpty => 'The ID of the kit to delete cannot be empty';

  @override
  String get dataGuard_deleteKitContentIdEmpty => 'The ID of the kit content to delete cannot be empty';

  @override
  String get dataGuard_deleteMaterialTypeIdEmpty => 'The ID of the material type to delete cannot be empty';

  @override
  String get dataGuard_deleteMedicineIdEmpty => 'The ID of the medicine to delete cannot be empty';

  @override
  String get dataGuard_activeServiceRequired => 'An active service must be selected to list free drugs';

  @override
  String get dataGuard_deletePatientIdEmpty => 'The ID of the patient to delete cannot be empty';

  @override
  String get dataGuard_deleteRoleIdEmpty => 'The ID of the role to delete cannot be empty';

  @override
  String get dataGuard_deleteServiceIdEmpty => 'The ID of the service to delete cannot be empty';

  @override
  String get dataGuard_deleteStationIdEmpty => 'The ID of the station to delete cannot be empty';

  @override
  String get dataGuard_deleteUnitIdEmpty => 'The ID of the unit to delete cannot be empty';

  @override
  String get dataGuard_deleteWarehouseIdEmpty => 'The ID of the warehouse to delete cannot be empty';

  @override
  String get dataGuard_deleteWarningIdEmpty => 'The ID of the warning to delete cannot be empty';

  @override
  String get dataGuard_updatePatientIdEmpty => 'The ID of the patient to update cannot be empty';

  @override
  String get dataGuard_updateHospitalizationIdEmpty => 'The ID of the admission to update cannot be empty';

  @override
  String get dataGuard_dosageFormNameRequired => 'Dosage form name is required';

  @override
  String get dataGuard_roleNameRequired => 'Role name is required';

  @override
  String get dataGuard_branchNameRequired => 'Branch name is required';

  @override
  String get dataGuard_warehouseNameRequired => 'Warehouse name is required';

  @override
  String get dataGuard_warningTextRequired => 'Warning text is required';

  @override
  String get dataGuard_activeIngredientNameRequired => 'The name field is required';

  @override
  String get core_genericErrorRetryMessage => 'An error occurred. Please try again later.';

  @override
  String get core_genericErrorShortMessage => 'An error occurred.';

  @override
  String get common_defaultReportTitle => 'Report';

  @override
  String fileExport_savedMessage(String path) {
    return 'File saved: $path';
  }

  @override
  String fileExport_pdfSaveErrorMessage(Object error) {
    return 'PDF save error: $error';
  }

  @override
  String fileExport_printErrorMessage(Object error) {
    return 'Print error: $error';
  }

  @override
  String get fileExport_saveDialogTitle => 'Save File';

  @override
  String fileExport_saveErrorMessage(Object error) {
    return 'File save error: $error';
  }

  @override
  String fileExport_saveToDesktopErrorMessage(Object error) {
    return 'Error saving to desktop: $error';
  }

  @override
  String fileExport_savedSuccessMessage(String path) {
    return 'File saved successfully: $path';
  }

  @override
  String get fileExport_saveCancelledMessage => 'File save was cancelled';

  @override
  String get fileExport_excelCreateFailedMessage => 'Failed to create the Excel file';

  @override
  String fileExport_excelExportFailedMessage(Object error) {
    return 'Excel export failed: $error';
  }

  @override
  String fileExport_tableExportFailedMessage(Object error) {
    return 'Table export failed: $error';
  }

  @override
  String get cabinCore_createError => 'An error occurred while creating the cabinet. Please try again later.';

  @override
  String get cabinCore_activeCabinNotFound => 'No active cabinet found';

  @override
  String get cabinCore_mobileCabinDesignNotFound => 'Mobile cabinet design not found';

  @override
  String get cabinCore_cabinDesignNotFound => 'Cabinet design not found';

  @override
  String get cabinCore_createdButIdMissing => 'The cabinet was created but its ID could not be retrieved.';

  @override
  String get cabinCore_definitionsNotFound => 'The definitions could not be retrieved.';

  @override
  String get cabinCore_noCardsFound => 'No cards were found.';

  @override
  String get cabinCore_noMatchingDrawerFound => 'No matching drawer was found.';

  @override
  String get cabinCore_designDataNotFound => 'No data was found to save.';

  @override
  String get cabinCore_targetDrawerNotFound => 'Target drawer/cell not found';

  @override
  String get cabinCore_unknownMedicineFallback => 'Unknown Medicine';

  @override
  String get cabinAssignmentList_selectColumn => 'Select';

  @override
  String get cabinAssignmentList_medicineColumn => 'Medicine';

  @override
  String get cabinAssignmentList_locationColumn => 'Location';

  @override
  String get cabinAssignmentList_stockColumn => 'Stock';

  @override
  String get cabinAssignmentList_miadColumn => 'Expiry';

  @override
  String get cabinAssignmentList_fillLevelColumn => 'Fill Level';

  @override
  String cabinAssignmentList_cubicLocationLabel(Object drawer, Object column, Object row) {
    return 'Drawer $drawer - Column $column - Row $row';
  }

  @override
  String cabinAssignmentList_unitLocationLabel(Object drawer, Object cell) {
    return 'Drawer $drawer - Cell $cell';
  }

  @override
  String get cabinOverview_panelTitle => 'CABIN OVERVIEW';

  @override
  String get cabinOverview_cubicDrawerSubtitle => 'Cubic Drawer';

  @override
  String get cabinOverview_unitDoseDrawerSubtitle => 'Unit Dose Drawer';

  @override
  String get cabinOverview_cubicTypeLabel => 'CUBIC';

  @override
  String get cabinOverview_unitDoseTypeLabel => 'UNIT DOSE';

  @override
  String get cabinOverview_returnMergedCellLabel => 'RETURN';

  @override
  String get cabinOverview_legendFillingLabel => 'Currently filling';

  @override
  String get cabinOverview_legendCompletedLabel => 'Completed';

  @override
  String get cabinOverview_legendQueuedLabel => 'Queued';

  @override
  String get cabinOverview_locationGuideLabel => 'LOCATION GUIDE';

  @override
  String get prescriptionCore_createError =>
      'An error occurred while creating the prescription. Please try again later.';

  @override
  String get prescriptionCore_rfidTagNotFoundInReader => 'No RFID tag was found in the reader\'s range.';

  @override
  String prescriptionCore_rfidReadErrorWithDetail(Object error) {
    return 'An error occurred while reading the RFID tag: $error';
  }

  @override
  String get prescriptionCore_actionApproveTitle => 'Approve Selected Requests';

  @override
  String get prescriptionCore_actionCancelTitle => 'Cancel Selected Requests';

  @override
  String get prescriptionCore_actionRejectTitle => 'Reject Selected Requests';

  @override
  String get prescriptionCore_actionRejectAfterApproveTitle => 'Reject Selected Requests';

  @override
  String get tableCore_roleNameColumn => 'Role Name';

  @override
  String get tableCore_warningSubjectColumn => 'Warning Subject';

  @override
  String get tableCore_warningTextColumn => 'Warning Text';

  @override
  String get tableCore_warehouseCodeColumn => 'Warehouse Code';

  @override
  String get tableCore_warehouseNameColumn => 'Warehouse Name';

  @override
  String get tableCore_warehouseManagerColumn => 'Warehouse Manager';

  @override
  String get tableCore_branchNameColumn => 'Branch Name';

  @override
  String get tableCore_dosageFormBranchColumn => 'Branch Name';

  @override
  String get tableCore_firmIdColumn => 'ID';

  @override
  String get tableCore_firmNameColumn => 'Name';

  @override
  String get tableCore_firmTypeColumn => 'Firm Type';

  @override
  String get tableCore_firmTaxOfficeColumn => 'Tax Office';

  @override
  String get tableCore_firmTaxNoColumn => 'Tax No.';

  @override
  String get tableCore_kitNameColumn => 'Kit Name';

  @override
  String get tableCore_kitContentMaterialNameColumn => 'Material Name';

  @override
  String get tableCore_kitContentPieceColumn => 'Piece Count';

  @override
  String get tableCore_drugTypeColumn => 'Drug Type';

  @override
  String get tableCore_drugClassColumn => 'Drug Class';

  @override
  String get tableCore_materialTypeColumn => 'Material Type';

  @override
  String get tableCore_stationCodeColumn => 'Station Code';

  @override
  String get tableCore_stationNameColumn => 'Station Name';

  @override
  String get tableCore_stationDrugWarehouseColumn => 'Drug Warehouse';

  @override
  String get tableCore_stationDrugColumn => 'Drug';

  @override
  String get tableCore_stationConsumableWarehouseColumn => 'Medical Consumable Warehouse';

  @override
  String get tableCore_stationConsumableColumn => 'Medical Consumable';

  @override
  String get tableCore_stationWorkingTypeColumn => 'Working Type';

  @override
  String get tableCore_hospitalizationProtocolNoColumn => 'Protocol No.';

  @override
  String get tableCore_hospitalizationNationalIdColumn => 'National ID No.';

  @override
  String get tableCore_hospitalizationPatientColumn => 'Patient';

  @override
  String get tableCore_patientRowNationalIdColumn => 'Patient National ID';

  @override
  String get tableCore_patientRowFullNameColumn => 'Full Name';

  @override
  String get tableCore_inconsistencyCabinColumn => 'Cabinet';

  @override
  String get tableCore_inconsistencyRowNoColumn => 'Row No.';

  @override
  String get tableCore_inconsistencyCellColumn => 'Cell';

  @override
  String get tableCore_inconsistencyExpectedColumn => 'Expected';

  @override
  String get tableCore_inconsistencyCountedColumn => 'Counted Quantity';

  @override
  String get tableCore_stockTransactionDateColumn => 'Date';

  @override
  String get tableCore_stockTransactionBarcodeColumn => 'Barcode';

  @override
  String get tableCore_stockTransactionTypeColumn => 'Transaction Type';

  @override
  String get tableCore_stockTransactionQuantityColumn => 'Quantity';

  @override
  String get tableCore_stockTransactionPreviousQuantityColumn => 'Quantity Before Movement';

  @override
  String get tableCore_stockTransactionActorColumn => 'Performed By';

  @override
  String get tableCore_serviceColumn => 'Service';

  @override
  String get tableCore_admissionDateColumn => 'Admission Date';

  @override
  String get tableCore_dischargeDateColumn => 'Discharge Date';

  @override
  String get tableCore_materialColumn => 'Material';

  @override
  String get tableCore_prescriptionMedicineColumn => 'Medicine';

  @override
  String get tableCore_prescriptionDoseColumn => 'Dose';

  @override
  String get tableCore_prescriptionApplicationUserColumn => 'Applied By';

  @override
  String get tableCore_prescriptionAppliedQuantityColumn => 'Applied Quantity';

  @override
  String get tableCore_prescriptionApplicationDateColumn => 'Application Date';

  @override
  String get tableCore_prescriptionReturnUserColumn => 'Returned By';

  @override
  String get tableCore_prescriptionReturnQuantityColumn => 'Returned Quantity';

  @override
  String get tableCore_prescriptionReturnDateColumn => 'Return Date';

  @override
  String get tableCore_prescriptionWastageUserColumn => 'Wasted By';

  @override
  String get tableCore_prescriptionWastageDateColumn => 'Wastage Date';

  @override
  String get tableCore_prescriptionDestructionUserColumn => 'Destroyed By';

  @override
  String get tableCore_prescriptionDestructionDateColumn => 'Destruction Date';

  @override
  String get tableCore_prescriptionStatusColumn => 'Status';

  @override
  String get enumCore_statusActive => 'Active';

  @override
  String get enumCore_statusPassive => 'Inactive';

  @override
  String get enumCore_warehouseTypeMain => 'Main Warehouse';

  @override
  String get enumCore_firmTypeSupplier => 'Supplier';

  @override
  String get enumCore_firmTypeCustomer => 'Customer';

  @override
  String get enumCore_firmTypeManufacturer => 'Manufacturer';

  @override
  String get enumCore_warningSubjectUntimelyPurchase => 'Untimely Purchase';

  @override
  String get enumCore_warningSubjectWaste => 'Waste';

  @override
  String get enumCore_warningSubjectInconsistencyResolution => 'Inconsistency Resolution';

  @override
  String get enumCore_warningSubjectDisposal => 'Disposal';

  @override
  String get enumCore_stockTxKindRefill => 'Material Refill';

  @override
  String get enumCore_stockTxKindStockOut => 'Stock Out';

  @override
  String get enumCore_stockTxKindConsistent => 'Consistent Count';

  @override
  String get enumCore_stockTxKindReturnInward => 'Return Intake';

  @override
  String get enumCore_stockTxKindWastage => 'Wastage';

  @override
  String get enumCore_stockTxTypeIn => 'Stock In';

  @override
  String get enumCore_stockTxTypeOut => 'Stock Out';

  @override
  String get enumCore_stockTxKindReturn => 'Material Return';

  @override
  String get enumCore_stockTxKindExcess => 'Count Excess';

  @override
  String get enumCore_stockTxKindShortage => 'Count Shortage';

  @override
  String get enumCore_stockTxKindPurchase => 'Material Intake';

  @override
  String get enumCore_stockTxKindUnload => 'Material Unload';

  @override
  String get enumCore_countTypeNone => 'No Census';

  @override
  String get enumCore_countTypeNormal => 'Normal Census';

  @override
  String get enumCore_countTypeBlind => 'Blind Census';

  @override
  String get enumCore_returnTypeToOrigin => 'Return to Origin';

  @override
  String get enumCore_returnTypeToDrawer => 'Return to Drawer';

  @override
  String get enumCore_returnTypeToReturnBox => 'Return to Return Box';

  @override
  String get enumCore_returnTypeToPharmacy => 'Return to Pharmacy';

  @override
  String get enumCore_requestTypeNormal => 'Normal Request';

  @override
  String get enumCore_requestTypeUrgent => 'Urgent Request';

  @override
  String get enumCore_purchaseTypeBoth => 'Both';

  @override
  String get enumCore_prescriptionTypeWhite => 'White Prescription';

  @override
  String get enumCore_prescriptionTypeSerumWhite => 'Serum (White Prescription)';

  @override
  String get enumCore_prescriptionTypeRed => 'Red Prescription';

  @override
  String get enumCore_prescriptionTypeGreen => 'Green Prescription';

  @override
  String get enumCore_prescriptionTypeOrange => 'Orange Prescription';

  @override
  String get enumCore_prescriptionTypePurple => 'Purple Prescription';

  @override
  String get enumCore_refillListStatusToCollect => 'To Collect';

  @override
  String get enumCore_refillListStatusCollected => 'Collected';

  @override
  String get enumCore_refillListStatusSent => 'Sent';

  @override
  String get enumCore_refillListStatusCompleted => 'Completed';

  @override
  String get enumCore_refillListStatusPartiallyCompleted => 'Partially Completed';

  @override
  String get enumCore_fillingTypeMinimum => 'Minimum';

  @override
  String get enumCore_fillingTypeCritical => 'Critical';

  @override
  String get enumCore_fillingTypeMaximum => 'Maximum';

  @override
  String get enumCore_patientFilterOrderTimeReached => 'Order Time Reached';

  @override
  String get enumCore_patientFilterAll => 'All Patients';

  @override
  String get enumCore_patientFilterTimeNotReached => 'Time Not Reached Yet';

  @override
  String get enumCore_patientFilterTimePassed => 'Time Passed';

  @override
  String get enumCore_patientFilterReturnable => 'Return Available';

  @override
  String get enumCore_patientFilterWasteDisposable => 'Waste/Disposal Available';

  @override
  String get enumCore_cabinTypeStandard => 'Master Cabinet';

  @override
  String get enumCore_cabinTypeCloset => 'Closet';

  @override
  String get enumCore_cabinTypeFridge => 'Refrigerator';

  @override
  String get enumCore_cabinTypeOpenCloset => 'Open Closet';

  @override
  String get enumCore_cabinTypeMobile => 'Mobile Cabinet';

  @override
  String get enumCore_cabinTypeExternalReturn => 'External Return Cabinet';

  @override
  String get enumCore_cabinTypeOpen => 'Open Cabinet';

  @override
  String get enumCore_cabinTypeSerum => 'Serum Cabinet';

  @override
  String get enumCore_cabinOpModeAssignDrug => 'Drug Assignment';

  @override
  String get enumCore_cabinOpModeRefill => 'Drug Refill';

  @override
  String get enumCore_cabinOpModeCensus => 'Drug Census';

  @override
  String get enumCore_cabinOpModeIntake => 'Drug Intake';

  @override
  String get enumCore_cabinOpModeFault => 'Drawer Fault';

  @override
  String get enumCore_cabinOpModeUnload => 'Drug Unload';

  @override
  String get enumCore_cabinOpModeDestruction => 'Drug Destruction';

  @override
  String get enumCore_cabinInventoryTypeRefillOperationLabel => 'Refill';

  @override
  String get enumCore_cabinInventoryTypeIntakeOperationLabel => 'Intake';

  @override
  String get enumCore_cabinInventoryTypeUnloadOperationLabel => 'Unload';

  @override
  String get enumCore_cabinInventoryTypeCensusOperationLabel => 'Census';

  @override
  String get enumCore_cabinInventoryTypeDisposalOperationLabel => 'Disposal';

  @override
  String get enumCore_cabinInventoryTypeRefillListOperationLabel => 'Refill';

  @override
  String get enumCore_cabinInventoryTypeRefillTitle => 'Drug Refill';

  @override
  String get enumCore_cabinInventoryTypeRefillListTitle => 'Drug Refill List';

  @override
  String get enumCore_cabinInventoryTypeCensusTitle => 'Drug Census';

  @override
  String get enumCore_cabinInventoryTypeDisposalTitle => 'Drug Disposal';

  @override
  String get enumCore_cabinInventoryTypeUnloadTitle => 'Drug Unload';

  @override
  String get enumCore_cabinInventoryTypeIntakeTitle => 'Drug Intake';

  @override
  String get enumCore_cabinInventoryTypeRefillButtonText => 'Refill';

  @override
  String get enumCore_cabinInventoryTypeRefillListButtonText => 'Refill';

  @override
  String get enumCore_cabinInventoryTypeCensusButtonText => 'Take Census';

  @override
  String get enumCore_cabinInventoryTypeDisposalButtonText => 'Dispose';

  @override
  String get enumCore_cabinInventoryTypeUnloadButtonText => 'Unload Drug';

  @override
  String get enumCore_cabinInventoryTypeIntakeButtonText => 'Take Drug';

  @override
  String get enumCore_cabinInventoryTypeRefillFieldText => 'Refill Quantity';

  @override
  String get enumCore_cabinInventoryTypeRefillListFieldText => 'Refill Quantity';

  @override
  String get enumCore_cabinInventoryTypeCensusFieldText => 'Census Quantity';

  @override
  String get enumCore_cabinInventoryTypeDisposalFieldText => 'Disposal Quantity';

  @override
  String get enumCore_cabinInventoryTypeUnloadFieldText => 'Unload Quantity';

  @override
  String get enumCore_cabinInventoryTypeIntakeFieldText => 'Intake Quantity';

  @override
  String get enumCore_cabinInventoryTypeRefillSequentialText => 'Start Automatic Refill';

  @override
  String get enumCore_cabinInventoryTypeRefillListSequentialText => 'Start Automatic Refill';

  @override
  String get enumCore_cabinInventoryTypeCensusSequentialText => 'Start Automatic Census';

  @override
  String get enumCore_cabinInventoryTypeDisposalSequentialText => 'Start Automatic Disposal';

  @override
  String get enumCore_cabinInventoryTypeUnloadSequentialText => 'Start Automatic Unload';

  @override
  String get enumCore_cabinInventoryTypeIntakeSequentialText => 'Start Automatic Intake';

  @override
  String get enumCore_permissionCan => 'Can';

  @override
  String get enumCore_permissionCannot => 'Cannot';

  @override
  String get enumCore_genderFemale => 'Female';

  @override
  String get enumCore_genderMale => 'Male';

  @override
  String get enumCore_genderUnknown => 'Unknown';

  @override
  String get enumCore_userTypeUnlimited => 'Unlimited';

  @override
  String get enumCore_appModeAdmin => 'Admin';

  @override
  String get enumCore_appModeManager => 'Management';

  @override
  String get enumCore_appModeStation => 'Station';

  @override
  String get enumCore_userRoleManager => 'Manager';

  @override
  String get enumCore_userRoleStationOperator => 'Station Operator';

  @override
  String get enumCore_parityBitNone => 'None';

  @override
  String get enumCore_parityBitEven => 'Even';

  @override
  String get enumCore_parityBitOdd => 'Odd';

  @override
  String get enumCore_cabinColorBlue => 'Blue';

  @override
  String get enumCore_cabinColorTurquoise => 'Turquoise';

  @override
  String get enumCore_cabinColorGreen => 'Green';

  @override
  String get enumCore_cabinColorRed => 'Red';

  @override
  String get enumCore_cabinColorOrange => 'Orange';

  @override
  String get enumCore_cabinColorPurple => 'Purple';

  @override
  String get enumCore_cabinColorGray => 'Gray';

  @override
  String get enumCore_cabinColorBlack => 'Black';

  @override
  String get enumCore_cabinColorWhite => 'White';

  @override
  String get common_confirmButton => 'Confirm';

  @override
  String get common_viewInPreparationMessage => 'This view is being prepared...';

  @override
  String get common_warningTitle => 'Warning!';

  @override
  String get dialog_deleteTitle => 'Delete';

  @override
  String get dialog_deleteDefaultMessage => 'Are you sure you want to delete this item?';

  @override
  String dialog_deleteItemMessage(String itemName) {
    return 'Are you sure you want to delete \"$itemName\"?\nThis action cannot be undone.';
  }

  @override
  String get dialog_exitConfirmButtonText => 'Exit';

  @override
  String get dialog_exitConfirmMessage => 'You have unsaved changes. If you exit, these changes will be lost.';

  @override
  String get dialog_exitConfirmMessageNoChanges => 'Are you sure you want to leave this page?';

  @override
  String get dialog_confirmDiscardButton => 'Yes, Discard';

  @override
  String get dialog_logoutTitle => 'Log Out';

  @override
  String get dialog_logoutMessage => 'Are you sure you want to log out of your account?';

  @override
  String get dialog_exitTitle => 'Exit';

  @override
  String get dialog_exitMessage => 'Unsaved changes may be lost.';

  @override
  String get dialog_saveTitle => 'Save';

  @override
  String get dialog_saveMessage => 'Do you want to save the changes?';

  @override
  String get dialog_discardTitle => 'Discard';

  @override
  String get dialog_discardMessage => 'The changes you made will be reverted.';

  @override
  String get dialog_customConfirmTitle => 'Confirm';

  @override
  String get dialog_customConfirmMessage => 'Do you confirm this action?';

  @override
  String get table_noDataTitle => 'No data found';

  @override
  String get table_defaultPdfReportTitle => 'Table Report';

  @override
  String get table_actionsColumnHeader => 'Actions';

  @override
  String get table_activeFiltersLabel => 'Filters:';

  @override
  String get common_clearButton => 'Clear';

  @override
  String table_selectedCountLabel(int count) {
    return '$count selected';
  }

  @override
  String table_columnSelectedCountLabel(String column, int count) {
    return '$column: $count selected';
  }

  @override
  String get table_columnFallbackLabel => 'Column';

  @override
  String table_selectAllCountLabel(int count) {
    return 'Select All ($count)';
  }

  @override
  String get table_noResultsShort => 'No results';

  @override
  String table_applyCountLabel(int count) {
    return 'Apply ($count)';
  }

  @override
  String get table_applyButton => 'Apply';

  @override
  String table_recordCountFiltered(int filtered, int total) {
    return '$filtered / $total records';
  }

  @override
  String table_recordCount(int total) {
    return '$total records';
  }

  @override
  String table_totalRecordCount(int total) {
    return 'Total $total records';
  }

  @override
  String get table_prevPageTooltip => 'Previous page';

  @override
  String get table_nextPageTooltip => 'Next page';

  @override
  String get table_exportSelectedTooltip => 'Export Selected';

  @override
  String get table_categoriesDefaultTitle => 'Categories';

  @override
  String table_columnFallback(int index) {
    return 'Column $index';
  }

  @override
  String table_showingOfTotal(String total, String loaded) {
    return 'Showing $loaded of $total records';
  }

  @override
  String get table_backToTop => 'Back to top';

  @override
  String table_loadedOfTotal(String total, String loaded) {
    return '$total records · $loaded loaded';
  }

  @override
  String get table_scrollUp => 'Top';

  @override
  String table_itemsSelected(String count) {
    return '$count items selected';
  }

  @override
  String get table_clearSelection => 'Clear selection';

  @override
  String get table_clearFilters => 'Clear filters';

  @override
  String get table_filtersButton => 'Filters';

  @override
  String get table_emptyFilteredMessage => 'No records match this filter.';

  @override
  String get table_loadErrorTitle => 'Records could not be loaded';

  @override
  String get table_loadErrorMessage => 'The server did not respond. Check the connection and try again.';

  @override
  String get table_columnsButton => 'Columns';

  @override
  String get table_resetColumns => 'Reset to default';

  @override
  String get table_pinnedColumn => 'Pinned column';

  @override
  String get dateFilter_yesterday => 'Yesterday';

  @override
  String get dateFilter_lastWeek => 'Last Week';

  @override
  String get dateFilter_thisMonth => 'This Month';

  @override
  String get dateFilter_last30Days => 'Last 30 Days';

  @override
  String get dateFilter_customRange => 'Set Custom Range...';

  @override
  String get dateFilter_clearFilter => 'Clear Filter';

  @override
  String get dateFilter_noFilter => 'No Filter';

  @override
  String get dateFilter_selectedRange => 'Selected Range';

  @override
  String get dateFilter_selectRangeTitle => 'Select Date Range';

  @override
  String get dateFilter_startDate => 'Start';

  @override
  String get dateFilter_endDate => 'End';

  @override
  String get common_selectPlaceholder => 'Please select';

  @override
  String selectionDialog_selectedCount(int count) {
    return '$count items selected';
  }

  @override
  String get selectionDialog_noSelection => 'No selection made';

  @override
  String get selectionDialog_confirmButton => 'Select';

  @override
  String get dateField_placeholder => 'Select date';

  @override
  String timeField_helpTextWithDay(String day) {
    return 'Select a time for $day';
  }

  @override
  String get timeField_helpText => 'Select a time';

  @override
  String get timeField_placeholder => 'Select time';

  @override
  String doseStepper_manualEntryTitle(String unit) {
    return 'Enter $unit Amount';
  }

  @override
  String get numpad_defaultTitle => 'Enter Amount';

  @override
  String get keyboard_closeButton => 'Close';

  @override
  String get keyboard_enterLabel => 'Enter';

  @override
  String get keyboard_dashKeyLabel => '— Dash';

  @override
  String get keyboard_periodKeyLabel => '. Period';

  @override
  String get keyboard_shiftLabel => '⇧ Shift';

  @override
  String get keyboard_spaceLabel => 'Turkish';

  @override
  String get keyboard_symbolsKey => '?123';

  @override
  String get keyboard_lettersKey => 'ABC';

  @override
  String get keyboard_moreSymbolsKey => '#+=';

  @override
  String get keyboard_showPassword => 'Show';

  @override
  String get keyboard_hidePassword => 'Hide';

  @override
  String numpad_rangeHint(String min, String max) {
    return 'Min $min · Max $max';
  }

  @override
  String numpad_maxError(String max) {
    return 'At most $max can be entered';
  }

  @override
  String numpad_minError(String min) {
    return 'At least $min is required';
  }

  @override
  String get staleBanner_justNow => 'just now';

  @override
  String staleBanner_minutesAgo(int minutes) {
    return '$minutes min ago';
  }

  @override
  String staleBanner_hoursAgo(int hours) {
    return '$hours hr ago';
  }

  @override
  String get staleBanner_dataStaleMessage => 'Data is not up to date. ';

  @override
  String get staleBanner_dataUnavailableMessage => 'Up-to-date data is unavailable. The operation cannot proceed. ';

  @override
  String staleBanner_lastUpdatedLabel(String time) {
    return 'Last updated: $time';
  }

  @override
  String get staleBanner_blockedBadge => 'Blocked';

  @override
  String timeChip_today(String time) {
    return 'Today $time';
  }

  @override
  String timeChip_tomorrow(String time) {
    return 'Tomorrow $time';
  }

  @override
  String get cabin_lockButton => 'Lock';

  @override
  String get cabin_criticalStockLabel => 'Critical Stock';

  @override
  String get cabin_criticalStockSubLabel => 'refill needed';

  @override
  String get cabin_legendFillNormal => 'Normal stock';

  @override
  String get cabin_legendFillNeeded => 'Refill needed';

  @override
  String get cabin_legendFillUrgent => 'Urgent refill';

  @override
  String get cabin_serumTypeLabel => 'Serum';

  @override
  String get cabin_unitDoseTypeLabel => 'Unit Dose';

  @override
  String get refund_showCompletedTooltip => 'Show Completed';

  @override
  String get refund_showIncompleteTooltip => 'Show Incomplete';

  @override
  String get refund_tabPending => 'Pending';

  @override
  String get refund_tabCompleted => 'Approved';

  @override
  String get refund_tabDrawer => 'Return drawer';

  @override
  String get refund_tabReturnBox => 'Return box';

  @override
  String get refund_takeTooltip => 'Take Refund';

  @override
  String get refund_deleteDialog_title => 'Description';

  @override
  String get refund_deleteDialog_saveButton => 'Delete';

  @override
  String get refund_deleteDialog_reasonLabel => 'Please explain your reason for deletion';

  @override
  String get refund_pdf_title => 'Pharmacy Refund Report';

  @override
  String refund_pdf_station(String station) {
    return 'Station: $station';
  }

  @override
  String refund_pdf_dateRange(String startDate, String endDate) {
    return 'Date: $startDate - $endDate';
  }

  @override
  String get dashboard_sensor_title => 'Sensors';

  @override
  String get dashboard_sensor_temperature => 'Temperature';

  @override
  String get dashboard_sensor_humidity => 'Humidity';

  @override
  String get dashboard_sensor_battery => 'Battery';

  @override
  String get dashboard_climate_title => 'Environment';

  @override
  String get dashboard_sensor_outOfRange => 'Out of range';

  @override
  String get dashboard_sensor_paused => 'Paused';

  @override
  String get dashboard_upcomingTreatmentsPanelTitle => 'Upcoming Treatments';

  @override
  String dashboard_upcomingTreatmentsCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count scheduled',
      one: '$count scheduled',
    );
    return '$_temp0';
  }

  @override
  String get dashboard_upcomingTreatmentsEmptyTitle => 'No scheduled treatments';

  @override
  String get dashboard_upcomingTreatmentsOverdueStatus => 'overdue';

  @override
  String get dashboard_drugActivityPanelTitle => 'Drug Activity';

  @override
  String get dashboard_drugActivityEmptyTitle => 'No activity yet';

  @override
  String get dashboard_activitiesLoadError => 'Drug activity could not be loaded';

  @override
  String get dashboard_telemetryPanelTitle => 'Cabin Climate';

  @override
  String get dashboard_telemetryPausedStatus => 'Paused';

  @override
  String get dashboard_kpiActivePatientsLabel => 'Active Patients';

  @override
  String get dashboard_kpiCompletedOperationsLabel => 'Completed Operations';

  @override
  String get dashboard_kpiPendingPrescriptionsLabel => 'Pending Prescriptions';

  @override
  String get dashboard_kpiCriticalAlertsLabel => 'Critical Alerts';

  @override
  String get common_seeAllButton => 'See All';

  @override
  String get common_unknownFallback => 'Unknown';

  @override
  String get common_justNowStatus => 'just now';

  @override
  String common_minutesAgoStatus(int count) {
    return '$count min ago';
  }

  @override
  String common_hoursAgoStatus(int count) {
    return '$count h ago';
  }

  @override
  String common_daysAgoStatus(int count) {
    return '$count d ago';
  }

  @override
  String common_minutesRemainingStatus(int count) {
    return 'in $count min';
  }

  @override
  String common_hoursRemainingStatus(int count) {
    return 'in $count h';
  }

  @override
  String common_daysRemainingStatus(int count) {
    return 'in $count d';
  }

  @override
  String get refill_hint_selectSlots => 'Select the cells to fill. Low-stock cells are marked.';

  @override
  String get refill_title_fillCells => 'Fill Cells';

  @override
  String get refill_hint_miadRequired => 'Expiry date required';

  @override
  String get refill_status_openingTitle => 'Opening drawer…';

  @override
  String get refill_status_openingBody => 'Please wait, the physical drawer is opening.';

  @override
  String get refill_status_waitingPullTitle => 'Pull the drawer';

  @override
  String get refill_status_waitingPullBody => 'The lock is released. Pull the drawer to continue.';

  @override
  String get refill_status_openingLidTitle => 'Opening cell…';

  @override
  String get refill_status_openingLidBody => 'Please wait, the cell lid is opening.';

  @override
  String get refill_status_stockOk => 'In stock';

  @override
  String get refill_status_stockLow => 'Low';

  @override
  String get refill_status_stockCritical => 'Critical';

  @override
  String get refill_stop_confirmTitle => 'Stop the refill?';

  @override
  String get refill_stop_confirmMessage =>
      'If you stop, the open drawer will be locked and this refill will be marked as partially completed. Entered counts and fill amounts are kept, but you cannot resume — you must start a new refill.';

  @override
  String get refill_stop_confirmYes => 'Yes, Stop';

  @override
  String get enumCore_prescriptionMovementPendingApprovalLabel => 'Pending Approval';

  @override
  String get enumCore_prescriptionMovementPurchasePendingLabel => 'Purchase Pending';

  @override
  String get enumCore_prescriptionMovementAppliedLabel => 'Applied';

  @override
  String get enumCore_prescriptionMovementReturnedLabel => 'Returned';

  @override
  String get enumCore_prescriptionMovementWastagedLabel => 'Wasted';

  @override
  String get enumCore_prescriptionMovementDestructedLabel => 'Destructed';

  @override
  String get enumCore_prescriptionMovementCancelledLabel => 'Cancelled';

  @override
  String get enumCore_prescriptionMovementRejectedLabel => 'Rejected';

  @override
  String get enumCore_prescriptionMovementFilledWaitingLabel => 'Awaiting Fill';

  @override
  String get enumCore_prescriptionMovementReturnPendingLabel => 'Return Pending';

  @override
  String get enumCore_prescriptionMovementUnloadedLabel => 'Unloaded';

  @override
  String get enumCore_prescriptionMovementShortageReportedLabel => 'Shortage Reported';

  @override
  String get enumCore_prescriptionMovementReplenishmentPendingLabel => 'Replenishment Pending';

  @override
  String get enumCore_prescriptionMovementPendingApprovalActorLabel => 'Created By';

  @override
  String get enumCore_prescriptionMovementPurchasePendingActorLabel => 'Filled By';

  @override
  String get enumCore_prescriptionMovementAppliedActorLabel => 'Applied By';

  @override
  String get enumCore_prescriptionMovementReturnedActorLabel => 'Returned By';

  @override
  String get enumCore_prescriptionMovementWastagedActorLabel => 'Wasted By';

  @override
  String get enumCore_prescriptionMovementDestructedActorLabel => 'Destructed By';

  @override
  String get enumCore_prescriptionMovementCancelledActorLabel => 'Cancelled By';

  @override
  String get enumCore_prescriptionMovementRejectedActorLabel => 'Rejected By';

  @override
  String get enumCore_prescriptionMovementFilledWaitingActorLabel => 'Approved By';

  @override
  String get enumCore_prescriptionMovementReturnPendingActorLabel => 'Return Requested By';

  @override
  String get enumCore_prescriptionMovementUnloadedActorLabel => 'Unloaded By';

  @override
  String get enumCore_prescriptionMovementShortageReportedActorLabel => 'Shortage Reported By';

  @override
  String get enumCore_prescriptionMovementReplenishmentPendingActorLabel => 'Replenishment Approved By';

  @override
  String get enumCore_prescriptionMovementRedirectedLabel => 'Redirected';

  @override
  String get enumCore_prescriptionMovementRedirectedActorLabel => 'Redirected by';

  @override
  String get enumCore_prescriptionMovementRedirectedActionLabel => 'Redirected';

  @override
  String get enumCore_prescriptionMovementPendingApprovalActionLabel => 'Created';

  @override
  String get enumCore_prescriptionMovementPurchasePendingActionLabel => 'Filled';

  @override
  String get enumCore_prescriptionMovementAppliedActionLabel => 'Applied';

  @override
  String get enumCore_prescriptionMovementReturnedActionLabel => 'Returned';

  @override
  String get enumCore_prescriptionMovementWastagedActionLabel => 'Wasted';

  @override
  String get enumCore_prescriptionMovementDestructedActionLabel => 'Destructed';

  @override
  String get enumCore_prescriptionMovementCancelledActionLabel => 'Cancelled';

  @override
  String get enumCore_prescriptionMovementRejectedActionLabel => 'Rejected';

  @override
  String get enumCore_prescriptionMovementFilledWaitingActionLabel => 'Approved';

  @override
  String get enumCore_prescriptionMovementReturnPendingActionLabel => 'Return Requested';

  @override
  String get enumCore_prescriptionMovementUnloadedActionLabel => 'Unloaded';

  @override
  String get enumCore_prescriptionMovementShortageReportedActionLabel => 'Shortage Reported';

  @override
  String get enumCore_prescriptionMovementReplenishmentPendingActionLabel => 'Replenishment Approved';

  @override
  String get userAuth_table_firstNameColumn => 'First Name';

  @override
  String get userAuth_table_lastNameColumn => 'Last Name';

  @override
  String get userAuth_table_occupationTypeColumn => 'Occupation Type';

  @override
  String get userAuth_table_expiryDateColumn => 'Expiry Date';

  @override
  String get userAuth_table_remainingDaysColumn => 'Remaining Days';

  @override
  String get userAuth_table_statusColumn => 'Status';

  @override
  String get medicine_table_barcodeColumn => 'Barcode';

  @override
  String get medicine_table_atcCodeColumn => 'ATC Code';

  @override
  String get medicine_table_nameColumn => 'Name';

  @override
  String get medicine_table_materialTypeColumn => 'Material Type';

  @override
  String get medicine_table_prescriptionTypeColumn => 'Prescription Type';

  @override
  String get medicine_table_countTypeColumn => 'Count Type';

  @override
  String get medicine_table_purchaseTypeColumn => 'Purchase Type';

  @override
  String get medicine_table_returnTypeColumn => 'Return Type';

  @override
  String get medicine_table_statusColumn => 'Active';

  @override
  String get enumCore_medicineTypeDrug => 'Drug';

  @override
  String get enumCore_medicineTypeConsumable => 'Medical Consumable';

  @override
  String get refund_table_patientCodeColumn => 'Patient Code';

  @override
  String get refund_table_patientColumn => 'Patient';

  @override
  String get refund_table_userColumn => 'User';

  @override
  String get refund_table_medicineColumn => 'Medicine';

  @override
  String get refund_table_quantityColumn => 'Quantity';

  @override
  String get refund_table_dateColumn => 'Date';

  @override
  String get refund_table_approvedUserColumn => 'Approved By';

  @override
  String get refund_table_approvedDateColumn => 'Approval Date';

  @override
  String get refund_table_descriptionColumn => 'Description';

  @override
  String get authorization_table_userColumn => 'User';

  @override
  String get authorization_table_roleColumn => 'Role';

  @override
  String get authorization_table_encryptedLoginColumn => 'Encrypted Login';

  @override
  String get authorization_table_isDeletedColumn => 'Deleted';

  @override
  String get authorization_table_extraAuthCountColumn => 'Extra Authorization';

  @override
  String get authorization_summary_viewDetailsTooltip => 'View Details';

  @override
  String get authorization_summary_dialogTitle => 'User Authorization Summary';

  @override
  String get authorization_summary_roleMenusTitle => 'Role-Based Authorized Menus';

  @override
  String get authorization_summary_roleMenusEmptyLabel => 'No role-based authorizations';

  @override
  String get authorization_summary_extraMenusTitle => 'Extra Authorized Menus';

  @override
  String get authorization_summary_extraMenusEmptyLabel => 'No extra authorizations';

  @override
  String get cabinTemperature_table_dateColumn => 'Date';

  @override
  String get cabinTemperature_table_cabinColumn => 'Cabin';

  @override
  String get cabinTemperature_header_dateTime => 'Date · time';

  @override
  String get cabinTemperature_header_inside => 'Inside temp.';

  @override
  String get cabinTemperature_header_outside => 'Outside temp.';

  @override
  String get cabinTemperature_header_humidity => 'Humidity';

  @override
  String get cabinTemperature_header_status => 'Status';

  @override
  String get cabinTemperature_onlyOutOfRange => 'Out of range only';

  @override
  String get cabinTemperature_limitsHint => 'Limits come from the Temperature Control screen';

  @override
  String get cabinTemperature_statusNormal => 'Normal';

  @override
  String cabinTemperature_statusAbove(String measure, String limit) {
    return '$measure > $limit';
  }

  @override
  String cabinTemperature_statusBelow(String measure, String limit) {
    return '$measure < $limit';
  }

  @override
  String get cabinTemperature_table_insideTempColumn => 'Inside Temperature';

  @override
  String get cabinTemperature_table_outsideTempColumn => 'Outside Temperature';

  @override
  String get cabinTemperature_table_humidityColumn => 'Humidity';

  @override
  String get cabinTemperature_action_showOutOfRange => 'Show Out of Range';

  @override
  String get cabinTemperature_action_showAll => 'Show All';

  @override
  String get cabinTemperature_currentStationNotFoundError => 'No active station could be found';

  @override
  String get expiredItems_table_barcodeColumn => 'Barcode';

  @override
  String get expiredItems_table_medicineColumn => 'Medicine';

  @override
  String get expiredItems_table_cabinColumn => 'Cabin';

  @override
  String get expiredItems_table_locationColumn => 'Location';

  @override
  String get expiredItems_table_minQuantityColumn => 'Minimum';

  @override
  String get expiredItems_table_maxQuantityColumn => 'Maximum';

  @override
  String get expiredItems_table_criticalQuantityColumn => 'Critical';

  @override
  String get expiredItems_table_quantityColumn => 'Quantity';

  @override
  String get expiredItems_table_expiryDateColumn => 'Exp. Date';

  @override
  String get expiredItems_table_remainingDaysColumn => 'Remaining Days';

  @override
  String get expiringItems_header_medicine => 'DRUG';

  @override
  String get expiringItems_header_barcode => 'BARCODE';

  @override
  String get expiringItems_header_location => 'LOCATION';

  @override
  String get expiringItems_header_quantity => 'QUANTITY';

  @override
  String get expiringItems_header_expiry => 'EXPIRY';

  @override
  String get expiringItems_header_remaining => 'TIME LEFT';

  @override
  String expiringItems_tab_days(String days) {
    return '$days days';
  }

  @override
  String expiringItems_remainingDays(String days) {
    return '$days days';
  }

  @override
  String get expiringItems_expired => 'Expired';

  @override
  String expiringItems_footer(String days, String count) {
    return '$count items expiring within $days days';
  }

  @override
  String get hospitalStock_table_serviceColumn => 'Service';

  @override
  String get hospitalStock_table_codeColumn => 'Code';

  @override
  String get hospitalStock_table_medicineColumn => 'Medicine';

  @override
  String get hospitalStock_table_quantityColumn => 'Quantity';

  @override
  String get patientInventory_table_doctorColumn => 'Doctor';

  @override
  String get patientInventory_table_departmentColumn => 'Department';

  @override
  String get patientInventory_table_barcodeColumn => 'Barcode';

  @override
  String get patientInventory_table_medicineColumn => 'Medicine';

  @override
  String get patientInventory_table_requestedQuantityColumn => 'Requested Qty';

  @override
  String get patientInventory_table_processedQuantityColumn => 'Processed Qty';

  @override
  String get patientInventory_table_requestDateColumn => 'Request Date';

  @override
  String get patientInventory_table_processDateColumn => 'Process Date';

  @override
  String get patientInventory_table_movementColumn => 'Movement';

  @override
  String patientInventory_pdf_title(String patientName) {
    return '$patientName adlı hastaya ait Hasta Envanter Listesi';
  }

  @override
  String patientInventory_pdf_patientCode(Object code) {
    return 'Hasta Kodu: $code';
  }

  @override
  String patientInventory_pdf_service(String name) {
    return 'Servis: $name';
  }

  @override
  String patientInventory_pdf_bed(String name) {
    return 'Yatak: $name';
  }

  @override
  String patientInventory_pdf_reportDate(String date) {
    return 'Rapor Tarihi: $date';
  }

  @override
  String get service_table_nameColumn => 'Service Name';

  @override
  String get service_table_branchColumn => 'Branch';

  @override
  String get service_table_managerColumn => 'Service Manager';

  @override
  String get service_table_statusColumn => 'Status';

  @override
  String get unappliedPrescription_table_serviceColumn => 'Service';

  @override
  String get unappliedPrescription_table_roomColumn => 'Room';

  @override
  String get unappliedPrescription_table_bedColumn => 'Bed';

  @override
  String get unappliedPrescription_table_patientCodeColumn => 'Patient Code';

  @override
  String get unappliedPrescription_table_patientColumn => 'Patient';

  @override
  String get unappliedPrescription_table_hospitalizationCodeColumn => 'Admission Code';

  @override
  String get unappliedPrescription_table_admissionDateColumn => 'Admission Date';

  @override
  String get unappliedPrescription_table_prescriptionDateColumn => 'Prescription Date';

  @override
  String get unappliedPrescription_table_pendingCountColumn => 'Pending';

  @override
  String get unappliedPrescription_table_medicinesColumn => 'Medicines';

  @override
  String get unappliedPrescription_overdueTable_medicineColumn => 'Medicine';

  @override
  String get unappliedPrescription_overdueTable_doseColumn => 'Dose';

  @override
  String get unappliedPrescription_overdueTable_scheduledTimeColumn => 'Scheduled Time';

  @override
  String get unappliedPrescription_overdueTable_applicationTimeColumn => 'Application Time';

  @override
  String get unappliedPrescription_overdueTable_appliedByColumn => 'Applied By';

  @override
  String get unappliedPrescription_overdueTable_delayColumn => 'Delay';

  @override
  String unappliedPrescription_overdueTable_delayMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String unappliedPrescription_overdueTable_delayHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get drugActivity_table_dateColumn => 'Date';

  @override
  String get drugActivity_table_timeColumn => 'Time';

  @override
  String get drugActivity_table_patientColumn => 'Patient';

  @override
  String get drugActivity_table_userColumn => 'User';

  @override
  String get drugActivity_table_medicineColumn => 'Medicine';

  @override
  String get drugActivity_table_quantityColumn => 'Quantity';

  @override
  String get drugActivity_table_movementColumn => 'Movement';

  @override
  String get drugActivity_header_time => 'TIME';

  @override
  String get drugActivity_header_patient => 'PATIENT';

  @override
  String get drugActivity_header_medicine => 'DRUG';

  @override
  String get drugActivity_header_dose => 'DOSE';

  @override
  String get drugActivity_header_status => 'STATUS';

  @override
  String get drugActivity_header_actor => 'PERFORMED BY';

  @override
  String get drugActivity_tab_all => 'All';

  @override
  String get drugActivity_tab_applied => 'Applied';

  @override
  String get drugActivity_tab_return => 'Return';

  @override
  String get drugActivity_tab_waste => 'Waste / Disposal';

  @override
  String get drugActivity_detail_date => 'Date';

  @override
  String get drugActivity_detail_dose => 'Dose';

  @override
  String get drugActivity_detail_orderTime => 'Order time';

  @override
  String get drugActivity_detail_doctor => 'Doctor';

  @override
  String get drugActivity_detail_service => 'Service';

  @override
  String get drugActivity_detail_performedBy => 'Performed by';

  @override
  String get drugActivity_detail_returnRequestedBy => 'Return requested by';

  @override
  String get drugActivity_detail_returnApprovedBy => 'Return approved by';

  @override
  String get common_todayLabel => 'Today';

  @override
  String get rfid_notConnectedError => 'RFID reader is not connected';

  @override
  String rfid_inventoryStartFailedError(String detail) {
    return 'Failed to start RFID inventory: $detail';
  }

  @override
  String rfid_inventoryStreamError(String detail) {
    return 'RFID inventory stream error: $detail';
  }

  @override
  String get mobileDrawer_cabinConnectionErrorMessage =>
      'Unable to communicate with the cabinet. Please try again or contact authorized personnel.';

  @override
  String get settingsView_title => 'Settings';

  @override
  String get settingsPage_subtitle => 'Settings for this station';

  @override
  String get settingsPage_languageHint => 'Interface language. The change applies immediately.';

  @override
  String get settingsPage_debugDescription => 'Tools for development and field diagnostics. These settings do not affect cabinet operations.';

  @override
  String get settingsPage_passwordSuccessHint => 'Use your new password next time you sign in.';

  @override
  String get settingsPage_noticeClearsHint => 'This notice clears when you edit the form.';

  @override
  String get settingsPage_fingerprintDescription => 'Your enrolled fingers. Enrolling a new finger opens a 3-step wizard (password → consent → scan).';

  @override
  String get settingsPage_fingerDeleteTitle => 'Delete fingerprint?';

  @override
  String settingsPage_fingerDeleteMessage(String finger) {
    return 'The $finger record will be deleted. You will not be able to sign in with this finger.';
  }

  @override
  String get settingsPage_fingerEnrollButton => 'Enroll new finger';

  @override
  String get settingsPage_fingerSaved => 'Saved';

  @override
  String settingsPage_fingerSavedOn(String date) {
    return 'Saved $date';
  }

  @override
  String get settingsPage_printerDescription => 'Connected printer → test receipt → save. The test receipt is printed with the unsaved settings in the form.';

  @override
  String get settingsPage_saved => 'Saved';

  @override
  String get settingsPage_notSaved => 'Not saved';

  @override
  String get settingsPage_stepSelect => 'Select printer';

  @override
  String get settingsPage_stepTest => 'Test receipt';

  @override
  String get settingsPage_stepSave => 'Save';

  @override
  String get settingsPage_usbPrinters => 'Connected USB printers';

  @override
  String get settingsPage_serialPorts => 'Serial ports';

  @override
  String get settingsPage_windowsPrinters => 'Windows printers';

  @override
  String get settingsPage_connectionCom => 'COM';

  @override
  String get settingsPage_comHint => 'The cabinet\'s own COM port is not listed.';

  @override
  String get settingsPage_selected => 'Selected';

  @override
  String get settingsPage_advanced => 'Advanced';

  @override
  String get settingsPage_receiptPreview => 'Test receipt preview';

  @override
  String get settingsPage_testOkHint => 'If the receipt printed correctly, save.';

  @override
  String get settingsPage_testAgain => 'Print test receipt again';

  @override
  String get settingsPage_saveAfterTest => 'Receipt is fine, save';

  @override
  String get settingsView_subtitle => 'SYSTEM CONFIGURATION';

  @override
  String get settingsView_generalNav => 'General';

  @override
  String get settingsView_appearanceNav => 'Appearance';

  @override
  String get settingsView_cabinNav => 'Cabinet Settings';

  @override
  String get settingsView_prescriptionNav => 'Prescription Settings';

  @override
  String get settingsView_developerNav => 'Developer';

  @override
  String get settingsView_debugNav => 'Debug';

  @override
  String get settingsView_sectionComingSoon => 'Content for this section is coming soon.';

  @override
  String get settingsMgr_sectionHint => 'Each parameter is saved separately. Below it you can see what it does and which screen it affects.';

  @override
  String get settingsMgr_saved => 'Saved';

  @override
  String get settingsMgr_notConnected => 'Not connected';

  @override
  String get settingsMgr_revert => 'Revert';

  @override
  String get settingsMgr_unsavedTitle => 'Unsaved changes';

  @override
  String get settingsMgr_unsavedMessage => 'Some parameters are not saved. If you close, the changes will be lost.';

  @override
  String get settingsMgr_discardAndClose => 'Close without saving';

  @override
  String get settingsMgr_collectOrderTimeDesc => 'In client intake, orders within this time from now are listed.';

  @override
  String get settingsMgr_collectOrderTimeAffects => 'Client · Drug intake list';

  @override
  String get settingsMgr_wasteTimeDesc => 'A dispensed drug can be wasted/destroyed within this time.';

  @override
  String get settingsMgr_wasteTimeAffects => 'Client · Waste / Destruction';

  @override
  String get settingsMgr_wasteOrderDesc => 'If on, the order can be taken again after waste.';

  @override
  String get settingsMgr_wasteOrderAffects => 'Client · Drug intake';

  @override
  String get settingsMgr_accessDurationDesc => 'Not used by any screen today.';

  @override
  String get settingsMgr_perCellMiadLabel => 'Separate expiry date per compartment in unit-dose drawers';

  @override
  String get settingsMgr_perCellMiadDesc => 'If on, a separate expiry date is entered for each compartment during refill of unit-dose drawers.';

  @override
  String get settingsMgr_perCellMiadAffects => 'Client · Refill';

  @override
  String get settingsMgr_managerCardDesc => 'If on, a password is also required when signing in with a manager card.';

  @override
  String get settingsMgr_managerCardAffects => 'Client · Card sign-in';

  @override
  String get settingsMgr_languageLabel => 'Language';

  @override
  String get settingsMgr_languageDesc => 'Manager interface language. Affects only this computer and applies immediately.';

  @override
  String get settingsMgr_languageAffects => 'Manager · all screens';

  @override
  String get census_mode_allCabin => 'Whole Cabinet';

  @override
  String get census_mode_byDrawer => 'By Drawer';

  @override
  String get census_mode_byMedicine => 'By Medicine';

  @override
  String get census_hint_noMedicines => 'No medicines found to count';

  @override
  String census_label_queueProgress(Object current, Object total) {
    return '$current / $total drawers';
  }

  @override
  String get census_action_stop => 'Stop';

  @override
  String get census_stop_confirmTitle => 'Are you sure you want to stop the census?';

  @override
  String get census_stop_confirmMessage =>
      'The census process will be stopped; counts completed so far will remain saved.';

  @override
  String get census_stop_confirmYes => 'Yes, Stop';

  @override
  String get census_status_waitingPullTitle => 'Waiting for drawer';

  @override
  String get census_status_waitingPullBody => 'Please pull the drawer';

  @override
  String get census_status_openingLidTitle => 'Opening cell';

  @override
  String get census_status_openingLidBody => 'Please wait, the cell is opening';

  @override
  String get census_status_openingTitle => 'Opening drawer';

  @override
  String get census_status_openingBody => 'Please wait, the drawer is opening';

  @override
  String get census_action_nextCell => 'Next Cell';

  @override
  String get census_action_completeCensus => 'Complete Census';

  @override
  String get census_error_queueTitle => 'An error occurred during the census';

  @override
  String get census_error_queueMessage =>
      'You can remove the medicines from the drawer and continue, or end the process here.';

  @override
  String get census_error_continueNext => 'Continue';

  @override
  String get census_error_endProcess => 'End';

  @override
  String get census_label_countQty => 'Count';

  @override
  String get intake_screenTitle => 'Medication Intake';

  @override
  String get intake_phase_patientLabel => 'Patient Selection';

  @override
  String get intake_phase_medicineLabel => 'Medication Selection';

  @override
  String get intake_phase_executingLabel => 'Intake Process';

  @override
  String patientPicker_roomLabel(String room) {
    return 'Room $room';
  }

  @override
  String patientPicker_bedLabel(String bed) {
    return 'Bed $bed';
  }

  @override
  String intake_label_countFieldLabelIndexed(String unit, int index) {
    return 'Count $index ($unit)';
  }

  @override
  String get patientListPanel_filter_patientStatusLabel => 'Patient Status';

  @override
  String get patientListPanel_filter_orderStatusLabel => 'Order Status';

  @override
  String get patientListPanel_filter_dialogTitle => 'Filters';

  @override
  String get masterDrawer_status_devicePreparingTitle => 'Preparing';

  @override
  String get masterDrawer_status_lockOpeningTitle => 'Unlocking';

  @override
  String get masterDrawer_status_waitingPullTitle => 'Please Pull the Drawer';

  @override
  String get masterDrawer_status_openingLidTitle => 'Opening Compartment Lid';

  @override
  String get masterDrawer_status_waitingCloseTitle => 'Please Close the Drawer';

  @override
  String get masterDrawer_status_failedTitle => 'A Problem Occurred';

  @override
  String get masterDrawer_status_openingTitle => 'Opening Drawer';

  @override
  String get masterDrawer_stop_waitingCloseTitle => 'Please Close the Open Drawer';

  @override
  String get masterDrawer_stop_waitingCloseSubtitle =>
      'Please close the open drawer. The process will stop once it is closed.';

  @override
  String intake_label_queueProgress(int done, int total) {
    return 'Drawer $done of $total';
  }

  @override
  String get intake_action_stop => 'Stop';

  @override
  String get intake_stop_confirmTitle => 'Stop Intake?';

  @override
  String get intake_stop_confirmMessage =>
      'The current intake process will be stopped. Completed drawers will be preserved.';

  @override
  String get intake_stop_confirmYes => 'Yes, Stop';

  @override
  String intake_hint_mergedFromMultiplePrescriptions(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Combined from $countString prescriptions',
      one: 'Combined from $countString prescription',
    );
    return '$_temp0';
  }

  @override
  String get refund_hint_searchMedicine => 'Search medicine';

  @override
  String get refund_hint_selectPatientFirst => 'Select a patient first';

  @override
  String get refund_hint_noMedicineFound => 'No refundable medicine found';

  @override
  String get refund_action_nextCell => 'Next Cell';

  @override
  String get refund_action_completeRefund => 'Complete Refund';

  @override
  String get refund_action_stop => 'Stop';

  @override
  String get refund_action_stopConfirmTitle => 'Stop Refund?';

  @override
  String get refund_action_stopConfirmMessage =>
      'Completed refunds will be kept, remaining drawers will not be processed.';

  @override
  String get refund_action_stopConfirmYes => 'Yes, Stop';

  @override
  String get refund_field_maxAmount => 'Max. Refundable';

  @override
  String get refund_field_returnNote => 'Return Note';

  @override
  String get refund_status_checking => 'Checking...';

  @override
  String get refund_status_ready => 'Ready';

  @override
  String get refund_status_checkFailed => 'Check failed';

  @override
  String get refund_error_queueTitle => 'Refund Error';

  @override
  String get refund_error_continueNext => 'Continue with Next';

  @override
  String get refund_error_endProcess => 'End Process';

  @override
  String get refund_error_amountZero => 'Refund quantity cannot be 0';

  @override
  String get refund_error_amountExceedsMax => 'Refund amount cannot exceed the received amount';

  @override
  String refund_label_progress(int done, int total) {
    return '$done / $total drawers';
  }

  @override
  String get waste_hint_searchMedicine => 'Search medicine';

  @override
  String get waste_hint_selectPatientFirst => 'Select a patient to continue';

  @override
  String get waste_hint_noMedicineFound => 'No disposable medicine found';

  @override
  String waste_label_availableAmount(String amount) {
    return 'Available amount: $amount';
  }

  @override
  String get waste_error_amountZero => 'Quantity cannot be 0.';

  @override
  String get waste_error_wastageAmountExceeded => 'The quantity to be wasted cannot exceed the intake quantity.';

  @override
  String get waste_error_destructionAmountExceeded => 'The quantity to be destroyed cannot exceed the intake quantity.';

  @override
  String get waste_success_operationCompleted => 'Waste/destruction operation successful.';

  @override
  String get witnessDialog_title => 'Witness Verification';

  @override
  String get witnessDialog_usernameLabel => 'Username';

  @override
  String get witnessDialog_usernameRequired => 'Username is required';

  @override
  String get witnessDialog_passwordLabel => 'Password';

  @override
  String get witnessDialog_passwordRequired => 'Password is required';

  @override
  String get witnessDialog_confirmButton => 'Confirm';

  @override
  String get witnessDialog_anyoneInfo => 'Any user may act as a witness for this item.';

  @override
  String witnessDialog_authorizedWitnesses(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString authorized witnesses',
      one: '$countString authorized witness',
    );
    return '$_temp0';
  }

  @override
  String get witnessDialog_error_selfWitness => 'You cannot witness your own operation.';

  @override
  String witnessDialog_success_confirmed(String witnessName) {
    return '$witnessName confirmed as witness.';
  }

  @override
  String witnessDialog_assignedLabel(String witnessName) {
    return 'Witness: $witnessName';
  }

  @override
  String get witnessDialog_requiredHint => 'Witness confirmation required';

  @override
  String witnessDialog_autoAssigned(String witnessName) {
    return '$witnessName was automatically assigned as witness for this item.';
  }

  @override
  String get unload_hint_searchMedicine => 'Search medicine or barcode';

  @override
  String get unload_hint_noMedicineFound => 'No medicine found';

  @override
  String get unload_action_stop => 'Stop';

  @override
  String get unload_action_nextCell => 'Next Cell';

  @override
  String get unload_action_completeUnloading => 'Complete Unloading';

  @override
  String get unload_stop_confirmTitle => 'Stop Unloading?';

  @override
  String get unload_stop_confirmMessage =>
      'The remaining drawers in the queue will not be unloaded. Are you sure you want to stop?';

  @override
  String get unload_stop_confirmYes => 'Yes, Stop';

  @override
  String get unload_error_queueTitle => 'Unload Error';

  @override
  String get unload_error_continueNext => 'Continue to Next Drawer';

  @override
  String get unload_error_endProcess => 'End Process';

  @override
  String unload_label_queueProgress(int done, int total) {
    return 'Drawer $done of $total';
  }

  @override
  String get unload_label_countQty => 'Count';

  @override
  String get unload_label_unloadQty => 'Unload Qty';

  @override
  String get refund_label_quantity => 'Quantity';

  @override
  String destruction_label_queueProgress(int current, int total) {
    return '$current of $total';
  }

  @override
  String get destruction_action_stop => 'Stop';

  @override
  String get destruction_stop_confirmTitle => 'Stop destruction?';

  @override
  String get destruction_stop_confirmMessage =>
      'The destruction process will be stopped. Items already processed will be kept.';

  @override
  String get destruction_stop_confirmYes => 'Yes, stop';

  @override
  String get destruction_label_quantity => 'Destroy Qty';

  @override
  String get destruction_action_nextCell => 'Next cell';

  @override
  String get destruction_action_completeDestruction => 'Complete destruction';

  @override
  String get waste_hint_notAuthorized => 'You are not authorized to destroy this medicine';

  @override
  String get intake_action_checkEquivalent => 'Check Equivalent';

  @override
  String get intake_hint_noEquivalentFound => 'No equivalent medicine found';

  @override
  String get intake_label_equivalentOptions => 'Available equivalents';

  @override
  String get intake_hint_searchingOtherStations => 'Searching other cabins...';

  @override
  String get intake_hint_noStockAnywhere => 'This medicine was not found in any cabin';

  @override
  String get intake_label_otherStationOptions => 'Available in other cabins';

  @override
  String get intake_action_redirect => 'Redirect';

  @override
  String intake_hint_redirectedTo(String stationName) {
    return 'Redirected to $stationName cabin';
  }

  @override
  String get intake_status_redirected => 'Redirected';

  @override
  String get intake_tab_prescriptions => 'Prescriptions';

  @override
  String get intake_tab_redirectedOrders => 'Redirected Orders';

  @override
  String get intake_hint_noRedirectedOrders => 'No redirected orders';

  @override
  String intake_status_redirectedFrom(String stationName) {
    return 'Redirected from $stationName';
  }

  @override
  String intake_label_redirectedBy(String userName) {
    return 'Redirected by $userName';
  }

  @override
  String get refund_action_completeDirect => 'Return';

  @override
  String get refund_success_dialogTitle => 'Return Completed';

  @override
  String get refund_success_toPharmacyMessage =>
      'The return has been completed. Please hand the medicine to the pharmacist.';

  @override
  String get refund_success_toReturnBoxMessage =>
      'The return has been completed. Please place the medicine in the return box.';

  @override
  String get refund_error_amountExceeded => 'The quantity to be refunded cannot exceed the intake quantity';

  @override
  String get refund_error_genericCheckFailed => 'An error occurred. Please try again later.';

  @override
  String get refund_error_returnDrawerNotDefined =>
      'The return drawer is not defined. Please define it in the Cabinet Design screen.';

  @override
  String get refund_error_completeFailed => 'An error occurred during the return.';

  @override
  String get cabin_returnDrawerName => 'Return Drawer';

  @override
  String get cabin_returnDrawerView => 'Return Box';

  @override
  String get cabin_returnDrawerViewTitle => 'This drawer is designated as the return box';

  @override
  String get cabin_returnDrawerViewSubtitle => 'Medicine assignment/refill is not available for this drawer';

  @override
  String get cabinDesign_dialogTitle => 'Cabin Design';

  @override
  String get cabinDesign_pageSubtitle => 'Cabin layout, drawer order and camera';

  @override
  String cabinDesign_frontViewTitle(String cabin) {
    return '$cabin · front view';
  }

  @override
  String get cabinDesign_frontViewHint => 'Tap a drawer to see its properties';

  @override
  String get cabinDesign_drawerPropsTitle => 'Drawer properties';

  @override
  String get cabinDesign_saveDesignButton => 'Save design';

  @override
  String get cabinDesign_stationCabinsTitle => 'Station cabins';

  @override
  String get cabinDesign_newCabinShort => 'New cabin';

  @override
  String get cabinDesign_syncBadge => 'SYNCED';

  @override
  String get cabinDesign_basicSettings_sectionTitle => 'Basic Settings';

  @override
  String get cabinDesign_basicSettings_nameLabel => 'Cabin Name';

  @override
  String get cabinDesign_basicSettings_stationLabel => 'Station';

  @override
  String get cabinDesign_basicSettings_comPortLabel => 'COM Port';

  @override
  String get cabinDesign_basicSettings_dvrIpLabel => 'DVR IP';

  @override
  String get cabinDesign_detail_sectionTitle => 'Drawer Detail';

  @override
  String get cabinDesign_detail_typeLabel => 'Type';

  @override
  String cabinDesign_detail_typeKubik(int rows, int cols) {
    return 'Cubic $rows×$cols';
  }

  @override
  String get cabinDesign_detail_cellCountLabel => 'Cell Count';

  @override
  String get cabinDesign_detail_addressLabel => 'Address';

  @override
  String get cabinDesign_detail_configLabel => 'Configuration';

  @override
  String get cabinDesign_returnDrawer_toggleLabel => 'Return drawer';

  @override
  String get cabinDesign_returnDrawer_toggleHint => 'This drawer will be reserved for return operations';

  @override
  String cabinDesign_returnDrawer_currentInfo(String address) {
    return 'Only one return drawer can be designated per cabinet. Currently: $address';
  }

  @override
  String get cabinDesign_returnDrawer_noneInfo =>
      'Only one return drawer can be designated per cabinet. None designated yet.';

  @override
  String get cabinDesign_position_sectionTitle => 'Drawer Position';

  @override
  String get cabinDesign_position_swapHint =>
      'Swaps this drawer with another unit-dose or cubic drawer in the cabinet. Assignments and stock move with the drawer.';

  @override
  String get cabinDesign_position_swapButton => 'Swap Position';

  @override
  String get cabinDesign_position_resetButton => 'Undo Order Change';

  @override
  String cabinDesign_position_selectTargetBanner(String address) {
    return 'Select the drawer to swap with drawer $address on the cabinet visual.';
  }

  @override
  String get cabinDesign_position_pendingInfo =>
      'Drawer order changed. Save after physically swapping the drawers; the cabinet is scanned to verify before saving.';

  @override
  String get cabinDesign_position_connectionPendingInfo =>
      'Drawer positions can\'t be swapped while a connection change is unsaved.';

  @override
  String get cabinDesign_position_layoutMismatchError =>
      'Drawers found in the scan don\'t match the saved design (missing or extra drawers). The swap was not saved.';

  @override
  String cabinDesign_position_notSwappedError(String addresses) {
    return 'The expected drawer was not found at addresses $addresses. Physically swap the drawers, then save again.';
  }

  @override
  String get cabinDesign_position_sameTypeConfirmTitle => 'Drawers of the Same Type';

  @override
  String cabinDesign_position_sameTypeConfirmMessage(String addresses) {
    return 'The drawers at addresses $addresses are the same type, so the swap can\'t be verified by scanning. Confirm only if you have physically swapped them; otherwise the wrong drawer will open during operations.';
  }

  @override
  String get cabinDesign_position_sameTypeConfirmButton => 'I Swapped Them, Save';

  @override
  String get cabinDesign_replace_scanButton => 'Scan Cabinet';

  @override
  String get cabinDesign_replace_sectionTitle => 'Drawer Replacement';

  @override
  String cabinDesign_replace_changeItem(String address, String oldType, String newType) {
    return '$address · $oldType → $newType';
  }

  @override
  String cabinDesign_replace_blockerWithStock(String medicineName, String quantity) {
    return '$medicineName · stock: $quantity';
  }

  @override
  String cabinDesign_replace_blockerAssignmentOnly(String medicineName) {
    return '$medicineName · no stock (assigned)';
  }

  @override
  String get cabinDesign_replace_blockedInfo =>
      'The replaced drawer still has assignments or stock. Unload the drawer and delete its assignments, then scan the cabinet again.';

  @override
  String get cabinDesign_replace_readyInfo => 'The new drawer will be applied to the cabinet design when you save.';

  @override
  String get cabinDesign_replace_noChangeInfo => 'Scan complete; no drawer change was found.';

  @override
  String get cabinDesign_replace_addressMismatchError =>
      'The number or addresses of drawers changed in the scan. Only replacing a drawer type at the same address is supported.';

  @override
  String get cabinDesign_replace_serumError =>
      'The serum cabinet can\'t be replaced; drawer replacement is only for unit-dose and cubic drawers.';

  @override
  String get cabinDesign_replace_scanChangedError =>
      'The scan before saving differs from the previous scan result. Please scan the cabinet again.';

  @override
  String get cabinDesign_replace_blockedSaveError =>
      'Assignments or stock were found in the replaced drawer. Unload the drawer and delete its assignments, then scan again.';

  @override
  String get cabinDesign_mobile_layoutSectionTitle => 'Row / Cell Layout';

  @override
  String get cabinDesign_mobile_rowCountLabel => 'Row Count';

  @override
  String get cabinDesign_mobile_statusLabel => 'Status';

  @override
  String get cabinDesign_mobile_changedBadge => 'CHANGED';

  @override
  String get cabinDesign_mobile_resetButton => 'Undo';

  @override
  String get cabinDesign_mobile_layoutInfo =>
      'If a drawer whose layout changes or that is removed has bed assignments, the layout cannot be saved; remove those assignments first.';

  @override
  String get cabinDesign_mobile_invalidLayoutError =>
      'Invalid cabinet layout: 1–5 drawers, each drawer with 1–8 rows and each row with 1–8 cells.';

  @override
  String cabinDesign_mobile_blockedSaveError(String details) {
    return 'Drawers whose layout changes or that are removed have bed assignments ($details). Remove these assignments first, then save again.';
  }

  @override
  String get cabinDesign_mobile_drawerCountLabel => 'Drawer Count';

  @override
  String get cabinDesign_mobile_drawerCountHint => 'Up to 5 drawers. Drawers are added and removed at the bottom.';

  @override
  String get cabinDesign_mobile_newBadge => 'NEW';

  @override
  String cabinDesign_mobile_removedInfo(int count) {
    return 'The last $count drawer(s) will be removed when you save.';
  }

  @override
  String get cabinDesign_serum_sectionTitle => 'Internal Layout';

  @override
  String get cabinDesign_serum_manualBadge => 'MANUAL SETUP';

  @override
  String get cabinDesign_serum_infoBanner =>
      'The internal layout of a serum cabinet is not read from the card; define its drawers and equipment placement here.';

  @override
  String get cabinDesign_serum_equipmentLayoutTitle => 'Equipment Layout';

  @override
  String cabinDesign_serum_drawerBadge(int index) {
    return 'S-0$index';
  }

  @override
  String get cabinDesign_serum_topViewLabel => 'Top View';

  @override
  String cabinDesign_serum_shelfCardTitle(int index) {
    return 'Shelf $index';
  }

  @override
  String cabinDesign_serum_shelfCardSummary(int used, int total, int count) {
    return '$used/$total slots • $count trays';
  }

  @override
  String get cabinDesign_serum_lockToggleLabel => 'Electromagnetic Lock';

  @override
  String get cabinDesign_serum_takeGiveToggleLabel => 'Take-Give Button Active?';

  @override
  String get cabinDesign_serum_takeGiveRequiresLockHint => 'Available only on shelves with an electromagnetic lock.';

  @override
  String get cabinDesign_serum_addSmallButton => 'Small';

  @override
  String get cabinDesign_serum_addMediumButton => 'Medium';

  @override
  String get cabinDesign_serum_addLargeButton => 'Large';

  @override
  String get cabinDesign_serum_traySizeSmallLabel => 'Small';

  @override
  String get cabinDesign_serum_traySizeMediumLabel => 'Medium';

  @override
  String get cabinDesign_serum_traySizeLargeLabel => 'Large';

  @override
  String get cabinDesign_serum_traySizeOpenShelfLabel => 'Open Shelf';

  @override
  String get cabinDesign_serum_shelfTypeLabel => 'Shelf Type';

  @override
  String get cabinDesign_serum_shelfTypeTraysOption => 'Tray Shelf';

  @override
  String get cabinDesign_serum_shelfTypeOpenOption => 'Open Shelf';

  @override
  String get cabinDesign_serum_openShelfInfo =>
      'An open shelf has no trays; several different medicines can be assigned to it. The electromagnetic lock and Take-Give are not used.';

  @override
  String cabinDesign_serum_trayListItemLabel(int index, String sizeLabel) {
    return '$index. Tray • $sizeLabel';
  }

  @override
  String cabinDesign_serum_areaUsedLabel(int used, int total) {
    return '$used/$total slots used';
  }

  @override
  String cabinDesign_serum_invalidLayoutError(String orderNos) {
    return 'The saved shelf layout of this serum cabinet is invalid (shelf numbers: $orderNos). It can\'t be edited until it is corrected; please contact your system administrator.';
  }

  @override
  String cabinDesign_serum_incompleteLayoutError(int saved, int total) {
    return 'The saved layout of this serum cabinet is incomplete: $saved of $total shelves are registered. It can\'t be edited until it is completed; please contact your system administrator.';
  }

  @override
  String get cabinDesign_serum_capacityFullWarning => 'Shelf is full, no more trays can be added';

  @override
  String get cabinDesign_serum_leftLabel => 'Left';

  @override
  String get cabinDesign_serum_rightLabel => 'Right';

  @override
  String get cabinDesign_noSelectionHint => 'Select a drawer to see its details.';

  @override
  String get cabinDesign_scanButton => 'Scan Device';

  @override
  String get cabinDesign_saveButton => 'Save Design';

  @override
  String get cabinDesign_returnBadge => 'RETURN';

  @override
  String get cabin_returnBoxLabel => 'RETURN BOX';

  @override
  String get unload_segment_returnDrawer => 'Return Drawer';

  @override
  String get unload_segment_returnBox => 'Return Box';

  @override
  String get unload_hint_noDrawerMedicineFound => 'No medicines found in the return drawer';

  @override
  String get unload_hint_noBoxMedicineFound => 'No medicines found in the return box';

  @override
  String get unload_fieldReturnedBy => 'Returned By';

  @override
  String unload_label_hospitalization(String patient) {
    return 'Admission: $patient';
  }

  @override
  String get unload_column_quantity => 'Quantity';

  @override
  String get unload_column_returnDate => 'Returned at';

  @override
  String get unload_column_status => 'Status';

  @override
  String get unload_status_taken => 'Taken';

  @override
  String get unload_status_inBox => 'In box';

  @override
  String get unload_status_inDrawer => 'In drawer';

  @override
  String unload_label_takenCount(String taken, String total) {
    return '$taken / $total items';
  }

  @override
  String get unload_label_takenSuffix => 'taken';

  @override
  String get unload_action_startDrawerUnload => 'Start Drawer Unload';

  @override
  String get unload_action_completeBoxUnload => 'Complete Box Unload';

  @override
  String get unload_label_drawerInProgress => 'Return Drawer Unload In Progress';

  @override
  String get unload_action_stopConfirmTitle => 'Stop Drawer Unload?';

  @override
  String get unload_action_stopConfirmMessage =>
      'The drawer will close and the unload will not be completed. Do you want to continue?';

  @override
  String get unload_action_stopConfirmYes => 'Yes, Stop';

  @override
  String get unload_action_completeDrawerUnload => 'Complete Drawer Unload';

  @override
  String get masterDrawer_error_managerNotFound => 'Management card not found. Check the cabin connection.';

  @override
  String get masterDrawer_error_managerConnectFailed =>
      'Could not connect to the cabin. Check the connection and try again.';

  @override
  String get masterDrawer_error_lockOpenFailed => 'The drawer lock could not be opened. Check the hardware.';

  @override
  String get masterDrawer_error_lidOpenFailed => 'The lid could not be opened. Make sure the drawer is fully open.';

  @override
  String get masterDrawer_error_lockOpenTimeout =>
      'The drawer did not fully open in time. Please pull the drawer all the way out.';

  @override
  String get masterDrawer_error_sensorCommunicationLost =>
      'Communication with the hardware was lost. Check the connection and try again.';

  @override
  String get masterDrawer_error_unexpectedlyClosed =>
      'The drawer was closed unexpectedly while still in use. Please reopen and try again.';

  @override
  String get masterDrawer_error_trayUnlockFailed => 'The tray lock could not be released.';

  @override
  String get masterDrawer_error_trayBusy =>
      'Another tray on this shelf is pulled out. Push it back first, then try again.';

  @override
  String get masterDrawer_error_traySensorLost => 'The tray status cannot be read.';

  @override
  String get masterDrawer_tray_openingTitle => 'Unlocking Tray';

  @override
  String get masterDrawer_tray_openingSubtitle => 'Please wait, the tray lock is being released.';

  @override
  String get masterDrawer_tray_waitingCloseTitle => 'Push the tray back in';

  @override
  String get masterDrawer_tray_waitingCloseSubtitle => 'Once the tray is pushed back, the next tray is unlocked.';

  @override
  String get masterDrawer_status_completingTitle => 'Completing Your Operation';

  @override
  String get masterDrawer_status_completingSubtitle => 'Please wait';

  @override
  String get cabinDesign_cabinList_sectionTitle => 'Defined Cabinets';

  @override
  String cabinDesign_cabinList_countBadge(int count) {
    return '$count Cabinets';
  }

  @override
  String get cabinDesign_cabinList_addCabinButton => 'Define New Cabinet';

  @override
  String get cabinDesign_cabinList_noPortLabel => 'No Port';

  @override
  String get cabinDesign_cabinList_passiveBadge => 'Inactive';

  @override
  String get cabinDesign_newCabin_addressLabel => 'Address';

  @override
  String get cabinDesign_newCabin_noAddressAvailableWarning =>
      'No address left to assign in this station (all 15 addresses B-P are in use).';

  @override
  String get cabinDesign_newCabin_saveAndScanButton => 'Save & Scan';

  @override
  String get cabinDesign_newCabin_invalidAddressError => 'The selected address is invalid.';

  @override
  String get cabinDesign_basicSettings_rescanButton => 'Rescan';

  @override
  String get cabinDesign_basicSettings_deactivateButton => 'Deactivate';

  @override
  String get cabinDesign_basicSettings_activateButton => 'Activate';

  @override
  String get cabinDesign_basicSettings_editButton => 'Edit';

  @override
  String get cabinDesign_editCabin_title => 'Edit Cabinet';

  @override
  String get cabinDesign_editCabin_addressLockedHint =>
      'The main cabinet\'s address is always A and cannot be changed.';

  @override
  String get cabinDesign_editCabin_comPortLockedHint =>
      'Additional cabinets share the main cabinet\'s line (COM port); it cannot be changed.';

  @override
  String get cabinDesign_editCabin_verifyInfo =>
      'If the address, COM port or type changes, the cabinet is scanned on the new connection before saving.';

  @override
  String get cabinDesign_editCabin_pendingChangesHint => 'Save or discard pending changes before editing.';

  @override
  String get cabinSelection_screenTitle => 'Select Cabinet';

  @override
  String get cabinSelection_continueButton => 'Continue';

  @override
  String get cabinSelection_dataUnavailableLabel => 'No Data';

  @override
  String get cabinOperation_changeCabinButton => 'Select Cabinet';

  @override
  String cabinOperation_serumShelfLabel(int index) {
    return 'Shelf $index';
  }

  @override
  String get cabinOperation_serumShelfNoTrays => 'No trays defined';

  @override
  String cabinOperation_openShelfTitle(int shelfNo) {
    return 'Open Shelf · Shelf $shelfNo';
  }

  @override
  String cabinOperation_openShelfMedicineCount(int count) {
    return '$count medicines';
  }

  @override
  String get cabinOperation_openShelfEmpty => 'No medicine has been assigned to this shelf yet.';

  @override
  String cabinOperation_serumTrayTitle(int shelfNo, int stepNo) {
    return 'Shelf $shelfNo · A-$stepNo';
  }

  @override
  String get cabinOperation_serumTrayEmpty => 'No medicine has been assigned to this tray yet.';

  @override
  String get cabinOperation_openShelfAddMedicine => 'Add Medicine';

  @override
  String get cabinOperation_openShelfDeleteNotSupported =>
      'This open shelf holds other medicines too; a single medicine\'s assignment cannot be deleted for now.';

  @override
  String get assignment_idle_kicker => 'CABINET CONFIGURATION';

  @override
  String get assignment_idle_title => 'Drug Assignment';

  @override
  String get assignment_idle_description =>
      'Tap a cell on the cabinet to the left; choose a drug from the list for that cell and enter minimum, critical, and maximum quantities. Tap a filled cell to edit its existing assignment.';

  @override
  String get assignment_idle_tableTitle => 'Current Assignments';

  @override
  String get assignment_idle_columnLocation => 'Location';

  @override
  String get assignment_idle_columnDrug => 'Drug';

  @override
  String get assignment_columnCell => 'Cell';

  @override
  String get assignment_columnThresholds => 'Min / Crit / Max';

  @override
  String get assignment_legendAssigned => 'Assigned';

  @override
  String get assignment_legendSelected => 'Selected';

  @override
  String get assignment_legendEmpty => 'Unassigned';

  @override
  String get assignment_legendFaulty => 'Faulty';

  @override
  String get assignment_idle_columnMin => 'Min';

  @override
  String get assignment_idle_columnCritical => 'Critical';

  @override
  String get assignment_idle_columnMax => 'Max';

  @override
  String get assignment_idle_editLink => 'Edit';

  @override
  String assignment_idle_locationLabel(String drawer, int cell) {
    return 'Drawer $drawer — Cell $cell';
  }

  @override
  String assignment_idle_serumLocationLabel(int shelf, int tray) {
    return 'Serum — Shelf $shelf, T-$tray';
  }

  @override
  String get assignment_edit_title => 'Edit Assignment';

  @override
  String get assignment_edit_cancelButton => 'Cancel';

  @override
  String get assignment_edit_selectDrugStep => '1 — Select Drug';

  @override
  String get assignment_edit_quantityStep => '2 — Enter Quantities';

  @override
  String get assignment_edit_searchHint => 'Search drug name...';

  @override
  String get assignment_edit_inCabinBadge => 'In Cabinet';

  @override
  String get assignment_edit_minQuantityLabel => 'Minimum Quantity';

  @override
  String get assignment_edit_minQuantityHint => 'Orders are suggested below this level';

  @override
  String get assignment_edit_criticalQuantityLabel => 'Critical Quantity';

  @override
  String get assignment_edit_criticalQuantityHint => 'A critical alert is raised at this level';

  @override
  String get assignment_edit_maxQuantityLabel => 'Maximum Quantity';

  @override
  String get assignment_edit_maxQuantityHint => 'The most the cell can hold';

  @override
  String get assignment_edit_quantityMissingError => 'Enter min, critical and max quantities';

  @override
  String get assignment_edit_minNotPositiveError => 'Min must be greater than 0';

  @override
  String get assignment_edit_maxBelowMinError => 'Max cannot be less than min';

  @override
  String get assignment_edit_criticalOutOfRangeError => 'Critical must be between min and max';

  @override
  String get assignment_edit_removeLink => 'Remove Assignment';

  @override
  String get assignment_edit_saveButton => 'Save Changes';

  @override
  String get assignment_edit_titleNew => 'New assignment';

  @override
  String get assignment_edit_titleEdit => 'Edit assignment';

  @override
  String get assignment_edit_assignedCell => 'Assigned cell';

  @override
  String get assignment_edit_unassignedCell => 'Unassigned cell';

  @override
  String assignment_edit_resultCount(String count) {
    return '$count results';
  }

  @override
  String get assignment_edit_previousPage => 'Previous';

  @override
  String get assignment_edit_nextPage => 'Next';

  @override
  String assignment_edit_pageIndicator(int current, int total) {
    return 'Page $current / $total';
  }

  @override
  String get unscannedBarcode_scan_actionLabel => 'Scan Barcode';

  @override
  String dashboard_delayMinutesLabel(int minutes) {
    return '$minutes min';
  }

  @override
  String dashboard_delayHoursMinutesLabel(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get dashboard_upcomingTreatmentsDelayedTitle => 'Delayed';

  @override
  String get dashboard_upcomingTreatmentsDueSoonTitle => 'Within 20 Minutes';

  @override
  String get dashboard_upcomingTreatmentsUpcomingTitle => '20-60 Min';

  @override
  String dashboard_upcomingTreatmentsDueInMinutesLabel(int minutes) {
    return '$minutes MIN LEFT';
  }

  @override
  String get assignment_edit_equivalentMedicinesSegment => 'Equivalent Medicines';

  @override
  String get assignment_edit_allMedicinesSegment => 'All Medicines';

  @override
  String get unapplied_showUnappliedTooltip => 'Show Unapplied';

  @override
  String get unapplied_showOverdueTooltip => 'Show Overdue';

  @override
  String get unapplied_tabUnapplied => 'Not applied';

  @override
  String get unapplied_tabOverdue => 'Overdue applications';

  @override
  String get stationStock_table_cabinNameColumn => 'Cabin Name';

  @override
  String get stationStock_table_maxQuantityColumn => 'Maximum';

  @override
  String get stationStock_table_currentQuantityColumn => 'Current';

  @override
  String get stationStock_table_reservedColumn => 'Reserved';

  @override
  String get stationStock_table_codeColumn => 'Code';

  @override
  String get stationStock_table_barcodeColumn => 'Barcode';

  @override
  String get stationStock_table_remainingColumn => 'Remaining';

  @override
  String get stationStock_table_fillingColumn => 'To Fill';

  @override
  String get stationStock_printButton => 'Print';

  @override
  String get stationStock_printHint => 'Select medicines from the list to print';

  @override
  String stationStock_printTitle(String stationName) {
    return 'Station Stock List — $stationName';
  }

  @override
  String get stationStock_print_idColumn => 'Id';

  @override
  String get stationStock_print_materialColumn => 'Material';

  @override
  String get stationStock_print_maxColumn => 'Max';

  @override
  String get stationStock_print_quantityColumn => 'Quantity';

  @override
  String get urgentPatient_intakeCompletedMessage => 'Emergency patient intake completed';

  @override
  String get urgentPatient_intakeCompletedDescription =>
      'You can close out this emergency patient from the Terminate Emergency Patient screen.';

  @override
  String get directedOrders_table_dateColumn => 'Date';

  @override
  String get directedOrders_table_patientColumn => 'Patient';

  @override
  String get directedOrders_table_materialColumn => 'Material';

  @override
  String get directedOrders_table_quantityColumn => 'Quantity';

  @override
  String get directedOrders_table_targetServiceColumn => 'Service';

  @override
  String get directedOrders_table_targetStationColumn => 'Station';

  @override
  String get directedOrders_table_sentByColumn => 'Sent By';

  @override
  String get directedOrders_table_cancelledColumn => 'Cancellation Status';

  @override
  String get directedOrders_table_cancelledYes => 'Cancelled';

  @override
  String get directedOrders_table_cancelledNo => 'Active';

  @override
  String get unscannedBarcodes_action_showScanned => 'Show Scanned Barcodes';

  @override
  String get unscannedBarcodes_action_showDeleted => 'Show Deleted Barcodes';

  @override
  String get unscannedBarcodes_action_showUnscanned => 'Show Unscanned Barcodes';

  @override
  String get unscannedBarcodes_tabUnscanned => 'Not scanned';

  @override
  String get unscannedBarcodes_tabScanned => 'Scanned';

  @override
  String get unscannedBarcodes_tabDeleted => 'Deleted';

  @override
  String get unscannedBarcodes_action_enableWarning => 'Turn Warning On';

  @override
  String get unscannedBarcodes_action_disableWarning => 'Turn Warning Off';

  @override
  String get unscannedBarcodes_table_scannedCountColumn => 'Scanned QR Codes';

  @override
  String get unscannedBarcodes_table_missingCountColumn => 'QR Codes to Scan';

  @override
  String unscannedBarcodes_scannedCountChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boxes scanned',
      one: '$count box scanned',
    );
    return '$_temp0';
  }

  @override
  String get unscannedBarcodes_table_warningColumn => 'Warning';

  @override
  String get unscannedBarcodes_status_warningOn => 'On';

  @override
  String get unscannedBarcodes_status_warningOff => 'Off';

  @override
  String unscannedBarcodes_alertTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unscanned QR codes',
      one: '$count unscanned QR code',
    );
    return '$_temp0';
  }

  @override
  String get unscannedBarcodes_alertDialogTitle => 'Unscanned QR Codes';

  @override
  String get unscannedBarcodes_alertDialogSubtitle => 'QR codes of medicines you administered were not scanned';

  @override
  String unscannedBarcodes_missingCountChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boxes not scanned',
      one: '$count box not scanned',
    );
    return '$_temp0';
  }

  @override
  String get unscannedBarcodes_scanButton => 'Scan QR Code';

  @override
  String get unscannedBarcodes_alertEmptyTitle => 'No unscanned QR codes left';

  @override
  String get unscannedBarcodes_detailTooltip => 'View Details';

  @override
  String get unscannedBarcodes_detailDialogTitle => 'QR Code Details';

  @override
  String get unscannedBarcodes_detail_orderTimeLabel => 'Order Time';

  @override
  String get unscannedBarcodes_detail_prescribedQuantityLabel => 'Prescribed Quantity';

  @override
  String get unscannedBarcodes_detail_appliedQuantityLabel => 'Applied Quantity';

  @override
  String get unscannedBarcodes_detail_applicationDateLabel => 'Application Date';

  @override
  String get unscannedBarcodes_detail_deleteDescriptionLabel => 'Deletion Reason';

  @override
  String get unscannedBarcodes_detail_orderDescriptionLabel => 'Order Note';

  @override
  String dashboard_expiringAlertTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expiring medicines',
      one: '$count expiring medicine',
    );
    return '$_temp0';
  }

  @override
  String dashboard_orderedNotLoadedAlertTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count out-of-cabin materials',
      one: '$count out-of-cabin material',
    );
    return '$_temp0';
  }

  @override
  String get dashboard_expiringAlertDialogTitle => 'Expiring Medicines';

  @override
  String get dashboard_expiringAlertDialogSubtitle => 'Cabin stocks with an approaching expiry date';

  @override
  String get dashboard_expiringAlertEmptyTitle => 'No expiring medicines left';

  @override
  String get dashboard_orderedNotLoadedAlertDialogTitle => 'Out-of-Cabin Materials';

  @override
  String get dashboard_orderedNotLoadedAlertDialogSubtitle =>
      'Ordered materials with no stock in the station\'s cabins';

  @override
  String get dashboard_orderedNotLoadedAlertEmptyTitle => 'No out-of-cabin materials left';

  @override
  String get urgentPatientTermination_listTitle => 'Emergency Patients';

  @override
  String urgentPatient_rowTitle(String id) {
    return 'Emergency patient #$id';
  }

  @override
  String get urgentPatient_recordOpen => 'Record open';

  @override
  String get urgentPatient_transferHint => 'drugs are transferred';

  @override
  String get urgentPatient_sourceEyebrow => 'SOURCE · EMERGENCY RECORD';

  @override
  String get urgentPatient_targetEyebrow => 'TARGET · ACTUAL ADMISSION';

  @override
  String get urgentPatient_targetTitle => 'Patient to match';

  @override
  String urgentPatient_openedAt(String time) {
    return 'Opened $time';
  }

  @override
  String urgentPatient_admittedAt(String time) {
    return 'Admitted $time';
  }

  @override
  String get urgentPatient_selected => 'Selected';

  @override
  String get urgentPatient_footerNote => 'Matching cannot be undone and requires confirmation. A record with taken drugs cannot be deleted.';

  @override
  String get urgentPatient_deleteRecord => 'Delete record';

  @override
  String urgentPatient_matchConfirmMessage(String code, String patient) {
    return 'Emergency record #$code will be matched to $patient and closed. This cannot be undone.';
  }

  @override
  String get urgentPatientTermination_selectHint => 'Select an emergency patient to continue';

  @override
  String get urgentPatientTermination_takenMedicinesTitle => 'Medicines Taken';

  @override
  String get urgentPatientTermination_defaultPatientLabel => 'Emergency Patient';

  @override
  String get urgentPatientTermination_openRecordChip => 'Record Open';

  @override
  String get urgentPatientTermination_serviceLabel => 'Service';

  @override
  String get urgentPatientTermination_sourceLabel => 'Emergency Record';

  @override
  String urgentPatientTermination_sourceValue(String code) {
    return 'Emergency Patient #$code';
  }

  @override
  String get urgentPatientTermination_targetLabel => 'Patient to Match';

  @override
  String get urgentPatientTermination_finalizeButton => 'Match and Finalize';

  @override
  String get urgentPatientTermination_medicineTakenChip => 'Medicine Taken';

  @override
  String get urgentPatientTermination_medicineNotTakenChip => 'No Medicine';

  @override
  String get urgentPatientTermination_noMedicineEmptyTitle => 'No medicine has been taken under this emergency record';

  @override
  String get urgentPatientTermination_noMedicineEmptyDescription =>
      'The record cannot be finalized because no medicine has been taken; however, the record may still be deleted.';

  @override
  String get table_inconsistency_currentColumn => 'Current';

  @override
  String get table_inconsistency_expectedColumn => 'Expected';

  @override
  String get table_inconsistency_differenceColumn => 'Difference';

  @override
  String get table_inconsistency_handledByColumn => 'Handled By';

  @override
  String get table_inconsistency_dateColumn => 'Date';

  @override
  String get refillList_hint_searchList => 'Search lists';

  @override
  String get refillList_hint_noLists => 'No refill lists found for this station';

  @override
  String get refillList_badge_cancelled => 'Cancelled';

  @override
  String get refillList_badge_filled => 'Filled';

  @override
  String refillList_label_plannedQuantity(String quantity, String unit) {
    return 'Target: $quantity $unit';
  }

  @override
  String get refillList_hint_selectListFirst => 'Select a list on the left to fill';

  @override
  String get refillList_hint_noRows => 'No records found in this list';

  @override
  String get refillList_action_startFilling => 'Start Filling';

  @override
  String get refillList_column_targetQuantity => 'Target Quantity';

  @override
  String get refillList_column_filledQuantity => 'Filled Quantity';

  @override
  String get fault_cellValueSolved => 'Solved';

  @override
  String get fault_cellValueUnsolved => 'Unsolved';

  @override
  String get fault_activeListTitle => 'FAULTY / IN MAINTENANCE CELLS';

  @override
  String get fault_activeListEmpty => 'No faulty or maintenance cells in this cabin';

  @override
  String get fault_assignedMedicineLabel => 'ASSIGNED MEDICINE';

  @override
  String get fault_noAssignedMedicine => 'No medicine assigned to this cell';

  @override
  String get fault_createRecordButton => 'Create Record';

  @override
  String get fault_recordTypeLabel => 'RECORD TYPE';

  @override
  String get cabinAssignmentList_actionsColumn => 'Actions';

  @override
  String get cabinAssignmentList_deleteTooltip => 'Delete Assignment';

  @override
  String get cabinAssignmentList_replaceTooltip => 'Replace Medicine';

  @override
  String get unload_replaceMedicine_dialogTitle => 'Select Equivalent Medicine';

  @override
  String get unload_replaceMedicine_allMedicinesButton => 'All Medicines List';

  @override
  String get intake_qrCode_dialogTitle => 'Scan Medicine QR Codes';

  @override
  String intake_qrCode_fieldHint(int index) {
    return 'QR code $index';
  }

  @override
  String get intake_qrCode_skipButton => 'Continue Without Scanning';

  @override
  String get intake_qrCode_submitErrorFallback => 'QR code could not be saved for this medicine.';

  @override
  String waste_label_groupRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count records', one: '$count record');
    return '$_temp0';
  }

  @override
  String get serviceSelection_screenTitle => 'Service Selection';

  @override
  String serviceSelection_subtitle(String stationName) {
    return 'Station $stationName serves multiple services. Select the service you\'ll work with to continue.';
  }

  @override
  String get serviceSelection_confirmButton => 'Confirm';

  @override
  String get serviceSelection_loadErrorMessage => 'Couldn\'t load service information for this station.';

  @override
  String get serviceSelection_question => 'Which service will you work for?';

  @override
  String serviceSelection_description(String station) {
    return '$station serves more than one service. Patient lists are filtered by the service you select.';
  }

  @override
  String get serviceSelection_changeLaterHint => 'You can change the service later from the home screen.';

  @override
  String get serviceSelection_continue => 'Continue';

  @override
  String serviceSelection_continueWith(String service) {
    return 'Continue with $service';
  }

  @override
  String get serviceSelection_primaryService => 'The station\'s own service';

  @override
  String get serviceSelection_servedService => 'Also served by this station';

  @override
  String get stationAccess_checkingTitle => 'Checking your access';

  @override
  String get stationAccess_deniedHeading => 'You have no access at this station';

  @override
  String stationAccess_deniedBody(String station) {
    return 'You are not assigned to $station. Contact your pharmacy administrator.';
  }

  @override
  String get stationAccess_notRegisteredHeading => 'This device is not linked to a station';

  @override
  String get stationAccess_notRegisteredBody => 'Setup has not been done or was removed. A field technician must complete the setup.';

  @override
  String get stationAccess_verifyErrorHeading => 'Access could not be verified';

  @override
  String get stationAccess_verifyErrorBody => 'The server could not be reached.';

  @override
  String get stationAccess_deniedTitle => 'No Authorization for This Station';

  @override
  String get stationAccess_deniedDescription =>
      'Your account is not authorized to operate at this station. You cannot perform any operations until access is granted.';

  @override
  String get stationAccess_contactAdminHint =>
      'Contact your system administrator to be granted access to this station.';

  @override
  String get stationAccess_userLabel => 'User';

  @override
  String get stationAccess_stationLabel => 'Station';

  @override
  String get stationAccess_logoutButton => 'Log Out';

  @override
  String get stationAccess_verifyErrorTitle => 'Station Access Could Not Be Verified';

  @override
  String get stationAccess_verifyErrorDescription =>
      'Station information could not be retrieved. Check your connection and try again.';

  @override
  String get stationAccess_notRegisteredTitle => 'This Device Is Not Registered to a Station';

  @override
  String get stationAccess_notRegisteredDescription =>
      'No station matching this device\'s address was found on the server. Run the setup again to use this device.';

  @override
  String get stationAccess_goToSetupButton => 'Go to Setup';

  @override
  String dashboard_activeStationLabel(String stationName) {
    return 'Station: $stationName';
  }

  @override
  String dashboard_activeServiceLabel(String serviceName) {
    return 'Service: $serviceName';
  }

  @override
  String get dashboard_changeServiceButton => 'Change service';

  @override
  String get myPatients_activeHospitalizationsPanelTitle => 'Active Admissions';

  @override
  String get myPatients_myPatientsPanelTitle => 'My Patients';

  @override
  String get myPatients_servicePanelTitle => 'Service patients';

  @override
  String get myPatients_servicePanelSubtitle => 'Inpatients of the active service · on mobile, patients assigned to the cabinet';

  @override
  String get myPatients_myPanelSubtitle => 'The “My patients” filter on the intake screen uses this list';

  @override
  String get myPatients_inList => 'In list';

  @override
  String get myPatients_addAction => 'Add';

  @override
  String get myPatients_removeAction => 'Remove';

  @override
  String get myPatients_emptyTitle => 'You don\'t have any assigned patients yet.';

  @override
  String get myPatients_emptyDescription =>
      'Add the patients you\'re responsible for; the treatment plan, cabin operations, and task list open from these patients.';

  @override
  String get myPatients_chip_step1 => '1. Search the patient on the left';

  @override
  String get myPatients_chip_step2 => '2. Tap the green + button';

  @override
  String get myPatients_chip_step3 => '3. Patient appears in this list';

  @override
  String get myPatients_screenDescription =>
      'Assign patients to yourself from among those with an active admission. Patients you add from the list on the left appear under your responsibility in treatment and cabin operations.';

  @override
  String get cabinOverview_workingCabinBadge => 'Working cabin';

  @override
  String get cabinOverview_drawerCountSuffix => 'drawers';

  @override
  String get cabinOverview_activeDrawerBadge => 'Active';

  @override
  String get masterDrawer_status_openedTitle => 'Drawer open';

  @override
  String get masterDrawer_status_openedSubtitle => 'Take the medicine, close the drawer — that\'s it.';

  @override
  String get masterDrawer_status_openedPill => 'Watching for closure';

  @override
  String get masterDrawer_status_workingPill => 'In progress';

  @override
  String get masterDrawer_status_closureMonitoredPill => 'Detecting closure';

  @override
  String get masterDrawer_status_openingSubtitle => 'Drawer opening, please wait.';

  @override
  String get masterDrawer_status_lockOpeningSubtitle => 'Unlocking, please wait.';

  @override
  String get masterDrawer_status_devicePreparingSubtitle => 'Preparing device.';

  @override
  String get masterDrawer_status_waitingPullSubtitle => 'Pull the drawer open.';

  @override
  String get masterDrawer_status_openingLidSubtitle => 'Opening cell lid.';

  @override
  String get masterDrawer_status_waitingCloseSubtitle => 'If you\'ve taken the medicine, you can close the drawer.';

  @override
  String get masterDrawer_status_failedSubtitle => 'Something went wrong, please try again.';

  @override
  String refund_appliedDateLabel(String date) {
    return 'Application Date: $date';
  }

  @override
  String refund_performedByLabel(String performedBy) {
    return 'Performed By: $performedBy';
  }

  @override
  String get refund_directReturnButton => 'İade Et';

  @override
  String get refund_directReturnSendingLabel => 'Gönderiliyor...';

  @override
  String get refund_directReturnPharmacyConfirmTitle => 'Return to Pharmacy';

  @override
  String refund_directReturnPharmacyConfirmMessage(String medicineName, String quantity, String unit) {
    return '$quantity $unit of $medicineName will be returned to the pharmacy. Do not put the medicine back into the cabinet; set it aside to be delivered to the pharmacy. The return will be completed once you confirm.';
  }

  @override
  String get refund_directReturnReturnBoxConfirmTitle => 'Return to Return Box';

  @override
  String refund_directReturnReturnBoxConfirmMessage(String medicineName, String quantity, String unit) {
    return '$quantity $unit of $medicineName will be returned to the return box. Do not put the medicine into a drawer; place it in the return box. The return will be completed once you confirm.';
  }

  @override
  String get refund_directReturnConfirmButton => 'Confirm Return';

  @override
  String get enumCore_returnTypeNotReturnable => 'İade Yapılamaz';

  @override
  String get refund_showToDrawerTooltip => 'Show Drawer Returns';

  @override
  String get refund_showToReturnBoxTooltip => 'Show Return Box Returns';

  @override
  String get common_noPatientSelectedEmptyTitle => 'No Patient Selected';

  @override
  String get intake_selectionEmptyDescription =>
      'Medication intake is performed per patient. When you select a patient from the list on the left, the medications ordered for that patient and available for intake are listed here.';

  @override
  String get dailyWorklist_selectionEmptyDescription =>
      'When you select a patient from the list on the left, the administrations scheduled for that patient today are listed here.';

  @override
  String get prescriptionReview_selectionEmptyDescription =>
      'When you select a patient from the list on the left, that patient\'s orders are listed here for your review.';

  @override
  String get rxReview_rangeAll => 'All';

  @override
  String get rxReview_rangeToday => 'Today';

  @override
  String get rxReview_rangeLast3 => 'Last 3 days';

  @override
  String get rxReview_rangeLast7 => 'Last 7 days';

  @override
  String get rxReview_statusAll => 'All';

  @override
  String get rxReview_statusPending => 'Pending';

  @override
  String get rxReview_statusOverdue => 'Overdue';

  @override
  String get rxReview_statusPlanned => 'Planned';

  @override
  String get rxReview_customRange => 'Pick dates';

  @override
  String rxReview_dayCount(String count) {
    return '$count drugs';
  }

  @override
  String get rxReview_filterEmptyTitle => 'No items match this filter';

  @override
  String get rxReview_filterEmptyHint => 'Change the date range or status.';

  @override
  String get refund_selectionEmptyDescription =>
      'Returns are processed per patient. When you select a patient from the list on the left, the medications administered to that patient that can be returned are listed here.';

  @override
  String get unappliedPrescription_selectionEmptyDescription =>
      'When you select a patient from the list on the left, that patient\'s prescriptions that have not yet been administered are listed here.';

  @override
  String get wastage_selectionEmptyDescription =>
      'Wastage and disposal are processed per patient. When you select a patient from the list on the left, the medications that can be recorded as wastage or disposal for that patient are listed here.';

  @override
  String get refillList_selectionEmptyTitle => 'No Refill List Selected';

  @override
  String get refillList_selectionEmptyDescription =>
      'When you select a refill list from the left, the medications in that list and their target cells are shown here.';

  @override
  String get enumCore_refillListItemFillStatusNotStarted => 'Pending';

  @override
  String get enumCore_refillListItemFillStatusPartial => 'Partial';

  @override
  String get enumCore_refillListItemFillStatusCompleted => 'Completed';

  @override
  String get refillList_column_status => 'Status';

  @override
  String cabinExecution_queueProgress(int current, int total) {
    return 'Drawer $current/$total';
  }

  @override
  String get cabinExecution_stopButton => 'Stop';

  @override
  String get cabinExecution_saveAndNextButton => 'Save and Next Drawer';

  @override
  String get cabinExecution_saveAndFinishButton => 'Save and Finish';

  @override
  String get cabinExecution_stopConfirmTitle => 'Stop the operation?';

  @override
  String get cabinExecution_stopConfirmMessage =>
      'Saved drawers are kept; unsaved entries in this drawer will be lost.';

  @override
  String get cabinExecution_stopConfirmYes => 'Stop';

  @override
  String get cabinExecution_errorTitle => 'Could not save';

  @override
  String cabinExecution_subtitleOpen(String cabin, String drawer) {
    return '$cabin · $drawer open';
  }

  @override
  String get cabinExecution_locationTitle => 'Location';

  @override
  String get cabinExecution_locationSubtitle => 'Drawers in queue';

  @override
  String get cabinExecution_cabinActive => 'Active';

  @override
  String get cabinExecution_cabinWaiting => 'Queued';

  @override
  String get cabinExecution_drawerDetailTitle => 'Drawer detail';

  @override
  String get cabinExecution_legendActive => 'Active';

  @override
  String get cabinExecution_legendCompleted => 'Completed';

  @override
  String get cabinExecution_legendFailed => 'Failed';

  @override
  String get cabinExecution_legendPending => 'Pending';

  @override
  String get cabinExecution_legendNotInQueue => 'Not in queue';

  @override
  String get cabinExecution_unitLabel => 'Unit';

  @override
  String cabinExecution_depthLabel(String no) {
    return 'Depth $no';
  }

  @override
  String cabinExecution_recordedLabel(String qty) {
    return 'recorded $qty';
  }

  @override
  String get cabinExecution_cellsTitle => 'Cells';

  @override
  String get cabinExecution_cellHeader => 'CELL';

  @override
  String get cabinExecution_expiryHeader => 'EXPIRY';

  @override
  String get cabinExecution_selectExpiry => 'Select expiry';

  @override
  String get cabinExecution_sharedExpiryLabel => 'One expiry for all cells';

  @override
  String cabinExecution_expiryMissingTitle(String cells) {
    return 'Expiry required for $cells';
  }

  @override
  String get cabinExecution_expiryMissingMessage => 'Complete stays disabled until every cell with a quantity has an expiry. Past dates are not accepted.';

  @override
  String cabinExecution_cellOfTotal(String current, String total) {
    return 'CELL $current / $total';
  }

  @override
  String get cabinExecution_expiryLabel => 'Expiry';

  @override
  String get cabinExecution_expiryRequiredLabel => 'Expiry · required';

  @override
  String cabinExecution_difference(String value) {
    return 'Difference $value';
  }

  @override
  String get cabinExecution_upcomingLids => 'UPCOMING LIDS';

  @override
  String get cabinExecution_stageWaiting => 'WAITING';

  @override
  String get cabinExecution_stageAction => 'ACTION';

  @override
  String get cabinExecution_stageError => 'ERROR';

  @override
  String get cabinExecution_confirmAndSave => 'Confirm and save';

  @override
  String intakeCheck_failedTitle(String count) {
    return '$count item(s) failed the check';
  }

  @override
  String get intakeCheck_failedMessage => 'You can continue the intake only with the successful items.';

  @override
  String get intakeCheck_checkingMessage => 'The selected items are being checked, please wait.';

  @override
  String get intakeCheck_itemSuccess => 'Check passed';

  @override
  String get intakeCheck_itemWaiting => 'Checking…';

  @override
  String intakeCheck_continueCount(String count) {
    return 'Continue intake ($count)';
  }

  @override
  String get mobileCabin_title => 'Mobile cabin';

  @override
  String mobileCabin_drawerCount(String count) {
    return '$count drawers';
  }

  @override
  String mobileCabin_drawerCode(String no) {
    return 'D$no';
  }

  @override
  String mobileCabin_cellCount(String count) {
    return '$count cells';
  }

  @override
  String get mobileCabin_drawerFaulty => 'Faulty';

  @override
  String get mobileCabin_drawerMaintenance => 'Maintenance';

  @override
  String mobileCabin_cellsTitle(String drawer) {
    return '$drawer · cells';
  }

  @override
  String get mobileCabin_cellsTitlePlain => 'Cells';

  @override
  String get mobileCabin_cellsSubtitle => 'Tap a cell or pick a patient on the right';

  @override
  String mobileCabin_cellCode(String no) {
    return 'C$no';
  }

  @override
  String get mobileCabin_cellUnassigned => 'No patient assigned';

  @override
  String get mobileCabin_cellUnassignedHint => 'Assign from the Bed Assignment screen';

  @override
  String mobileCabin_drawerFooter(String drawer) {
    return 'DRAWER $drawer · TOP VIEW · FRONT AT BOTTOM';
  }

  @override
  String get mobileCabin_pickPatientTitle => 'Select a patient';

  @override
  String get mobileCabin_pickPatientSubtitle => 'The patient\'s cell is selected automatically';

  @override
  String get mobileCabin_changePatient => 'Change patient';

  @override
  String get rxCard_noRfid => 'No RFID';

  @override
  String mobileCabin_selectedSummary(String count) {
    return '$count item(s) selected';
  }

  @override
  String get mobileCabin_selectHint => 'Select medicines to start';

  @override
  String get mobileOp_stepPreScan => 'Pre-scan';

  @override
  String get mobileOp_stepDrawerOpen => 'Drawer open';

  @override
  String get mobileOp_stepCloseScan => 'Closing scan';

  @override
  String get mobileOp_stepSave => 'Save';

  @override
  String get operationBanner_blocking => 'Blocking';

  @override
  String get operationBanner_nonBlocking => 'Non-blocking';

  @override
  String get bedAssign_title => 'Assign a bed to the cell';

  @override
  String get bedAssign_assigned => 'Assigned';

  @override
  String get bedAssign_unassigned => 'Unassigned';

  @override
  String get bedAssign_stepService => '1 · SERVICE';

  @override
  String get bedAssign_stepRoom => '2 · ROOM';

  @override
  String get bedAssign_stepBed => '3 · BED';

  @override
  String get bedAssign_infoTitle => 'The patient in the bed comes with the cell';

  @override
  String get bedAssign_infoMessage => 'When the patient is discharged the cell frees up; a new patient in the same bed takes it over.';

  @override
  String get bedAssign_empty => 'Empty list';

  @override
  String get bedAssign_successMoved => 'Cell moved to the new bed.';

  @override
  String mobileFault_drawerTitle(String no, String cells) {
    return 'Drawer $no · $cells cells';
  }

  @override
  String witnessDialog_message(String medicine) {
    return '$medicine needs a second user\'s approval. The witness must be someone other than the operator.';
  }

  @override
  String get witnessDialog_messageGeneric => 'This operation needs a second user\'s approval. The witness must be someone other than the operator.';

  @override
  String get witnessDialog_sessionHint => 'The witness is also assigned to other items that need a witness in this session.';

  @override
  String get witnessDialog_confirmWitness => 'Confirm witness';

  @override
  String get intakeOverdue_title => 'Overdue medicine intake';

  @override
  String get intakeOverdue_message => 'Pick a reason for each medicine or use one shared reason.';

  @override
  String get intakeOverdue_sameToggle => 'One reason for all medicines';

  @override
  String intakeOverdue_allMedicines(String count) {
    return 'All medicines ($count)';
  }

  @override
  String get intakeOverdue_newReason => '+ New reason';

  @override
  String get intakeOverdue_pickReason => 'Select a reason';

  @override
  String get intakeOverdue_continue => 'Continue';

  @override
  String get drawerDetail_frontSide => 'FRONT · USER SIDE';

  @override
  String get drawerDetail_open => 'OPEN';

  @override
  String get drawerDetail_serumEyebrow => 'SERUM CABINET';

  @override
  String drawerDetail_shelf(String no) {
    return 'Shelf $no';
  }

  @override
  String get drawerDetail_lockedShelf => 'Locked shelf';

  @override
  String get drawerDetail_openShelf => 'Open shelf';

  @override
  String get drawerDetail_takeGive => 'Take-Give';

  @override
  String drawerDetail_trayLabel(String no) {
    return 'T-$no';
  }

  @override
  String get drawerDetail_legendOpenLid => 'Open lid';

  @override
  String get drawerDetail_legendDone => 'Done';

  @override
  String get drawerDetail_legendQueued => 'Queued';

  @override
  String get drawerDetail_kubikInfo => 'Lids open one by one. A cell with no entry is skipped without saving.';

  @override
  String get drawerDetail_serumInfo => 'One tray opens at a time. Push the tray back to move to the next.';

  @override
  String drawerDetail_unitCode(String no) {
    return 'C$no';
  }

  @override
  String drawerDetail_drawerCode(String no) {
    return 'D$no';
  }

  @override
  String get cabinExecution_drawerTargets => 'TARGETS IN THIS DRAWER';

  @override
  String get cabinExecution_targetProcessing => 'In progress';

  @override
  String get cabinExecution_targetDone => 'Done';

  @override
  String get cabinExecution_targetQueued => 'Queued';

  @override
  String get mobileWaste_listTitle => 'Medicines that can be wasted / destroyed';

  @override
  String get mobileWaste_listSubtitle => 'The amount left from the applied dose is wasted or destroyed';

  @override
  String get mobileRefund_listTitle => 'Refundable medicines';

  @override
  String get mobileRefund_listSubtitle => 'Medicines taken but not applied are returned to the cabin';

  @override
  String get mobileStock_cellsSubtitle => 'For information';

  @override
  String get mobileStock_allCabin => 'Whole cabin';

  @override
  String get mobileStock_searchHint => 'Patient or medicine';

  @override
  String mobileStock_medicineCount(String count) {
    return '$count meds';
  }

  @override
  String mobileStock_tagCount(String count) {
    return '$count tags';
  }

  @override
  String mobileStock_summary(String scope, String patients, String items) {
    return '$scope · $patients patients · $items items';
  }

  @override
  String mobileStock_summaryNoRfid(String count) {
    return ' · $count items cannot be verified by RFID';
  }

  @override
  String get census_extraStockDialogMessage => 'Enter the medicine you found in excess during the count and its quantity.';

  @override
  String get census_extraStockAmountLabel => 'Excess quantity';

  @override
  String get census_extraStockAddToList => 'Add to list';

  @override
  String get census_extraStockFailureNote => 'A reporting error does not stop the operation.';

  @override
  String get excessStock_runTitle => 'Inconsistency resolution';

  @override
  String get excessStock_drawerOpenSubtitle => 'The cabin is scanned when it closes.';

  @override
  String get excessStock_resolvedCount => 'Resolved';

  @override
  String get cabinExecution_takeGive_title => 'Take-Give Verification';

  @override
  String cabinExecution_takeGive_instruction(int expected) {
    return 'Enter $expected pcs with the take-give buttons on the cabinet.';
  }

  @override
  String get cabinExecution_takeGive_matched => 'Value matches, you can complete the step.';

  @override
  String get cabinExecution_takeGive_staleValue =>
      'The previous value is still shown — enter the quantity again with the buttons.';

  @override
  String get cabinExecution_takeGive_reading => 'Reading take-give value…';

  @override
  String get cabinExecution_takeGive_mismatchError =>
      'The take-give value does not match the expected quantity. Nothing was saved; the tray is being unlocked again.';

  @override
  String cabinExecution_takeGive_wrongValue(int expected) {
    return 'The entered quantity does not match the expected $expected pcs.';
  }

  @override
  String cabinExecution_takeGive_enterBeforePush(int expected) {
    return 'Enter the quantity you took with the take-give buttons before pushing the tray back (planned: $expected pcs).';
  }

  @override
  String get cabinExecution_takeGive_continueButton => 'Continue';

  @override
  String cabinExecution_takeGive_retryWrong(int entered, int expected) {
    return 'The entered quantity ($entered) was different, so the tray was reopened. Pull the tray and enter exactly $expected pcs with the take-give buttons.';
  }

  @override
  String cabinExecution_takeGive_retryZero(int expected) {
    return 'The tray was pushed back with 0 and has been reopened. If you did not take or return anything, press Continue; otherwise pull the tray and enter $expected pcs.';
  }

  @override
  String get cabinExecution_errorSkipButton => 'Skip to Next Drawer';

  @override
  String get cabinExecution_errorAbortButton => 'End Operation';

  @override
  String cabinEntryCard_cellBadge(String label) {
    return 'CELL $label';
  }

  @override
  String cabinEntryCard_cellPosition(int current, int total) {
    return 'Cell $current/$total';
  }

  @override
  String get cabinEntryCard_miadTitle => 'Expiry Date';

  @override
  String get cabinEntryTable_miadPlaceholder => 'Select date';

  @override
  String get cabinEntryCard_miadRequired => 'Expiry date is required when a quantity is entered';

  @override
  String get refillList_panelTitle => 'Refill Lists';

  @override
  String get refillList_panelSubtitle => 'Lists prepared by the pharmacy';

  @override
  String get refillList_assignedToLabel => 'Filled by';

  @override
  String get refillList_dateLabel => 'Date';

  @override
  String get refillList_targetInfoHint => 'Target quantity is for information only';

  @override
  String get refillList_tab_waiting => 'Pending';

  @override
  String get refillList_tab_completed => 'Completed';

  @override
  String get refillList_tab_cancelled => 'Cancelled';

  @override
  String refillList_listTitle(int id) {
    return 'Refill List #$id';
  }

  @override
  String get cabinExecution_recordedQuantity => 'Recorded Quantity';

  @override
  String common_quantityPieces(String count) {
    return '$count pcs';
  }

  @override
  String common_quantityWithMeasure(String count, String dose, String unit) {
    return '$count pcs × $dose $unit';
  }

  @override
  String common_quantityRatioPieces(String current, String max) {
    return '$current/$max pcs';
  }

  @override
  String common_quantityRatioWithMeasure(String current, String max, String dose, String unit) {
    return '$current/$max pcs × $dose $unit';
  }

  @override
  String get cabinEntry_takeLabel => 'To Take';

  @override
  String get cabinEntry_blindCountHint => 'Count the items in the cell and enter the amount';

  @override
  String get tableCore_stationTransactionDateColumn => 'Transaction Date';

  @override
  String get tableCore_stationTransactionCabinColumn => 'Cabin';

  @override
  String get tableCore_stationTransactionTypeColumn => 'Transaction';

  @override
  String get tableCore_stationTransactionCodeColumn => 'Code';

  @override
  String get tableCore_stationTransactionBarcodeColumn => 'Barcode';

  @override
  String get tableCore_stationTransactionMaterialColumn => 'Material';

  @override
  String get tableCore_stationTransactionQuantityColumn => 'Quantity';

  @override
  String get tableCore_stationTransactionOrderColumn => 'Order';

  @override
  String get tableCore_stationTransactionCompartmentColumn => 'Compartment';

  @override
  String get tableCore_stationTransactionPatientColumn => 'Patient';

  @override
  String get tableCore_stationTransactionProtocolCodeColumn => 'Protocol No.';

  @override
  String get tableCore_stationTransactionPerformedByColumn => 'Performed By';

  @override
  String get tableCore_stationTransactionWitnessColumn => 'Witness';

  @override
  String get tableCore_unorderedLoadedMaterialStationColumn => 'Station';

  @override
  String get tableCore_unorderedLoadedMaterialBarcodeColumn => 'Barcode';

  @override
  String get tableCore_unorderedLoadedMaterialMaterialColumn => 'Material';

  @override
  String get tableCore_unorderedLoadedMaterialQuantityColumn => 'Quantity';

  @override
  String get tableCore_orderedNotLoadedMaterialStationColumn => 'Station';

  @override
  String get tableCore_orderedNotLoadedMaterialServiceColumn => 'Department';

  @override
  String get tableCore_orderedNotLoadedMaterialBarcodeColumn => 'Barcode';

  @override
  String get tableCore_orderedNotLoadedMaterialMaterialColumn => 'Material';

  @override
  String get tableCore_orderedNotLoadedMaterialDateColumn => 'Date';

  @override
  String get tableCore_orderedNotLoadedMaterialProtocolColumn => 'Protocol';

  @override
  String get tableCore_orderedNotLoadedMaterialQuantityColumn => 'Quantity';

  @override
  String get tableCore_orderedNotLoadedMaterialPatientColumn => 'Full Name';

  @override
  String get tableCore_orderedLoadedMaterialStationColumn => 'Station';

  @override
  String get tableCore_orderedLoadedMaterialCabinColumn => 'Cabin';

  @override
  String get tableCore_orderedLoadedMaterialServiceColumn => 'Department';

  @override
  String get tableCore_orderedLoadedMaterialBarcodeColumn => 'Barcode';

  @override
  String get tableCore_orderedLoadedMaterialMaterialColumn => 'Material';

  @override
  String get tableCore_stationEmptyCompartmentStationColumn => 'Station';

  @override
  String get tableCore_stationEmptyCompartmentCabinColumn => 'Cabin';

  @override
  String get tableCore_stationEmptyCompartmentDrawerColumn => 'Drawer';

  @override
  String get tableCore_stationEmptyCompartmentEmptyColumn => 'Empty';

  @override
  String get tableCore_stationEmptyCompartmentOccupiedColumn => 'Occupied';

  @override
  String get tableCore_stationEmptyCompartmentDetailLocationColumn => 'Location';

  @override
  String get tableCore_stationEmptyCompartmentDetailCompartmentCountColumn => 'Compartment Count';

  @override
  String get tableCore_stationEmptyCompartmentDetailStepCountColumn => 'Step Count';

  @override
  String get report_stationEmptyCompartment_detailTooltip => 'View Empty Compartments';

  @override
  String get report_stationEmptyCompartment_detailDialogTitle => 'Empty Compartment Detail';

  @override
  String get report_stationEmptyCompartment_detailsSectionTitle => 'Empty Compartments';

  @override
  String get report_stationEmptyCompartment_detailsLoadError => 'Empty compartment details could not be loaded.';

  @override
  String get report_stationEmptyCompartment_detailsEmpty => 'There are no empty compartments in this drawer.';

  @override
  String get tableCore_inertMaterialStationColumn => 'Station';

  @override
  String get tableCore_inertMaterialBarcodeColumn => 'Barcode';

  @override
  String get tableCore_inertMaterialMaterialColumn => 'Material';

  @override
  String get tableCore_inertMaterialQuantityColumn => 'Quantity';

  @override
  String get tableCore_authorizationBreakdownDateColumn => 'Date';

  @override
  String get tableCore_authorizationBreakdownPatientColumn => 'Patient';

  @override
  String get tableCore_authorizationBreakdownMaterialColumn => 'Material';

  @override
  String get tableCore_authorizationBreakdownQuantityColumn => 'Quantity';

  @override
  String get tableCore_authorizationBreakdownTypeColumn => 'Breakdown Type';

  @override
  String get tableCore_authorizationBreakdownUserColumn => 'User';

  @override
  String get tableCore_authorizationBreakdownStationColumn => 'Station';

  @override
  String get report_authorizationBreakdown_orderlessType => 'Orderless Intake';

  @override
  String get report_authorizationBreakdown_freeAccessType => 'Free Access';

  @override
  String get report_stationTransaction_detailDialogTitle => 'Transaction Detail';

  @override
  String get report_stationTransaction_detailTooltip => 'View Detail';

  @override
  String get report_stationTransaction_stepsSectionTitle => 'Compartment Steps';

  @override
  String report_stationTransaction_stepsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Processed in $count steps',
      one: 'Processed in $count step',
    );
    return '$_temp0';
  }

  @override
  String get report_stationTransaction_stepsLoadError => 'Step details could not be loaded.';

  @override
  String get report_stationTransaction_stepsEmpty => 'No step details found for this transaction.';

  @override
  String get enumCore_stationTransactionTypeRefill => 'Refill';

  @override
  String get enumCore_stationTransactionTypeStockOut => 'Stock Out';

  @override
  String get enumCore_stationTransactionTypeRefund => 'Return';

  @override
  String get enumCore_stationTransactionTypeCountExcess => 'Count Excess';

  @override
  String get enumCore_stationTransactionTypeCountShortage => 'Count Shortage';

  @override
  String get enumCore_stationTransactionTypeCountConsistent => 'Count Consistent';

  @override
  String get enumCore_stationTransactionTypeMaterialPurchasing => 'Material Intake';

  @override
  String get enumCore_stationTransactionTypeRefundInward => 'Inward Return';

  @override
  String get enumCore_stationTransactionTypeWastage => 'Wastage';

  @override
  String get enumCore_stationTransactionTypeUnloading => 'Unloading';

  @override
  String get enumCore_stationTransactionTypeDestruction => 'Destruction';

  @override
  String get masterDrawer_error_lidDrawerNotOpen =>
      'The cubic lid could not open because the drawer is not fully open. Pull the drawer all the way out.';

  @override
  String get masterDrawer_error_lidNotOpened => 'The cubic lid did not open. Try opening the lid by hand.';

  @override
  String get masterDrawer_error_lidSensorLost => 'The cubic lid status cannot be read. Make sure the lid is closed.';

  @override
  String get masterDrawer_lid_waitingCloseTitle => 'Close the lid';

  @override
  String get masterDrawer_lid_waitingCloseSubtitle =>
      'Once the lid is closed, the step is completed and the next cell opens.';

  @override
  String get masterDrawer_lid_failedTitle => 'Lid operation could not be completed';

  @override
  String get masterDrawer_lid_retryButton => 'Try Again';

  @override
  String get masterDrawer_lid_skipButton => 'Skip This Cell';

  @override
  String get masterDrawer_lid_acknowledgeClosedButton => 'I Closed the Lid';

  @override
  String get masterDrawer_lid_sensorLostHint =>
      'If the connection comes back, the process will continue automatically.';

  @override
  String get qrScan_dialogTitle => 'Scan QR Code';

  @override
  String qrScan_subtitleSingle(String operation) {
    return '$operation · Verify the medication\'s QR code';
  }

  @override
  String qrScan_subtitleMulti(String operation) {
    return '$operation · Scan each box separately';
  }

  @override
  String get qrScan_operationIntake => 'Medication Intake';

  @override
  String get qrScan_operationUnscanned => 'Unscanned QR Codes';

  @override
  String get unscannedQr_scopeMine => 'My intakes';

  @override
  String get unscannedQr_scopeStation => 'Whole station';

  @override
  String get unscannedQr_searchHint => 'Drug or patient';

  @override
  String unscannedQr_selectionLabel(String items, String codes) {
    return '$items items selected · $codes codes to scan';
  }

  @override
  String get unscannedQr_scanSelected => 'Scan selected';

  @override
  String get unscannedQr_header_medicine => 'Drug';

  @override
  String get unscannedQr_header_patient => 'Patient';

  @override
  String get unscannedQr_header_intake => 'Intake';

  @override
  String get unscannedQr_header_missing => 'Missing';

  @override
  String get unscannedQr_scan => 'Scan';

  @override
  String get redirectedOrders_tabPending => 'Pending';

  @override
  String get redirectedOrders_tabAll => 'All';

  @override
  String get redirectedOrders_searchHint => 'Patient or drug';

  @override
  String get redirectedOrders_header_date => 'Date';

  @override
  String get redirectedOrders_header_status => 'Status';

  @override
  String get redirectedOrders_statusPending => 'Pending';

  @override
  String get redirectedOrders_statusCancelling => 'Cancelling';

  @override
  String get redirectedOrders_statusCancelled => 'Cancelled';

  @override
  String get redirectedOrders_statusReceived => 'Received';

  @override
  String get redirectedOrders_cancelAction => 'Cancel';

  @override
  String get redirectedOrders_cancelTitle => 'Cancel the redirection?';

  @override
  String redirectedOrders_cancelMessage(String patient, String drug, String station) {
    return 'The $drug redirection for $patient will be cancelled. The order can be taken at this station again and leaves the $station list.';
  }

  @override
  String get redirectedOrders_cancelConfirm => 'Cancel redirection';

  @override
  String get redirectedOrders_emptyTitle => 'No redirected orders';

  @override
  String get stationInventory_searchHint => 'Drug, barcode or cabinet';

  @override
  String get stationInventory_header_medicine => 'Drug';

  @override
  String get stationInventory_header_cabin => 'Cabinet';

  @override
  String get stationInventory_header_location => 'Location';

  @override
  String get stationInventory_header_quantity => 'Quantity';

  @override
  String get stationInventory_emptyTitle => 'No drug assignments at this station';

  @override
  String get qrScan_closeTooltip => 'Close';

  @override
  String get qrScan_scannedCounterLabel => 'Scanned';

  @override
  String qrScan_boxCountSuffix(int total) {
    return ' / $total boxes';
  }

  @override
  String qrScan_progressSemantics(int scanned, int total) {
    return '$scanned of $total boxes scanned';
  }

  @override
  String get qrScan_scanPromptTitle => 'Show the QR code on the box to the reader';

  @override
  String get qrScan_scanPromptBody => 'Scan the QR code of each box separately. The code will appear below once read.';

  @override
  String get qrScan_readerReady => 'Reader ready';

  @override
  String get qrScan_readerReadyShort => 'Ready';

  @override
  String qrScan_multiPromptTitle(int index) {
    return 'Scan the QR code of box $index';
  }

  @override
  String get qrScan_multiPromptBody => 'Each box has a unique QR code; do not scan the same box twice.';

  @override
  String get qrScan_scannedCodeLabel => 'Scanned QR Code';

  @override
  String get qrScan_scannedCodesLabel => 'Scanned QR Codes';

  @override
  String get qrScan_waitingPlaceholder => 'Waiting for QR code…';

  @override
  String get qrScan_successTitle => 'QR code verified';

  @override
  String get qrScan_successBody => 'The scanned box matches this medication. Check the details and confirm.';

  @override
  String get qrScan_allScannedTitle => 'All QR codes scanned';

  @override
  String qrScan_allScannedBody(int count) {
    return 'QR codes of $count boxes verified. Check the list and confirm.';
  }

  @override
  String get qrScan_gtinLabel => 'GTIN / Barcode';

  @override
  String get qrScan_serialLabel => 'Serial No';

  @override
  String get qrScan_expiryLabel => 'Expiry';

  @override
  String get qrScan_lotLabel => 'Lot No';

  @override
  String qrScan_serialValue(String serial) {
    return 'SN $serial';
  }

  @override
  String qrScan_expiryShort(String date) {
    return 'EXP $date';
  }

  @override
  String qrScan_lotShort(String lot) {
    return 'Lot $lot';
  }

  @override
  String qrScan_boxLabel(int index) {
    return 'Box $index';
  }

  @override
  String get qrScan_duplicateRowNote => 'Scanned again';

  @override
  String qrScan_removeCodeTooltip(int index) {
    return 'Remove the QR code of box $index';
  }

  @override
  String get qrScan_mismatchTitle => 'QR code does not match this medication';

  @override
  String get qrScan_mismatchBody =>
      'The scanned box belongs to a different product. Scan the QR code of the correct medication.';

  @override
  String get qrScan_expectedLabel => 'Expected';

  @override
  String get qrScan_duplicateTitle => 'This QR code was already scanned';

  @override
  String qrScan_duplicateBody(String serial, int index, int next) {
    return 'Serial No $serial is already listed as box $index. Scan a different box for box $next.';
  }

  @override
  String get qrScan_unreadableTitle => 'QR code could not be read';

  @override
  String get qrScan_unreadableBody =>
      'The scanned code is not a valid medication QR code. Scan the QR code on the box again.';

  @override
  String qrScan_errorCode(String code) {
    return 'Error code: $code';
  }

  @override
  String get qrScan_submitErrorTitle => 'QR codes could not be sent';

  @override
  String get qrScan_resubmitButton => 'Send Again';

  @override
  String get qrScan_manualEntryButton => 'Enter Manually';

  @override
  String get qrScan_scannerEntryButton => 'Back to Reader';

  @override
  String get qrScan_manualEntryHint => 'Type the QR code';

  @override
  String get qrScan_manualEntryAddButton => 'Add';

  @override
  String get qrScan_rescanButton => 'Rescan';

  @override
  String get qrScan_retryScanButton => 'Scan Again';

  @override
  String get qrScan_cancelButton => 'Cancel';

  @override
  String get qrScan_confirmButton => 'Confirm';

  @override
  String qrScan_confirmProgress(String label, int scanned, int total) {
    return '$label ($scanned/$total)';
  }

  @override
  String get dashboard_navigationLockedWarning => 'There is a cabin operation in progress. Complete or stop it first.';

  @override
  String common_unitWithMeasure(String dose, String unit) {
    return 'Piece × $dose $unit';
  }

  @override
  String get intake_hint_overdueNotPermitted => 'No permission to take overdue medication';

  @override
  String get intake_overdue_dialogTitle => 'Overdue Medication Intake';

  @override
  String intake_overdue_dialogSubtitle(int count) {
    return 'The administration time of $count selected medications has passed. A reason must be entered for each to continue.';
  }

  @override
  String get intake_overdue_authorizedBadge => 'AUTHORIZED';

  @override
  String get intake_overdue_modeLabel => 'Description method';

  @override
  String get intake_overdue_modeSame => 'Same reason for all';

  @override
  String get intake_overdue_modeEach => 'Separate reason for each';

  @override
  String intake_overdue_itemsLabel(int count) {
    return 'Medications to take ($count)';
  }

  @override
  String get intake_overdue_statusShared => 'Shared:';

  @override
  String get intake_overdue_statusEntered => 'Entered:';

  @override
  String get intake_overdue_statusPending => 'Reason pending';

  @override
  String get intake_overdue_tapToCustomizeHint => 'Tap a medication to enter a different reason for it.';

  @override
  String get intake_overdue_sharedEditorTitle => 'Shared reason for all medications';

  @override
  String intake_overdue_sharedEditorSubtitle(int count) {
    return 'The selected reason applies to all $count medications.';
  }

  @override
  String intake_overdue_scheduledAt(String time) {
    return 'Scheduled: $time';
  }

  @override
  String intake_overdue_overdueBy(int hours, int minutes) {
    return '$hours h $minutes min overdue';
  }

  @override
  String get intake_overdue_applyToRemaining => 'Apply to remaining';

  @override
  String get intake_overdue_presetsLabel => 'Predefined reasons';

  @override
  String get intake_overdue_presetsEmpty => 'No predefined reasons yet.';

  @override
  String get intake_overdue_newBadge => 'NEW';

  @override
  String get intake_overdue_orWriteNew => 'or write a new reason';

  @override
  String get intake_overdue_descriptionLabel => 'Reason';

  @override
  String get intake_overdue_descriptionPlaceholder =>
      'E.g. Patient was away for an examination, administered on return…';

  @override
  String get intake_overdue_hintPresetSelected => 'A predefined reason is selected. Typing will clear the selection.';

  @override
  String intake_overdue_hintMinLength(int min) {
    return 'Enter at least $min characters.';
  }

  @override
  String get intake_overdue_hintAlreadyPreset => 'This reason is already in the predefined list.';

  @override
  String get intake_overdue_hintCanSave => 'If you use it often, you can add it to predefined reasons.';

  @override
  String intake_overdue_hintDefault(int min) {
    return 'Pick from the list or write a reason of at least $min characters.';
  }

  @override
  String get intake_overdue_addPreset => 'Add to predefined';

  @override
  String intake_overdue_progress(int done, int total) {
    return 'Reason entered for $done / $total medications';
  }

  @override
  String get intake_overdue_progressComplete => 'Reasons entered for all medications';

  @override
  String get intake_overdue_auditNote => 'Reasons are recorded with user and time information.';

  @override
  String get intake_overdue_cancelButton => 'Cancel';

  @override
  String get intake_overdue_confirmButton => 'Confirm and Continue';

  @override
  String get intake_overdue_descriptionRequiredError => 'A reason is required for overdue medications.';

  @override
  String get cabinOperation_noEntryInstruction =>
      'Place the items in the highlighted cell, then press Complete or close the drawer.';

  @override
  String get refund_action_start => 'Start Refund';

  @override
  String get refund_listTitle => 'Returnable items';

  @override
  String get refund_listHint => 'Items without hardware are returned one by one on the card';

  @override
  String get refund_footerDrawerHint => 'drawers will open';

  @override
  String get refund_hint_notRefundable => 'This item cannot be returned';

  @override
  String get refund_action_starting => 'Starting...';

  @override
  String refund_error_drawerNotResolved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Drawer could not be resolved for $count items',
      one: 'Drawer could not be resolved for $count item',
    );
    return '$_temp0; refund was not started.';
  }

  @override
  String get enumCore_cabinOpModeRefund => 'Refund';

  @override
  String get refund_qr_confirmButton => 'Proceed to Refund';

  @override
  String refund_qr_progressChip(int current, int total) {
    return 'Medicine $current/$total';
  }

  @override
  String refund_qr_notFromIntake(String serial) {
    return 'The box with serial number $serial was not scanned when this medicine was taken. Remove the row and scan the correct box.';
  }

  @override
  String refund_qr_insufficientIntakeCodes(String medicine, int required, int available) {
    return '$medicine: $required boxes are being refunded but only $available were scanned at intake. Reduce the refund quantity.';
  }

  @override
  String get qrScan_operationRefund => 'Medicine Refund';

  @override
  String get movement_range_todaySegment => 'Today';

  @override
  String get movement_range_last7DaysSegment => 'Last 7 Days';

  @override
  String get movement_range_last30DaysSegment => 'Last 30 Days';

  @override
  String get movement_range_customSegment => 'Custom';

  @override
  String get movement_refreshTooltip => 'Refresh';

  @override
  String get movement_filter_clearButton => 'Clear Filters';

  @override
  String get movement_kpi_totalLabel => 'Total Movements';

  @override
  String get movement_chart_timelineTitle => 'Movements Over Time';

  @override
  String get movement_chart_typeDistributionTitle => 'Distribution by Type';

  @override
  String get movement_chart_topMaterialsTitle => 'Most Active Materials';

  @override
  String get movement_chart_cabinDistributionTitle => 'Movements by Cabin';

  @override
  String movement_chart_tooltipTotal(int count) {
    return 'Total: $count';
  }

  @override
  String movement_chart_movementCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count movements', one: '$count movement');
    return '$_temp0';
  }

  @override
  String get movement_emptyTitle => 'No Movements Found';

  @override
  String get movement_emptyDescription => 'There are no stock movements for the selected range and filters.';

  @override
  String movement_truncatedWarning(int count) {
    return 'Showing the first $count records. Narrow the date range for complete results.';
  }

  @override
  String get movement_loadErrorMessage => 'Stock movements could not be loaded.';

  @override
  String get movement_group_all => 'All';

  @override
  String get movement_group_refill => 'Refill';

  @override
  String get movement_group_intake => 'Intake';

  @override
  String get movement_group_refund => 'Return';

  @override
  String get movement_group_waste => 'Waste / Disposal';

  @override
  String get movement_header_date => 'DATE';

  @override
  String get movement_header_type => 'OPERATION';

  @override
  String get movement_header_material => 'DRUG';

  @override
  String get movement_header_location => 'LOCATION';

  @override
  String get movement_header_quantity => 'QUANTITY';

  @override
  String get movement_header_patient => 'PATIENT';

  @override
  String get movement_header_user => 'USER';

  @override
  String movement_stat_quantity(String quantity) {
    return '$quantity units';
  }

  @override
  String movement_stat_patients(String count) {
    return '$count patients';
  }

  @override
  String get movement_chart_dailyTitle => 'Daily movements (count)';

  @override
  String get movement_cabinFilterTitle => 'CABINETS';

  @override
  String get movement_searchHint => 'Search drug, patient or barcode';

  @override
  String get stationStock_drugColumn => 'Medicine';

  @override
  String get stationStock_levelColumn => 'Level';

  @override
  String get stationStock_levelCritical => 'Critical';

  @override
  String get stationStock_levelLow => 'Low';

  @override
  String get stationStock_levelNormal => 'Normal';

  @override
  String get stationStock_summaryAssignedCells => 'Assigned cells';

  @override
  String stationStock_summaryEmptyCells(String count) {
    return '$count empty cells';
  }

  @override
  String get stationStock_stockColumn => 'Stock';

  @override
  String get stationStock_fillRateColumn => 'Fill Rate';

  @override
  String get stationStock_minColumn => 'Min';

  @override
  String get stationStock_criticalColumn => 'Critical';

  @override
  String get stationStock_maxColumn => 'Max';

  @override
  String get stationStock_locationColumn => 'Compartment';

  @override
  String get stationStock_patientColumn => 'Patient';

  @override
  String get stationStock_protocolNoColumn => 'Protocol No';

  @override
  String get stationStock_bedColumn => 'Room / Bed';

  @override
  String get stationStock_serviceColumn => 'Service';

  @override
  String get stationStock_medicinesColumn => 'Medicines';

  @override
  String stationStock_mobileCellLabel(int drawer, int row, int column) {
    return 'D$drawer · R$row · C$column';
  }

  @override
  String get cabinDesign_load_stationNotFoundError => 'Station information could not be retrieved.';

  @override
  String get cabinDesign_load_noCabinsError => 'No cabins are defined for this station.';

  @override
  String get cabinDesign_load_cabinIdMissingError => 'The selected cabin has no identifier.';

  @override
  String get cabinDesign_newCabin_typeLabel => 'Cabin Type';

  @override
  String get cabinDesign_cameraList_sectionTitle => 'Cameras';

  @override
  String get cabinDesign_cameraList_addCameraButton => 'Add Camera';

  @override
  String get cabinDesign_cameraList_emptyHint => 'No cameras defined yet.';

  @override
  String cabinDesign_cameraList_cabinCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count cabins', one: '1 cabin');
    return '$_temp0';
  }

  @override
  String get cabinDesign_cameraList_disabledBadge => 'Disabled';

  @override
  String get cabinDesign_basicSettings_cameraNone => 'No camera assigned';

  @override
  String cabinDesign_basicSettings_cameraAssigned(String name) {
    return 'Camera: $name';
  }

  @override
  String get cabinDesign_basicSettings_cameraOpenButton => 'Camera Settings';

  @override
  String get cabinDesign_camera_newTitle => 'New Camera';

  @override
  String get cabinDesign_camera_editTitle => 'Edit Camera';

  @override
  String get cabinDesign_camera_nameLabel => 'Camera Name';

  @override
  String get cabinDesign_camera_hostLabel => 'IP Address';

  @override
  String get cabinDesign_camera_portLabel => 'RTSP Port';

  @override
  String get cabinDesign_camera_usernameLabel => 'Username';

  @override
  String get cabinDesign_camera_passwordLabel => 'Password';

  @override
  String get cabinDesign_camera_passwordKeepHint => 'Leave empty to keep current password';

  @override
  String get cabinDesign_camera_streamLabel => 'Recording Stream';

  @override
  String get cabinDesign_camera_streamMain => 'Main stream (high quality)';

  @override
  String get cabinDesign_camera_streamSub => 'Sub stream (low size)';

  @override
  String get cabinDesign_camera_cabinsLabel => 'Cabins This Camera Serves';

  @override
  String cabinDesign_camera_cabinAssignedTo(String name) {
    return 'Assigned to $name';
  }

  @override
  String get cabinDesign_camera_enabledLabel => 'Record operations';

  @override
  String get cabinDesign_camera_enabledHint => 'When off, the camera stays defined but does not record.';

  @override
  String get cabinDesign_camera_testButton => 'Test Connection';

  @override
  String get cabinDesign_camera_testRequiredHint => 'Run a connection test before saving.';

  @override
  String get cabinDesign_camera_testStale => 'Connection settings changed. Test again before saving.';

  @override
  String cabinDesign_camera_testValid(int connectMs, String mbPerMinute) {
    return 'Test passed · connected in $connectMs ms · ~$mbPerMinute MB/min';
  }

  @override
  String get cabinDesign_camera_deleteButton => 'Delete Camera';

  @override
  String get cabinDesign_camera_deleteConfirmTitle => 'Delete camera?';

  @override
  String cabinDesign_camera_deleteConfirmMessage(String name) {
    return '\"$name\" will be removed and its cabins will no longer be recorded. Existing recordings are kept.';
  }

  @override
  String get cabinDesign_camera_testDialogTitle => 'Camera Test';

  @override
  String get cabinDesign_camera_testInProgress => 'Connecting to the camera and taking a test recording…';

  @override
  String get cabinDesign_camera_testConnectLabel => 'CONNECTION';

  @override
  String get cabinDesign_camera_testBitrateLabel => 'BITRATE';

  @override
  String get cabinDesign_camera_testStorageLabel => 'STORAGE';

  @override
  String cabinDesign_camera_testStorageValue(String mb) {
    return '~$mb MB/min';
  }

  @override
  String get cabinDesign_camera_testRefreshButton => 'Refresh Image';

  @override
  String get cabinDesign_camera_testRetryButton => 'Try Again';

  @override
  String get cabinDesign_camera_testAuthFailedError => 'The camera rejected the username or password.';

  @override
  String get cabinDesign_camera_testUnreachableError =>
      'Could not reach the camera. Check the IP address, port and network connection.';

  @override
  String get cabinDesign_camera_testTimeoutError => 'The camera did not respond in time.';

  @override
  String get cabinDesign_camera_testFfmpegMissingError => 'Recording component (ffmpeg) not found on this device.';

  @override
  String get cabinDesign_camera_passwordRequiredError => 'Enter the camera password.';

  @override
  String get cabinDesign_camera_nameRequiredError => 'Enter a camera name.';

  @override
  String get cabinDesign_camera_invalidHostError => 'Enter a valid IP address.';

  @override
  String cabinDesign_camera_duplicateHostError(String name) {
    return 'This address is already used by camera \"$name\".';
  }

  @override
  String get cabinDesign_camera_invalidPortError => 'Port must be between 1 and 65535.';

  @override
  String get cabinDesign_camera_usernameRequiredError => 'Enter the camera username.';

  @override
  String get cabinDesign_camera_noCabinSelectedError => 'Select at least one cabin.';

  @override
  String cabinDesign_camera_cabinAlreadyAssignedError(String name) {
    return 'Some selected cabins are already assigned to camera \"$name\".';
  }

  @override
  String get cabinDesign_camera_saveFailedError => 'The camera could not be saved.';

  @override
  String cabinDesign_cameraSetup_defaultName(int index) {
    return 'Camera $index';
  }

  @override
  String get cabinDesign_cameraSetup_cameraSection => 'Camera';

  @override
  String get cabinDesign_cameraSetup_credentialsSection => 'Camera Password';

  @override
  String get cabinDesign_cameraSetup_recordingSection => 'Recording Settings';

  @override
  String get cabinDesign_cameraSetup_discoveredTitle => 'Cameras on the network';

  @override
  String get cabinDesign_cameraSetup_refreshTooltip => 'Search again';

  @override
  String get cabinDesign_cameraSetup_searching => 'Searching the network for cameras…';

  @override
  String get cabinDesign_cameraSetup_emptyTitle => 'No camera found on the network';

  @override
  String get cabinDesign_cameraSetup_emptyHint =>
      'Make sure the camera is powered and connected to this computer\'s network, then search again. A camera can take 1–2 minutes to appear after power-up. You can also enter its IP address manually.';

  @override
  String get cabinDesign_cameraSetup_manualEntryButton => 'Enter IP address manually';

  @override
  String get cabinDesign_cameraSetup_backToListButton => 'Back to the camera list';

  @override
  String get cabinDesign_cameraSetup_checkButton => 'Check';

  @override
  String get cabinDesign_cameraSetup_selectCameraHint =>
      'Select a camera from the list, or enter its IP address and check it.';

  @override
  String get cabinDesign_cameraSetup_statusNew => 'New';

  @override
  String get cabinDesign_cameraSetup_statusReady => 'Activated';

  @override
  String cabinDesign_cameraSetup_statusDefinedAs(String name) {
    return 'Defined: $name';
  }

  @override
  String get cabinDesign_cameraSetup_statusOtherNetwork => 'Other network';

  @override
  String cabinDesign_cameraSetup_differentSubnetError(String ip) {
    return 'The camera ($ip) is on a different network than this computer. Connect it to the network card reserved for the camera, or give this computer an address on the same network.';
  }

  @override
  String get cabinDesign_cameraSetup_duplicateIpWarning =>
      'More than one device uses this IP address. Give this camera a different address below, or connect the cameras one at a time.';

  @override
  String get cabinDesign_cameraSetup_newCameraInfo =>
      'This camera is being set up for the first time. The password you set becomes the camera\'s administrator password; keep it in your institution\'s records. For recording, PharMed creates a separate account on the camera that can only watch the video.';

  @override
  String get cabinDesign_cameraSetup_existingCameraInfo =>
      'This camera has already been activated. Enter its administrator account; PharMed will create a separate view-only account for recording.';

  @override
  String get cabinDesign_cameraSetup_manualCameraInfo =>
      'This device does not support automatic setup. Enter an account on the camera that can view the video.';

  @override
  String get cabinDesign_cameraSetup_adminPasswordLabel => 'Administrator password';

  @override
  String get cabinDesign_cameraSetup_adminPasswordConfirmLabel => 'Password (again)';

  @override
  String get cabinDesign_cameraSetup_adminUsernameLabel => 'Administrator username';

  @override
  String get cabinDesign_cameraSetup_ruleLength => '8–16 characters';

  @override
  String get cabinDesign_cameraSetup_ruleVariety => 'At least two of: digits, lowercase, uppercase, symbols';

  @override
  String get cabinDesign_cameraSetup_ruleCharacters => 'No spaces or accented letters';

  @override
  String get cabinDesign_cameraSetup_ruleNoUsername => 'Does not contain \"admin\"';

  @override
  String get cabinDesign_cameraSetup_ruleMatch => 'Passwords match';

  @override
  String get cabinDesign_cameraSetup_changeIpLabel => 'Change IP address';

  @override
  String get cabinDesign_cameraSetup_changeIpHint =>
      'The camera gets a fixed address on this network and restarts (about 1 minute).';

  @override
  String cabinDesign_cameraSetup_defaultIpWarning(String ip) {
    return 'The camera is at its factory address ($ip). If you will add another camera, give this one a different address.';
  }

  @override
  String get cabinDesign_cameraSetup_currentIpLabel => 'Current IP';

  @override
  String get cabinDesign_cameraSetup_newIpLabel => 'New IP address';

  @override
  String get cabinDesign_cameraSetup_advancedTitle => 'Advanced';

  @override
  String cabinDesign_cameraSetup_connectionSummary(String username) {
    return 'Recording account: $username';
  }

  @override
  String get cabinDesign_cameraSetup_reconfigureButton => 'Set Up Connection Again';

  @override
  String get cabinDesign_cameraSetup_reconfigureHint =>
      'If the camera was replaced, its password changed or it was reset to factory settings.';

  @override
  String get cabinDesign_cameraSetup_cancelReconfigureButton => 'Cancel';

  @override
  String get cabinDesign_cameraSetup_setupButton => 'Set Up and Save';

  @override
  String get cabinDesign_cameraSetup_stepCheck => 'Checking the camera';

  @override
  String get cabinDesign_cameraSetup_stepActivate => 'Activating the camera';

  @override
  String get cabinDesign_cameraSetup_stepAccount => 'Preparing the recording account';

  @override
  String get cabinDesign_cameraSetup_stepChangeIp => 'Changing the IP address and restarting';

  @override
  String get cabinDesign_cameraSetup_stepVerify => 'Verifying the image';

  @override
  String get cabinDesign_cameraSetup_stepSave => 'Saving';

  @override
  String get cabinDesign_cameraSetup_discoveryFailedError =>
      'The network could not be searched. If the SADP tool is open, close it and try again, or enter the IP address manually.';

  @override
  String get cabinDesign_cameraSetup_unreachableError =>
      'The camera could not be reached. Make sure it is powered and on the same network as this computer.';

  @override
  String get cabinDesign_cameraSetup_notSupportedError => 'This device does not support automatic setup.';

  @override
  String get cabinDesign_cameraSetup_alreadyActivatedError =>
      'The camera is already activated. Enter its administrator username and password.';

  @override
  String get cabinDesign_cameraSetup_notActivatedError =>
      'The camera is not activated (it may have been reset). Set a new administrator password.';

  @override
  String get cabinDesign_cameraSetup_passwordRejectedError =>
      'The camera did not accept this password. Choose a stronger one.';

  @override
  String get cabinDesign_cameraSetup_authFailedError =>
      'The camera did not accept the administrator username or password.';

  @override
  String get cabinDesign_cameraSetup_accountLockedError =>
      'Camera logins are temporarily locked after too many failed attempts. Wait a few minutes and try again.';

  @override
  String cabinDesign_cameraSetup_ipInUseError(String ip) {
    return 'Another device on the network uses $ip. Choose a different address.';
  }

  @override
  String cabinDesign_cameraSetup_ipChangeTimeoutError(String ip) {
    return 'The camera did not answer at $ip. Wait for it to finish restarting, then search again.';
  }

  @override
  String get cabinDesign_cameraSetup_unexpectedError =>
      'The camera gave an unexpected response. Try again; if it persists, reset the camera to factory settings.';

  @override
  String get cabinDesign_cameraSetup_invalidIpError => 'Enter a valid IP address.';

  @override
  String get cabinDesign_cameraSetup_ipNotInSubnetError => 'The new address must be on the same network as the camera.';

  @override
  String cabinDesign_cameraSetup_ipTakenByCameraError(String name) {
    return 'This address is used by camera \"$name\".';
  }

  @override
  String get cabinDesign_cameraSetup_reconfigureRequiredError =>
      'The camera connection details are missing on this computer. Use \"Set Up Connection Again\".';

  @override
  String get common_closeButton => 'Close';

  @override
  String get settingsView_fingerprintNav => 'Fingerprint';

  @override
  String get settingsView_printerNav => 'Printer';

  @override
  String get fingerprint_settings_title => 'Fingerprint login';

  @override
  String get fingerprint_settings_description =>
      'Enrol your fingerprints to your account to log in to the cabinet without typing a password. Enrol any fingers you like; a single finger is enough.';

  @override
  String fingerprint_settings_enrolledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fingers enrolled',
      one: '$count finger enrolled',
    );
    return '$_temp0';
  }

  @override
  String get fingerprint_settings_noneEnrolled => 'You have no enrolled fingerprints yet';

  @override
  String get fingerprint_settings_enrollButton => 'Enrol fingerprints';

  @override
  String get fingerprint_settings_manageButton => 'Manage fingerprints';

  @override
  String get fingerprint_settings_loginRequired => 'Log in first to enrol fingerprints.';

  @override
  String get fingerprint_settings_simulatedNotice =>
      'The fingerprint service is not ready yet. Enrolment runs in test mode; no data is sent to the server.';

  @override
  String get printer_settings_title => 'Receipt printer';

  @override
  String get printer_settings_description =>
      'Set up the thermal printer that prints a receipt after medication intake, return and waste/destruction operations. This setting applies to this kiosk only.';

  @override
  String get printer_settings_connectionLabel => 'Connection type';

  @override
  String get printer_settings_connectionSerial => 'Serial port';

  @override
  String get printer_settings_connectionSpooler => 'Windows printer';

  @override
  String get printer_settings_portLabel => 'Port';

  @override
  String get printer_settings_printerLabel => 'Printer';

  @override
  String get printer_settings_baudLabel => 'Baud rate';

  @override
  String get printer_settings_selectPlaceholder => 'Select';

  @override
  String get printer_settings_noPortsWarning =>
      'No serial port found. Check that the converter is plugged in and refresh the list.';

  @override
  String get printer_settings_noPrintersWarning => 'No installed Windows printer found.';

  @override
  String get printer_settings_connectionUsb => 'USB';

  @override
  String get printer_settings_usbPrinterLabel => 'USB printer';

  @override
  String printer_settings_usbDeviceLabel(String deviceId) {
    return 'Receipt printer (USB · $deviceId)';
  }

  @override
  String get printer_settings_noUsbPrintersWarning =>
      'No USB printer found. Check that the printer is on and its USB cable is plugged in, then refresh the list.';

  @override
  String get printer_settings_showAdvancedButton => 'Advanced connection settings';

  @override
  String get printer_settings_hideAdvancedButton => 'Hide advanced settings';

  @override
  String get printer_settings_refreshTooltip => 'Refresh list';

  @override
  String get printer_settings_saveButton => 'Save';

  @override
  String get printer_settings_testButton => 'Print test receipt';

  @override
  String get printer_settings_removeButton => 'Remove printer';

  @override
  String get printer_settings_savedMessage => 'Printer setting saved.';

  @override
  String get printer_settings_removedMessage => 'Printer removed.';

  @override
  String get printer_settings_testSuccessMessage => 'Test receipt sent to the printer.';

  @override
  String get printer_settings_notConfiguredNotice =>
      'No printer is set up on this kiosk. Receipts will not be printed after operations.';

  @override
  String get printer_settings_unsavedNotice => 'There are unsaved changes. The test receipt uses the selected setting.';

  @override
  String printer_settings_mockNotice(String path) {
    return 'Development mode: receipts are not sent to a printer; they are saved as PNG files in $path.';
  }

  @override
  String get printer_error_notConfigured => 'No printer is set up. Select the connection under Settings › Printer.';

  @override
  String get printer_error_connectionFailed =>
      'Could not connect to the printer. Check that the printer is on, its cable is plugged in, and the selection in Settings › Printer.';

  @override
  String get printer_error_writeFailed => 'The receipt could not be sent to the printer.';

  @override
  String get printer_error_timeout => 'The printer did not respond in time.';

  @override
  String get printer_error_renderFailed => 'The receipt could not be prepared.';

  @override
  String get printer_error_invalidDocument => 'There is nothing to print.';

  @override
  String get printer_error_unexpected => 'An unexpected error occurred while printing the receipt.';

  @override
  String get printer_testReceipt_title => 'Printer Test';

  @override
  String get printer_testReceipt_charsetLabel => 'Character test';

  @override
  String get printer_testReceipt_barcodeLabel => 'Barcode test';

  @override
  String get printer_receipt_intakeTitle => 'MEDICATION INTAKE RECEIPT';

  @override
  String get printer_receipt_refundTitle => 'MEDICATION RETURN RECEIPT';

  @override
  String get printer_receipt_wastageTitle => 'WASTAGE RECEIPT';

  @override
  String get printer_receipt_destructionTitle => 'DESTRUCTION RECEIPT';

  @override
  String get printer_receipt_serviceLabel => 'Service';

  @override
  String get printer_receipt_roomBedLabel => 'Room / Bed';

  @override
  String get printer_receipt_operatorLabel => 'Performed by';

  @override
  String get printer_receipt_medicineListTitle => 'MEDICATION LIST';

  @override
  String get printer_receipt_returnDrawerLocation => 'Return drawer';

  @override
  String get printer_receipt_itemCountLabel => 'Total items';

  @override
  String get printer_receipt_inventoryTitle => 'STATION INVENTORY LIST';

  @override
  String get printer_receipt_cabinStockTitle => 'CABIN STOCK LIST';

  @override
  String get printer_receipt_cabinLabel => 'Cabin';

  @override
  String get printer_printButton => 'Print';

  @override
  String get printer_sentMessage => 'Sent to the printer.';

  @override
  String get fingerprint_enroll_screenTitle => 'Fingerprint Enrolment';

  @override
  String get fingerprint_enroll_passwordTitle => 'Verify your identity';

  @override
  String fingerprint_enroll_passwordDescription(String name) {
    return '$name, enter your password to continue.';
  }

  @override
  String get fingerprint_enroll_passwordLabel => 'Password';

  @override
  String get fingerprint_enroll_passwordRequired => 'Password cannot be empty';

  @override
  String get fingerprint_enroll_verifyButton => 'Verify';

  @override
  String get fingerprint_enroll_passwordWrong => 'Password could not be verified';

  @override
  String get fingerprint_enroll_consentTitle => 'Biometric data notice';

  @override
  String get fingerprint_enroll_consentBody =>
      'Your fingerprint will be processed only to verify your identity in this system. The scanner image is not stored; a template extracted from it is sent to the server over an encrypted connection and linked to your account. You can delete your enrolled fingers at any time, or ask your administrator to delete all of your biometric data. Enrolling is optional; password and badge login always remain available.';

  @override
  String get fingerprint_enroll_consentCheckbox =>
      'I have read this and give explicit consent to my fingerprint being processed for this purpose.';

  @override
  String get fingerprint_enroll_continueButton => 'Continue';

  @override
  String get fingerprint_enroll_leftHand => 'Left hand';

  @override
  String get fingerprint_enroll_rightHand => 'Right hand';

  @override
  String get fingerprint_enroll_statusEnrolled => 'Enrolled';

  @override
  String get fingerprint_enroll_statusReady => 'Ready to save';

  @override
  String get fingerprint_enroll_statusNotEnrolled => 'Not enrolled';

  @override
  String get fingerprint_enroll_selectFingerHint => 'Select the finger you want to enrol';

  @override
  String fingerprint_enroll_sampleProgress(int current, int total) {
    return 'Scan $current of $total';
  }

  @override
  String get fingerprint_enroll_placeFinger => 'Place your finger on the scanner';

  @override
  String get fingerprint_enroll_liftFinger => 'Lift your finger';

  @override
  String get fingerprint_enroll_fingerReady => 'Scans complete. Remember to save.';

  @override
  String get fingerprint_enroll_startButton => 'Start scanning';

  @override
  String get fingerprint_enroll_retakeButton => 'Scan again';

  @override
  String get fingerprint_enroll_cancelButton => 'Cancel';

  @override
  String get fingerprint_enroll_discardDraftButton => 'Discard scans';

  @override
  String get fingerprint_enroll_deleteButton => 'Delete enrolment';

  @override
  String fingerprint_enroll_enrolledAt(String date) {
    return 'Enrolled on $date';
  }

  @override
  String fingerprint_enroll_qualityLabel(int quality) {
    return 'Quality: $quality';
  }

  @override
  String get fingerprint_enroll_saveButton => 'Save';

  @override
  String fingerprint_enroll_pendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fingers waiting to be saved',
      one: '$count finger waiting to be saved',
    );
    return '$_temp0';
  }

  @override
  String get fingerprint_enroll_saveSuccess => 'Your fingerprints have been saved';

  @override
  String get fingerprint_enroll_livenessOffWarning => 'This scanner has no fake-finger detection.';

  @override
  String get fingerprint_enroll_scannerRetryButton => 'Try again';

  @override
  String get fingerprint_enroll_stepPassword => 'Password check';

  @override
  String get fingerprint_enroll_stepConsent => 'Privacy consent';

  @override
  String get fingerprint_enroll_stepFingers => 'Finger reading';

  @override
  String get fingerprint_enroll_consentConfirmButton => 'Accept and continue';

  @override
  String get fingerprint_enroll_backButton => 'Back';

  @override
  String get fingerprint_enroll_otherFingerButton => 'Choose another finger';

  @override
  String get fingerprint_enroll_finishButton => 'Finish';

  @override
  String fingerprint_enroll_sampleDoneLabel(String index, String quality) {
    return 'Read $index · quality $quality';
  }

  @override
  String fingerprint_enroll_samplePendingLabel(String index) {
    return 'Read $index · waiting';
  }

  @override
  String get fingerprint_enroll_legendSelected => 'Selected';

  @override
  String get fingerprint_enroll_retryHint => 'Place your finger fully and flat on the reader.';

  @override
  String get fingerprint_enroll_retryButton => 'Read again';

  @override
  String get fingerprint_finger_rightThumb => 'Right thumb';

  @override
  String get fingerprint_finger_rightIndex => 'Right index finger';

  @override
  String get fingerprint_finger_rightMiddle => 'Right middle finger';

  @override
  String get fingerprint_finger_rightRing => 'Right ring finger';

  @override
  String get fingerprint_finger_rightLittle => 'Right little finger';

  @override
  String get fingerprint_finger_leftThumb => 'Left thumb';

  @override
  String get fingerprint_finger_leftIndex => 'Left index finger';

  @override
  String get fingerprint_finger_leftMiddle => 'Left middle finger';

  @override
  String get fingerprint_finger_leftRing => 'Left ring finger';

  @override
  String get fingerprint_finger_leftLittle => 'Left little finger';

  @override
  String get fingerprint_finger_thumbShort => 'Thumb';

  @override
  String get fingerprint_finger_indexShort => 'Index';

  @override
  String get fingerprint_finger_middleShort => 'Middle';

  @override
  String get fingerprint_finger_ringShort => 'Ring';

  @override
  String get fingerprint_finger_littleShort => 'Little';

  @override
  String get fingerprint_error_libraryNotFound => 'Scanner software not found';

  @override
  String get fingerprint_error_deviceNotFound => 'Fingerprint scanner not found';

  @override
  String get fingerprint_error_deviceDisconnected => 'The scanner was disconnected';

  @override
  String get fingerprint_error_notOpen => 'The scanner is not ready';

  @override
  String get fingerprint_error_busy => 'The scanner is busy';

  @override
  String get fingerprint_error_timeout => 'No finger detected';

  @override
  String get fingerprint_error_cancelled => 'Scan cancelled';

  @override
  String get fingerprint_error_fingerOnSensor => 'Lift your finger and place it again';

  @override
  String get fingerprint_error_fakeFinger => 'The finger could not be verified, try again';

  @override
  String get fingerprint_error_lowQuality => 'Low scan quality: centre your finger and press lightly';

  @override
  String get fingerprint_error_extractionFailed => 'The fingerprint could not be processed, try again';

  @override
  String get fingerprint_error_sensorDirty => 'Clean the scanner surface';

  @override
  String get fingerprint_error_unexpected => 'An unexpected scanner error occurred';

  @override
  String get fingerprint_login_divider => 'or fingerprint';

  @override
  String get fingerprint_login_opening => 'Preparing the fingerprint scanner…';

  @override
  String get fingerprint_login_hint => 'Place your finger on the scanner to log in';

  @override
  String get fingerprint_login_checking => 'Verifying fingerprint…';

  @override
  String get fingerprint_login_success => 'Logged in';

  @override
  String get fingerprint_login_serviceUnavailable => 'Fingerprint login service is not ready yet';

  @override
  String get fingerprint_login_scannerUnavailable => 'Fingerprint scanner unavailable';

  @override
  String fingerprint_login_cooldown(int seconds) {
    return 'Too many failed attempts. Try again in $seconds s.';
  }

  @override
  String get fingerprint_login_idle => 'Fingerprint scanner paused';

  @override
  String get fingerprint_login_resumeButton => 'Listen';

  @override
  String get fingerprint_tile_openingTitle => 'Opening reader';

  @override
  String get fingerprint_tile_openingHint => 'This may take a few seconds.';

  @override
  String get fingerprint_tile_liftHint => 'The sensor must be clear to start reading.';

  @override
  String get fingerprint_tile_listeningTitle => 'Place your finger';

  @override
  String get fingerprint_tile_listeningHint => 'Place your enrolled finger on the reader.';

  @override
  String get fingerprint_tile_checkingTitle => 'Verifying';

  @override
  String get fingerprint_tile_checkingHint => 'Please keep your finger on the reader.';

  @override
  String get fingerprint_tile_successHint => 'Signing in…';

  @override
  String get fingerprint_tile_cooldownTitle => 'Too many attempts';

  @override
  String fingerprint_tile_cooldownHint(String seconds) {
    return 'You can try again in $seconds s.';
  }

  @override
  String get fingerprint_tile_idleTitle => 'Listening stopped';

  @override
  String get fingerprint_tile_idleHint => 'No finger was detected for a long time.';

  @override
  String get fingerprint_tile_unavailableTitle => 'Reader unavailable';

  @override
  String get fingerprint_tile_unavailableHint => 'Check the cable connection.';

  @override
  String get cabinSelection_stripTitle => 'Cabinets';

  @override
  String get cabinSelection_areaTitle => 'Cabinet area';

  @override
  String get cabinSelection_allCabins => 'All cabinets';

  @override
  String cabinSelection_drawerCount(String count) {
    return '$count drawers';
  }

  @override
  String cabinSelection_interiorTitle(String cabin) {
    return '$cabin · layout';
  }

  @override
  String get cabinSelection_interiorTitleNoCabin => 'Layout';

  @override
  String get cabinSelection_interiorHint => 'Tap a cell to select · tap a drawer title for all';

  @override
  String get cabinSelection_interiorHintDrawer => 'Tap a drawer to select';

  @override
  String get cabinSelection_legendAssigned => 'Assigned';

  @override
  String get cabinSelection_legendSelected => 'Selected';

  @override
  String get cabinSelection_legendEmpty => 'Unassigned';

  @override
  String get cabinSelection_legendFaulty => 'Faulty';

  @override
  String cabinSelection_summaryItems(String count) {
    return '$count items';
  }

  @override
  String cabinSelection_summaryDrawers(String count) {
    return '$count drawers';
  }

  @override
  String cabinSelection_summaryCabins(String count) {
    return '$count cabinets';
  }

  @override
  String get cabinSelection_clearSelection => 'Clear selection';

  @override
  String cabinAssignmentList_footer(String count) {
    return '$count items';
  }

  @override
  String get cabinAssignmentList_limitsColumn => 'Min/Crit/Max';

  @override
  String get cabinAssignmentList_levelColumn => 'Level';

  @override
  String get cabinAssignmentList_levelCritical => 'Critical';

  @override
  String get cabinAssignmentList_levelLow => 'Low';

  @override
  String get cabinAssignmentList_levelNormal => 'Normal';

  @override
  String get cabinSelection_stripHint => 'Tap a cabinet to see its layout';

  @override
  String cabinSelection_selectedCountBadge(int count) {
    return '$count selected';
  }

  @override
  String get cabinAssignmentList_cabinColumn => 'Cabinet';

  @override
  String get unload_hint_noReturnDrawerInCabin => 'No return drawer is defined in this cabinet';

  @override
  String get dateFilter_startTime => 'Start Time';

  @override
  String get dateFilter_endTime => 'End Time';

  @override
  String get tableCore_stationTransactionTimeColumn => 'Time';

  @override
  String get tableCore_stationTransactionBeforeQuantityColumn => 'Quantity Before';

  @override
  String get tableCore_stationTransactionRfidTagColumn => 'RFID Tag No';

  @override
  String get authorization_table_isActiveColumn => 'Active';

  @override
  String get patientInventory_table_tcNoColumn => 'National ID';

  @override
  String get patientInventory_table_genderColumn => 'Gender';

  @override
  String get patientInventory_table_birthDateColumn => 'Date of Birth';

  @override
  String get patientInventory_table_medicineCodeColumn => 'Drug No';

  @override
  String get tableCore_unorderedLoadedMaterialMedicineCodeColumn => 'Drug No';

  @override
  String get hospitalStock_table_barcodeColumn => 'Barcode';

  @override
  String get tableCore_stockTransactionMedicineCodeColumn => 'Drug No';

  @override
  String report_materialUsage_totalQuantityLabel(String total) {
    return 'Total Quantity: $total';
  }

  @override
  String get report_materialUsage_totalLabel => 'Total';

  @override
  String get refillList_form_addSectionTitle => 'Add Medicines';

  @override
  String refillList_form_listSectionTitle(int count) {
    return 'Medicines in List ($count)';
  }

  @override
  String get refillList_form_searchHint => 'Search by medicine name or barcode';

  @override
  String get refillList_form_selectAll => 'Select all';

  @override
  String refillList_form_addSelectedButton(int count) {
    return 'Add Selected ($count)';
  }

  @override
  String get refillList_form_emptyListHint =>
      'No medicines in the list. Check medicines on the left and press \"Add Selected\".';

  @override
  String get refillList_form_noCandidates => 'No medicines found for this type';

  @override
  String get refillList_form_clearListButton => 'Clear List';

  @override
  String refillList_form_totalLabel(int count, String quantity) {
    return '$count medicines · Total refill: $quantity';
  }

  @override
  String refillList_form_currentStockLabel(String quantity) {
    return 'Current: $quantity';
  }

  @override
  String get refillList_form_inListBadge => 'In list';

  @override
  String refillList_form_suggestedLabel(String quantity) {
    return 'Suggested: $quantity';
  }

  @override
  String get refillList_form_removeTooltip => 'Remove from list';

  @override
  String get refillList_printTooltip => 'Print';

  @override
  String get refillList_print_noDetails => 'This list has no medicines to print';

  @override
  String get refillList_print_stationLabel => 'Station';

  @override
  String get refillList_print_fillingColumn => 'Refill';

  @override
  String get refillList_print_currentColumn => 'Current';

  @override
  String get cabinDesign_serum_lidCountLabel => 'Number of lids';

  @override
  String get cabinDesign_serum_lidCountHint =>
      'This is a standalone serum cabinet. The number of lids can\'t be read from the card; select how many lids the cabinet has and continue saving.';

  @override
  String cabinDesign_serum_lidLabel(int lidNo) {
    return 'Serum Lid $lidNo';
  }

  @override
  String get cabinDesign_serum_addLidButton => 'Add Lid';

  @override
  String cabinDesign_serum_lidLimitError(int max) {
    return 'A serum cabinet can have at most $max lids.';
  }

  @override
  String get cabinDesign_serum_removeLidButton => 'Delete Lid';

  @override
  String cabinDesign_serum_removeLidConfirm(String lidName) {
    return 'Delete $lidName? The lid\'s shelf and tray layout will be deleted too.';
  }

  @override
  String cabinDesign_serum_removeLastLidConfirm(String cabinName) {
    return 'This is the cabinet\'s last lid. Deleting it will also delete the \"$cabinName\" cabinet. Do you confirm?';
  }

  @override
  String get cabinDesign_serum_lidHasAssignmentsError =>
      'This lid has medicine assignments; remove them before deleting it.';

  @override
  String cabinOperation_openShelfDeleteRemovedOthersWarning(int count) {
    return 'The assignment was deleted, but the service also deleted the assignments of $count other medicine(s) in the same location. A single-assignment delete service is needed; please inform your system administrator.';
  }

  @override
  String common_stockWithMeasure(String amount, String unit, String count) {
    return '$amount $unit ($count pcs)';
  }

  @override
  String get cabinOperation_openBottle_dialogTitle => 'Opened Bottle';

  @override
  String cabinOperation_openBottle_dialogMessage(String medicine, String amount, String unit) {
    return '$medicine: According to recorded stock, one of the bottles contains $amount $unit. This bottle will be included in the operation. Do you confirm?';
  }

  @override
  String get report_refund_patientTypeTooltip => 'Patient Refund List';

  @override
  String get report_refund_refundTypeTooltip => 'Refund List';

  @override
  String get report_refund_missingTypeTooltip => 'Missing Refund List';

  @override
  String get report_refund_pharmacyTypeTooltip => 'Pharmacy Refund List';

  @override
  String get report_refund_tabPatient => 'Patient return';

  @override
  String get report_refund_tabRefund => 'Return';

  @override
  String get report_refund_tabMissing => 'Missing return';

  @override
  String get report_refund_tabPharmacy => 'Return to pharmacy';

  @override
  String get report_refund_cabinColumn => 'Cabinet';

  @override
  String get report_refund_returnFormColumn => 'Refund Method';

  @override
  String get report_refund_materialCodeColumn => 'Material Code';

  @override
  String get report_refund_barcodeColumn => 'Barcode';

  @override
  String get report_refund_materialNameColumn => 'Material Name';

  @override
  String get report_refund_quantityColumn => 'Refund Quantity';

  @override
  String get report_refund_descriptionColumn => 'Description';

  @override
  String get report_refund_patientCodeColumn => 'Patient Code';

  @override
  String get report_refund_patientTcNoColumn => 'Patient ID No';

  @override
  String get report_refund_patientNameColumn => 'Patient Name';

  @override
  String get report_refund_operationDateColumn => 'Operation Date';

  @override
  String get report_refund_refundDateColumn => 'Refund Date';

  @override
  String get report_refund_refundReceiveDateColumn => 'Refund Receipt Date';

  @override
  String get report_refund_collectUserColumn => 'Collected From Cabinet By';

  @override
  String get report_refund_pharmacyReceiveUserColumn => 'Received at Pharmacy By';

  @override
  String get report_refund_refundUserColumn => 'Refunded By';

  @override
  String intake_hint_redirectedFrom(String stationName) {
    return 'Redirected from $stationName';
  }

  @override
  String get cabinDesign_serum_compartmentLabel => 'Compartments';

  @override
  String get cabinDesign_serum_compartmentDecreaseTooltip => 'Remove compartment';

  @override
  String get cabinDesign_serum_compartmentIncreaseTooltip => 'Add compartment';

  @override
  String get cabinDesign_serum_compartmentsHint =>
      'Trays on an unlocked shelf can be divided front to back. Each compartment holds one medicine.';

  @override
  String get cabinDesign_serum_compartmentsRequireUnlockHint =>
      'Tray compartments are only available on unlocked shelves.';

  @override
  String get cabinDesign_serum_frontLabel => 'Front';

  @override
  String get cabinDesign_serum_backLabel => 'Back';

  @override
  String cabinOperation_trayCompartmentLabel(String no) {
    return 'Compartment $no';
  }

  @override
  String get cabinOperation_trayCompartmentFrontTag => 'Front';

  @override
  String get cabinOperation_trayCompartmentBackTag => 'Back';

  @override
  String cabinOperation_trayCompartmentFill(String filled, String total) {
    return '$filled/$total compartments';
  }

  @override
  String get cabinOperation_trayCompartmentsAssignHint =>
      'Select a compartment to assign or edit its medicine. Compartment 1 is at the front.';

  @override
  String get cabinOperation_trayCompartmentsSelectHint =>
      'Select the compartments to process. Compartment 1 is at the front.';

  @override
  String cabinOperation_shelfSelectMessage(String count) {
    return 'There are $count medicines here. Select the ones to include in this operation.';
  }

  @override
  String get cabinOperation_shelfAssignMessage => 'Select a medicine to edit or add a new one.';

  @override
  String cabinOperation_applySelection(String count) {
    return 'Apply selection ($count)';
  }

  @override
  String cabinOperation_stockCount(String count) {
    return 'Stock $count';
  }

  @override
  String get cabinOperation_stockNormal => 'Normal';

  @override
  String get cabinOperation_stockLow => 'Low';

  @override
  String get cabinOperation_stockCritical => 'Critical';

  @override
  String get cabinOperation_stockEmpty => 'Out of stock';

  @override
  String get cabinOperation_notSelectable => 'not selectable';

  @override
  String assignment_idle_serumCompartmentLocationLabel(String shelf, String tray, String compartment) {
    return 'Serum — Shelf $shelf, T-$tray, Compartment $compartment';
  }

  @override
  String assignment_serumCompartmentTargetLabel(String shelf, String tray, String compartment) {
    return 'Shelf $shelf · T-$tray · Compartment $compartment';
  }

  @override
  String get user_newPasswordLabel => 'New Password';

  @override
  String get user_newPasswordHint => 'Leave empty to keep the current password';

  @override
  String excessStock_alertTooltip(int count) {
    return '$count cabin inconsistencies (excess stock)';
  }

  @override
  String get excessStock_dialogTitle => 'Cabin Inconsistencies';

  @override
  String get excessStock_dialogSubtitle => 'Medicines placed in the cabin outside an operation. Select the ones to resolve; when the drawer opens, remove the medicine and close the drawer.';

  @override
  String get excessStock_emptyTitle => 'No inconsistencies to resolve';

  @override
  String excessStock_location(int drawer, int cell) {
    return 'Drawer $drawer · Cell $cell';
  }

  @override
  String get excessStock_selectAll => 'Select all';

  @override
  String excessStock_resolveButton(int count) {
    return 'Resolve Selected ($count)';
  }

  @override
  String get excessStock_noTag => 'No tag, cannot be verified by RFID';

  @override
  String excessStock_drawerProgress(int current, int total) {
    return 'Drawer $current/$total';
  }

  @override
  String get excessStock_hint_scanning => 'Scanning the cabin, please wait';

  @override
  String get excessStock_hint_drawerOpen => 'Remove the listed medicines from the drawer and close it';

  @override
  String get excessStock_hint_verifying => 'Drawer closed, scanning the cabin';

  @override
  String excessStock_hint_stillPresent(int count) {
    return '$count medicine(s) are still read in the cabin. Open the drawer and remove them, or leave these records and continue';
  }

  @override
  String get excessStock_action_reopen => 'Open Drawer and Remove';

  @override
  String get excessStock_action_skip => 'Leave and Continue';

  @override
  String get excessStock_action_back => 'Back to List';

  @override
  String get excessStock_status_pending => 'To remove';

  @override
  String get excessStock_status_removed => 'Removed';

  @override
  String get excessStock_status_stillPresent => 'Still in cabin';

  @override
  String get excessStock_status_skipped => 'Left';

  @override
  String get excessStock_doneTitle => 'Inconsistency resolution completed';

  @override
  String excessStock_doneSummary(int resolved, int skipped) {
    return '$resolved record(s) resolved, $skipped left.';
  }

  @override
  String excessStock_unlocated(int count) {
    return 'The drawer of $count record(s) could not be found; resolve them in the manager.';
  }

  @override
  String get excessStock_action_end => 'End Operation';

  @override
  String get excessStock_hint_endAfterStep => 'Ending the operation; close the drawer if it is open';
}
