// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get common_selectCellTitle => 'Sélectionner une case';

  @override
  String get common_noAssignmentBadge => 'Non attribué';

  @override
  String get common_drugAssignedBadge => 'Médicament attribué';

  @override
  String get common_patientAssignedBadge => 'Patient attribué';

  @override
  String get common_noCabinDataTitle => 'Aucune donnée de cabine trouvée';

  @override
  String get common_noCabinDataDescription =>
      'La cabine n\'est peut-être pas encore configurée\nou la connexion n\'a pas pu être établie.';

  @override
  String get common_noResultsTitle => 'Aucun résultat trouvé';

  @override
  String get common_noResultsDescription => 'Essayez de modifier vos critères de recherche.';

  @override
  String get common_retryButton => 'Réessayer';

  @override
  String get common_completeButton => 'Terminer';

  @override
  String get common_cancelButton => 'Annuler';

  @override
  String get common_barcodeLabel => 'Code-barres';

  @override
  String get common_pageNotFound => 'Page introuvable';

  @override
  String get common_pageNotFoundDescription => 'Cet écran n\'existe pas dans cette version ou vous n\'y avez pas accès.';

  @override
  String get common_backToHomeButton => 'Retour à l\'accueil';

  @override
  String get common_minLabel => 'Min';

  @override
  String get common_maxLabel => 'Max';

  @override
  String get common_criticalLabel => 'Critique';

  @override
  String get common_boolYes => 'Oui';

  @override
  String get common_boolNo => 'Non';

  @override
  String get common_action_discharge => 'Sortie du patient';

  @override
  String get auth_loginSubtitle => 'Connectez-vous au système';

  @override
  String get auth_loginTitle => 'Se connecter';

  @override
  String get auth_loggingIn => 'Connexion…';

  @override
  String get auth_orDivider => 'ou';

  @override
  String get auth_badgeTileTitle => 'Carte administrateur';

  @override
  String get auth_badgeTileHint => 'Approchez la carte du lecteur';

  @override
  String get auth_badgeWaitingTitle => 'Approchez votre carte du lecteur';

  @override
  String get auth_badgeWaitingHint => 'La session s\'ouvre dès la lecture de la carte.';

  @override
  String get auth_badgeFieldLabel => 'Numéro de carte';

  @override
  String get auth_errorHint => 'Vérifiez vos informations et réessayez.';

  @override
  String get auth_emailLabel => 'E-mail / Nom d\'utilisateur';

  @override
  String get auth_passwordLabel => 'Mot de passe';

  @override
  String get auth_loginButton => 'Se connecter';

  @override
  String get auth_genericError => 'Une erreur s\'est produite';

  @override
  String get dashboard_appBarTitle => 'GESTION DES ARMOIRES À MÉDICAMENTS';

  @override
  String get topBar_systemNormal => 'Système normal';

  @override
  String get topBar_serverUnreachable => 'Serveur injoignable';

  @override
  String get topBar_homeTab => 'Accueil';

  @override
  String get topBar_menuTab => 'Menu';

  @override
  String get menuPage_searchHint => 'Rechercher dans le menu (ex. remplissage, retour)';

  @override
  String get menuPage_lockedHint => 'Les menus indisponibles sur cette armoire apparaissent verrouillés';

  @override
  String get menuPage_frequent => 'Fréquemment utilisé';

  @override
  String get menuPage_noAccess => 'Pas d\'accès';

  @override
  String get topBar_menuLocked => 'Menu verrouillé · opération en cours';

  @override
  String get topBar_alertQr => 'Code QR';

  @override
  String get topBar_alertInconsistency => 'Incohérence';

  @override
  String get topBar_alertExpiry => 'Péremption';

  @override
  String get topBar_alertOutOfCabin => 'Hors armoire';

  @override
  String home_qrBannerTitle(String count) {
    return 'Vous avez $count codes QR non scannés';
  }

  @override
  String get home_qrBannerHint => 'Scannez les codes QR des boîtes non scannées lors du retrait.';

  @override
  String get home_qrBannerAction => 'Scanner';

  @override
  String get home_activeStationService => 'Station et service actifs';

  @override
  String home_cabinCount(String count) {
    return '$count armoires';
  }

  @override
  String home_criticalCount(String count) {
    return '$count critiques';
  }

  @override
  String home_upcomingSummary(String patients, String items) {
    return '$patients patients · $items médicaments';
  }

  @override
  String get home_showAll => 'Tout';

  @override
  String get home_delayed => 'En retard';

  @override
  String home_minutesLeft(String minutes) {
    return '$minutes min restantes';
  }

  @override
  String get home_queued => 'En attente';

  @override
  String home_drugCount(String count) {
    return '$count médicaments';
  }

  @override
  String get home_takeAction => 'Prendre';

  @override
  String get home_unappliedTitle => 'Prescriptions non appliquées';

  @override
  String home_moreItems(String count) {
    return '+$count de plus';
  }

  @override
  String get screenSaver_tagline => 'Système intelligent de gestion des médicaments';

  @override
  String get screenSaver_systemsNormal => 'Tous les systèmes sont normaux';

  @override
  String get screenSaver_systemsAttention => 'Attention requise';

  @override
  String get screenSaver_networkOnline => 'Réseau connecté';

  @override
  String get screenSaver_networkOffline => 'Serveur injoignable';

  @override
  String get screenSaver_networkUnknown => 'En attente de connexion';

  @override
  String get screenSaver_upcomingTitle => 'Traitements à venir';

  @override
  String get screenSaver_patientsUnit => 'patients';

  @override
  String screenSaver_itemsSuffix(String count) {
    return '· $count éléments';
  }

  @override
  String get screenSaver_upcomingEmpty => 'Aucun traitement à venir';

  @override
  String get screenSaver_upcomingEmptyHint => 'Aucun traitement planifié.';

  @override
  String get screenSaver_next => 'SUIVANT';

  @override
  String get screenSaver_delayed => 'EN RETARD';

  @override
  String get screenSaver_activityTitle => 'Activité des médicaments';

  @override
  String get screenSaver_activityEmpty => 'Aucun enregistrement';

  @override
  String get screenSaver_activityEmptyHint => 'Aucun mouvement de médicament à afficher.';

  @override
  String screenSaver_activityCount(String count) {
    return '$count mouvements';
  }

  @override
  String screenSaver_activityLast(String time) {
    return 'Dernier mouvement $time';
  }

  @override
  String get screenSaver_cabinTitle => 'État de l\'armoire';

  @override
  String get screenSaver_envTitle => 'Conditions ambiantes';

  @override
  String get screenSaver_envAllInRange => 'Tout dans la plage';

  @override
  String get screenSaver_envOutOfRange => 'Valeur hors plage';

  @override
  String get screenSaver_noData => 'Aucune donnée';

  @override
  String screenSaver_range(String range) {
    return 'Plage $range';
  }

  @override
  String screenSaver_batteryCharge(String percent) {
    return 'Charge $percent %';
  }

  @override
  String get screenSaver_tapToStart => 'Touchez l\'écran pour commencer';

  @override
  String get dashboard_logoutTooltip => 'Se déconnecter';

  @override
  String get dashboard_loginBarButton => 'Se connecter';

  @override
  String get dashboard_kpiActivePatients => 'Patients actifs';

  @override
  String get dashboard_kpiCompletedOps => 'Opérations terminées';

  @override
  String get dashboard_kpiPendingPrescriptions => 'Ordonnances en attente';

  @override
  String get dashboard_kpiCriticalAlerts => 'Alertes critiques';

  @override
  String get dashboard_cabinStatusHeader => 'ÉTAT DE LA CABINE';

  @override
  String get dashboard_cabinStatusLabel => 'État de la cabine';

  @override
  String get dashboard_kpiLoadError => 'Échec du chargement des données KPI';

  @override
  String get dashboard_cabinLoadError => 'Échec du chargement des données de la cabine';

  @override
  String get dashboard_treatmentsLoadError => 'Impossible de charger les traitements à venir';

  @override
  String get dashboard_sktLoadError => 'Échec du chargement des données de péremption';

  @override
  String get assignment_assignBedPlaceholder => 'Sélectionnez une case dans le\npanneau central pour attribuer un lit.';

  @override
  String get assignment_assignDrugPlaceholder =>
      'Sélectionnez une case dans le\npanneau central pour effectuer une attribution.';

  @override
  String get assignment_hospitalizationSectionLabel => 'PATIENT / ADMISSION';

  @override
  String get assignment_hospitalizationSelectorHint => 'Sélectionner une admission...';

  @override
  String get assignment_selectHospitalizationDialogTitle => 'Sélectionner une admission';

  @override
  String get assignment_drugSectionLabel => 'MÉDICAMENT';

  @override
  String get assignment_drugSelectorHint => 'Sélectionner un médicament...';

  @override
  String get assignment_selectDrugDialogTitle => 'Sélectionner un médicament';

  @override
  String get assignment_quantitySectionLabel => 'QUANTITÉ';

  @override
  String get assignment_saveAssignmentButton => 'Enregistrer l\'attribution';

  @override
  String get assignment_removeAssignmentButton => 'Supprimer l\'attribution';

  @override
  String get assignment_changeAssignmentButton => 'Modifier l\'attribution';

  @override
  String get assignment_roomBedLabel => 'Chambre / Lit';

  @override
  String get assignment_serviceLabel => 'Service';

  @override
  String get assignment_cellNotFoundError => 'Case sélectionnée introuvable';

  @override
  String get assignment_patientSavedSuccess => 'Attribution du patient enregistrée avec succès';

  @override
  String get assignment_patientRemovedSuccess => 'Attribution du patient supprimée';

  @override
  String get fault_selectCellPlaceholder => 'Sélectionnez une case dans le\npanneau central pour signaler une panne.';

  @override
  String get fault_descriptionSectionLabel => 'DESCRIPTION';

  @override
  String get fault_descriptionHint => 'Décrivez la panne...';

  @override
  String get fault_faultSegmentLabel => 'PANNE';

  @override
  String get fault_maintenanceSegmentLabel => 'MAINTENANCE';

  @override
  String get fault_historySectionLabel => 'HISTORIQUE';

  @override
  String get fault_historyStatusCompleted => 'Résolu';

  @override
  String get fault_historyStatusMaintenance => 'Maintenance';

  @override
  String get fault_historyStatusFault => 'Panne';

  @override
  String get fault_historyActiveBadge => 'Actif';

  @override
  String fault_activeFaultBanner(String label) {
    return 'Cette case a un enregistrement $label actif. La confirmation clôturera cet enregistrement.';
  }

  @override
  String get fault_reportFaultButton => 'Signaler une panne';

  @override
  String get fault_closeFaultButton => 'Clôturer l\'enregistrement';

  @override
  String get fault_newRecordEyebrow => 'NOUVEL ENREGISTREMENT';

  @override
  String get fault_historyEyebrow => 'HISTORIQUE';

  @override
  String get fault_activeFaultTitle => 'Cette case a une panne ouverte';

  @override
  String get fault_activeMaintenanceTitle => 'Cette case a une maintenance ouverte';

  @override
  String get fault_activeRecordHint => 'Remplissage, prise et autres opérations sont bloqués sur cette case.';

  @override
  String get fault_recordCreatedSuccess => 'Enregistrement de panne créé.';

  @override
  String get fault_recordClosedSuccess => 'Enregistrement de panne clôturé.';

  @override
  String get cabin_mobileTypeLabel => 'MOBILE';

  @override
  String get cabin_mobileDrawerTitle => 'Tiroir mobile';

  @override
  String cabin_cellCountLabel(int count) {
    return '$count cases';
  }

  @override
  String get cabin_drawerStatsLabel => 'Tiroirs';

  @override
  String cabin_statsFullEmpty(int full, int empty) {
    return '$full pleins · $empty vides';
  }

  @override
  String get cabin_touchDrawerHint => 'Touchez un tiroir';

  @override
  String get cabin_mobileGridPlaceholder => 'La grille de cases de la cabine mobile sera affichée';

  @override
  String get cabin_masterGridPlaceholder => 'Les structures internes Cubique · Dose unitaire · Sérum seront affichées';

  @override
  String get cabin_kubikTypeLabel => 'CUBIQUE';

  @override
  String get cabin_serumDrawerName => 'Tiroir sérum';

  @override
  String get cabin_kubikDrawerName => 'Tiroir cubique';

  @override
  String get cabin_unitDoseDrawerName => 'Tiroir dose unitaire';

  @override
  String get cabin_closetDrawerName => 'Placard';

  @override
  String get cabin_mobileDrawerName => 'Tiroir mobile';

  @override
  String get cabin_serumRackView => 'Vue en rack';

  @override
  String get cabin_serumViewTitle => 'Vue sérum';

  @override
  String get cabin_serumViewTodo => 'À FAIRE : sera complété une fois la structure interne du sérum finalisée';

  @override
  String get cabin_openButton => 'Ouvrir';

  @override
  String get cabin_assignDrugButton => 'Attribuer un médicament';

  @override
  String get cabin_bannerPatientAssign => 'Attribution de patient — attribuez un patient / une admission aux cases.';

  @override
  String get cabin_bannerDrugAssign =>
      'Attribution de médicament — attribuez des médicaments aux cases, définissez les valeurs min/max/critique.';

  @override
  String get cabin_bannerDrugFill => 'Remplissage de médicament — touchez la case à remplir, saisissez la quantité.';

  @override
  String get cabin_bannerDrugCount =>
      'Comptage de stock — saisissez la quantité réelle, le système calculera la différence.';

  @override
  String get cabin_bannerFault => 'Panne — marquez la case défectueuse et saisissez une description.';

  @override
  String get cabin_statusWorking => 'Opérationnel';

  @override
  String get cabin_statusFaultRecord => 'Enregistrement de panne';

  @override
  String get cabin_statusMaintenanceRecord => 'Enregistrement de maintenance';

  @override
  String get cabin_modeAssignLabel => 'Attribution de médicament';

  @override
  String get cabin_modeFillLabel => 'Remplissage de médicament';

  @override
  String get cabin_modeCountLabel => 'Comptage de médicament';

  @override
  String get cabin_modeFaultLabel => 'Panne de tiroir';

  @override
  String get cabin_operationPanelAssign => 'ATTRIBUTION DE MÉDICAMENT';

  @override
  String get cabin_operationPanelFill => 'REMPLISSAGE DE MÉDICAMENT';

  @override
  String get cabin_operationPanelCount => 'COMPTAGE DE MÉDICAMENT';

  @override
  String get cabin_operationPanelFault => 'SIGNALER UNE PANNE';

  @override
  String get cabin_legendAssignEmpty => 'Case vide (attribuer)';

  @override
  String get cabin_legendAssignAssigned => 'Médicament attribué';

  @override
  String get cabin_legendAssignFault => 'En panne';

  @override
  String get cabin_legendAssignMaintenance => 'En maintenance';

  @override
  String get cabin_legendPatientAssigned => 'Patient attribué';

  @override
  String get cabin_legendFilled => 'Rempli';

  @override
  String get cabin_legendFillEmpty => 'Vide (aucun remplissage nécessaire)';

  @override
  String get cabin_legendCountAssigned => 'À compter (contient un médicament)';

  @override
  String get cabin_legendCountLow => 'Stock faible';

  @override
  String get cabin_legendCountEmpty => 'Vide (ignorer)';

  @override
  String get cabin_legendFaultNormal => 'Fonctionnement normal';

  @override
  String get cabin_legendFaultReported => 'Panne signalée';

  @override
  String get cabin_legendFaultEmpty => 'Case vide';

  @override
  String get wizard_sidebarTitle => 'Configuration de la cabine';

  @override
  String get wizard_sidebarSubtitle => 'Configuration d\'un nouvel appareil';

  @override
  String get wizard_step1SidebarTitle => 'Type de cabine';

  @override
  String get wizard_step1SidebarDesc => 'Standard ou mobile';

  @override
  String get wizard_step2SidebarTitle => 'Informations de base';

  @override
  String get wizard_step2SidebarDesc => 'Nom, emplacement, connexion';

  @override
  String get wizard_step3SidebarTitle => 'Périmètre de service';

  @override
  String get wizard_step3SidebarDesc => 'Définitions de service ou de chambre';

  @override
  String get wizard_step4SidebarTitle => 'Structure des tiroirs';

  @override
  String get wizard_step4SidebarDesc => 'Scan ou saisie manuelle';

  @override
  String get wizard_step5SidebarTitle => 'Résumé';

  @override
  String get wizard_step5SidebarDesc => 'Vérifier et terminer';

  @override
  String get wizard_step1Header => 'Sélectionner le type de cabine';

  @override
  String get wizard_step1Subtitle =>
      'Précisez le type de cabine que vous souhaitez gérer. Ce choix déterminera les étapes suivantes.';

  @override
  String get wizard_cabinTypeNote => 'Le type de cabine ne peut pas être modifié ultérieurement.';

  @override
  String get wizard_masterCabinSpec1 => 'Cubique / Dose unitaire';

  @override
  String get wizard_masterCabinSpec2 => 'Par service';

  @override
  String get wizard_masterCabinDescription =>
      'Cabine murale ou autoportante combinant des tiroirs cubiques et à dose unitaire.';

  @override
  String get wizard_mobileCabinSpec1 => 'Sur roulettes';

  @override
  String get wizard_mobileCabinSpec2 => 'Par chambre';

  @override
  String get wizard_mobileCabinDescription =>
      'Unité de médication portable à 4 rangées, montée sur roulettes, conçue pour les tournées de service.';

  @override
  String get wizard_step2Header => 'Informations de base';

  @override
  String get wizard_step2Subtitle =>
      'Saisissez le nom de la cabine, son emplacement et les paramètres de connexion de l\'appareil.';

  @override
  String get wizard_cabinNameLabel => 'Nom de la cabine';

  @override
  String get wizard_cabinNameHint => 'ex. CB-304';

  @override
  String get wizard_connectionSettingsLabel => 'PARAMÈTRES DE CONNEXION';

  @override
  String get wizard_noComPortWarning => 'Aucun port COM actif trouvé. Assurez-vous que les pilotes sont installés.';

  @override
  String get wizard_antennaSettingsLabel => 'PARAMÈTRES D\'ANTENNE';

  @override
  String get wizard_ipAddressLabel => 'Adresse IP';

  @override
  String get wizard_testConnectionButton => 'Tester la connexion';

  @override
  String get wizard_step3Header => 'Périmètre de service';

  @override
  String get wizard_step3Subtitle => 'Définitions de service ou de chambre.';

  @override
  String get wizard_roomBedSelectionLabel => 'SÉLECTION DE CHAMBRE ET DE LIT';

  @override
  String get wizard_scanTitle => 'Scanner l\'appareil';

  @override
  String get wizard_scanDescription =>
      'La structure des tiroirs de la cabine connectée sera lue automatiquement via le port série.';

  @override
  String get wizard_startScanButton => 'Démarrer le scan';

  @override
  String get wizard_scanningStatus => 'Scan de la cabine en cours...';

  @override
  String wizard_scanSuccessBanner(int count) {
    return 'Scan réussi — $count tiroirs trouvés';
  }

  @override
  String get wizard_scanSuccessDescription =>
      'La disposition interne de la cabine a été lue avec succès depuis l\'appareil. Confirmez la structure ci-dessous.';

  @override
  String get wizard_scanWrongStructure =>
      'Si la structure est incorrecte, revenez en arrière et vérifiez les détails de connexion.';

  @override
  String get wizard_rescanButton => 'Rescanner';

  @override
  String get wizard_scanErrorBanner => 'Échec du scan. Vérifiez la connexion du port COM et réessayez.';

  @override
  String get wizard_scanLogConnecting => 'Connexion au port série…';

  @override
  String get wizard_scanLogFetchingMetadata => 'Chargement des définitions de tiroirs…';

  @override
  String get wizard_scanLogSearchingManager => 'Recherche de la carte de gestion…';

  @override
  String get wizard_scanLogScanningCards => 'Scan des cartes de contrôle…';

  @override
  String get wizard_scanLogDrawerFound => 'Tiroir trouvé';

  @override
  String wizard_drawerLabel(int index) {
    return 'TIROIR $index';
  }

  @override
  String wizard_cellCountLabel(int count) {
    return '$count cases';
  }

  @override
  String wizard_rowCountLabel(int count) {
    return '$count rangées';
  }

  @override
  String get wizard_drawerCountLabel => 'Nombre de tiroirs';

  @override
  String get wizard_addRowButton => 'Ajouter une rangée';

  @override
  String get wizard_removeLastRowButton => 'Supprimer la dernière rangée';

  @override
  String get wizard_step5Header => 'Résumé et finalisation';

  @override
  String get wizard_step5Subtitle =>
      'Confirmez les informations saisies. La configuration sera finalisée après confirmation.';

  @override
  String get wizard_summaryCabinInfoTitle => 'INFORMATIONS SUR LA CABINE';

  @override
  String get wizard_summaryServiceScopeTitle => 'PÉRIMÈTRE DE SERVICE';

  @override
  String get wizard_summaryDrawerStructureTitle => 'STRUCTURE DES TIROIRS';

  @override
  String get wizard_summaryCabinPreviewTitle => 'APERÇU DE LA CABINE';

  @override
  String get wizard_summaryLabelType => 'Type';

  @override
  String get wizard_summaryLabelName => 'Nom';

  @override
  String get wizard_summaryLabelStation => 'Station';

  @override
  String get wizard_summaryLabelRoomCount => 'Nombre de chambres';

  @override
  String get wizard_summaryLabelRooms => 'Chambres';

  @override
  String get wizard_summaryLabelBeds => 'Lits';

  @override
  String get wizard_summaryLabelDrawerCount => 'Nombre de tiroirs';

  @override
  String get wizard_summaryLabelTotalDrawers => 'Total des tiroirs';

  @override
  String wizard_summaryLabelDrawerIndexed(int index) {
    return 'Tiroir $index';
  }

  @override
  String get wizard_summaryTypeMobile => 'Cabine mobile';

  @override
  String get wizard_summaryTypeStandard => 'Cabine standard';

  @override
  String get wizard_summaryLabelComPort => 'Port COM';

  @override
  String get wizard_summaryLabelDvrIp => 'IP DVR';

  @override
  String get wizard_summaryLabelRfidAddress => 'Adresse RFID';

  @override
  String get wizard_summaryLabelRfidPort => 'Port RFID';

  @override
  String get wizard_savingMessage => 'Enregistrement de la cabine…';

  @override
  String get wizard_successTitle => 'Configuration terminée !';

  @override
  String wizard_successMessage(String cabinName) {
    return '$cabinName a été ajouté avec succès au système.';
  }

  @override
  String wizard_successCabinId(int id) {
    return 'ID de la cabine : #$id';
  }

  @override
  String get wizard_successReloginPrompt => 'Vous devez vous connecter pour continuer.';

  @override
  String get wizard_successLoginButton => 'Se connecter';

  @override
  String get wizard_successDashboardButton => 'Aller au tableau de bord';

  @override
  String get wizard_errorTitle => 'Échec de l\'enregistrement';

  @override
  String get wizard_retryButton => 'Retour et réessayer';

  @override
  String get wizard_restore_checkingMessage => 'Recherche d\'une installation existante pour cet appareil…';

  @override
  String get wizard_restore_foundTitle => 'Installation existante trouvée';

  @override
  String wizard_restore_foundDescription(String stationName, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count cabines', one: '1 cabine');
    return 'Cet ordinateur est enregistré sur la station $stationName avec $_temp0. Vous pouvez continuer avec cette installation sans relancer l\'assistant.';
  }

  @override
  String get wizard_restore_primaryBadge => 'Cabine principale';

  @override
  String get wizard_restore_passiveBadge => 'Passive';

  @override
  String get wizard_restore_noDesignWarning =>
      'La disposition des tiroirs de la cabine principale n\'a pas été enregistrée ; l\'installation précédente a peut-être été interrompue.';

  @override
  String get wizard_restore_passiveWarning => 'La cabine principale est passive dans le système.';

  @override
  String get wizard_restore_continueButton => 'Continuer avec cette installation';

  @override
  String get wizard_restore_newSetupButton => 'Nouvelle installation';

  @override
  String get wizard_restore_newSetupHint =>
      'Une nouvelle installation crée un enregistrement de cabine supplémentaire pour cette station.';

  @override
  String get wizard_restore_checkErrorTitle => 'Impossible de vérifier l\'installation existante';

  @override
  String get wizard_restore_proceedToSetupButton => 'Passer à l\'installation';

  @override
  String get settings_title => 'Paramètres';

  @override
  String get settings_systemConfigTitle => 'CONFIGURATION SYSTÈME';

  @override
  String get settings_appearanceLabel => 'Apparence';

  @override
  String get settings_generalLabel => 'Général';

  @override
  String get assignment_patientUpdatedSuccess => 'Attribution du patient mise à jour avec succès';

  @override
  String get fault_selectSlotPlaceholder =>
      'Sélectionnez un tiroir dans le\npanneau de gauche pour signaler une panne.';

  @override
  String get assignment_bedSectionLabel => 'Sélection du lit';

  @override
  String get assignment_serviceSelectorHint => 'Sélectionner un service';

  @override
  String get assignment_roomSelectorHint => 'Sélectionner une chambre';

  @override
  String get assignment_bedSelectorHint => 'Sélectionner un lit';

  @override
  String get assignment_patientLabel => 'PATIENT';

  @override
  String get settings_languageTitle => 'LANGUE';

  @override
  String get settings_languageSubtitle => 'Langue de l\'interface';

  @override
  String get emptyState_cabinDataTitle => 'Données de la cabine introuvables';

  @override
  String get emptyState_cabinDataDescription =>
      'La cabine n\'est peut-être pas encore configurée\nou la connexion n\'a pas pu être établie.';

  @override
  String get emptyState_noResultsTitle => 'Aucun résultat trouvé';

  @override
  String get emptyState_noResultsDescription => 'Essayez de modifier vos critères de recherche.';

  @override
  String get emptyState_noCellSelectedTitle => 'Aucune case sélectionnée';

  @override
  String get emptyState_noCellSelectedDescription => 'Sélectionnez une case pour commencer le remplissage.';

  @override
  String get emptyState_noPatientTitle => 'Aucun patient attribué';

  @override
  String get emptyState_noPatientDescription => 'Aucun patient n\'a encore été attribué à cette case.';

  @override
  String get emptyState_noPrescriptionTitle => 'Aucune ordonnance trouvée';

  @override
  String get emptyState_noPrescriptionDescription => 'Il n\'y a aucune ordonnance active pour ce patient.';

  @override
  String get emptyState_noOrderlessMedicineTitle => 'Aucun médicament sans ordonnance trouvé';

  @override
  String get emptyState_noOrderlessMedicineDescription =>
      'Aucun médicament n\'est défini dans le cabinet sous le statut sans ordonnance.';

  @override
  String get emptyState_noFreeMedicineTitle => 'Aucun médicament libre trouvé';

  @override
  String get emptyState_noFreeMedicineDescription =>
      'Aucun médicament n\'est défini dans le cabinet sous le statut libre/indépendant.';

  @override
  String get emptyState_noUrgentMedicineTitle => 'Aucun médicament d\'urgence trouvé';

  @override
  String get emptyState_noUrgentMedicineDescription =>
      'Aucun médicament n\'est défini dans le cabinet pour une utilisation d\'urgence.';

  @override
  String get emptyState_noCabinTitle => 'Aucune cabine trouvée';

  @override
  String get emptyState_noCabinDescription =>
      'Aucune cabine n\'a encore été définie. Veuillez définir une cabine pour continuer.';

  @override
  String get emptyState_networkErrorTitle => 'Pas de connexion Internet';

  @override
  String get emptyState_networkErrorDescription => 'Veuillez vérifier votre connexion réseau et réessayer.';

  @override
  String get emptyState_serverErrorTitle => 'Serveur inaccessible';

  @override
  String get emptyState_serverErrorDescription => 'Le serveur n\'a pas pu être atteint. Veuillez réessayer plus tard.';

  @override
  String get emptyState_errorTitle => 'Une erreur s\'est produite';

  @override
  String get emptyState_errorDescription =>
      'Une erreur inattendue s\'est produite. Veuillez réessayer ou contacter votre administrateur système.';

  @override
  String get emptyState_noDataTitle => 'Aucune donnée';

  @override
  String get emptyState_noDataDescription => 'Il n\'y a encore aucune donnée à afficher.';

  @override
  String get refund_noRefundableDrugs => 'Aucun médicament remboursable trouvé pour ce patient.';

  @override
  String get refund_selectPatient => 'Sélectionnez un patient dans la liste de gauche pour démarrer un retour.';

  @override
  String get waste_noWastableDrugs => 'Aucun médicament à éliminer trouvé.';

  @override
  String get waste_selectPatient => 'Sélectionnez un patient pour continuer.';

  @override
  String get common_confirmCancelButton => 'Annuler';

  @override
  String get common_dismissButton => 'Ignorer';

  @override
  String get common_action_saving => 'Enregistrement';

  @override
  String get common_action_drawerOpening => 'Ouverture du tiroir';

  @override
  String get common_action_connecting => 'Connexion en cours';

  @override
  String get common_action_processing => 'Traitement en cours...';

  @override
  String get common_cancelInfo_drawerClose => 'Pour annuler l\'opération, fermez le tiroir.';

  @override
  String get common_patientListTitle => 'Liste des patients';

  @override
  String common_patientCountSubtitle(int count) {
    return 'Total $count patients';
  }

  @override
  String get assignment_error_stationLoadFailed => 'Impossible de charger les informations de la station de la cabine';

  @override
  String get cabinStock_panel_title => 'Médicaments de la cabine attribués au patient';

  @override
  String get census_cancelDialog_title => 'Annuler le comptage';

  @override
  String get census_cancelDialog_message => 'Annuler l\'opération de comptage ?';

  @override
  String get census_action_start => 'Démarrer l\'inventaire';

  @override
  String get census_action_drawerOpen => 'Compter les médicaments';

  @override
  String get census_action_complete => 'Terminer le comptage';

  @override
  String get census_action_continue => 'Poursuivre le comptage';

  @override
  String get census_success_completed => 'Comptage terminé avec succès.';

  @override
  String get drugActivity_column_date => 'Date';

  @override
  String get drugActivity_column_time => 'Heure';

  @override
  String get drugActivity_column_patient => 'Patient';

  @override
  String get drugActivity_column_user => 'Utilisateur';

  @override
  String get drugActivity_column_material => 'Matériel';

  @override
  String get drugActivity_column_quantity => 'Quantité';

  @override
  String get drugActivity_column_movement => 'Mouvement';

  @override
  String get intake_cancelDialog_title => 'Annuler la prise';

  @override
  String get intake_cancelDialog_message => 'Aucun médicament pris pour l\'instant. Annuler la prise ?';

  @override
  String get intake_action_start => 'Démarrer la prise';

  @override
  String get intake_tab_free => 'Médicament libre';

  @override
  String get intake_label_selectedSuffix => 'sélectionnées';

  @override
  String get intake_hint_redirected => 'Redirigé';

  @override
  String get intake_action_enterWitness => 'Ajouter un témoin';

  @override
  String intake_label_dailyMax(String value) {
    return 'Max. quotidien $value';
  }

  @override
  String get intake_action_drawerOpen => 'Prendre les médicaments';

  @override
  String get intake_action_complete => 'Terminer la prise';

  @override
  String get intake_action_continue => 'Poursuivre la prise';

  @override
  String get intake_success_completed => 'Prise terminée avec succès.';

  @override
  String get intake_action_reportMissingStock => 'Signaler un stock manquant';

  @override
  String get myPatients_search_hint => 'Rechercher un patient, une chambre, un service...';

  @override
  String get refill_cancelDialog_title => 'Annuler le remplissage';

  @override
  String get refill_cancelDialog_message =>
      'Les médicaments seront considérés comme retirés du tiroir. Annuler le remplissage ?';

  @override
  String get refill_action_start => 'Démarrer le remplissage';

  @override
  String get refill_action_placeDrugs => 'Placer les médicaments';

  @override
  String get refill_action_complete => 'Terminer le remplissage';

  @override
  String get refill_action_continue => 'Poursuivre le remplissage';

  @override
  String get refill_success_completedMobile => 'Remplissage terminé avec succès.';

  @override
  String get refill_success_completedMaster => 'Remplissage terminé avec succès';

  @override
  String get refill_hint_selectDrawer =>
      'Sélectionnez un tiroir dans le panneau de gauche pour commencer le remplissage.';

  @override
  String get refill_hint_selectCell => 'Sélectionnez une case dans le tiroir.';

  @override
  String get refill_hint_cellError => 'Sélectionnez une case.';

  @override
  String get refill_label_countQty => 'Quantité comptée';

  @override
  String get refill_label_fillQty => 'Quantité de remplissage';

  @override
  String get refill_label_expiryDate => 'Péremption';

  @override
  String get refill_title_selectMedicines => 'Sélectionner les médicaments à remplir';

  @override
  String get refill_title_autoRefill => 'Remplissage automatique';

  @override
  String refill_label_selectedCount(int count) {
    return '$count sélectionné(s)';
  }

  @override
  String refill_label_cellCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count cases', one: '$count case');
    return '$_temp0';
  }

  @override
  String refill_label_multiMedicine(int count) {
    return '$count médicaments';
  }

  @override
  String get refill_label_targetCells => 'Cases à remplir';

  @override
  String refill_label_queueProgress(int done, int total) {
    return '$done / $total tiroirs';
  }

  @override
  String refill_label_current(String qty) {
    return 'Actuel : $qty';
  }

  @override
  String refill_chip_drawer(String address) {
    return 'Tiroir $address';
  }

  @override
  String refill_chip_drawerCell(String address, String cell) {
    return 'Tiroir $address - Case $cell';
  }

  @override
  String refill_subtitle_kubikCells(String address, int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count cases', one: '$count case');
    return 'Tiroir $address · $_temp0';
  }

  @override
  String get refill_status_done => 'Terminé';

  @override
  String get refill_status_open => 'Ouvert';

  @override
  String get refill_status_queued => 'En attente';

  @override
  String get refill_status_drawerOpen => 'Tiroir ouvert';

  @override
  String get refill_status_drawerOpening => 'Ouverture du tiroir';

  @override
  String get refill_hint_searchMedicine => 'Rechercher un médicament…';

  @override
  String get refill_hint_noMedicines => 'Aucun médicament attribué à cette cabine';

  @override
  String get refill_hint_autoQueueOrder =>
      'Les tiroirs sélectionnés s\'ouvrent un par un ; le suivant s\'ouvre une fois le tiroir actuel fermé.';

  @override
  String get refill_hint_confirmCloses => 'L\'enregistrement fermera le tiroir et ouvrira le suivant.';

  @override
  String get refill_action_startAuto => 'Démarrer le remplissage automatique';

  @override
  String get refill_action_completeFilling => 'Terminer le remplissage';

  @override
  String get refill_action_stop => 'Arrêter';

  @override
  String get refill_label_min => 'Min';

  @override
  String get refill_label_critical => 'Critique';

  @override
  String get refill_label_max => 'Max';

  @override
  String get refill_error_queueTitle => 'L\'opération n\'a pas pu être terminée';

  @override
  String get refill_error_queueMessage =>
      'Le remplissage de ce tiroir n\'a pas pu être enregistré. Veuillez reprendre les médicaments que vous avez placés.';

  @override
  String get refill_error_continueNext => 'Tiroir suivant';

  @override
  String get refill_error_endProcess => 'Terminer le processus';

  @override
  String get refill_status_failed => 'Échoué';

  @override
  String refill_label_cellProgress(int current, int total) {
    return 'Case $current/$total';
  }

  @override
  String refill_label_cellNo(int no) {
    return 'Case $no';
  }

  @override
  String get refill_action_nextCell => 'Case suivante';

  @override
  String get refill_hint_nextCellOpens => 'L\'enregistrement ferme cette case et ouvre la suivante.';

  @override
  String get refill_hint_selectionLocked => 'Remplissage en cours — sélection verrouillée.';

  @override
  String get refill_hint_idleExecution => 'Sélectionnez des médicaments à gauche pour démarrer le remplissage.';

  @override
  String get refund_success_title => 'Retour réussi';

  @override
  String get refund_success_message => 'Veuillez remettre le médicament retourné au pharmacien.';

  @override
  String get refund_panel_title => 'Médicaments remboursables';

  @override
  String get refund_action_checking => 'Vérification...';

  @override
  String get refund_action_refunding => 'Retour en cours...';

  @override
  String get refund_action_refund => 'Retourner';

  @override
  String get unappliedPrescription_panel_patientTitle => 'Patients';

  @override
  String get unload_cancelDialog_title => 'Annuler le déchargement';

  @override
  String get unload_cancelDialog_message => 'Aucun médicament retiré pour l\'instant. Annuler le déchargement ?';

  @override
  String get unload_action_start => 'Démarrer le déchargement';

  @override
  String get unload_action_drawerOpen => 'Retirer les médicaments';

  @override
  String get unload_action_complete => 'Terminer le déchargement';

  @override
  String get unload_action_continue => 'Poursuivre le déchargement';

  @override
  String get unload_success_completed => 'Déchargement terminé avec succès.';

  @override
  String get waste_panel_title => 'Médicaments à gaspiller/détruire';

  @override
  String get waste_action_wastage => 'Perte';

  @override
  String get waste_action_destruction => 'Destruction';

  @override
  String get waste_listTitle => 'Médicaments à perte ou destruction';

  @override
  String get waste_listHint => 'La quantité ne peut dépasser la dose administrée · fixe pour les médicaments mesurés';

  @override
  String get waste_hint_witnessNotRequired => 'Pas de témoin requis';

  @override
  String waste_label_applied(String dose) {
    return 'Administré $dose';
  }

  @override
  String get wastage_success_title => 'Gaspillage enregistré';

  @override
  String get wastage_success_message => 'Veuillez placer le médicament gaspillé dans le bac de gaspillage.';

  @override
  String get destruction_success_title => 'Destruction enregistrée';

  @override
  String get destruction_success_message =>
      'Veuillez éliminer le médicament conformément à la procédure de destruction.';

  @override
  String get assignment_success_created => 'Attribution du lit enregistrée avec succès.';

  @override
  String get assignment_success_deleted => 'Attribution du lit supprimée.';

  @override
  String get cabin_bannerCensus =>
      'Une fois le tiroir ouvert, sélectionnez les médicaments présents dans la cabine et terminez le comptage. Les médicaments dont le statut est « En attente de prise » peuvent être comptés ; les médicaments non sélectionnés sont considérés comme ayant une quantité de 0.';

  @override
  String get cabin_bannerIntake => 'Prise de médicament';

  @override
  String get cabin_bannerUnload => 'Déchargement de médicament';

  @override
  String get operationPanel_title_assign => 'ATTRIBUTION DE MÉDICAMENT';

  @override
  String get operationPanel_badge_assign => 'ATTRIBUER';

  @override
  String get operationPanel_title_refill => 'REMPLISSAGE DE MÉDICAMENT';

  @override
  String get operationPanel_badge_refill => 'REMPLISSAGE';

  @override
  String get operationPanel_title_census => 'COMPTAGE DE MÉDICAMENT';

  @override
  String get operationPanel_badge_census => 'COMPTAGE';

  @override
  String get operationPanel_title_fault => 'SIGNALER UNE PANNE';

  @override
  String get operationPanel_badge_fault => 'PANNE';

  @override
  String get operationPanel_title_intake => 'PRISE DE MÉDICAMENT';

  @override
  String get operationPanel_badge_intake => 'PRISE';

  @override
  String get operationPanel_title_unload => 'DÉCHARGEMENT DE MÉDICAMENT';

  @override
  String get operationPanel_badge_unload => 'DÉCHARGEMENT';

  @override
  String get drugAssignment_panel_title => 'Sélectionner un médicament';

  @override
  String get session_timeout_warning => 'Votre session est sur le point d\'expirer.';

  @override
  String get session_timeout_continueButton => 'Continuer';

  @override
  String get session_timeout_prefix => 'Votre session se fermera dans ';

  @override
  String get session_timeout_suffix => ' secondes.';

  @override
  String get session_locked_prefix => 'Votre session ';

  @override
  String get session_locked_reason => 'a expiré';

  @override
  String get session_locked_suffix => ' et a été fermée. Veuillez vous connecter pour continuer.';

  @override
  String get session_expired_title => 'Session expirée';

  @override
  String get session_expired_message =>
      'Votre session a expiré. Ce compte s’est peut-être connecté depuis un autre emplacement ou la session a expiré. Veuillez vous reconnecter pour continuer.';

  @override
  String get movement_noHistory => 'Aucun historique de mouvement trouvé.';

  @override
  String get movement_performedBy => 'Effectué par';

  @override
  String get common_search_noPatientResults => 'Aucun patient ne correspond à votre recherche.';

  @override
  String get common_drug_noFilterResults => 'Aucun médicament ne correspond à ce filtre.';

  @override
  String get common_unknownName => 'Inconnu';

  @override
  String get rfidStatus_read => 'Lu';

  @override
  String get rfidStatus_waiting => 'En attente';

  @override
  String get rfidStatus_inCabin => 'Dans la cabine';

  @override
  String get rfidStatus_notInCabin => 'Pas dans la cabine';

  @override
  String get rfidStatus_taken => 'Pris';

  @override
  String get rfidStatus_missing => 'Manquant';

  @override
  String get drawerStatus_full => 'Plein';

  @override
  String get drawerStatus_low => 'Faible';

  @override
  String get drawerStatus_critical => 'Critique';

  @override
  String get drawerStatus_empty => 'Vide';

  @override
  String cabin_cellCount(Object count) {
    return '$count cases';
  }

  @override
  String cabin_drawerStats(Object columns, Object rowCount, Object totalCells) {
    return '$rowCount rangées · $totalCells cases · $columns colonnes';
  }

  @override
  String hospitalization_admissionDate(Object date) {
    return 'Date d\'admission | $date';
  }

  @override
  String get movement_dateLabel => 'Date';

  @override
  String get movement_quantityLabel => 'Quantité';

  @override
  String get movement_showAll => 'Afficher tous les mouvements';

  @override
  String cabin_masterDrawerStats(Object groupCount, Object mult, Object steps) {
    return '$groupCount groupes · $steps étapes × $mult';
  }

  @override
  String get dashboard_cabinConnectionStatus_connected => 'Connecté';

  @override
  String get dashboard_cabinConnectionStatus_connecting => 'Connexion…';

  @override
  String get dashboard_cabinConnectionStatus_error => 'Aucune connexion';

  @override
  String get dashboard_cabinConnectionStatus_disconnected => 'Déconnecté';

  @override
  String get dashboard_cabinConnection_reconnectButton => 'Reconnecter';

  @override
  String get prescription_noPatients_title => 'Aucun patient attribué';

  @override
  String get prescription_noPatients_message =>
      'Aucun patient n\'a encore été attribué à cette cabine. Les patients doivent être attribués avant que les ordonnances puissent être examinées.';

  @override
  String get myPatients_empty_title => 'Aucun patient sélectionné pour l\'instant';

  @override
  String get myPatients_empty_description =>
      'Sélectionnez des patients dans la liste de gauche pour les ajouter à votre liste de patients. Les patients sélectionnés apparaîtront ici.';

  @override
  String get cabinStock_emptyTitle => 'Aucun stock pour ce patient';

  @override
  String get cabinStock_emptyDescription => 'Ce patient n\'a encore aucun médicament stocké dans cette cabine.';

  @override
  String get prescription_unadministeredEmptyTitle => 'Aucune ordonnance en attente';

  @override
  String get prescription_unadministeredEmptyDescription =>
      'Il n\'y a aucune ordonnance en attente d\'administration pour ce patient.';

  @override
  String get emptyState_noPatientSelectedTitle => 'Sélectionnez un patient';

  @override
  String get emptyState_noPatientSelectedDescription => 'Choisissez un patient dans la liste pour voir ses détails.';

  @override
  String get dateFilter_todayPreset => 'Aujourd\'hui';

  @override
  String get dateFilter_tomorrowPreset => 'Demain';

  @override
  String get dateFilter_last3DaysPreset => '3 derniers jours';

  @override
  String get dateFilter_last7DaysPreset => '7 derniers jours';

  @override
  String get dateFilter_allPreset => 'Tout';

  @override
  String get filter_all => 'Tous';

  @override
  String get census_action_reportExtraStock => 'Signaler un surplus de stock';

  @override
  String get census_extraStockDialogTitle => 'Signaler un surplus de stock';

  @override
  String get census_extraStockQuantityLabel => 'Quantité';

  @override
  String get common_action_add => 'Ajouter';

  @override
  String get census_extraStockSummaryTitle => 'Surplus de stock signalés';

  @override
  String get core_serialPortDisconnectedLabel => 'Non connecté';

  @override
  String core_serialConnectingStatus(String portName) {
    return 'Connexion au port : $portName...';
  }

  @override
  String core_errorReferenceLabel(String reference) {
    return 'Référence d\'erreur : $reference';
  }

  @override
  String core_serialConnectSuccessStatus(String portName) {
    return 'Connexion réussie : $portName';
  }

  @override
  String core_serialPortFailedScanningOthersStatus(String portName) {
    return 'Échec de $portName. Analyse des autres ports...';
  }

  @override
  String core_serialNoOtherPortsError(String portName) {
    return 'Le port par défaut ($portName) a échoué et aucun autre port n\'a été trouvé.';
  }

  @override
  String core_serialTryingPortStatus(String portName) {
    return 'Tentative : $portName...';
  }

  @override
  String core_serialConnectionEstablishedStatus(String portName) {
    return 'Connexion établie : $portName';
  }

  @override
  String get core_serialNoPortConnectedError => 'Impossible de se connecter à un port. Vérifiez les câbles.';

  @override
  String core_serialPortOpenFailedError(String portName) {
    return 'Le port n\'a pas pu être ouvert ($portName).';
  }

  @override
  String get core_serialNoConnectionError => 'Aucune connexion.';

  @override
  String get core_serialPortBusyTimeoutError => 'Délai d\'expiration du port.';

  @override
  String get core_serialWriteFailedError => 'Échec de l\'écriture.';

  @override
  String get common_defaultSuccessMessage => 'Opération réussie';

  @override
  String get common_operationSuccessMessage => 'Votre opération a été effectuée avec succès.';

  @override
  String get common_loadingEllipsis => 'Chargement...';

  @override
  String get common_searchHint => 'Rechercher...';

  @override
  String get common_searchTooltip => 'Rechercher';

  @override
  String get common_addTooltip => 'Ajouter';

  @override
  String get common_closeTooltip => 'Fermer';

  @override
  String get common_saveButton => 'Enregistrer';

  @override
  String get common_editTooltip => 'Modifier';

  @override
  String get common_deleteTooltip => 'Supprimer';

  @override
  String get common_statusLabel => 'Statut';

  @override
  String get common_emptyListMessage => 'La liste est actuellement vide';

  @override
  String get common_nameLabel => 'Nom';

  @override
  String get common_requiredFieldsError => 'Veuillez remplir les champs obligatoires.';

  @override
  String get common_descriptionLabel => 'Description';

  @override
  String get common_deselectAllButton => 'Tout désélectionner';

  @override
  String get common_selectAllButton => 'Tout sélectionner';

  @override
  String get common_defaultUnitFallback => 'Pièce';

  @override
  String get common_flagFirstDoseEmergency => 'Première dose urgente';

  @override
  String get common_flagAskDoctor => 'Demander au médecin';

  @override
  String get common_flagInCaseOfNecessity => 'Si nécessaire';

  @override
  String common_addItemHint(String item) {
    return 'Appuyez sur le bouton « + » pour ajouter un(e) nouveau/nouvelle $item';
  }

  @override
  String get common_genericErrorMessage => 'Une erreur s\'est produite.';

  @override
  String get hospitalizationCard_noDoctorFallback => 'Aucun médecin spécifié';

  @override
  String get hospitalizationCard_nationalIdLabel => 'N° d\'identité nationale';

  @override
  String get hospitalizationCard_admissionDateLabel => 'Date d\'admission';

  @override
  String get menuBrowser_categoriesHeader => 'CATÉGORIES';

  @override
  String get menuBrowser_searchHint => 'Rechercher une catégorie...';

  @override
  String menuBrowser_selectionCountBadge(int selected, int total) {
    return '$selected/$total';
  }

  @override
  String get menuBrowser_emptyCategoryMessage => 'Aucun menu trouvé dans cette catégorie';

  @override
  String rxGroup_headerTitle(Object id) {
    return 'Ordonnance n° $id';
  }

  @override
  String rxGroup_headerSubtitle(String doctorName, String date) {
    return '$doctorName · $date';
  }

  @override
  String rxGroup_itemCountBadge(int count) {
    return '$count articles';
  }

  @override
  String rxGroup_selectableCountLabel(int count) {
    return '$count articles pouvant faire l\'objet d\'une action';
  }

  @override
  String get rxGroup_unknownDoctorFallback => 'Inconnu';

  @override
  String get rxGroup_rfidTagLabel => 'ÉTIQUETTE RFID';

  @override
  String get rxGroup_rfidTagLoadingLabel => 'En attente de l\'étiquette...';

  @override
  String get rxGroup_rfidTagUnassignedLabel => 'Aucune étiquette assignée pour le moment';

  @override
  String get rxGroup_rfidChangeButton => 'Modifier';

  @override
  String get rxGroup_rfidAssignButton => 'Assigner une étiquette';

  @override
  String rxGroup_selectedCountBar(int count) {
    return '$count articles sélectionnés';
  }

  @override
  String get rxGroup_approveAction => 'Approuver';

  @override
  String get rxGroup_rejectAction => 'Rejeter';

  @override
  String get changePassword_dialogTitle => 'Changer le mot de passe';

  @override
  String get changePassword_currentPasswordLabel => 'Mot de passe actuel';

  @override
  String get changePassword_newPasswordLabel => 'Nouveau mot de passe';

  @override
  String get changePassword_confirmPasswordLabel => 'Confirmer le nouveau mot de passe';

  @override
  String get changePassword_submitButton => 'Changer le mot de passe';

  @override
  String get changePassword_showPassword => 'Afficher le mot de passe';

  @override
  String get changePassword_hidePassword => 'Masquer le mot de passe';

  @override
  String get changePassword_settingsDescription =>
      'Modifiez le mot de passe du compte avec lequel vous êtes connecté. Le nouveau mot de passe s\'applique dès votre prochaine connexion.';

  @override
  String get changePassword_successMessage => 'Votre mot de passe a été modifié avec succès.';

  @override
  String get changePassword_errorFallback => 'Le mot de passe n\'a pas pu être modifié. Veuillez réessayer.';

  @override
  String get settingsView_passwordNav => 'Changer le mot de passe';

  @override
  String get home_appBarBadgeLabel => 'PANNEAU DE GESTION';

  @override
  String get home_devSettingsTooltip => 'Paramètres développeur';

  @override
  String get home_noAuthorizedMenuTitle => 'Aucun menu autorisé trouvé';

  @override
  String get home_noAuthorizedMenuDescription =>
      'Aucune autorisation d\'accès n\'est définie pour votre compte.\nVeuillez contacter votre administrateur système pour obtenir un accès.';

  @override
  String get managerShell_appLabel => 'MANAGER';

  @override
  String get managerShell_home => 'Accueil';

  @override
  String get managerShell_menuSearch => 'Rechercher dans le menu';

  @override
  String get managerShell_menuSearchHint => 'Saisissez un nom de menu';

  @override
  String get managerShell_menuSearchMatches => 'CORRESPONDANCES';

  @override
  String get managerShell_menuSearchAll => 'TOUS LES MENUS';

  @override
  String get managerShell_menuSearchEmpty => 'Aucun menu correspondant';

  @override
  String get managerShell_outOfCabin => 'Articles hors armoire';

  @override
  String get managerShell_serverUnreachable => 'Serveur injoignable · nouvelle tentative';

  @override
  String get managerShell_changePassword => 'Changer le mot de passe';

  @override
  String get managerShell_settings => 'Paramètres';

  @override
  String managerShell_language(String language) {
    return 'Langue : $language';
  }

  @override
  String get managerShell_logout => 'Se déconnecter';

  @override
  String get managerLogin_title => 'Connectez-vous';

  @override
  String get managerLogin_rememberMe => 'Se souvenir de moi';

  @override
  String get managerLogin_language => 'Langue';

  @override
  String get managerLogin_showPassword => 'Afficher le mot de passe';

  @override
  String get managerLogin_hidePassword => 'Masquer le mot de passe';

  @override
  String get session_timeoutTitle => 'Session expirée';

  @override
  String get session_lockedSubtitle => 'Reconnectez-vous pour continuer. L\'écran ouvert est conservé en arrière-plan.';

  @override
  String get session_warningTitle => 'Votre session va bientôt se fermer';

  @override
  String session_warningMessage(String time) {
    return 'En raison d\'inactivité, la session se fermera dans $time.';
  }

  @override
  String changePassword_minLengthHint(String count) {
    return 'Doit contenir au moins $count caractères.';
  }

  @override
  String get managerShell_login => 'Se connecter';

  @override
  String get branch_listDialogTitle => 'Définition de la spécialité';

  @override
  String get branch_addTitle => 'Ajouter une spécialité';

  @override
  String get branch_editTitle => 'Modifier la spécialité';

  @override
  String get branch_nameLabel => 'Nom de la spécialité';

  @override
  String get firm_createSuccessMessage => 'Entreprise créée avec succès';

  @override
  String get firm_updateSuccessMessage => 'Entreprise mise à jour avec succès';

  @override
  String get firm_createPanelTitle => 'Nouvelle entreprise';

  @override
  String get firm_editPanelTitle => 'Modifier l\'entreprise';

  @override
  String get firm_createPanelSubtitle => 'Renseignez les informations de l\'entreprise';

  @override
  String get firm_editPanelSubtitle => 'Mettez à jour les informations de l\'entreprise';

  @override
  String get firm_nameLabel => 'Nom de l\'entreprise';

  @override
  String get firm_taxNoLabel => 'N° fiscal';

  @override
  String get firm_taxOfficeLabel => 'Centre des impôts';

  @override
  String get firm_typeLabel => 'Type d\'entreprise';

  @override
  String get firm_screenDefaultTitle => 'Définition de l\'entreprise';

  @override
  String get dosageForm_deleteSuccessMessage => 'La forme posologique a été supprimée avec succès.';

  @override
  String get dosageForm_saveSuccessMessage => 'La forme posologique a été enregistrée avec succès.';

  @override
  String get dosageForm_createTitle => 'Créer une forme posologique';

  @override
  String get dosageForm_editTitle => 'Modifier la forme posologique';

  @override
  String get dosageForm_listDialogTitle => 'Forme posologique';

  @override
  String get dosageForm_emptyTitle => 'Aucune forme posologique pour le moment';

  @override
  String get dosageForm_emptyDescription => 'Appuyez sur le bouton « + » pour créer une forme posologique';

  @override
  String get authorization_userTabTitle => 'Autorisation utilisateur';

  @override
  String get authorization_roleTabTitle => 'Autorisation de rôle';

  @override
  String get authorization_screenTitleFallback => 'Autorisation utilisateur/rôle';

  @override
  String authorization_rolePanelTitle(String roleName) {
    return 'Autorisation de rôle - $roleName';
  }

  @override
  String get authorization_unsavedChanges => 'Modifications non enregistrées';

  @override
  String get authorization_rolesHeader => 'Rôles';

  @override
  String get authorization_selectRoleTitle => 'Sélectionnez un rôle';

  @override
  String get authorization_selectRoleHint => 'Sélectionnez un rôle dans la liste de gauche pour modifier ses autorisations.';

  @override
  String get authorization_tabMenuLabel => 'Menu';

  @override
  String get authorization_tabDrugLabel => 'Médicament';

  @override
  String get authorization_tabConsumableLabel => 'Consommable médical';

  @override
  String get authorization_drugTable_pullColumn => 'Prélever le médicament';

  @override
  String get authorization_drugTable_fillColumn => 'Remplissage';

  @override
  String get authorization_drugTable_returnColumn => 'Retour';

  @override
  String get authorization_drugTable_disposeColumn => 'Élimination';

  @override
  String get authorization_drugTable_allDrugsRow => 'Tous les médicaments';

  @override
  String get authorization_drugTable_unknownDrugFallback => 'Médicament inconnu';

  @override
  String get settings_updateSuccessMessage => 'Paramètres mis à jour avec succès.';

  @override
  String get settingsCabin_drawerOpenWaitLabel => 'Délai d\'attente tiroir ouvert (secondes)';

  @override
  String get settingsCabin_drawerOpenWaitDescription =>
      'Indique quand le système enverra une commande de fermeture au tiroir s\'il reste ouvert.';

  @override
  String get settingsDeveloper_adminDashboardActiveLabel => 'Tableau de bord admin actif';

  @override
  String get settingsDeveloper_appModeLabel => 'Mode de l\'application';

  @override
  String get settingsDeveloper_clientModeButton => 'Mode client';

  @override
  String get settingsDeveloper_managerModeButton => 'Mode gestionnaire';

  @override
  String get settingsGeneral_autoStandbyDurationLabel => 'Durée avant mise en veille automatique (secondes)';

  @override
  String get settingsGeneral_expiryWarningLabel => 'Alerte d\'expiration';

  @override
  String get settingsGeneral_hbysStockControlLabel => 'Contrôle de stock SIH';

  @override
  String get settingsGeneral_fingerprintOnlyLabel =>
      'N\'autoriser que le lecteur d\'empreintes digitales sur les cabines.';

  @override
  String get settingsGeneral_allowOutOfWindowOrdersLabel => 'Les commandes hors délai peuvent être acceptées.';

  @override
  String get settingsGeneral_perCellExpiryDateLabel =>
      'Autoriser la saisie d\'une date d\'expiration distincte pour chaque compartiment des tiroirs à dose unitaire lors du remplissage.';

  @override
  String get settingsGeneral_collectOrderTimeLabel => 'Plage horaire de consultation des détails de commande (heures)';

  @override
  String get settingsGeneral_wasteDestructionTimeLabel => 'Délai de péremption/destruction (heures)';

  @override
  String get settingsGeneral_wasteOrderReactivateLabel => 'Réactiver la commande après péremption/destruction';

  @override
  String get settingsGeneral_badgeCardPasswordLabel => 'Exiger un mot de passe lors de la connexion par badge';

  @override
  String get settingsPrescription_accessDurationLabel => 'Durée d\'accès à l\'ordonnance (minutes)';

  @override
  String get settingsPrescription_accessDurationDescription =>
      'Indique la durée pendant laquelle les ordonnances restent accessibles avant et après les heures de retrait des produits.';

  @override
  String get settingsView_cabinTabTitle => 'Paramètres de communication de la cabine';

  @override
  String get settingsView_prescriptionTabTitle => 'Paramètres de l\'ordonnance';

  @override
  String get settingsView_generalTabTitle => 'Paramètres généraux';

  @override
  String get settingsView_developerTabTitle => 'Paramètres développeur';

  @override
  String get settingsView_refreshPermissionsButton => 'Actualiser les autorisations';

  @override
  String stationSetup_defaultRoomName(int index) {
    return 'Chambre $index';
  }

  @override
  String get stationSetup_service_createdSuccessMessage => 'Service créé avec succès';

  @override
  String get stationSetup_service_updatedSuccessMessage => 'Service mis à jour avec succès';

  @override
  String get stationSetup_roomsSectionTitle => 'Chambres et lits';

  @override
  String stationSetup_roomsBedsSummary(int roomCount, int bedCount) {
    return '$roomCount chambres · $bedCount lits';
  }

  @override
  String get stationSetup_addRoomButton => 'Ajouter une chambre';

  @override
  String stationSetup_bedCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count lits', one: '$count lit');
    return '$_temp0';
  }

  @override
  String get stationSetup_noBedsAddedYetMessage => 'Aucun lit ajouté pour le moment';

  @override
  String get stationSetup_addBedButton => 'Ajouter un lit';

  @override
  String get stationSetup_service_formTitleNew => 'Nouveau service';

  @override
  String get stationSetup_service_formTitleEdit => 'Modifier le service';

  @override
  String get stationSetup_service_formSubtitleNew => 'Renseignez les informations du service';

  @override
  String get stationSetup_service_formSubtitleEdit => 'Mettez à jour les informations du service';

  @override
  String get stationSetup_service_nameLabel => 'Nom du service';

  @override
  String get stationSetup_service_branchLabel => 'Spécialité';

  @override
  String get stationSetup_service_branchSelectTitle => 'Sélectionner une spécialité';

  @override
  String get stationSetup_service_userLabel => 'Utilisateur';

  @override
  String get stationSetup_common_statusLabel => 'Statut';

  @override
  String get stationSetup_station_createdSuccessMessage => 'Station créée avec succès';

  @override
  String get stationSetup_station_updatedSuccessMessage => 'Station mise à jour avec succès';

  @override
  String get stationSetup_station_formTitleNew => 'Nouvelle station';

  @override
  String get stationSetup_station_formTitleEdit => 'Modifier la station';

  @override
  String get stationSetup_station_formSubtitleNew => 'Renseignez les informations de la station';

  @override
  String get stationSetup_station_formSubtitleEdit => 'Mettez à jour les informations de la station';

  @override
  String get stationSetup_station_nameLabel => 'Nom de la station';

  @override
  String get stationSetup_station_drugWarehouseLabel => 'Entrepôt de médicaments';

  @override
  String get stationSetup_station_drugWarehouseSelectTitle => 'Sélectionner un entrepôt de médicaments';

  @override
  String get stationSetup_station_drugStatusLabel => 'Statut du médicament';

  @override
  String get stationSetup_station_consumableWarehouseLabel => 'Entrepôt de consommables médicaux';

  @override
  String get stationSetup_station_consumableWarehouseSelectTitle => 'Sélectionner un entrepôt de consommables médicaux';

  @override
  String get stationSetup_station_consumableStatusLabel => 'Statut du consommable médical';

  @override
  String get stationSetup_station_serviceLabel => 'Service';

  @override
  String get stationSetup_station_serviceSelectTitle => 'Sélectionner un service';

  @override
  String get stationSetup_station_providedServicesLabel => 'Services desservis';

  @override
  String get stationSetup_station_typeLabel => 'Type de station';

  @override
  String get stationSetup_station_typePatientBasedLabel => 'Basé sur le patient';

  @override
  String get stationSetup_station_typeMedicineBasedLabel => 'Basé sur le médicament';

  @override
  String get stationSetup_warehouse_createdSuccessMessage => 'Entrepôt créé avec succès';

  @override
  String get stationSetup_warehouse_updatedSuccessMessage => 'Entrepôt mis à jour avec succès';

  @override
  String get stationSetup_warehouse_formTitleNew => 'Nouvel entrepôt';

  @override
  String get stationSetup_warehouse_formTitleEdit => 'Modifier l\'entrepôt';

  @override
  String get stationSetup_warehouse_formSubtitleNew => 'Renseignez les informations de l\'entrepôt';

  @override
  String get stationSetup_warehouse_formSubtitleEdit => 'Mettez à jour les informations de l\'entrepôt';

  @override
  String get stationSetup_warehouse_codeLabel => 'Code de l\'entrepôt';

  @override
  String get stationSetup_warehouse_nameLabel => 'Nom de l\'entrepôt';

  @override
  String get stationSetup_warehouse_typeLabel => 'Type d\'entrepôt';

  @override
  String get stationSetup_warehouse_managerLabel => 'Responsable de l\'entrepôt';

  @override
  String get stationSetup_warehouse_managerSelectTitle => 'Sélectionner un responsable d\'entrepôt';

  @override
  String get stationSetup_branch_createdSuccessMessage => 'Spécialité créée avec succès';

  @override
  String get stationSetup_branch_updatedSuccessMessage => 'Spécialité mise à jour avec succès';

  @override
  String get stationSetup_branch_formTitleNew => 'Nouvelle spécialité';

  @override
  String get stationSetup_branch_formTitleEdit => 'Modifier la spécialité';

  @override
  String get stationSetup_branch_formSubtitleNew => 'Renseignez les informations de la spécialité';

  @override
  String get stationSetup_branch_formSubtitleEdit => 'Mettez à jour les informations de la spécialité';

  @override
  String get stationSetup_branch_nameLabel => 'Nom de la spécialité';

  @override
  String get stationSetup_screen_stationTabTitle => 'Définition de la station';

  @override
  String get stationSetup_screen_serviceTabTitle => 'Définition du service';

  @override
  String get stationSetup_screen_warehouseTabTitle => 'Définition de l\'entrepôt';

  @override
  String get stationSetup_screen_branchTabTitle => 'Définition des spécialités';

  @override
  String get stationSetup_orgTitle => 'Organisation';

  @override
  String get stationSetup_addBranch => 'Ajouter une branche';

  @override
  String stationSetup_bedCount(String count) {
    return '$count lits';
  }

  @override
  String get stationSetup_station_sectionGeneral => 'Général';

  @override
  String get stationSetup_station_sectionWarehouses => 'Dépôts';

  @override
  String get stationSetup_station_sectionPermissions => 'Autorisations de la station';

  @override
  String get stationSetup_station_permissionsHint => 'Ces autorisations pilotent l\'écran de retrait client : l\'onglet sans ordre et « Créer un patient urgent ».';

  @override
  String get stationSetup_station_branchColumn => 'Branche';

  @override
  String get stationSetup_station_servicesColumn => 'Services';

  @override
  String get stationSetup_station_clientSetupColumn => 'Installation client';

  @override
  String stationSetup_station_installed(String count) {
    return 'Installé · $count armoires';
  }

  @override
  String get stationSetup_station_notInstalled => 'Non installé';

  @override
  String get stationSetup_screen_setupWizardButton => 'Assistant de configuration';

  @override
  String get stationSetup_wizard_title => 'Assistant de configuration de la station';

  @override
  String get stationSetup_wizard_completeSetupButton => 'Terminer la configuration';

  @override
  String get stationSetup_wizard_continueButton => 'Continuer';

  @override
  String get stationSetup_wizard_backButton => 'Retour';

  @override
  String get unappliedPrescription_detailDialogTitle => 'Liste des matériaux';

  @override
  String get unappliedPrescription_screenTitleFallback => 'Ordonnances non appliquées';

  @override
  String get unappliedPrescription_viewDetailsTooltip => 'Voir les détails';

  @override
  String get dashboard_cabinsLoadErrorFallback => 'Les cabines n\'ont pas pu être chargées';

  @override
  String get dashboard_cabinListStaleLabel => 'La liste des cabines n\'est pas à jour';

  @override
  String get managerDash_subtitle => 'Vue d\'ensemble de l\'établissement';

  @override
  String get managerDash_shortageTitle => 'Signalements de stock manquant';

  @override
  String get managerDash_shortageSubtitle => 'Des armoires mobiles · seul panneau nécessitant une action';

  @override
  String managerDash_pendingCount(String count) {
    return '$count en attente d\'approbation';
  }

  @override
  String get managerDash_cabinsTitle => 'Armoires';

  @override
  String managerDash_cabinCount(String count) {
    return '$count armoires';
  }

  @override
  String get managerDash_cabinsActive => 'Actif';

  @override
  String managerDash_cabinsPassive(String count) {
    return '$count inactive(s)';
  }

  @override
  String managerDash_cabinsStale(String time) {
    return 'Liste des armoires non à jour · dernière mise à jour $time';
  }

  @override
  String get managerDash_unappliedTitle => 'Prescriptions non administrées';

  @override
  String managerDash_itemCount(String count) {
    return '$count lignes';
  }

  @override
  String get managerDash_overdue => 'En retard';

  @override
  String get managerDash_waiting => 'En attente';

  @override
  String get managerDash_upcomingTitle => 'Traitements à venir';

  @override
  String managerDash_upcomingSubtitle(String hours) {
    return 'Prochaines $hours heures';
  }

  @override
  String get managerDash_activitiesTitle => 'Mouvements de médicaments';

  @override
  String get managerDash_allStations => 'Toutes les stations';

  @override
  String get managerDash_expiredTitle => 'Matériels périmés';

  @override
  String get managerDash_viewAll => 'Tout voir';

  @override
  String get managerDash_refresh => 'Actualiser';

  @override
  String get managerDash_empty => 'Aucun enregistrement';

  @override
  String get defDialog_searchHint => 'Rechercher';

  @override
  String get defDialog_nameLabel => 'Nom';

  @override
  String get defDialog_activeLabel => 'Actif';

  @override
  String get defDialog_new => 'Nouveau';

  @override
  String get defDialog_newItemTitle => 'Nouvel enregistrement';

  @override
  String get defDialog_selectAndClose => 'Sélectionner et fermer';

  @override
  String get defDialog_inactive => 'Inactif';

  @override
  String get dashboardDrugActivityPanelTitle => 'MOUVEMENTS DE MÉDICAMENTS';

  @override
  String get dashboardDrugActivityEmptyTitle => 'Aucun mouvement';

  @override
  String get dashboard_drugActivityDateTimeLabel => 'DATE / HEURE';

  @override
  String get dashboard_missingStockPanelTitle => 'SIGNALEMENTS DE STOCK MANQUANT';

  @override
  String get dashboard_missingStockEmptyTitle => 'Aucun signalement de stock manquant';

  @override
  String get dashboard_missingStockTimeLabel => 'HEURE';

  @override
  String get dashboard_missingStockApproveButton => 'Approuver';

  @override
  String get dashboard_missingStockRejectButton => 'Rejeter';

  @override
  String get dashboard_expiredStockPanelTitle => 'MATÉRIAUX PÉRIMÉS';

  @override
  String get dashboard_expiredStockLocationLabel => 'CABINE / EMPLACEMENT';

  @override
  String get dashboard_expiredStockQuantityLabel => 'QUANTITÉ';

  @override
  String get dashboard_expiredStockExpiryDateLabel => 'DATE D\'EXPIRATION';

  @override
  String get dashboard_unappliedPrescriptionsPanelTitle => 'ORDONNANCES NON APPLIQUÉES';

  @override
  String get dashboard_unappliedPrescriptionsEmptyTitle => 'Aucune ordonnance non appliquée';

  @override
  String get dashboard_doctorLabel => 'MÉDECIN';

  @override
  String get dashboard_roomBedLabel => 'CHAMBRE / LIT';

  @override
  String get dashboard_serviceLabel => 'SERVICE';

  @override
  String remainingDayChip_overdueLabel(int days) {
    return 'Dépassé de $days j';
  }

  @override
  String remainingDayChip_daysLabel(int days) {
    return '$days j';
  }

  @override
  String get dashboardUpcomingTreatmentsPanelTitle => 'TRAITEMENTS À VENIR';

  @override
  String get dashboardUpcomingTreatmentsEmptyTitle => 'Aucun traitement à venir';

  @override
  String get dashboard_listPanelLoadErrorFallback => 'Le chargement a échoué';

  @override
  String get prescription_actionCompletedSuccess => 'L\'opération a été effectuée avec succès.';

  @override
  String get prescription_approvedSuccess => 'L\'ordonnance a été approuvée avec succès.';

  @override
  String get prescription_detailPanelPatientFallback => 'Patient';

  @override
  String get prescription_detailPanelSubtitle => 'Historique des ordonnances';

  @override
  String get prescription_detailStartDateLabel => 'Date de début';

  @override
  String get prescription_detailEndDateLabel => 'Date de fin';

  @override
  String get prescription_detailStatusLabel => 'Statut';

  @override
  String get prescription_checkWarningDialogTitle => 'Avertissement de contrôle';

  @override
  String get prescription_approveDespiteWarnings => 'Approuver malgré les avertissements';

  @override
  String get prescription_selectPatientTitle => 'Sélectionnez une hospitalisation';

  @override
  String get prescription_selectPatientHint => 'Sélectionnez un patient dans la liste de gauche pour voir les prescriptions.';

  @override
  String get prescription_saveWithTemplateSuccess => 'L\'ordonnance et le modèle ont été enregistrés avec succès.';

  @override
  String get prescription_savedTemplateFailedMessage =>
      'L\'ordonnance a été enregistrée, mais le modèle n\'a pas pu être enregistré.';

  @override
  String get prescription_savedSuccess => 'L\'ordonnance a été enregistrée avec succès.';

  @override
  String get prescription_creatingLoadingMessage => 'Création de l\'ordonnance en cours. Veuillez patienter.';

  @override
  String get prescription_templateSavingLoadingMessage => 'Enregistrement du modèle en cours.';

  @override
  String get prescription_newTitle => 'Nouvelle ordonnance';

  @override
  String get prescription_newDialogSubtitle => 'Créer une ordonnance ou en importer une depuis l\'historique';

  @override
  String prescription_itemsToAdd(String count) {
    return 'À ajouter à la prescription · $count';
  }

  @override
  String get prescription_tabHistory => 'Historique';

  @override
  String get prescription_tabTemplates => 'Modèles';

  @override
  String get prescription_contentEmptyTitle => 'Vous n\'avez pas encore ajouté de médicament à l\'ordonnance.';

  @override
  String get prescription_contentEmptyDescription => 'Les médicaments que vous ajoutez s\'afficheront ici.';

  @override
  String get prescription_itemNoTimesLabel => 'Aucun horaire ajouté';

  @override
  String get prescription_itemNoMedicineSelected => 'Aucun médicament sélectionné pour le moment';

  @override
  String get prescription_patientFieldLabel => 'Patient';

  @override
  String get prescription_doctorFieldLabel => 'Médecin';

  @override
  String get prescription_saveButton => 'Enregistrer l\'ordonnance';

  @override
  String get prescription_saveAsTemplateCheckboxLabel => 'Enregistrer également comme modèle';

  @override
  String get prescription_templateNameHint => 'Nom du modèle';

  @override
  String get prescription_medicineFieldLabel => 'Médicament / Matériel';

  @override
  String get prescription_descriptionFieldLabel => 'Description';

  @override
  String get prescription_tomorrowLabel => 'Demain';

  @override
  String get prescription_timesLabel => 'Horaires';

  @override
  String get prescription_addTimeButton => 'Ajouter un horaire';

  @override
  String get prescription_historySelectPatientTitle => 'Sélectionner un patient';

  @override
  String get prescription_historySelectPatientDescription =>
      'Sélectionnez d\'abord un patient pour consulter son historique d\'ordonnances';

  @override
  String get prescription_historyEmptyDescription => 'Ce patient n\'a aucun historique d\'ordonnances';

  @override
  String prescription_addToRxButton(int count) {
    return 'Ajouter à l\'ordonnance ($count)';
  }

  @override
  String get prescription_templateEmptyTitle => 'Aucun modèle trouvé';

  @override
  String get prescription_templateEmptyDescription => 'Aucun modèle d\'ordonnance enregistré';

  @override
  String get prescription_templateNoItemsMessage => 'Ce modèle ne contient aucun article';

  @override
  String get prescription_screenTitleFallback => 'Opérations d\'ordonnance';

  @override
  String get prescription_contentTooltip => 'Contenu de l\'ordonnance';

  @override
  String get prescription_showActiveButton => 'Afficher les admissions actives';

  @override
  String get prescription_showDischargedButton => 'Afficher les patients sortis';

  @override
  String get cabinTemperature_screenTitle => 'Contrôle de température de la cabine';

  @override
  String get cabinTemperature_formDialogTitle => 'Modifier la cabine';

  @override
  String get cabinTemperature_insideBottomLabel => 'Température intérieure basse';

  @override
  String cabinTemperature_limitsTitle(String cabin) {
    return '$cabin · limites des capteurs';
  }

  @override
  String get cabinTemperature_groupInsideTemp => 'Température intérieure';

  @override
  String get cabinTemperature_groupOutsideTemp => 'Température extérieure';

  @override
  String get cabinTemperature_groupHumidity => 'Humidité';

  @override
  String get cabinTemperature_rangeError => 'La limite inférieure ne peut pas dépasser la limite supérieure.';

  @override
  String get cabinTemperature_insideTopLabel => 'Température intérieure haute';

  @override
  String get cabinTemperature_outsideBottomLabel => 'Température extérieure basse';

  @override
  String get cabinTemperature_outsideTopLabel => 'Température extérieure haute';

  @override
  String get cabinTemperature_humidityBottomLabel => 'Limite inférieure d\'humidité';

  @override
  String get cabinTemperature_humidityTopLabel => 'Limite supérieure d\'humidité';

  @override
  String cabinTemperature_genericErrorMessage(String error) {
    return 'Une erreur s\'est produite : $error';
  }

  @override
  String get cabinTemperature_stationNotSelectedError => 'Aucune station sélectionnée';

  @override
  String get cabinTemperature_createSuccess => 'Le paramètre de température de la cabine a été créé avec succès.';

  @override
  String get cabinTemperature_updateRecordNotFoundError => 'Aucun enregistrement trouvé à mettre à jour';

  @override
  String get cabinTemperature_updateSuccess => 'Le paramètre de température de la cabine a été mis à jour avec succès.';

  @override
  String get cabinTemperature_unnamedStationFallback => 'Station sans nom';

  @override
  String get cabinTemperature_stationsLoadingMessage => 'Chargement des stations...';

  @override
  String get cabinTemperature_detailsLoadingMessage => 'Chargement des détails de température...';

  @override
  String get cabinTemperature_columnCabin => 'Cabine';

  @override
  String get directedOrders_screenTitle => 'Liste des commandes dirigées';

  @override
  String get directedOrders_columnProtocolNo => 'N° de protocole';

  @override
  String get directedOrders_columnBed => 'Lit';

  @override
  String get directedOrders_columnRoom => 'Chambre';

  @override
  String get directedOrders_medicinesTooltip => 'Médicaments';

  @override
  String get directedOrders_patientsLoadingMessage => 'Chargement des patients...';

  @override
  String get directedOrders_columnBarcode => 'Code-barres';

  @override
  String get medicine_successCreated => 'Médicament créé';

  @override
  String get medicine_successUpdated => 'Médicament mis à jour';

  @override
  String get medicalConsumable_successCreated => 'Consommable médical créé';

  @override
  String get medicalConsumable_successUpdated => 'Consommable médical mis à jour';

  @override
  String get medicine_formTitleNew => 'Nouveau médicament';

  @override
  String get medicine_formTitleEdit => 'Modifier le médicament';

  @override
  String get medicine_formSubtitleNew => 'Renseignez les informations du médicament';

  @override
  String get medicine_formSubtitleEdit => 'Mettez à jour les informations du médicament';

  @override
  String get medicine_fieldDefinitionName => 'Nom de la définition';

  @override
  String get medicine_fieldBarcode => 'Code-barres';

  @override
  String get medicine_fieldName => 'Nom du médicament';

  @override
  String get medicine_fieldCode => 'Code du médicament';

  @override
  String get medicine_fieldPrescriptionType => 'Type d\'ordonnance';

  @override
  String get medicine_fieldDose => 'Dose';

  @override
  String get medicine_fieldUsageMeasureUnit => 'Unité de mesure d\'utilisation';

  @override
  String get medicine_fieldManufacturer => 'Fabricant';

  @override
  String get medicine_fieldDailyMaxUsage => 'Quantité d\'utilisation maximale quotidienne';

  @override
  String get medicine_fieldDrugType => 'Type de médicament';

  @override
  String get medicine_fieldReturnType => 'Mode de retour';

  @override
  String get medicine_checkboxSerumMaxValue => 'Vérifier la valeur maximale dans l\'armoire à sérum';

  @override
  String get medicine_checkboxCubicMaxValue => 'Vérifier la valeur maximale dans le tiroir cubique';

  @override
  String get medicine_checkboxQrCode => 'Avec code QR';

  @override
  String get medicine_fieldPieceCountLabel => 'Nombre de pièces';

  @override
  String get medicine_fieldDrugClass => 'Classe de médicament';

  @override
  String get medicine_fieldPurchaseType => 'Mode d\'achat';

  @override
  String get medicine_checkboxUseMeasurementUnit => 'Utiliser une unité de mesure';

  @override
  String get medicine_fieldVolume => 'Volume';

  @override
  String get medicine_fieldDosageForm => 'Forme posologique';

  @override
  String get medicine_fieldStatus => 'Statut';

  @override
  String get medicine_fieldCountType => 'Type de comptage';

  @override
  String get medicine_fieldAtcCode => 'Code ATC';

  @override
  String get medicine_fieldEquivalentCode => 'Code équivalent';

  @override
  String get medicine_checkboxWitnessedPurchase => 'Achat avec témoin';

  @override
  String get medicine_checkboxWastageWitnessed => 'Perte/élimination avec témoin';

  @override
  String get medicine_checkboxDestroyable => 'Peut être éliminé';

  @override
  String get medicine_fieldActiveIngredient => 'Principe actif';

  @override
  String get medicine_fieldCollectNote => 'Note d\'achat';

  @override
  String get medicine_fieldReturnNote => 'Note de retour';

  @override
  String get medicine_fieldDestructionNote => 'Note d\'élimination';

  @override
  String get medicalConsumable_dialogTitle => 'Ajouter/Modifier un consommable médical';

  @override
  String get medicalConsumable_fieldName => 'Nom du matériel';

  @override
  String get medicalConsumable_fieldInstitutionCode => 'Code de l\'établissement';

  @override
  String get medicalConsumable_fieldSutCode => 'Code/Annexe SUT';

  @override
  String get medicalConsumable_fieldUbbCode => 'Code UBB';

  @override
  String get medicalConsumable_fieldMaterialType => 'Type de matériel';

  @override
  String get medicalConsumable_fieldStatus => 'Statut';

  @override
  String get medicine_screenTitleFallback => 'Définition médicament/consommable médical';

  @override
  String get medicine_newButtonLabel => 'Nouveau médicament';

  @override
  String get medicine_defineMedicalConsumableButton => 'Définir un consommable médical';

  @override
  String get medicine_defineActiveIngredientButton => 'Définir un principe actif';

  @override
  String get medicine_defineDrugClassButton => 'Définir une classe de médicament';

  @override
  String get medicine_defineDrugTypeButton => 'Définir un type de médicament';

  @override
  String get medicine_createKitButton => 'Créer un kit de médicaments';

  @override
  String get medicine_defineMaterialTypeButton => 'Définir un type de matériel';

  @override
  String get medicine_checkboxLowerDose => 'Une dose inférieure à celle spécifiée peut être prise';

  @override
  String get medicine_checkboxRfid => 'RFID disponible';

  @override
  String get medicine_checkboxTakeGiveButton => 'Bouton Prendre-Rendre actif ?';

  @override
  String get medicine_checkboxMultiPatientAccess => 'Accès multi-patients';

  @override
  String get medicine_checkboxSingleUse => 'Usage unique';

  @override
  String get medicine_checkboxCameraRecording => 'Enregistrement caméra';

  @override
  String get medicine_checkboxIndependentMaterial => 'Médicament libre';

  @override
  String get medicine_checkboxWastagePharmacyApproval =>
      'Exiger l\'approbation de la pharmacie pour la perte/élimination ?';

  @override
  String get medicine_checkboxWastageOrderRenewed => 'Renouveler la commande de perte ?';

  @override
  String get medicine_fieldPersonnel => 'Personnel';

  @override
  String get medicine_fieldStation => 'Station';

  @override
  String get medicine_fieldUnit => 'Unité';

  @override
  String get medicine_section_basicInfoTitle => 'Informations de base';

  @override
  String get medicine_section_classificationTitle => 'Classification';

  @override
  String get medicine_section_doseUnitTitle => 'Dose et unité';

  @override
  String get medicine_section_purchaseReturnTitle => 'Prise et retour';

  @override
  String get medicine_section_witnessTitle => 'Témoins et destruction';

  @override
  String get medicine_section_cabinBehaviorTitle => 'Comportement de l\'armoire';

  @override
  String get medicine_section_notesTitle => 'Notes';

  @override
  String get medicine_section_equivalentsTitle => 'Médicaments Équivalents';

  @override
  String get medicine_tabGeneral => 'Général';

  @override
  String get medicine_tabFlags => 'Indicateurs de sécurité';

  @override
  String get medicine_tabEquivalents => 'Équivalents et restrictions';

  @override
  String get medicine_flagsHint => 'Les indicateurs modifient le retrait, le retour, le rebut et le remplissage côté client.';

  @override
  String get medicine_section_restrictionsTitle => 'Restrictions station / service';

  @override
  String get medicine_equivalentsAfterSaveHint => 'Les équivalents s\'affichent après l\'enregistrement du médicament.';

  @override
  String medicine_flagsSummary(String count) {
    return '$count indicateurs de sécurité activés';
  }

  @override
  String get medicine_flagQrCode => 'Code QR';

  @override
  String get medicine_flagWitnessedPurchase => 'Retrait avec témoin';

  @override
  String get medicine_flagWastageWitnessed => 'Rebut avec témoin';

  @override
  String get medicine_flagPharmacyApproval => 'Approbation pharmacie';

  @override
  String get medicine_flagOrderRenewed => 'Ordre renouvelé après rebut';

  @override
  String get medicine_flagLowerDose => 'Dose inférieure autorisée';

  @override
  String get medicine_flagRfid => 'RFID';

  @override
  String get medicine_flagTakeGive => 'Prendre-Donner';

  @override
  String get medicine_flagCamera => 'Enregistrement caméra';

  @override
  String get medicine_flagDestroyable => 'Destructible';

  @override
  String get medicine_flagIndependent => 'Médicament libre';

  @override
  String get medicine_flagMultiPatient => 'Accès multi-patients';

  @override
  String get medicine_flagSingleUse => 'Usage unique';

  @override
  String get medicine_table_formColumn => 'Forme';

  @override
  String get medicine_table_flagsColumn => 'Indicateurs';

  @override
  String get medicine_typeConsumable => 'Consommable médical';

  @override
  String get medicine_newConsumableButton => 'Nouveau consommable';

  @override
  String get medicine_definitionsMenu => 'Définitions';

  @override
  String get medicine_equivalents_emptyMessage => 'Ce médicament n\'a aucun équivalent défini';

  @override
  String get medicine_equivalents_loadErrorMessage => 'Les médicaments équivalents n\'ont pas pu être chargés';

  @override
  String get medicine_equivalents_inactiveBadge => 'Inactif';

  @override
  String get medicine_fieldIndependentServices => 'Services autorisés';

  @override
  String get medicine_independentServicesDialogSelectTitle => 'Sélectionner des services';

  @override
  String medicine_independentServicesSaveError(Object detail) {
    return 'Le médicament a été enregistré, mais ses services de médicament libre n\'ont pas pu être enregistrés : $detail';
  }

  @override
  String get refillList_dialogTitle => 'Liste de remplissage de médicaments';

  @override
  String refillList_recordNoLabel(Object id) {
    return 'N° d\'enregistrement de remplissage : $id';
  }

  @override
  String refillList_createdDateLabel(String date) {
    return 'Date de création : $date';
  }

  @override
  String refillList_assignedUserNameLabel(String name) {
    return 'Assigné à : $name';
  }

  @override
  String get refillList_formTitleCreate => 'Créer une liste de remplissage';

  @override
  String get refillList_formTitleUpdate => 'Mettre à jour la liste de remplissage';

  @override
  String get refillList_fieldAssignedUser => 'Utilisateur assigné au remplissage';

  @override
  String get refillList_screenTitleFallback => 'Liste de remplissage';

  @override
  String get refillList_newButtonLabel => 'Nouvelle liste de remplissage';

  @override
  String get report_stationsCategoryTitle => 'Stations';

  @override
  String get dateRange_title => 'Date';

  @override
  String get dateRange_today => 'Aujourd\'hui';

  @override
  String get dateRange_last7Days => '7 derniers jours';

  @override
  String get dateRange_thisMonth => 'Ce mois-ci';

  @override
  String get dateRange_lastMonth => 'Le mois dernier';

  @override
  String get dateRange_custom => 'Période personnalisée';

  @override
  String get dateRange_all => 'Toutes les dates';

  @override
  String get report_stationLabel => 'Station';

  @override
  String get report_selectPlaceholder => 'Choisir';

  @override
  String get report_selectStationTitle => 'Choisissez une station';

  @override
  String get report_selectStationMessage => 'Le rapport se charge une fois la station choisie.';

  @override
  String get report_exportExcel => 'Exporter vers Excel';

  @override
  String get report_exportPdf => 'PDF';

  @override
  String get report_emptyRangeTitle => 'Aucun enregistrement sur cette période';

  @override
  String get report_emptyRangeMessage => 'Élargissez la période ou effacez les filtres.';

  @override
  String report_selectedCount(String count) {
    return '$count sélectionnés';
  }

  @override
  String get report_allOption => 'Tous';

  @override
  String get report_patientLabel => 'Patient';

  @override
  String get report_selectPatientTitle => 'Choisissez un patient';

  @override
  String get report_selectPatientMessage => 'Le rapport se charge une fois le patient choisi.';

  @override
  String get refillList_cellValueYes => 'Oui';

  @override
  String get refillList_cellValueNo => 'Non';

  @override
  String get refillList_updateStatusTooltip => 'Mettre à jour le statut';

  @override
  String get refillList_defaultUnitFallback => 'Pièce';

  @override
  String get report_expiredItemsTitleFallback => 'Matériaux périmés';

  @override
  String get report_stationStockTitle => 'Stock de la cabine de station';

  @override
  String get report_stationTransactionTitleFallback => 'Mouvements de la station';

  @override
  String get report_hospitalStocksTitleFallback => 'Liste du Matériel Hospitalier';

  @override
  String get inconsistency_screenTitleFallback => 'Mouvements d\'incohérence';

  @override
  String get inconsistency_viewTooltip => 'Afficher';

  @override
  String get inconsistency_photoTooltip => 'Photo';

  @override
  String get inconsistency_showUnsolvedTooltip => 'Afficher les incohérences non résolues';

  @override
  String get inconsistency_tabUnsolved => 'Non résolues';

  @override
  String get inconsistency_locationColumn => 'Station · emplacement';

  @override
  String get inconsistency_tabSolved => 'Résolues';

  @override
  String get inconsistency_showSolvedTooltip => 'Afficher les incohérences résolues';

  @override
  String get inconsistency_resolvedByUserLabel => 'Résolu par';

  @override
  String get inconsistency_detailDialogTitle => 'Détail de l\'incohérence';

  @override
  String get inconsistency_medicineLabel => 'Médicament';

  @override
  String get inconsistency_quantityLabel => 'Quantité réelle';

  @override
  String get inconsistency_requiredQuantityLabel => 'Quantité requise';

  @override
  String get inconsistency_miadDateLabel => 'Date de péremption';

  @override
  String get inconsistency_shelfLabel => 'N° d\'étagère';

  @override
  String get inconsistency_compartmentLabel => 'N° de compartiment';

  @override
  String get inconsistency_activeIngredientsLabel => 'Principe actif';

  @override
  String get inconsistency_reportedByUserLabel => 'Signalé par';

  @override
  String get inconsistency_createdDateLabel => 'Date de création';

  @override
  String get inconsistency_resolvedDateLabel => 'Date de résolution';

  @override
  String get inconsistency_descriptionLabel => 'Description';

  @override
  String get inconsistency_statusSolvedBadge => 'Résolu';

  @override
  String get inconsistency_statusUnsolvedBadge => 'Non résolu';

  @override
  String get inconsistency_watchRecordingTooltip => 'Voir l\'enregistrement';

  @override
  String get operationRecording_dialogTitle => 'Enregistrement de l\'opération';

  @override
  String operationRecording_dialogSubtitle(String operationType, String date) {
    return '$operationType · $date';
  }

  @override
  String get operationRecording_loadErrorMessage => 'Impossible de charger l\'enregistrement.';

  @override
  String get operationRecording_notFoundTitle => 'Aucun enregistrement pour cette opération';

  @override
  String get operationRecording_notFoundDescription =>
      'Cette opération n\'a pas été filmée ou l\'enregistrement n\'a pas encore été téléversé.';

  @override
  String get operationRecording_status_pending =>
      'Téléversement en cours — la station n\'a pas encore terminé l\'envoi de cette vidéo.';

  @override
  String get operationRecording_status_purged => 'Cette vidéo a été supprimée à la fin de la durée de conservation.';

  @override
  String get operationRecording_status_unavailable => 'Aucune vidéo pour cette caméra.';

  @override
  String operationRecording_cameraFailedMessage(String reason) {
    return 'La caméra n\'a pas pu démarrer l\'enregistrement ($reason).';
  }

  @override
  String get operationRecording_playbackErrorMessage => 'Impossible de lire la vidéo.';

  @override
  String get operationRecording_eventsTitle => 'Événements';

  @override
  String get operationRecording_noEventsMessage => 'Aucun événement enregistré.';

  @override
  String get operationRecording_operationIdsLabel => 'Opérations';

  @override
  String get operationRecording_endReasonLabel => 'Fin';

  @override
  String get operationRecording_seekTooltip => 'Aller à ce moment';

  @override
  String get operationRecording_marker_drawerOpened => 'Tiroir ouvert';

  @override
  String get operationRecording_marker_drawerClosed => 'Tiroir fermé';

  @override
  String get operationRecording_marker_drawerFailed => 'Erreur de tiroir';

  @override
  String get operationRecording_marker_lidOpened => 'Couvercle ouvert';

  @override
  String get operationRecording_marker_lidClosed => 'Couvercle fermé';

  @override
  String get operationRecording_marker_lidFailed => 'Le couvercle n\'a pas pu s\'ouvrir';

  @override
  String get operationRecording_marker_recordingInterrupted => 'Enregistrement interrompu';

  @override
  String get operationRecording_marker_unknown => 'Événement';

  @override
  String get operationRecording_type_refill => 'Remplissage';

  @override
  String get operationRecording_type_census => 'Inventaire';

  @override
  String get operationRecording_type_intake => 'Prélèvement';

  @override
  String get operationRecording_type_refund => 'Retour';

  @override
  String get operationRecording_type_waste => 'Destruction';

  @override
  String get operationRecording_type_unload => 'Déchargement';

  @override
  String get operationRecording_endReason_completed => 'Terminée';

  @override
  String get operationRecording_endReason_stoppedByUser => 'Arrêtée par l\'utilisateur';

  @override
  String get operationRecording_endReason_abortedAfterError => 'Terminée après une erreur';

  @override
  String get operationRecording_endReason_screenClosed => 'Écran fermé';

  @override
  String get operationRecording_endReason_superseded => 'Interrompue par une nouvelle opération';

  @override
  String get operationRecording_endReason_recovered => 'Récupérée après la fermeture de l\'application';

  @override
  String get operationRecording_startedAtLabel => 'Début';

  @override
  String get operationRecording_durationLabel => 'Durée';

  @override
  String get operationRecording_camerasLabel => 'Caméras';

  @override
  String get operationRecording_eventCountLabel => 'Événements';

  @override
  String get operationRecording_playTooltip => 'Lire';

  @override
  String get operationRecording_pauseTooltip => 'Pause';

  @override
  String get operationRecording_speedTooltip => 'Vitesse de lecture';

  @override
  String get hospitalization_formTitleNew => 'Saisir une nouvelle admission';

  @override
  String get hospitalization_formTitleEdit => 'Modifier l\'admission';

  @override
  String get hospitalization_fieldPatient => 'Patient';

  @override
  String get hospitalization_fieldCode => 'Code d\'admission';

  @override
  String get hospitalization_fieldDoctor => 'Médecin';

  @override
  String get hospitalization_fieldPhysicalService => 'Service physique';

  @override
  String get hospitalization_fieldInpatientService => 'Service d\'hospitalisation';

  @override
  String get hospitalization_fieldRoom => 'Chambre';

  @override
  String get hospitalization_roomDialogTitle => 'Sélectionner une chambre';

  @override
  String get hospitalization_fieldBed => 'Lit';

  @override
  String get hospitalization_bedDialogTitle => 'Sélectionner un lit';

  @override
  String get hospitalization_fieldAdmissionDate => 'Date d\'admission';

  @override
  String get hospitalization_fieldExitDate => 'Date de sortie';

  @override
  String get hospitalization_checkboxBaby => 'Nourrisson';

  @override
  String get hospitalization_screenTitleFallback => 'Opérations patient';

  @override
  String get hospitalization_editPatientTooltip => 'Modifier les informations du patient';

  @override
  String get hospitalization_showActiveTooltip => 'Afficher les admissions actives';

  @override
  String get hospitalization_showDischargedTooltip => 'Afficher les patients sortis';

  @override
  String get hospitalization_tabActive => 'Actifs';

  @override
  String get hospitalization_tabDischarged => 'Sortis';

  @override
  String get hospitalization_dischargeEllipsis => 'Sortie…';

  @override
  String get hospitalization_chainTitle => 'Sélection en chaîne';

  @override
  String get hospitalization_chainHint => 'Changer de service efface la chambre et le lit.';

  @override
  String get hospitalization_detailsTitle => 'Détails de l\'hospitalisation';

  @override
  String get hospitalization_dischargeConfirmTitle => 'Faire sortir le patient ?';

  @override
  String hospitalization_dischargeConfirmMessage(String name) {
    return '$name va sortir. Cette action est irréversible.';
  }

  @override
  String get unapplied_delayShort => '< 30 min';

  @override
  String get unapplied_delayMid => '30 min – 2 h';

  @override
  String get unapplied_delayLong => '> 2 h';

  @override
  String get hospitalization_createButton => 'Créer une nouvelle admission';

  @override
  String get patient_formTitleNew => 'Créer un nouveau patient';

  @override
  String get patient_formTitleEdit => 'Modifier le patient';

  @override
  String get patient_fieldIdentity => 'N° d\'identité nationale';

  @override
  String get patient_fieldName => 'Prénom';

  @override
  String get patient_fieldSurname => 'Nom de famille';

  @override
  String get patient_fieldBirthDate => 'Date de naissance';

  @override
  String get patient_fieldGender => 'Sexe';

  @override
  String get patient_fieldWeight => 'Poids';

  @override
  String get patient_fieldMotherName => 'Nom de la mère';

  @override
  String get patient_fieldFatherName => 'Nom du père';

  @override
  String get patient_fieldPhone => 'Téléphone';

  @override
  String get patient_fieldAddress => 'Adresse';

  @override
  String get patient_fieldProtocolNo => 'N° de protocole';

  @override
  String patientCard_room(String room) {
    return 'Chambre $room';
  }

  @override
  String patientCard_bed(String bed) {
    return 'Lit $bed';
  }

  @override
  String get activeIngredient_dialogSelectTitle => 'Sélectionner un principe actif';

  @override
  String get activeIngredient_dialogTitle => 'Définition du principe actif';

  @override
  String get activeIngredient_formAddTitle => 'Ajouter un principe actif';

  @override
  String get activeIngredient_formEditTitle => 'Modifier le principe actif';

  @override
  String get activeIngredient_listEmptyTitle => 'Aucun principe actif pour le moment';

  @override
  String get activeIngredient_itemNameLabel => 'principe actif';

  @override
  String get assignment_screenTitle => 'Attribution de matériel de station';

  @override
  String get assignment_stationSelectPlaceholder => 'Sélectionnez une station';

  @override
  String get drugClass_dialogSelectTitle => 'Sélectionner une classe de médicament';

  @override
  String get drugClass_dialogTitle => 'Définition de la classe de médicament';

  @override
  String get drugClass_formAddTitle => 'Ajouter une classe de médicament';

  @override
  String get drugClass_formEditTitle => 'Modifier la classe de médicament';

  @override
  String get drugClass_formNameLabel => 'Nom de la classe de médicament';

  @override
  String get drugClass_listEmptyTitle => 'Aucune classe de médicament pour le moment';

  @override
  String get drugClass_itemNameLabel => 'classe de médicament';

  @override
  String get drugType_dialogSelectTitle => 'Sélectionner un type de médicament';

  @override
  String get drugType_dialogTitle => 'Définition du type de médicament';

  @override
  String get drugType_formAddTitle => 'Ajouter un type de médicament';

  @override
  String get drugType_formEditTitle => 'Modifier le type de médicament';

  @override
  String get drugType_formNameLabel => 'Nom du type de médicament';

  @override
  String get drugType_listEmptyTitle => 'Aucun type de médicament pour le moment';

  @override
  String get drugType_itemNameLabel => 'type de médicament';

  @override
  String get kit_formAddTitle => 'Nouveau kit';

  @override
  String get kit_formEditTitle => 'Modifier le kit';

  @override
  String get kit_formNameLabel => 'Nom du kit';

  @override
  String get kit_dialogSelectTitle => 'Sélectionner un kit';

  @override
  String get kit_dialogTitle => 'Définition du kit';

  @override
  String get kit_listEmptyTitle => 'Aucun kit pour le moment';

  @override
  String get kit_listManageContentTooltip => 'Gérer le contenu du kit';

  @override
  String get kit_itemNameLabel => 'kit';

  @override
  String get kitContent_formAddTitle => 'Ajouter le contenu du kit';

  @override
  String get kitContent_formEditTitle => 'Modifier le contenu du kit';

  @override
  String get kitContent_formMaterialLabel => 'Matériel';

  @override
  String get kitContent_formPieceLabel => 'Nombre de pièces';

  @override
  String get kitContent_dialogTitle => 'Définition du contenu du kit';

  @override
  String get kitContent_listEmptyTitle => 'Aucun contenu de kit pour le moment';

  @override
  String get kitContent_itemNameLabel => 'contenu';

  @override
  String get materialType_formAddTitle => 'Nouveau type de matériel';

  @override
  String get materialType_formEditTitle => 'Modifier le type de matériel';

  @override
  String get materialType_formNameLabel => 'Nom du type de matériel';

  @override
  String get materialType_dialogSelectTitle => 'Sélectionner un type de matériel';

  @override
  String get materialType_dialogTitle => 'Définition du type de matériel';

  @override
  String get materialType_listEmptyTitle => 'Aucun type de matériel pour le moment';

  @override
  String get materialType_itemNameLabel => 'type de matériel';

  @override
  String get role_formEditTitle => 'Modifier le rôle';

  @override
  String get role_formAddTitle => 'Ajouter un rôle';

  @override
  String get role_formNameLabel => 'Nom du rôle';

  @override
  String get role_screenTitle => 'Définition du rôle';

  @override
  String get role_screenAddButton => 'Nouveau rôle';

  @override
  String get role_deleteSuccessMessage => 'Rôle supprimé avec succès';

  @override
  String get unit_formAddTitle => 'Créer une nouvelle unité';

  @override
  String get unit_formEditTitle => 'Modifier l\'unité';

  @override
  String get unit_dialogTitle => 'Unité';

  @override
  String get unit_itemNameLabel => 'unité';

  @override
  String get unit_listEmptyTitle => 'Aucune unité pour le moment';

  @override
  String get user_categoryNormalLabel => 'Normal';

  @override
  String get user_categoryTimeBasedLabel => 'Limité dans le temps';

  @override
  String get user_categoryTemporaryLabel => 'Temporaire';

  @override
  String get user_deleteSuccessMessage => 'Utilisateur supprimé avec succès';

  @override
  String get user_validDateUpdateSuccessMessage => 'Date d\'expiration mise à jour';

  @override
  String get user_formEditTitle => 'Modifier l\'utilisateur';

  @override
  String get user_sectionIdentity => 'Identité';

  @override
  String get user_sectionAccess => 'Rôle et accès';

  @override
  String get user_sectionSignIn => 'Connexion';

  @override
  String get user_sectionPersonalPermissions => 'Autorisations personnelles';

  @override
  String get user_passwordUnchangedHint => 'Laissé vide lors de la modification, le mot de passe ne change pas.';

  @override
  String get user_fullNameColumn => 'Nom complet';

  @override
  String get user_stationsColumn => 'Stations';

  @override
  String user_stationCount(String count) {
    return '$count stations';
  }

  @override
  String get user_formCreateTitle => 'Créer un utilisateur';

  @override
  String get user_registrationNumberLabel => 'N° de registre de l\'établissement';

  @override
  String get user_nameLabel => 'Prénom';

  @override
  String get user_surnameLabel => 'Nom de famille';

  @override
  String get user_roleTypeLabel => 'Type de profession';

  @override
  String get user_usageTypeLabel => 'Type d\'utilisation';

  @override
  String get user_validUntilLabel => 'Date d\'expiration';

  @override
  String get user_emailLabel => 'E-mail';

  @override
  String get user_orderPermissionLabel => 'Achat sans commande';

  @override
  String get user_witnessedStationEntryLabel => 'Entrée de station avec témoin';

  @override
  String get user_kitPurchaseLabel => 'Achat de kit';

  @override
  String get user_badgeCardLabel => 'Badge';

  @override
  String get user_emergencyAccessLabel => 'Peut créer un patient d\'urgence ?';

  @override
  String get user_overdueIntakeAccessLabel => 'Peut effectuer un retrait hors délai ?';

  @override
  String get user_badgeCardHint => 'Scannez la carte';

  @override
  String get user_authorizedStationsLabel => 'Stations autorisées';

  @override
  String get user_usernameLabel => 'Nom d\'utilisateur';

  @override
  String get user_screenTitle => 'Liste des utilisateurs';

  @override
  String get user_screenAddButton => 'Nouvel utilisateur';

  @override
  String get user_bulkUpdateValidDateButton => 'Mettre à jour la date d\'expiration';

  @override
  String get user_validDateDialogTitle => 'Mettre à jour la date';

  @override
  String get user_validDateDialogSaveButton => 'Mettre à jour';

  @override
  String get user_newValidUntilLabel => 'Nouvelle date d\'expiration';

  @override
  String get user_nationalIdColumnHeader => 'N° d\'identité nationale';

  @override
  String get warning_formAddTitle => 'Nouvel avertissement';

  @override
  String get warning_formEditTitle => 'Modifier l\'avertissement';

  @override
  String get warning_formAddSubtitle => 'Renseignez les informations de l\'avertissement';

  @override
  String get warning_formEditSubtitle => 'Mettez à jour les informations de l\'avertissement';

  @override
  String get warning_formSubjectLabel => 'Objet de l\'avertissement';

  @override
  String get warning_formTextLabel => 'Texte de l\'avertissement';

  @override
  String get warning_screenTitle => 'Définition de l\'avertissement';

  @override
  String get dashboard_allSectionsLoadError => 'Les données n\'ont pas pu être chargées. Veuillez réessayer.';

  @override
  String get dashboard_sktCriticalRingLabel => 'Critique\n(<7 jours)';

  @override
  String get dashboard_sktWarningRingLabel => 'Avertissement\n(7-30 jours)';

  @override
  String get dashboard_sktExpiredRingLabel => 'Périmés';

  @override
  String get dashboard_sktStatusHeader => 'STATUT D\'EXPIRATION';

  @override
  String dashboard_sktItemCountBadge(int count) {
    return '$count articles';
  }

  @override
  String get dashboard_sktExpiredTag => 'EXPIRÉ';

  @override
  String get dashboard_sktDestroyHint => 'détruire';

  @override
  String dashboard_sktDaysRemainingLabel(int days) {
    String _temp0 = intl.Intl.pluralLogic(days, locale: localeName, other: 'jours restants', one: 'jour restant');
    return '$_temp0';
  }

  @override
  String get dashboard_upcomingTreatmentsHeader => 'TRAITEMENTS À VENIR';

  @override
  String dashboard_pendingTreatmentsBadge(int count) {
    return '$count en attente';
  }

  @override
  String get dashboard_pendingFilterLabel => 'En attente';

  @override
  String get dashboard_urgentFilterLabel => 'Urgent';

  @override
  String get dashboard_treatmentSearchHint => 'Rechercher un patient ou un médicament...';

  @override
  String get dashboard_newAssignButton => 'Nouvelle attribution';

  @override
  String get dashboard_noTreatmentsAllFilter => 'Aucun enregistrement de traitement trouvé';

  @override
  String get dashboard_noTreatmentsPendingFilter => 'Aucun traitement en attente';

  @override
  String get dashboard_noTreatmentsUrgentFilter => 'Aucun traitement urgent';

  @override
  String get dashboard_priorityUrgentLabel => 'Urgent';

  @override
  String get dashboard_priorityNormalLabel => 'Normal';

  @override
  String get dashboard_priorityRoutineLabel => 'Routine';

  @override
  String get dashboard_statusPendingLabel => 'En attente';

  @override
  String get dashboard_statusDoneLabel => 'Distribué';

  @override
  String get dashboard_statusReturnedLabel => 'Retourné';

  @override
  String settings_sectionComingSoon(String label) {
    return 'Paramètres $label bientôt disponibles';
  }

  @override
  String get refund_masterScreenNotReady => 'L\'écran de retour de la cabine maître n\'est pas encore prêt.';

  @override
  String get core_cabinConn_managerNotFoundError => 'Carte de gestion introuvable.';

  @override
  String get core_cabinConn_disconnectedError => 'Connexion perdue';

  @override
  String get common_action_pullDrawerTitle => 'Ouvrez le tiroir';

  @override
  String get common_action_pullDrawerSubtitle => 'Le verrou est ouvert, veuillez tirer.';

  @override
  String get masterDrawer_openingLidTitle => 'Ouverture des couvercles';

  @override
  String get masterDrawer_openingLidSubtitle => 'Préparation des couvercles du tiroir cubique.';

  @override
  String get masterDrawer_readySubtitle => 'Terminez l\'opération et confirmez.';

  @override
  String get common_action_closeDrawerTitle => 'Fermez le tiroir';

  @override
  String get common_action_closeDrawerSubtitle => 'L\'opération est confirmée, veuillez fermer.';

  @override
  String get common_action_drawerClosed => 'Tiroir fermé';

  @override
  String get common_action_operationCompletedSubtitle => 'L\'opération est terminée.';

  @override
  String get common_action_drawerError => 'Erreur de tiroir';

  @override
  String common_error_unexpectedWithDetail(Object error) {
    return 'Erreur inattendue : $error';
  }

  @override
  String masterDrawer_lidOpenFailedError(Object error) {
    return 'Le couvercle n\'a pas pu être ouvert : $error';
  }

  @override
  String get common_action_devicePreparing => 'Préparation de l\'appareil...';

  @override
  String common_error_connectionErrorWithDetail(Object error) {
    return 'Erreur de connexion : $error';
  }

  @override
  String get common_action_lockOpening => 'Ouverture du verrou...';

  @override
  String common_error_lockOpenFailedWithDetail(Object error) {
    return 'Le verrou n\'a pas pu être ouvert : $error';
  }

  @override
  String mobileDrawer_portSubtitle(int port) {
    return 'Tiroir $port';
  }

  @override
  String get mobileDrawer_openedSubtitle => 'Fermez le tiroir pour terminer l\'opération.';

  @override
  String get mobileDrawer_closedSubtitle => 'En attente de votre confirmation';

  @override
  String common_error_managerConnectFailedWithDetail(Object error) {
    return 'Impossible de se connecter à la carte de gestion : $error';
  }

  @override
  String mobileDrawer_openCommandFailedError(Object error) {
    return 'Impossible d\'envoyer la commande d\'ouverture du tiroir : $error';
  }

  @override
  String get mobileDrawer_statusTimeoutError => 'Délai d\'expiration lors de la lecture de l\'état du tiroir.';

  @override
  String get mobileDrawer_openNotConfirmedError => 'Impossible de confirmer que le tiroir s\'est ouvert.';

  @override
  String mobileDrawer_statusReadError(Object error) {
    return 'Une erreur s\'est produite lors de la lecture de l\'état du tiroir : $error';
  }

  @override
  String get patientPicker_searchHint => 'Rechercher un patient';

  @override
  String get patientPicker_filterAllPrescriptions => 'Toutes les prescriptions';

  @override
  String get patientPicker_orderlessToggleLabel => 'Sans commande';

  @override
  String get patientPicker_orderedToggleLabel => 'Avec commande';

  @override
  String get patientPicker_myPatientsToggleLabel => 'Mes patients';

  @override
  String get patientPicker_otherServiceToggleLabel => 'Autre service';

  @override
  String patientPicker_inpatientServiceLabel(String name) {
    return 'Hospitalisé en : $name';
  }

  @override
  String get patientPicker_urgentPatientHint =>
      'Créez un dossier pour un patient urgent qui ne figure pas dans la liste.';

  @override
  String get patientPicker_createUrgentPatientButton => 'Créer un patient urgent';

  @override
  String get patientPicker_urgentPatientCreatedMessage => 'Patient urgent créé.';

  @override
  String get patientPicker_urgentPatientCardDescription =>
      'Un patient urgent a été créé. Pour revenir au flux normal, vous devez supprimer le patient urgent.';

  @override
  String get hw_cabinOps_serumSlaveModeError => 'La carte sérum n\'a pas pu être mise en mode esclave...';

  @override
  String hw_cabinOps_solenoidMissingError(Object port) {
    return 'Le port $port n\'a pas de solénoïde (.no).';
  }

  @override
  String hw_cabinOps_portOpenFailedError(Object port, Object response) {
    return 'Le port $port n\'a pas pu être ouvert. Réponse : $response';
  }

  @override
  String hw_cabinOps_masterDrawerOpenFailedError(Object row, Object port, Object drawer, Object response) {
    return 'Le tiroir maître n\'a pas pu être ouvert (ligne=$row, port=$port, tiroir=$drawer). Réponse : $response';
  }

  @override
  String hw_cabinOps_masterSerumOpenFailedError(Object row, Object response) {
    return 'Le tiroir sérum maître n\'a pas pu être ouvert (ligne=$row). Réponse : $response';
  }

  @override
  String get hw_cabinOps_sensorLostDuringCloseDetail =>
      'La communication avec le matériel a été perdue (le capteur ne répond pas pendant la surveillance de la fermeture).';

  @override
  String get hw_cabinOps_sensorLostDuringOpenDetail =>
      'La communication avec le matériel a été perdue (le capteur ne répond pas).';

  @override
  String hw_cabinOps_fullyOpenTimeoutDetail(Object timeout) {
    return 'Le tiroir n\'a pas atteint l\'état complètement ouvert dans le délai de $timeout.';
  }

  @override
  String hw_serial_connectFailedDetailedError(String portName) {
    return 'Impossible de se connecter au port $portName. Assurez-vous que l\'appareil est connecté et sous tension, et que le port n\'est pas utilisé par une autre application.';
  }

  @override
  String hw_serial_portConfigFailedError(String portName, Object error) {
    return 'Échec de la configuration du port ($portName) : $error';
  }

  @override
  String hw_serial_systemErrorSuffix(Object error) {
    return 'Erreur système : $error';
  }

  @override
  String get hw_serial_portInUseSuffix => 'Le port est peut-être utilisé par une autre application.';

  @override
  String hw_serial_readErrorWithDetail(Object error) {
    return 'Erreur de lecture du port : $error';
  }

  @override
  String get hw_serial_reconnectingStatus => 'Redémarrage de la connexion.';

  @override
  String hw_rfid_connectFailedError(Object error) {
    return 'Impossible de se connecter au lecteur RFID : $error';
  }

  @override
  String get hw_rfid_invalidResponseError => 'Une réponse invalide a été reçue.';

  @override
  String hw_rfid_unreachableError(Object error) {
    return 'Le lecteur RFID n\'a pas pu être joint : $error';
  }

  @override
  String get hw_rfid_testTimeoutError => 'Le test de connexion RFID a expiré.';

  @override
  String get hw_rfid_powerChangeBlockedError =>
      'Le réglage de puissance ne peut pas être modifié pendant que l\'inventaire est actif. Appelez d\'abord stopInventory().';

  @override
  String hw_rfid_setModeRejectedError(Object status) {
    return 'SetWorkingMode a été rejeté (statut=0x$status)';
  }

  @override
  String hw_rfid_setAntennaRejectedError(Object status) {
    return 'SetWorkingAntenna a été rejeté (statut=0x$status)';
  }

  @override
  String get hw_rfid_antennaConnFailedHint => ' (erreur de connexion d\'antenne — l\'un des ports activés est vide)';

  @override
  String get hw_rfid_noAntennaConnectedError => 'Impossible de se connecter à une antenne (tous les ports sont vides).';

  @override
  String get hw_rfid_notConnectedError => 'Le service RFID n\'est pas connecté.';

  @override
  String get hw_rfid_commandPendingError => 'La commande précédente est toujours en attente d\'une réponse.';

  @override
  String hw_rfid_commandTimeoutError(Object cmd) {
    return 'La réponse à la commande a expiré (cmd=0x$cmd).';
  }

  @override
  String hw_rfid_commandErrorWithDetail(Object error) {
    return 'Erreur de commande : $error';
  }

  @override
  String get hw_rfid_mockNotConnectedError => 'Le service RFID simulé n\'est pas connecté.';

  @override
  String get operationStatus_fatalErrorLabel => 'Erreur critique';

  @override
  String get operationStatus_errorLabel => 'Erreur';

  @override
  String get operationStatus_rollingBackLabel => 'Annulation de l\'opération en cours';

  @override
  String get operationStatus_finalizingLabel => 'Finalisation de l\'opération en cours';

  @override
  String get operationStatus_drugsStillInCabinetLabel => 'Les médicaments sont toujours dans la cabine';

  @override
  String get operationStatus_incompleteLabel => 'Incomplet / Incohérent';

  @override
  String get operationStatus_scanningLabel => 'Analyse en cours';

  @override
  String get operationStatus_reportedMissingLabel => 'Signalé manquant';

  @override
  String get operationBanner_unplannedMovementTitle => 'Mouvement imprévu détecté';

  @override
  String operationBanner_unplannedMovementMessage(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString étiquettes ont été retirées de la cabine de manière imprévue.',
      one: '$countString étiquette a été retirée de la cabine de manière imprévue.',
    );
    return '$_temp0 Un signalement sera envoyé à la pharmacie.';
  }

  @override
  String get operationBanner_unexpectedTagBlockingTitle => 'Étiquette(s) n\'appartenant pas à cette cabine détectée(s)';

  @override
  String get operationBanner_unexpectedTagWarningTitle => 'Médicament inattendu';

  @override
  String operationBanner_unexpectedTagBlockingMessage(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'les $countString étiquettes suivantes',
      one: 'la $countString étiquette suivante',
    );
    return 'Retirez $_temp0 du tiroir pour continuer.';
  }

  @override
  String operationBanner_unexpectedTagWarningMessage(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString étiquettes n\'appartenant pas',
      one: '$countString étiquette n\'appartenant pas',
    );
    String _temp1 = intl.Intl.pluralLogic(count, locale: localeName, other: 'ont été lues', one: 'a été lue');
    return '$_temp0 à cette cabine $_temp1. Veuillez la/les retirer.';
  }

  @override
  String get operationBanner_missingStockTitle => 'Stock manquant';

  @override
  String operationBanner_missingStockMessage(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString médicaments n\'ont pas été trouvés',
      one: '$countString médicament n\'a pas été trouvé',
    );
    return '$_temp0 dans la cabine. Cela sera signalé comme stock manquant une fois terminé.';
  }

  @override
  String get common_okButton => 'OK';

  @override
  String get cabinPatientPicker_searchHint => 'Rechercher un patient, un n° de protocole, une chambre, un lit ou un service...';

  @override
  String get common_unknownPatientFallback => 'Patient inconnu';

  @override
  String get patientListPanel_searchHint => 'Rechercher un patient...';

  @override
  String rxItemCard_maxQuantitySuffix(String max, String unit) {
    return '/ max. $max $unit';
  }

  @override
  String get census_extraStockSummaryMessage => 'Le stock excédentaire sera signalé à la fin de l\'opération.';

  @override
  String get cabinOperation_hint_scanning => 'Analyse de la cabine en cours, veuillez patienter';

  @override
  String get census_hint_waitingClose => 'Enregistré — fermez le tiroir pour terminer le comptage';

  @override
  String get census_hint_closedEarly => 'Le tiroir s\'est fermé prématurément — vous pouvez réessayer ou annuler';

  @override
  String get cabinOperation_hint_error => 'Une erreur s\'est produite — vous pouvez réessayer';

  @override
  String get census_hint_unexpectedTag =>
      'Une étiquette n\'appartenant pas à cette cabine est présente — retirez-la pour continuer';

  @override
  String get census_hint_readyToComplete => 'Appuyez sur le bouton pour terminer le comptage';

  @override
  String get cabinOperation_action_closeDrawer => 'Fermez le tiroir';

  @override
  String get census_label_counted => 'Compté';

  @override
  String get census_label_excess => 'Excédent';

  @override
  String get cabinOperation_label_unexpectedTag => 'Étranger';

  @override
  String get intake_error_witnessRequired => 'Une connexion de témoin est requise.';

  @override
  String get intake_error_noValidTargets => 'L\'entrée n\'a pas pu être effectuée pour les médicaments sélectionnés.';

  @override
  String get intake_error_noDrawerFound => 'Aucun tiroir trouvé pour le prélèvement.';

  @override
  String get intake_hint_noStock => 'Il n\'y a pas de stock dans la cabine';

  @override
  String get intake_hint_insufficientStock => 'Il n\'y a pas assez de stock dans la cabine';

  @override
  String get intake_error_totalExceedsStock =>
      'Le total des prescriptions sélectionnées dépasse le stock de la cabine.';

  @override
  String intake_label_witnessName(String name) {
    return 'Témoin : $name';
  }

  @override
  String get intake_hint_witnessRequired => 'Connexion de témoin requise';

  @override
  String get intake_status_checking => 'Vérification en cours...';

  @override
  String get intake_status_readyToTake => 'Prêt pour le prélèvement';

  @override
  String get intake_status_checkFailed => 'Échec de la vérification';

  @override
  String get intake_emptyState_selectMedicine => 'Sélectionnez un médicament pour commencer l\'entrée.';

  @override
  String intake_label_multiMedicine(int count) {
    return '$count médicaments différents';
  }

  @override
  String intake_label_takenAmount(String amount, String unit) {
    return 'Prélevé : $amount $unit';
  }

  @override
  String intake_label_countFieldLabel(String unit) {
    return 'Comptage ($unit)';
  }

  @override
  String get intake_hint_nextCellOpens => 'La case suivante s\'ouvrira une fois que vous aurez confirmé.';

  @override
  String get intake_hint_confirmCloses => 'Le tiroir se fermera une fois que vous aurez confirmé.';

  @override
  String get intake_hint_searchMedicine => 'Rechercher un médicament (nom / code-barres)';

  @override
  String get intake_hint_selectionLocked => 'Entrée en cours — la sélection est verrouillée.';

  @override
  String get intake_hint_autoQueueOrder => 'Les tiroirs s\'ouvriront dans l\'ordre du chemin le plus court.';

  @override
  String intake_info_witnessAutoAssigned(String name) {
    return '$name a également été désigné comme témoin pour ce médicament.';
  }

  @override
  String get intake_error_queueTitle => 'L\'entrée n\'a pas pu être terminée';

  @override
  String get intake_error_queueMessage => 'Remettez les médicaments à l\'endroit où vous les avez pris.';

  @override
  String get intake_error_selfWitness => 'L\'utilisateur effectuant l\'opération ne peut pas également en être témoin.';

  @override
  String intake_success_witnessConfirmed(String name) {
    return '$name a été confirmé comme témoin.';
  }

  @override
  String get intake_witnessDialog_title => 'Vérification du témoin';

  @override
  String get intake_witnessDialog_usernameLabel => 'Nom d\'utilisateur du témoin';

  @override
  String get intake_witnessDialog_usernameRequired => 'Saisissez un nom d\'utilisateur';

  @override
  String get intake_witnessDialog_passwordLabel => 'Mot de passe du témoin';

  @override
  String get intake_witnessDialog_passwordRequired => 'Saisissez un mot de passe';

  @override
  String get intake_witnessDialog_confirmButton => 'Confirmer le témoin';

  @override
  String get intake_witnessDialog_anyoneInfo => 'Tout membre du personnel peut être témoin de cette opération.';

  @override
  String intake_witnessDialog_authorizedWitnesses(int count) {
    return 'Témoins autorisés ($count)';
  }

  @override
  String cabinOperation_hint_fatalError(String message) {
    return 'Une erreur critique s\'est produite : $message';
  }

  @override
  String get cabinOperation_hint_completed => 'Opération terminée';

  @override
  String get cabinOperation_hint_waitingCloseGeneric => 'Enregistré. Fermez le tiroir pour terminer l\'opération';

  @override
  String get operationStatus_verifyingLabel => 'Analyse de l\'armoire';

  @override
  String get cabinOperation_hint_verifying => 'Tiroir fermé, analyse de l\'armoire';

  @override
  String get cabinOperation_hint_scanningBeforeOpen => 'Analyse de l\'armoire, le tiroir va s\'ouvrir';

  @override
  String get cabinOperation_hint_doThenClose =>
      'Effectuez l\'opération et fermez le tiroir. L\'armoire est analysée à la fermeture';

  @override
  String get cabinOperation_hint_anomaly =>
      'Mouvement inattendu détecté. Terminez tel quel ou ouvrez le tiroir pour corriger';

  @override
  String get cabinOperation_action_completeAsIs => 'Terminer tel quel';

  @override
  String get cabinOperation_action_openAndFix => 'Ouvrir le tiroir et corriger';

  @override
  String get cabinOperation_action_closeDrawerMock => 'Fermer le tiroir (test)';

  @override
  String get cabinOperation_error_rfidScanFailed =>
      'L\'armoire n\'a pas pu être analysée par RFID. Vérifiez la connexion du lecteur et réessayez';

  @override
  String get operationBanner_notPlacedTitle => 'Médicament non placé';

  @override
  String operationBanner_notPlacedMessage(int count) {
    return '$count médicament(s) à remplir n\'ont pas été placés. Si vous terminez tel quel, ils ne seront pas enregistrés.';
  }

  @override
  String get operationBanner_notRemovedTitle => 'Médicament non pris';

  @override
  String operationBanner_notRemovedMessage(int count) {
    return '$count médicament(s) à prendre n\'ont pas été pris. Si vous terminez tel quel, ils ne seront pas enregistrés et aucun signalement de stock manquant n\'est envoyé.';
  }

  @override
  String get operationBanner_unplannedRemovalTitle => 'Médicament retiré hors opération';

  @override
  String operationBanner_unplannedRemovalMessage(int count) {
    return '$count médicament(s) hors opération ont été retirés de l\'armoire. Ouvrez le tiroir et remettez-les en place.';
  }

  @override
  String get operationBanner_foreignTagTitle => 'Médicament différent placé';

  @override
  String operationBanner_foreignTagMessage(int count) {
    return '$count médicament(s) hors opération ont été placés dans l\'armoire. Ouvrez le tiroir et retirez-les, puis continuez.';
  }

  @override
  String operationBanner_foreignTagUnresolved(int count) {
    return 'Le médicament de $count étiquette(s) n\'a pas pu être identifié.';
  }

  @override
  String get cabinOperation_hint_anomalyBlocking => 'Mouvement inattendu détecté. Ouvrez le tiroir et corrigez';

  @override
  String get operationBanner_autoCompleteTitle => 'L\'opération sera terminée si rien n\'est corrigé';

  @override
  String operationBanner_autoCompleteMessage(int seconds) {
    return 'Si vous n\'ouvrez pas le tiroir pour corriger, l\'opération sera terminée telle quelle dans $seconds s et un enregistrement d\'incohérence sera créé.';
  }

  @override
  String operationBanner_foreignTagItem(String medicine, String patient) {
    return '$medicine · $patient';
  }

  @override
  String operationBanner_foreignTagUnregistered(String epc) {
    return 'Étiquette non attribuée à un médicament · $epc';
  }

  @override
  String get cabinOperation_hint_closedEarlyGeneric =>
      'Le tiroir a été fermé. Vous pouvez annuler ou continuer là où vous vous êtes arrêté';

  @override
  String get cabinOperation_hint_ready => 'Prêt — vous pouvez terminer l\'opération';

  @override
  String get intake_hint_extraPlacement =>
      'Un médicament qui ne devrait pas se trouver dans la cabine a été chargé, veuillez le retirer.';

  @override
  String get intake_hint_takeItems => 'Prenez les médicaments, puis terminez l\'opération';

  @override
  String get cabinOperation_action_completeGeneric => 'Terminer l\'opération';

  @override
  String get rfidStatus_notFound => 'Introuvable';

  @override
  String get rfidStatus_scanning => 'Analyse en cours';

  @override
  String get intake_label_noRfid => 'Pas de RFID';

  @override
  String get cabinOperation_label_selected => 'Sélectionné';

  @override
  String get intake_label_readInCabin => 'Lu dans la cabine';

  @override
  String intake_label_tagCount(int count) {
    return '$count étiquettes';
  }

  @override
  String get intake_label_takenCount => 'Prélevé';

  @override
  String get intake_label_unauthorizedTake => 'Prélèvement non autorisé';

  @override
  String get intake_error_retryOrFinish =>
      'Vous pouvez réessayer, ou terminer l\'opération en reprenant les médicaments que vous avez placés.';

  @override
  String get refill_label_placed => 'Placé';

  @override
  String get refill_label_placedCount => 'Placé';

  @override
  String refill_label_placedProgress(Object done, Object total) {
    return '$done / $total';
  }

  @override
  String get cabinOperation_label_unplanned => 'Imprévu';

  @override
  String get refill_label_extraTag => 'Étiquette en trop';

  @override
  String get refill_error_retry => 'Vous pouvez réessayer.';

  @override
  String get unload_hint_waitingClose => 'Enregistré — fermez le tiroir pour terminer le déchargement';

  @override
  String get unload_hint_closedEarly => 'Le tiroir s\'est fermé prématurément — vous pouvez réessayer ou annuler';

  @override
  String get unload_hint_readyToComplete => 'Appuyez sur le bouton pour terminer le déchargement';

  @override
  String get unload_label_unloaded => 'Déchargé';

  @override
  String unload_label_unloadProgress(Object done, Object total) {
    return '$done / $total';
  }

  @override
  String wizard_stepBadge(int step, int total) {
    return 'Étape $step / $total';
  }

  @override
  String get wizard_step4Header => 'Configuration du tiroir';

  @override
  String get wizard_step4SubtitleMobile =>
      'Définissez le nombre de tiroirs, les sections internes et les connexions de port de la cabine mobile.';

  @override
  String get wizard_step4SubtitleMaster =>
      'La structure interne de la cabine sera lue automatiquement depuis l\'appareil.';

  @override
  String get wizard_backButton => 'Retour';

  @override
  String get wizard_testCabinConnectionButton => 'Tester la connexion de la cabine';

  @override
  String get wizard_testingInProgress => 'Test en cours…';

  @override
  String get wizard_connectionSuccessLabel => 'Connexion réussie';

  @override
  String get wizard_retestLink => 'Tester à nouveau';

  @override
  String get wizard_cabinConnectionErrorFallback =>
      'Impossible d\'établir une connexion. Vérifiez les paramètres du port.';

  @override
  String get wizard_testRfidConnectionButton => 'Tester la connexion de l\'antenne';

  @override
  String wizard_rfidFirmwareInfo(String firmwareVersion, Object power) {
    return '· FW $firmwareVersion  $power dBm';
  }

  @override
  String get wizard_rfidConnectionErrorFallback =>
      'Impossible d\'établir une connexion. Vérifiez les paramètres IP et de port.';

  @override
  String get wizard_portLabel => 'Port';

  @override
  String get wizard_rfidReaderToggleLabel => 'Possède un lecteur RFID';

  @override
  String get wizard_rfidIpAddressLabel => 'Adresse IP RFID';

  @override
  String get wizard_rfidPortFieldLabel => 'Port RFID';

  @override
  String get wizard_drawerCountRangeHint => '1 à 5 tiroirs';

  @override
  String get wizard_sameConfigToggleLabel => 'Tous les tiroirs ont la même structure';

  @override
  String get wizard_sameConfigToggleOnDesc => 'Tous les tiroirs utilisent la même configuration de lignes/colonnes';

  @override
  String get wizard_sameConfigToggleOffDesc =>
      'Si désactivé, les lignes/colonnes peuvent être définies séparément pour chaque tiroir';

  @override
  String wizard_drawerRowCellSummary(int rowCount, int totalCells) {
    return '$rowCount lignes · $totalCells cellules';
  }

  @override
  String wizard_drawerPortLabel(Object portNumber) {
    return 'Port $portNumber';
  }

  @override
  String wizard_rowLabel(int rowIndex) {
    return 'LIGNE $rowIndex';
  }

  @override
  String get wizard_serviceDetailsLoadError => 'Impossible de charger les détails du service.';

  @override
  String get wizard_stationDetailsLoadError => 'Impossible de charger les détails de la station.';

  @override
  String get wizard_stationsLoadErrorFallback => 'Impossible de charger les stations.';

  @override
  String get wizard_noStationsFoundMessage => 'Aucune station enregistrée n\'a été trouvée.';

  @override
  String get wizard_noRoomsDefinedMessage => 'Aucune chambre n\'est définie pour cette station.';

  @override
  String wizard_selectedRoomCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count chambres', one: '$count chambre');
    return '$_temp0';
  }

  @override
  String wizard_roomSelectionFraction(int selected, int total) {
    return '$selected/$total';
  }

  @override
  String get refill_hint_extraPlacement =>
      'Une étiquette autre que les médicaments sélectionnés a été placée, veuillez la retirer';

  @override
  String get refill_hint_placeItems => 'Placez les médicaments, puis terminez l\'opération';

  @override
  String get appException_networkUnavailable =>
      'Impossible de se connecter au serveur. Vérifiez votre connexion réseau.';

  @override
  String get appException_timeout => 'Le serveur n\'a pas répondu. Veuillez réessayer.';

  @override
  String appException_serviceError5xx(Object statusCode) {
    return 'Erreur du serveur ($statusCode). Veuillez réessayer.';
  }

  @override
  String appException_serviceErrorOther(Object statusCode) {
    return 'L\'opération n\'a pas pu être terminée ($statusCode).';
  }

  @override
  String get appException_malformedData => 'Des données inattendues ont été reçues du serveur.';

  @override
  String get appException_emptyResponse => 'Le serveur a renvoyé une réponse vide.';

  @override
  String appException_validationField(String field) {
    return 'Le champ $field est invalide.';
  }

  @override
  String get appException_validationGeneric => 'Les informations saisies sont invalides.';

  @override
  String get appException_mapping => 'Une erreur s\'est produite lors du traitement des données.';

  @override
  String get appException_cache => 'Impossible de lire les données locales.';

  @override
  String get appException_staleCache => 'Impossible d\'accéder aux données à jour. Veuillez vérifier la connexion.';

  @override
  String appException_notFoundWithType(String resourceType) {
    return '$resourceType introuvable.';
  }

  @override
  String get appException_notFoundGeneric => 'Enregistrement introuvable.';

  @override
  String get appException_unexpected => 'Une erreur inattendue s\'est produite. Veuillez réessayer.';

  @override
  String get appException_serialPort =>
      'Impossible de se connecter au port série. Veuillez contacter le service technique.';

  @override
  String get appException_custom => 'Une erreur inconnue s\'est produite. Veuillez réessayer plus tard.';

  @override
  String get dataError_emptyResponse => 'Le serveur a renvoyé une réponse vide';

  @override
  String get appException_cameraRecording => 'L\'enregistrement de la caméra n\'a pas pu être effectué.';

  @override
  String get appException_cameraSetup => 'La configuration de la caméra n\'a pas pu être terminée.';

  @override
  String get appException_fingerprint => 'L\'empreinte digitale n\'a pas pu être lue.';

  @override
  String get appException_printer => 'Le reçu n\'a pas pu être imprimé.';

  @override
  String get dataError_malformedResponse => 'La réponse n\'a pas pu être traitée';

  @override
  String get dataError_requestTimeout => 'La requête a expiré';

  @override
  String get dataError_networkUnavailable => 'Impossible de se connecter au réseau';

  @override
  String get dataError_genericApiError => 'Nous avons rencontré une erreur. Veuillez réessayer plus tard.';

  @override
  String get dataError_requestCancelled => 'La requête a été annulée';

  @override
  String get dataError_envelopeErrorFallback => 'Erreur';

  @override
  String get authError_invalidTokenResponse => 'Une réponse de jeton invalide a été reçue du serveur';

  @override
  String get authError_userInfoFetchFailed => 'Impossible de récupérer les informations utilisateur';

  @override
  String get authError_userInfoEmpty => 'Les informations utilisateur renvoyées étaient vides';

  @override
  String get authError_genericLoginError => 'Une erreur s\'est produite';

  @override
  String get authError_invalidCredentialsMock => 'Nom d\'utilisateur ou mot de passe incorrect.';

  @override
  String get dataGuard_deleteActiveIngredientIdEmpty => 'L\'ID du principe actif à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteBranchIdEmpty => 'L\'ID de la spécialité à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteCabinIdEmpty => 'L\'ID de la cabine à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteDosageFormIdEmpty => 'L\'ID de la forme posologique à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteDrugClassIdEmpty => 'L\'ID de la classe de médicament à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteFirmIdEmpty => 'L\'ID de l\'entreprise à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteDrugTypeIdEmpty => 'L\'ID du type de médicament à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteHospitalizationIdEmpty => 'L\'ID de l\'admission à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteKitIdEmpty => 'L\'ID du kit à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteKitContentIdEmpty => 'L\'ID du contenu du kit à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteMaterialTypeIdEmpty => 'L\'ID du type de matériel à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteMedicineIdEmpty => 'L\'ID du médicament à supprimer ne peut pas être vide';

  @override
  String get dataGuard_activeServiceRequired =>
      'Un service actif doit être sélectionné pour lister les médicaments libres';

  @override
  String get dataGuard_deletePatientIdEmpty => 'L\'ID du patient à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteRoleIdEmpty => 'L\'ID du rôle à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteServiceIdEmpty => 'L\'ID du service à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteStationIdEmpty => 'L\'ID de la station à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteUnitIdEmpty => 'L\'ID de l\'unité à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteWarehouseIdEmpty => 'L\'ID de l\'entrepôt à supprimer ne peut pas être vide';

  @override
  String get dataGuard_deleteWarningIdEmpty => 'L\'ID de l\'avertissement à supprimer ne peut pas être vide';

  @override
  String get dataGuard_updatePatientIdEmpty => 'L\'ID du patient à mettre à jour ne peut pas être vide';

  @override
  String get dataGuard_updateHospitalizationIdEmpty => 'L\'ID de l\'admission à mettre à jour ne peut pas être vide';

  @override
  String get dataGuard_dosageFormNameRequired => 'Le nom de la forme galénique est requis';

  @override
  String get dataGuard_roleNameRequired => 'Le nom du rôle est requis';

  @override
  String get dataGuard_branchNameRequired => 'Le nom de la branche est requis';

  @override
  String get dataGuard_warehouseNameRequired => 'Le nom de l\'entrepôt est requis';

  @override
  String get dataGuard_warningTextRequired => 'Le texte de l\'avertissement est requis';

  @override
  String get dataGuard_activeIngredientNameRequired => 'Le champ nom est requis';

  @override
  String get core_genericErrorRetryMessage => 'Une erreur s\'est produite. Veuillez réessayer plus tard.';

  @override
  String get core_genericErrorShortMessage => 'Une erreur s\'est produite.';

  @override
  String get common_defaultReportTitle => 'Rapport';

  @override
  String fileExport_savedMessage(String path) {
    return 'Fichier enregistré : $path';
  }

  @override
  String fileExport_pdfSaveErrorMessage(Object error) {
    return 'Erreur d\'enregistrement du PDF : $error';
  }

  @override
  String fileExport_printErrorMessage(Object error) {
    return 'Erreur d\'impression : $error';
  }

  @override
  String get fileExport_saveDialogTitle => 'Enregistrer le fichier';

  @override
  String fileExport_saveErrorMessage(Object error) {
    return 'Erreur d\'enregistrement du fichier : $error';
  }

  @override
  String fileExport_saveToDesktopErrorMessage(Object error) {
    return 'Erreur lors de l\'enregistrement sur le bureau : $error';
  }

  @override
  String fileExport_savedSuccessMessage(String path) {
    return 'Fichier enregistré avec succès : $path';
  }

  @override
  String get fileExport_saveCancelledMessage => 'L\'enregistrement du fichier a été annulé';

  @override
  String get fileExport_excelCreateFailedMessage => 'Impossible de créer le fichier Excel';

  @override
  String fileExport_excelExportFailedMessage(Object error) {
    return 'L\'export Excel a échoué : $error';
  }

  @override
  String fileExport_tableExportFailedMessage(Object error) {
    return 'L\'export du tableau a échoué : $error';
  }

  @override
  String get cabinCore_createError =>
      'Une erreur s\'est produite lors de la création de la cabine. Veuillez réessayer plus tard.';

  @override
  String get cabinCore_activeCabinNotFound => 'Aucune cabine active trouvée';

  @override
  String get cabinCore_mobileCabinDesignNotFound => 'Conception de cabine mobile introuvable';

  @override
  String get cabinCore_cabinDesignNotFound => 'Conception de cabine introuvable';

  @override
  String get cabinCore_createdButIdMissing => 'La cabine a été créée mais son ID n\'a pas pu être récupéré.';

  @override
  String get cabinCore_definitionsNotFound => 'Les définitions n\'ont pas pu être récupérées.';

  @override
  String get cabinCore_noCardsFound => 'Aucune carte n\'a été trouvée.';

  @override
  String get cabinCore_noMatchingDrawerFound => 'Aucun tiroir correspondant n\'a été trouvé.';

  @override
  String get cabinCore_designDataNotFound => 'Aucune donnée trouvée à enregistrer.';

  @override
  String get cabinCore_targetDrawerNotFound => 'Tiroir/case cible introuvable';

  @override
  String get cabinCore_unknownMedicineFallback => 'Médicament inconnu';

  @override
  String get cabinAssignmentList_selectColumn => 'Sélectionner';

  @override
  String get cabinAssignmentList_medicineColumn => 'Médicament';

  @override
  String get cabinAssignmentList_locationColumn => 'Emplacement';

  @override
  String get cabinAssignmentList_stockColumn => 'Stock';

  @override
  String get cabinAssignmentList_miadColumn => 'Péremption';

  @override
  String get cabinAssignmentList_fillLevelColumn => 'Niveau de remplissage';

  @override
  String cabinAssignmentList_cubicLocationLabel(Object drawer, Object column, Object row) {
    return 'Tiroir $drawer - Colonne $column - Ligne $row';
  }

  @override
  String cabinAssignmentList_unitLocationLabel(Object drawer, Object cell) {
    return 'Tiroir $drawer - Case $cell';
  }

  @override
  String get cabinOverview_panelTitle => 'APERÇU DE LA CABINE';

  @override
  String get cabinOverview_cubicDrawerSubtitle => 'Tiroir cubique';

  @override
  String get cabinOverview_unitDoseDrawerSubtitle => 'Tiroir dose unitaire';

  @override
  String get cabinOverview_cubicTypeLabel => 'CUBIQUE';

  @override
  String get cabinOverview_unitDoseTypeLabel => 'DOSE UNITAIRE';

  @override
  String get cabinOverview_returnMergedCellLabel => 'RETOUR';

  @override
  String get cabinOverview_legendFillingLabel => 'En cours de remplissage';

  @override
  String get cabinOverview_legendCompletedLabel => 'Terminé';

  @override
  String get cabinOverview_legendQueuedLabel => 'En attente';

  @override
  String get cabinOverview_locationGuideLabel => 'GUIDE D\'EMPLACEMENT';

  @override
  String get prescriptionCore_createError =>
      'Une erreur s\'est produite lors de la création de l\'ordonnance. Veuillez réessayer plus tard.';

  @override
  String get prescriptionCore_rfidTagNotFoundInReader => 'Aucune étiquette RFID trouvée dans la zone du lecteur.';

  @override
  String prescriptionCore_rfidReadErrorWithDetail(Object error) {
    return 'Une erreur s\'est produite lors de la lecture de l\'étiquette RFID : $error';
  }

  @override
  String get prescriptionCore_actionApproveTitle => 'Approuver les demandes sélectionnées';

  @override
  String get prescriptionCore_actionCancelTitle => 'Annuler les demandes sélectionnées';

  @override
  String get prescriptionCore_actionRejectTitle => 'Rejeter les demandes sélectionnées';

  @override
  String get prescriptionCore_actionRejectAfterApproveTitle => 'Rejeter les demandes sélectionnées';

  @override
  String get tableCore_roleNameColumn => 'Nom du rôle';

  @override
  String get tableCore_warningSubjectColumn => 'Objet de l\'avertissement';

  @override
  String get tableCore_warningTextColumn => 'Texte de l\'avertissement';

  @override
  String get tableCore_warehouseCodeColumn => 'Code de l\'entrepôt';

  @override
  String get tableCore_warehouseNameColumn => 'Nom de l\'entrepôt';

  @override
  String get tableCore_warehouseManagerColumn => 'Responsable de l\'entrepôt';

  @override
  String get tableCore_branchNameColumn => 'Nom de la spécialité';

  @override
  String get tableCore_dosageFormBranchColumn => 'Nom de la spécialité';

  @override
  String get tableCore_firmIdColumn => 'ID';

  @override
  String get tableCore_firmNameColumn => 'Nom';

  @override
  String get tableCore_firmTypeColumn => 'Type d\'entreprise';

  @override
  String get tableCore_firmTaxOfficeColumn => 'Centre des impôts';

  @override
  String get tableCore_firmTaxNoColumn => 'N° fiscal';

  @override
  String get tableCore_kitNameColumn => 'Nom du kit';

  @override
  String get tableCore_kitContentMaterialNameColumn => 'Nom du matériel';

  @override
  String get tableCore_kitContentPieceColumn => 'Nombre de pièces';

  @override
  String get tableCore_drugTypeColumn => 'Type de médicament';

  @override
  String get tableCore_drugClassColumn => 'Classe de médicament';

  @override
  String get tableCore_materialTypeColumn => 'Type de matériel';

  @override
  String get tableCore_stationCodeColumn => 'Code de la station';

  @override
  String get tableCore_stationNameColumn => 'Nom de la station';

  @override
  String get tableCore_stationDrugWarehouseColumn => 'Entrepôt de médicaments';

  @override
  String get tableCore_stationDrugColumn => 'Médicament';

  @override
  String get tableCore_stationConsumableWarehouseColumn => 'Entrepôt de consommables médicaux';

  @override
  String get tableCore_stationConsumableColumn => 'Consommable médical';

  @override
  String get tableCore_stationWorkingTypeColumn => 'Type de fonctionnement';

  @override
  String get tableCore_hospitalizationProtocolNoColumn => 'N° de protocole';

  @override
  String get tableCore_hospitalizationNationalIdColumn => 'N° d\'identité nationale';

  @override
  String get tableCore_hospitalizationPatientColumn => 'Patient';

  @override
  String get tableCore_patientRowNationalIdColumn => 'Identité nationale du patient';

  @override
  String get tableCore_patientRowFullNameColumn => 'Nom complet';

  @override
  String get tableCore_inconsistencyCabinColumn => 'Cabine';

  @override
  String get tableCore_inconsistencyRowNoColumn => 'N° de ligne';

  @override
  String get tableCore_inconsistencyCellColumn => 'Case';

  @override
  String get tableCore_inconsistencyExpectedColumn => 'Attendu';

  @override
  String get tableCore_inconsistencyCountedColumn => 'Quantité comptée';

  @override
  String get tableCore_stockTransactionDateColumn => 'Date';

  @override
  String get tableCore_stockTransactionBarcodeColumn => 'Code-barres';

  @override
  String get tableCore_stockTransactionTypeColumn => 'Type de transaction';

  @override
  String get tableCore_stockTransactionQuantityColumn => 'Quantité';

  @override
  String get tableCore_stockTransactionPreviousQuantityColumn => 'Quantité avant mouvement';

  @override
  String get tableCore_stockTransactionActorColumn => 'Effectué par';

  @override
  String get tableCore_serviceColumn => 'Service';

  @override
  String get tableCore_admissionDateColumn => 'Date d\'admission';

  @override
  String get tableCore_dischargeDateColumn => 'Date de sortie';

  @override
  String get tableCore_materialColumn => 'Matériel';

  @override
  String get tableCore_prescriptionMedicineColumn => 'Médicament';

  @override
  String get tableCore_prescriptionDoseColumn => 'Dose';

  @override
  String get tableCore_prescriptionApplicationUserColumn => 'Appliqué par';

  @override
  String get tableCore_prescriptionAppliedQuantityColumn => 'Quantité appliquée';

  @override
  String get tableCore_prescriptionApplicationDateColumn => 'Date d\'application';

  @override
  String get tableCore_prescriptionReturnUserColumn => 'Retourné par';

  @override
  String get tableCore_prescriptionReturnQuantityColumn => 'Quantité retournée';

  @override
  String get tableCore_prescriptionReturnDateColumn => 'Date de retour';

  @override
  String get tableCore_prescriptionWastageUserColumn => 'Gaspillé par';

  @override
  String get tableCore_prescriptionWastageDateColumn => 'Date de gaspillage';

  @override
  String get tableCore_prescriptionDestructionUserColumn => 'Détruit par';

  @override
  String get tableCore_prescriptionDestructionDateColumn => 'Date de destruction';

  @override
  String get tableCore_prescriptionStatusColumn => 'Statut';

  @override
  String get enumCore_statusActive => 'Actif';

  @override
  String get enumCore_statusPassive => 'Inactif';

  @override
  String get enumCore_warehouseTypeMain => 'Entrepôt principal';

  @override
  String get enumCore_firmTypeSupplier => 'Fournisseur';

  @override
  String get enumCore_firmTypeCustomer => 'Client';

  @override
  String get enumCore_firmTypeManufacturer => 'Fabricant';

  @override
  String get enumCore_warningSubjectUntimelyPurchase => 'Achat intempestif';

  @override
  String get enumCore_warningSubjectWaste => 'Perte';

  @override
  String get enumCore_warningSubjectInconsistencyResolution => 'Résolution d\'incohérence';

  @override
  String get enumCore_warningSubjectDisposal => 'Élimination';

  @override
  String get enumCore_stockTxKindRefill => 'Remplissage de Matériel';

  @override
  String get enumCore_stockTxKindStockOut => 'Sortie de Stock';

  @override
  String get enumCore_stockTxKindConsistent => 'Comptage Conforme';

  @override
  String get enumCore_stockTxKindReturnInward => 'Réception de Retour';

  @override
  String get enumCore_stockTxKindWastage => 'Gaspillage';

  @override
  String get enumCore_stockTxTypeIn => 'Entrée de stock';

  @override
  String get enumCore_stockTxTypeOut => 'Sortie de stock';

  @override
  String get enumCore_stockTxKindReturn => 'Retour de Matériel';

  @override
  String get enumCore_stockTxKindExcess => 'Excédent de Comptage';

  @override
  String get enumCore_stockTxKindShortage => 'Manque de Comptage';

  @override
  String get enumCore_stockTxKindPurchase => 'Réception de Matériel';

  @override
  String get enumCore_stockTxKindUnload => 'Déchargement de Matériel';

  @override
  String get enumCore_countTypeNone => 'Aucun comptage';

  @override
  String get enumCore_countTypeNormal => 'Comptage normal';

  @override
  String get enumCore_countTypeBlind => 'Comptage à l\'aveugle';

  @override
  String get enumCore_returnTypeToOrigin => 'Retour à l\'origine';

  @override
  String get enumCore_returnTypeToDrawer => 'Retour au tiroir';

  @override
  String get enumCore_returnTypeToReturnBox => 'Retour à la boîte de retour';

  @override
  String get enumCore_returnTypeToPharmacy => 'Retour à la pharmacie';

  @override
  String get enumCore_requestTypeNormal => 'Demande normale';

  @override
  String get enumCore_requestTypeUrgent => 'Demande urgente';

  @override
  String get enumCore_purchaseTypeBoth => 'Les deux';

  @override
  String get enumCore_prescriptionTypeWhite => 'Ordonnance blanche';

  @override
  String get enumCore_prescriptionTypeSerumWhite => 'Sérum (ordonnance blanche)';

  @override
  String get enumCore_prescriptionTypeRed => 'Ordonnance rouge';

  @override
  String get enumCore_prescriptionTypeGreen => 'Ordonnance verte';

  @override
  String get enumCore_prescriptionTypeOrange => 'Ordonnance orange';

  @override
  String get enumCore_prescriptionTypePurple => 'Ordonnance violette';

  @override
  String get enumCore_refillListStatusToCollect => 'À rassembler';

  @override
  String get enumCore_refillListStatusCollected => 'Rassemblé';

  @override
  String get enumCore_refillListStatusSent => 'Envoyé';

  @override
  String get enumCore_refillListStatusCompleted => 'Terminé';

  @override
  String get enumCore_refillListStatusPartiallyCompleted => 'Partiellement terminé';

  @override
  String get enumCore_fillingTypeMinimum => 'Minimum';

  @override
  String get enumCore_fillingTypeCritical => 'Critique';

  @override
  String get enumCore_fillingTypeMaximum => 'Maximum';

  @override
  String get enumCore_patientFilterOrderTimeReached => 'Heure de commande atteinte';

  @override
  String get enumCore_patientFilterAll => 'Tous les patients';

  @override
  String get enumCore_patientFilterTimeNotReached => 'Heure non atteinte';

  @override
  String get enumCore_patientFilterTimePassed => 'Heure dépassée';

  @override
  String get enumCore_patientFilterReturnable => 'Retour possible';

  @override
  String get enumCore_patientFilterWasteDisposable => 'Perte/élimination possible';

  @override
  String get enumCore_cabinTypeStandard => 'Armoire Maître';

  @override
  String get enumCore_cabinTypeCloset => 'Armoire';

  @override
  String get enumCore_cabinTypeFridge => 'Réfrigérateur';

  @override
  String get enumCore_cabinTypeOpenCloset => 'Armoire ouverte';

  @override
  String get enumCore_cabinTypeMobile => 'Cabine mobile';

  @override
  String get enumCore_cabinTypeExternalReturn => 'Cabine de retour externe';

  @override
  String get enumCore_cabinTypeOpen => 'Cabine ouverte';

  @override
  String get enumCore_cabinTypeSerum => 'Cabine à sérum';

  @override
  String get enumCore_cabinOpModeAssignDrug => 'Attribution de médicament';

  @override
  String get enumCore_cabinOpModeRefill => 'Remplissage de médicament';

  @override
  String get enumCore_cabinOpModeCensus => 'Comptage de médicament';

  @override
  String get enumCore_cabinOpModeIntake => 'Entrée de médicament';

  @override
  String get enumCore_cabinOpModeFault => 'Panne de tiroir';

  @override
  String get enumCore_cabinOpModeUnload => 'Déchargement de médicament';

  @override
  String get enumCore_cabinOpModeDestruction => 'Destruction de médicaments';

  @override
  String get enumCore_cabinInventoryTypeRefillOperationLabel => 'Remplissage';

  @override
  String get enumCore_cabinInventoryTypeIntakeOperationLabel => 'Prise';

  @override
  String get enumCore_cabinInventoryTypeUnloadOperationLabel => 'Déchargement';

  @override
  String get enumCore_cabinInventoryTypeCensusOperationLabel => 'Comptage';

  @override
  String get enumCore_cabinInventoryTypeDisposalOperationLabel => 'Élimination';

  @override
  String get enumCore_cabinInventoryTypeRefillListOperationLabel => 'Remplissage';

  @override
  String get enumCore_cabinInventoryTypeRefillTitle => 'Remplissage de médicament';

  @override
  String get enumCore_cabinInventoryTypeRefillListTitle => 'Liste de remplissage de médicament';

  @override
  String get enumCore_cabinInventoryTypeCensusTitle => 'Comptage de médicament';

  @override
  String get enumCore_cabinInventoryTypeDisposalTitle => 'Élimination de médicament';

  @override
  String get enumCore_cabinInventoryTypeUnloadTitle => 'Déchargement de médicament';

  @override
  String get enumCore_cabinInventoryTypeIntakeTitle => 'Prise de médicament';

  @override
  String get enumCore_cabinInventoryTypeRefillButtonText => 'Remplir';

  @override
  String get enumCore_cabinInventoryTypeRefillListButtonText => 'Remplir';

  @override
  String get enumCore_cabinInventoryTypeCensusButtonText => 'Effectuer le comptage';

  @override
  String get enumCore_cabinInventoryTypeDisposalButtonText => 'Éliminer';

  @override
  String get enumCore_cabinInventoryTypeUnloadButtonText => 'Décharger le médicament';

  @override
  String get enumCore_cabinInventoryTypeIntakeButtonText => 'Prendre le médicament';

  @override
  String get enumCore_cabinInventoryTypeRefillFieldText => 'Quantité de remplissage';

  @override
  String get enumCore_cabinInventoryTypeRefillListFieldText => 'Quantité de remplissage';

  @override
  String get enumCore_cabinInventoryTypeCensusFieldText => 'Quantité de comptage';

  @override
  String get enumCore_cabinInventoryTypeDisposalFieldText => 'Quantité d\'élimination';

  @override
  String get enumCore_cabinInventoryTypeUnloadFieldText => 'Quantité de déchargement';

  @override
  String get enumCore_cabinInventoryTypeIntakeFieldText => 'Quantité de prise';

  @override
  String get enumCore_cabinInventoryTypeRefillSequentialText => 'Démarrer le remplissage automatique';

  @override
  String get enumCore_cabinInventoryTypeRefillListSequentialText => 'Démarrer le remplissage automatique';

  @override
  String get enumCore_cabinInventoryTypeCensusSequentialText => 'Démarrer le comptage automatique';

  @override
  String get enumCore_cabinInventoryTypeDisposalSequentialText => 'Démarrer l\'élimination automatique';

  @override
  String get enumCore_cabinInventoryTypeUnloadSequentialText => 'Démarrer le déchargement automatique';

  @override
  String get enumCore_cabinInventoryTypeIntakeSequentialText => 'Démarrer la prise automatique';

  @override
  String get enumCore_permissionCan => 'Peut';

  @override
  String get enumCore_permissionCannot => 'Ne peut pas';

  @override
  String get enumCore_genderFemale => 'Femme';

  @override
  String get enumCore_genderMale => 'Homme';

  @override
  String get enumCore_genderUnknown => 'Inconnu';

  @override
  String get enumCore_userTypeUnlimited => 'Illimité';

  @override
  String get enumCore_appModeAdmin => 'Admin';

  @override
  String get enumCore_appModeManager => 'Gestion';

  @override
  String get enumCore_appModeStation => 'Station';

  @override
  String get enumCore_userRoleManager => 'Gestionnaire';

  @override
  String get enumCore_userRoleStationOperator => 'Opérateur de station';

  @override
  String get enumCore_parityBitNone => 'Aucun';

  @override
  String get enumCore_parityBitEven => 'Pair';

  @override
  String get enumCore_parityBitOdd => 'Impair';

  @override
  String get enumCore_cabinColorBlue => 'Bleu';

  @override
  String get enumCore_cabinColorTurquoise => 'Turquoise';

  @override
  String get enumCore_cabinColorGreen => 'Vert';

  @override
  String get enumCore_cabinColorRed => 'Rouge';

  @override
  String get enumCore_cabinColorOrange => 'Orange';

  @override
  String get enumCore_cabinColorPurple => 'Violet';

  @override
  String get enumCore_cabinColorGray => 'Gris';

  @override
  String get enumCore_cabinColorBlack => 'Noir';

  @override
  String get enumCore_cabinColorWhite => 'Blanc';

  @override
  String get common_confirmButton => 'Confirmer';

  @override
  String get common_viewInPreparationMessage => 'Cette vue est en cours de préparation...';

  @override
  String get common_warningTitle => 'Avertissement !';

  @override
  String get dialog_deleteTitle => 'Suppression';

  @override
  String get dialog_deleteDefaultMessage => 'Êtes-vous sûr de vouloir supprimer cet élément ?';

  @override
  String dialog_deleteItemMessage(String itemName) {
    return 'Êtes-vous sûr de vouloir supprimer « $itemName » ?\nCette action est irréversible.';
  }

  @override
  String get dialog_exitConfirmButtonText => 'Quitter';

  @override
  String get dialog_exitConfirmMessage =>
      'Vous avez des modifications non enregistrées. Si vous quittez, ces modifications seront perdues.';

  @override
  String get dialog_exitConfirmMessageNoChanges => 'Êtes-vous sûr de vouloir quitter cette page ?';

  @override
  String get dialog_confirmDiscardButton => 'Oui, annuler';

  @override
  String get dialog_logoutTitle => 'Se déconnecter';

  @override
  String get dialog_logoutMessage => 'Êtes-vous sûr de vouloir vous déconnecter de votre compte ?';

  @override
  String get dialog_exitTitle => 'Quitter';

  @override
  String get dialog_exitMessage => 'Les modifications non enregistrées peuvent être perdues.';

  @override
  String get dialog_saveTitle => 'Enregistrer';

  @override
  String get dialog_saveMessage => 'Voulez-vous enregistrer les modifications ?';

  @override
  String get dialog_discardTitle => 'Annuler';

  @override
  String get dialog_discardMessage => 'Les modifications apportées seront annulées.';

  @override
  String get dialog_customConfirmTitle => 'Confirmation';

  @override
  String get dialog_customConfirmMessage => 'Confirmez-vous cette action ?';

  @override
  String get table_noDataTitle => 'Aucune donnée trouvée';

  @override
  String get table_defaultPdfReportTitle => 'Rapport de tableau';

  @override
  String get table_actionsColumnHeader => 'Actions';

  @override
  String get table_activeFiltersLabel => 'Filtres :';

  @override
  String get common_clearButton => 'Effacer';

  @override
  String table_selectedCountLabel(int count) {
    return '$count sélectionné(s)';
  }

  @override
  String table_columnSelectedCountLabel(String column, int count) {
    return '$column : $count sélectionné(s)';
  }

  @override
  String get table_columnFallbackLabel => 'Colonne';

  @override
  String table_selectAllCountLabel(int count) {
    return 'Tout sélectionner ($count)';
  }

  @override
  String get table_noResultsShort => 'Aucun résultat';

  @override
  String table_applyCountLabel(int count) {
    return 'Appliquer ($count)';
  }

  @override
  String get table_applyButton => 'Appliquer';

  @override
  String table_recordCountFiltered(int filtered, int total) {
    return '$filtered / $total enregistrements';
  }

  @override
  String table_recordCount(int total) {
    return '$total enregistrements';
  }

  @override
  String table_totalRecordCount(int total) {
    return 'Total : $total enregistrements';
  }

  @override
  String get table_prevPageTooltip => 'Page précédente';

  @override
  String get table_nextPageTooltip => 'Page suivante';

  @override
  String get table_exportSelectedTooltip => 'Exporter la sélection';

  @override
  String get table_categoriesDefaultTitle => 'Catégories';

  @override
  String table_columnFallback(int index) {
    return 'Colonne $index';
  }

  @override
  String table_showingOfTotal(String total, String loaded) {
    return '$loaded sur $total enregistrements affichés';
  }

  @override
  String get table_backToTop => 'Retour en haut';

  @override
  String table_loadedOfTotal(String total, String loaded) {
    return '$total enregistrements · $loaded chargés';
  }

  @override
  String get table_scrollUp => 'Haut';

  @override
  String table_itemsSelected(String count) {
    return '$count éléments sélectionnés';
  }

  @override
  String get table_clearSelection => 'Effacer la sélection';

  @override
  String get table_clearFilters => 'Effacer les filtres';

  @override
  String get table_filtersButton => 'Filtres';

  @override
  String get table_emptyFilteredMessage => 'Aucun enregistrement ne correspond à ce filtre.';

  @override
  String get table_loadErrorTitle => 'Impossible de charger les enregistrements';

  @override
  String get table_loadErrorMessage => 'Le serveur n\'a pas répondu. Vérifiez la connexion et réessayez.';

  @override
  String get table_columnsButton => 'Colonnes';

  @override
  String get table_resetColumns => 'Réinitialiser';

  @override
  String get table_pinnedColumn => 'Colonne épinglée';

  @override
  String get dateFilter_yesterday => 'Hier';

  @override
  String get dateFilter_lastWeek => 'La semaine dernière';

  @override
  String get dateFilter_thisMonth => 'Ce mois-ci';

  @override
  String get dateFilter_last30Days => 'Les 30 derniers jours';

  @override
  String get dateFilter_customRange => 'Définir une plage personnalisée...';

  @override
  String get dateFilter_clearFilter => 'Effacer le filtre';

  @override
  String get dateFilter_noFilter => 'Aucun filtre';

  @override
  String get dateFilter_selectedRange => 'Plage sélectionnée';

  @override
  String get dateFilter_selectRangeTitle => 'Sélectionner la plage de dates';

  @override
  String get dateFilter_startDate => 'Début';

  @override
  String get dateFilter_endDate => 'Fin';

  @override
  String get common_selectPlaceholder => 'Veuillez sélectionner';

  @override
  String selectionDialog_selectedCount(int count) {
    return '$count éléments sélectionnés';
  }

  @override
  String get selectionDialog_noSelection => 'Aucune sélection effectuée';

  @override
  String get selectionDialog_confirmButton => 'Sélectionner';

  @override
  String get dateField_placeholder => 'Sélectionner une date';

  @override
  String timeField_helpTextWithDay(String day) {
    return 'Sélectionnez une heure pour $day';
  }

  @override
  String get timeField_helpText => 'Sélectionner une heure';

  @override
  String get timeField_placeholder => 'Sélectionner l\'heure';

  @override
  String doseStepper_manualEntryTitle(String unit) {
    return 'Entrez la quantité en $unit';
  }

  @override
  String get numpad_defaultTitle => 'Entrez la quantité';

  @override
  String get keyboard_closeButton => 'Fermer';

  @override
  String get keyboard_enterLabel => 'Entrée';

  @override
  String get keyboard_dashKeyLabel => '— Tiret';

  @override
  String get keyboard_periodKeyLabel => '. Point';

  @override
  String get keyboard_shiftLabel => '⇧ Majuscule';

  @override
  String get keyboard_spaceLabel => 'Turc';

  @override
  String get keyboard_symbolsKey => '?123';

  @override
  String get keyboard_lettersKey => 'ABC';

  @override
  String get keyboard_moreSymbolsKey => '#+=';

  @override
  String get keyboard_showPassword => 'Afficher';

  @override
  String get keyboard_hidePassword => 'Masquer';

  @override
  String numpad_rangeHint(String min, String max) {
    return 'Min $min · Max $max';
  }

  @override
  String numpad_maxError(String max) {
    return '$max au maximum';
  }

  @override
  String numpad_minError(String min) {
    return '$min au minimum';
  }

  @override
  String get staleBanner_justNow => 'à l\'instant';

  @override
  String staleBanner_minutesAgo(int minutes) {
    return 'il y a $minutes min';
  }

  @override
  String staleBanner_hoursAgo(int hours) {
    return 'il y a $hours h';
  }

  @override
  String get staleBanner_dataStaleMessage => 'Les données ne sont pas à jour. ';

  @override
  String get staleBanner_dataUnavailableMessage =>
      'Les données à jour sont indisponibles. L\'opération ne peut pas continuer. ';

  @override
  String staleBanner_lastUpdatedLabel(String time) {
    return 'Dernière mise à jour : $time';
  }

  @override
  String get staleBanner_blockedBadge => 'Bloqué';

  @override
  String timeChip_today(String time) {
    return 'Aujourd\'hui $time';
  }

  @override
  String timeChip_tomorrow(String time) {
    return 'Demain $time';
  }

  @override
  String get cabin_lockButton => 'Verrouiller';

  @override
  String get cabin_criticalStockLabel => 'Stock critique';

  @override
  String get cabin_criticalStockSubLabel => 'réapprovisionnement nécessaire';

  @override
  String get cabin_legendFillNormal => 'Stock normal';

  @override
  String get cabin_legendFillNeeded => 'Remplissage nécessaire';

  @override
  String get cabin_legendFillUrgent => 'Remplissage urgent';

  @override
  String get cabin_serumTypeLabel => 'Serum';

  @override
  String get cabin_unitDoseTypeLabel => 'Dose Unitaire';

  @override
  String get refund_showCompletedTooltip => 'Afficher les Terminés';

  @override
  String get refund_showIncompleteTooltip => 'Afficher les Non Terminés';

  @override
  String get refund_tabPending => 'En attente';

  @override
  String get refund_tabCompleted => 'Approuvés';

  @override
  String get refund_tabDrawer => 'Tiroir de retour';

  @override
  String get refund_tabReturnBox => 'Boîte de retour';

  @override
  String get refund_takeTooltip => 'Prendre le retour';

  @override
  String get refund_deleteDialog_title => 'Description';

  @override
  String get refund_deleteDialog_saveButton => 'Supprimer';

  @override
  String get refund_deleteDialog_reasonLabel => 'Veuillez expliquer la raison de la suppression';

  @override
  String get refund_pdf_title => 'Rapport de retour pharmacie';

  @override
  String refund_pdf_station(String station) {
    return 'Station : $station';
  }

  @override
  String refund_pdf_dateRange(String startDate, String endDate) {
    return 'Date : $startDate - $endDate';
  }

  @override
  String get dashboard_sensor_title => 'Capteurs';

  @override
  String get dashboard_sensor_temperature => 'Température';

  @override
  String get dashboard_sensor_humidity => 'Humidité';

  @override
  String get dashboard_sensor_battery => 'Batterie';

  @override
  String get dashboard_climate_title => 'Conditions ambiantes';

  @override
  String get dashboard_sensor_outOfRange => 'Hors plage';

  @override
  String get dashboard_sensor_paused => 'En pause';

  @override
  String get dashboard_upcomingTreatmentsPanelTitle => 'Traitements à Venir';

  @override
  String dashboard_upcomingTreatmentsCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count planifiés', one: '$count planifié');
    return '$_temp0';
  }

  @override
  String get dashboard_upcomingTreatmentsEmptyTitle => 'Aucun traitement planifié';

  @override
  String get dashboard_upcomingTreatmentsOverdueStatus => 'en retard';

  @override
  String get dashboard_drugActivityPanelTitle => 'Activité des Médicaments';

  @override
  String get dashboard_drugActivityEmptyTitle => 'Aucune activité pour le moment';

  @override
  String get dashboard_activitiesLoadError => 'Impossible de charger l\'activité des médicaments';

  @override
  String get dashboard_telemetryPanelTitle => 'Environnement de l\'Armoire';

  @override
  String get dashboard_telemetryPausedStatus => 'En pause';

  @override
  String get dashboard_kpiActivePatientsLabel => 'Patients Actifs';

  @override
  String get dashboard_kpiCompletedOperationsLabel => 'Opérations Terminées';

  @override
  String get dashboard_kpiPendingPrescriptionsLabel => 'Prescriptions en Attente';

  @override
  String get dashboard_kpiCriticalAlertsLabel => 'Alertes Critiques';

  @override
  String get common_seeAllButton => 'Tout Voir';

  @override
  String get common_unknownFallback => 'Inconnu';

  @override
  String get common_justNowStatus => 'à l\'instant';

  @override
  String common_minutesAgoStatus(int count) {
    return 'il y a $count min';
  }

  @override
  String common_hoursAgoStatus(int count) {
    return 'il y a $count h';
  }

  @override
  String common_daysAgoStatus(int count) {
    return 'il y a $count j';
  }

  @override
  String common_minutesRemainingStatus(int count) {
    return 'dans $count min';
  }

  @override
  String common_hoursRemainingStatus(int count) {
    return 'dans $count h';
  }

  @override
  String common_daysRemainingStatus(int count) {
    return 'dans $count j';
  }

  @override
  String get refill_hint_selectSlots =>
      'Sélectionnez les cellules à remplir. Les cellules à faible stock sont signalées.';

  @override
  String get refill_title_fillCells => 'Remplir les cellules';

  @override
  String get refill_hint_miadRequired => 'Date de péremption requise';

  @override
  String get refill_status_openingTitle => 'Ouverture du tiroir…';

  @override
  String get refill_status_openingBody => 'Veuillez patienter, le tiroir physique s\'ouvre.';

  @override
  String get refill_status_waitingPullTitle => 'Tirez le tiroir';

  @override
  String get refill_status_waitingPullBody => 'Le verrou est libéré. Tirez le tiroir pour continuer.';

  @override
  String get refill_status_openingLidTitle => 'Ouverture de la cellule…';

  @override
  String get refill_status_openingLidBody => 'Veuillez patienter, le couvercle de la cellule s\'ouvre.';

  @override
  String get refill_status_stockOk => 'En stock';

  @override
  String get refill_status_stockLow => 'Faible';

  @override
  String get refill_status_stockCritical => 'Critique';

  @override
  String get refill_stop_confirmTitle => 'Arrêter le remplissage ?';

  @override
  String get refill_stop_confirmMessage =>
      'Si vous arrêtez, le tiroir ouvert sera verrouillé et ce remplissage sera marqué comme partiellement terminé. Les quantités saisies sont conservées, mais vous ne pourrez pas reprendre — vous devrez démarrer un nouveau remplissage.';

  @override
  String get refill_stop_confirmYes => 'Oui, arrêter';

  @override
  String get enumCore_prescriptionMovementPendingApprovalLabel => 'En attente d\'approbation';

  @override
  String get enumCore_prescriptionMovementPurchasePendingLabel => 'En attente d\'achat';

  @override
  String get enumCore_prescriptionMovementAppliedLabel => 'Appliqué';

  @override
  String get enumCore_prescriptionMovementReturnedLabel => 'Retourné';

  @override
  String get enumCore_prescriptionMovementWastagedLabel => 'Gaspillé';

  @override
  String get enumCore_prescriptionMovementDestructedLabel => 'Détruit';

  @override
  String get enumCore_prescriptionMovementCancelledLabel => 'Annulé';

  @override
  String get enumCore_prescriptionMovementRejectedLabel => 'Rejeté';

  @override
  String get enumCore_prescriptionMovementFilledWaitingLabel => 'En attente de remplissage';

  @override
  String get enumCore_prescriptionMovementReturnPendingLabel => 'Retour en attente';

  @override
  String get enumCore_prescriptionMovementUnloadedLabel => 'Déchargé';

  @override
  String get enumCore_prescriptionMovementShortageReportedLabel => 'Pénurie signalée';

  @override
  String get enumCore_prescriptionMovementReplenishmentPendingLabel => 'Réapprovisionnement en attente';

  @override
  String get enumCore_prescriptionMovementPendingApprovalActorLabel => 'Créé par';

  @override
  String get enumCore_prescriptionMovementPurchasePendingActorLabel => 'Rempli par';

  @override
  String get enumCore_prescriptionMovementAppliedActorLabel => 'Appliqué par';

  @override
  String get enumCore_prescriptionMovementReturnedActorLabel => 'Retourné par';

  @override
  String get enumCore_prescriptionMovementWastagedActorLabel => 'Gaspillé par';

  @override
  String get enumCore_prescriptionMovementDestructedActorLabel => 'Détruit par';

  @override
  String get enumCore_prescriptionMovementCancelledActorLabel => 'Annulé par';

  @override
  String get enumCore_prescriptionMovementRejectedActorLabel => 'Rejeté par';

  @override
  String get enumCore_prescriptionMovementFilledWaitingActorLabel => 'Approuvé par';

  @override
  String get enumCore_prescriptionMovementReturnPendingActorLabel => 'Retour demandé par';

  @override
  String get enumCore_prescriptionMovementUnloadedActorLabel => 'Déchargé par';

  @override
  String get enumCore_prescriptionMovementShortageReportedActorLabel => 'Pénurie signalée par';

  @override
  String get enumCore_prescriptionMovementReplenishmentPendingActorLabel => 'Réapprovisionnement approuvé par';

  @override
  String get enumCore_prescriptionMovementRedirectedLabel => 'Redirigé';

  @override
  String get enumCore_prescriptionMovementRedirectedActorLabel => 'Redirigé par';

  @override
  String get enumCore_prescriptionMovementRedirectedActionLabel => 'A redirigé';

  @override
  String get enumCore_prescriptionMovementPendingApprovalActionLabel => 'Créé';

  @override
  String get enumCore_prescriptionMovementPurchasePendingActionLabel => 'Rempli';

  @override
  String get enumCore_prescriptionMovementAppliedActionLabel => 'Appliqué';

  @override
  String get enumCore_prescriptionMovementReturnedActionLabel => 'Retourné';

  @override
  String get enumCore_prescriptionMovementWastagedActionLabel => 'Gaspillé';

  @override
  String get enumCore_prescriptionMovementDestructedActionLabel => 'Détruit';

  @override
  String get enumCore_prescriptionMovementCancelledActionLabel => 'Annulé';

  @override
  String get enumCore_prescriptionMovementRejectedActionLabel => 'Rejeté';

  @override
  String get enumCore_prescriptionMovementFilledWaitingActionLabel => 'Approuvé';

  @override
  String get enumCore_prescriptionMovementReturnPendingActionLabel => 'Retour demandé';

  @override
  String get enumCore_prescriptionMovementUnloadedActionLabel => 'Déchargé';

  @override
  String get enumCore_prescriptionMovementShortageReportedActionLabel => 'Pénurie signalée';

  @override
  String get enumCore_prescriptionMovementReplenishmentPendingActionLabel => 'Réapprovisionnement approuvé';

  @override
  String get userAuth_table_firstNameColumn => 'Prénom';

  @override
  String get userAuth_table_lastNameColumn => 'Nom';

  @override
  String get userAuth_table_occupationTypeColumn => 'Type de profession';

  @override
  String get userAuth_table_expiryDateColumn => 'Date d\'expiration';

  @override
  String get userAuth_table_remainingDaysColumn => 'Jours restants';

  @override
  String get userAuth_table_statusColumn => 'Statut';

  @override
  String get medicine_table_barcodeColumn => 'Code-barres';

  @override
  String get medicine_table_atcCodeColumn => 'Code ATC';

  @override
  String get medicine_table_nameColumn => 'Nom';

  @override
  String get medicine_table_materialTypeColumn => 'Type de matériel';

  @override
  String get medicine_table_prescriptionTypeColumn => 'Type d\'ordonnance';

  @override
  String get medicine_table_countTypeColumn => 'Type de comptage';

  @override
  String get medicine_table_purchaseTypeColumn => 'Mode d\'acquisition';

  @override
  String get medicine_table_returnTypeColumn => 'Mode de retour';

  @override
  String get medicine_table_statusColumn => 'Actif';

  @override
  String get enumCore_medicineTypeDrug => 'Médicament';

  @override
  String get enumCore_medicineTypeConsumable => 'Consommable médical';

  @override
  String get refund_table_patientCodeColumn => 'Code patient';

  @override
  String get refund_table_patientColumn => 'Patient';

  @override
  String get refund_table_userColumn => 'Utilisateur';

  @override
  String get refund_table_medicineColumn => 'Médicament';

  @override
  String get refund_table_quantityColumn => 'Quantité';

  @override
  String get refund_table_dateColumn => 'Date';

  @override
  String get refund_table_approvedUserColumn => 'Retour accepté par';

  @override
  String get refund_table_approvedDateColumn => 'Date d\'acceptation';

  @override
  String get refund_table_descriptionColumn => 'Description';

  @override
  String get authorization_table_userColumn => 'Utilisateur';

  @override
  String get authorization_table_roleColumn => 'Rôle';

  @override
  String get authorization_table_encryptedLoginColumn => 'Connexion chiffrée';

  @override
  String get authorization_table_isDeletedColumn => 'Supprimé';

  @override
  String get authorization_table_extraAuthCountColumn => 'Autorisation supplémentaire';

  @override
  String get authorization_summary_viewDetailsTooltip => 'Voir les détails';

  @override
  String get authorization_summary_dialogTitle => 'Résumé des autorisations utilisateur';

  @override
  String get authorization_summary_roleMenusTitle => 'Menus autorisés par rôle';

  @override
  String get authorization_summary_roleMenusEmptyLabel => 'Aucune autorisation par rôle';

  @override
  String get authorization_summary_extraMenusTitle => 'Menus supplémentaires autorisés';

  @override
  String get authorization_summary_extraMenusEmptyLabel => 'Aucune autorisation supplémentaire';

  @override
  String get cabinTemperature_table_dateColumn => 'Date';

  @override
  String get cabinTemperature_table_cabinColumn => 'Armoire';

  @override
  String get cabinTemperature_header_dateTime => 'Date · heure';

  @override
  String get cabinTemperature_header_inside => 'Temp. intérieure';

  @override
  String get cabinTemperature_header_outside => 'Temp. extérieure';

  @override
  String get cabinTemperature_header_humidity => 'Humidité';

  @override
  String get cabinTemperature_header_status => 'Statut';

  @override
  String get cabinTemperature_onlyOutOfRange => 'Hors limites uniquement';

  @override
  String get cabinTemperature_limitsHint => 'Les limites viennent de l\'écran Contrôle de température';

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
  String get cabinTemperature_table_insideTempColumn => 'Température intérieure';

  @override
  String get cabinTemperature_table_outsideTempColumn => 'Température extérieure';

  @override
  String get cabinTemperature_table_humidityColumn => 'Humidité';

  @override
  String get cabinTemperature_action_showOutOfRange => 'Afficher hors limites';

  @override
  String get cabinTemperature_action_showAll => 'Tout afficher';

  @override
  String get cabinTemperature_currentStationNotFoundError => 'Aucune station active n\'a pu être trouvée';

  @override
  String get expiredItems_table_barcodeColumn => 'Code-barres';

  @override
  String get expiredItems_table_medicineColumn => 'Médicament';

  @override
  String get expiredItems_table_cabinColumn => 'Armoire';

  @override
  String get expiredItems_table_locationColumn => 'Emplacement';

  @override
  String get expiredItems_table_minQuantityColumn => 'Minimum';

  @override
  String get expiredItems_table_maxQuantityColumn => 'Maximum';

  @override
  String get expiredItems_table_criticalQuantityColumn => 'Critique';

  @override
  String get expiredItems_table_quantityColumn => 'Quantité';

  @override
  String get expiredItems_table_expiryDateColumn => 'Date d\'exp.';

  @override
  String get expiredItems_table_remainingDaysColumn => 'Jours restants';

  @override
  String get expiringItems_header_medicine => 'MÉDICAMENT';

  @override
  String get expiringItems_header_barcode => 'CODE-BARRES';

  @override
  String get expiringItems_header_location => 'EMPLACEMENT';

  @override
  String get expiringItems_header_quantity => 'QUANTITÉ';

  @override
  String get expiringItems_header_expiry => 'PÉREMPTION';

  @override
  String get expiringItems_header_remaining => 'TEMPS RESTANT';

  @override
  String expiringItems_tab_days(String days) {
    return '$days jours';
  }

  @override
  String expiringItems_remainingDays(String days) {
    return '$days jours';
  }

  @override
  String get expiringItems_expired => 'Périmé';

  @override
  String expiringItems_footer(String days, String count) {
    return '$count articles expirant sous $days jours';
  }

  @override
  String get hospitalStock_table_serviceColumn => 'Service';

  @override
  String get hospitalStock_table_codeColumn => 'Code';

  @override
  String get hospitalStock_table_medicineColumn => 'Médicament';

  @override
  String get hospitalStock_table_quantityColumn => 'Quantité';

  @override
  String get patientInventory_table_doctorColumn => 'Médecin';

  @override
  String get patientInventory_table_departmentColumn => 'Département';

  @override
  String get patientInventory_table_barcodeColumn => 'Code-barres';

  @override
  String get patientInventory_table_medicineColumn => 'Médicament';

  @override
  String get patientInventory_table_requestedQuantityColumn => 'Qté demandée';

  @override
  String get patientInventory_table_processedQuantityColumn => 'Qté traitée';

  @override
  String get patientInventory_table_requestDateColumn => 'Date de demande';

  @override
  String get patientInventory_table_processDateColumn => 'Date de traitement';

  @override
  String get patientInventory_table_movementColumn => 'Mouvement';

  @override
  String patientInventory_pdf_title(String patientName) {
    return 'Liste d\'inventaire du patient $patientName';
  }

  @override
  String patientInventory_pdf_patientCode(Object code) {
    return 'Code patient : $code';
  }

  @override
  String patientInventory_pdf_service(String name) {
    return 'Service : $name';
  }

  @override
  String patientInventory_pdf_bed(String name) {
    return 'Lit : $name';
  }

  @override
  String patientInventory_pdf_reportDate(String date) {
    return 'Date du rapport : $date';
  }

  @override
  String get service_table_nameColumn => 'Nom du service';

  @override
  String get service_table_branchColumn => 'Branche';

  @override
  String get service_table_managerColumn => 'Responsable du service';

  @override
  String get service_table_statusColumn => 'Statut';

  @override
  String get unappliedPrescription_table_serviceColumn => 'Service';

  @override
  String get unappliedPrescription_table_roomColumn => 'Chambre';

  @override
  String get unappliedPrescription_table_bedColumn => 'Lit';

  @override
  String get unappliedPrescription_table_patientCodeColumn => 'Code patient';

  @override
  String get unappliedPrescription_table_patientColumn => 'Patient';

  @override
  String get unappliedPrescription_table_hospitalizationCodeColumn => 'Code d\'admission';

  @override
  String get unappliedPrescription_table_admissionDateColumn => 'Date d\'admission';

  @override
  String get unappliedPrescription_table_prescriptionDateColumn => 'Date de prescription';

  @override
  String get unappliedPrescription_table_pendingCountColumn => 'En attente';

  @override
  String get unappliedPrescription_table_medicinesColumn => 'Médicaments';

  @override
  String get unappliedPrescription_overdueTable_medicineColumn => 'Médicament';

  @override
  String get unappliedPrescription_overdueTable_doseColumn => 'Dose';

  @override
  String get unappliedPrescription_overdueTable_scheduledTimeColumn => 'Heure prévue';

  @override
  String get unappliedPrescription_overdueTable_applicationTimeColumn => 'Heure d\'administration';

  @override
  String get unappliedPrescription_overdueTable_appliedByColumn => 'Administré par';

  @override
  String get unappliedPrescription_overdueTable_delayColumn => 'Retard';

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
  String get drugActivity_table_timeColumn => 'Heure';

  @override
  String get drugActivity_table_patientColumn => 'Patient';

  @override
  String get drugActivity_table_userColumn => 'Utilisateur';

  @override
  String get drugActivity_table_medicineColumn => 'Médicament';

  @override
  String get drugActivity_table_quantityColumn => 'Quantité';

  @override
  String get drugActivity_table_movementColumn => 'Mouvement';

  @override
  String get drugActivity_header_time => 'HEURE';

  @override
  String get drugActivity_header_patient => 'PATIENT';

  @override
  String get drugActivity_header_medicine => 'MÉDICAMENT';

  @override
  String get drugActivity_header_dose => 'DOSE';

  @override
  String get drugActivity_header_status => 'STATUT';

  @override
  String get drugActivity_header_actor => 'EFFECTUÉ PAR';

  @override
  String get drugActivity_tab_all => 'Tous';

  @override
  String get drugActivity_tab_applied => 'Administré';

  @override
  String get drugActivity_tab_return => 'Retour';

  @override
  String get drugActivity_tab_waste => 'Perte / Destruction';

  @override
  String get drugActivity_detail_date => 'Date';

  @override
  String get drugActivity_detail_dose => 'Dose';

  @override
  String get drugActivity_detail_orderTime => 'Heure de prescription';

  @override
  String get drugActivity_detail_doctor => 'Médecin';

  @override
  String get drugActivity_detail_service => 'Service';

  @override
  String get drugActivity_detail_performedBy => 'Effectué par';

  @override
  String get drugActivity_detail_returnRequestedBy => 'Retour demandé par';

  @override
  String get drugActivity_detail_returnApprovedBy => 'Retour approuvé par';

  @override
  String get common_todayLabel => 'Aujourd\'hui';

  @override
  String get rfid_notConnectedError => 'Le lecteur RFID n\'est pas connecté';

  @override
  String rfid_inventoryStartFailedError(String detail) {
    return 'Échec du démarrage de l\'inventaire RFID : $detail';
  }

  @override
  String rfid_inventoryStreamError(String detail) {
    return 'Erreur du flux d\'inventaire RFID : $detail';
  }

  @override
  String get mobileDrawer_cabinConnectionErrorMessage =>
      'Impossible de communiquer avec l\'armoire. Veuillez réessayer ou contacter le personnel autorisé.';

  @override
  String get settingsView_title => 'Paramètres';

  @override
  String get settingsPage_subtitle => 'Paramètres de cette station';

  @override
  String get settingsPage_languageHint => 'Langue de l\'interface. Le changement s\'applique immédiatement.';

  @override
  String get settingsPage_debugDescription => 'Outils de développement et de diagnostic. Ces réglages n\'affectent pas les opérations de l\'armoire.';

  @override
  String get settingsPage_passwordSuccessHint => 'Utilisez votre nouveau mot de passe à la prochaine connexion.';

  @override
  String get settingsPage_noticeClearsHint => 'Cet avis disparaît lorsque vous modifiez le formulaire.';

  @override
  String get settingsPage_fingerprintDescription => 'Vos doigts enregistrés. L\'enregistrement d\'un nouveau doigt ouvre un assistant en 3 étapes (mot de passe → consentement → lecture).';

  @override
  String get settingsPage_fingerDeleteTitle => 'Supprimer l\'empreinte ?';

  @override
  String settingsPage_fingerDeleteMessage(String finger) {
    return 'L\'enregistrement $finger sera supprimé. Ce doigt ne permettra plus de se connecter.';
  }

  @override
  String get settingsPage_fingerEnrollButton => 'Enregistrer un doigt';

  @override
  String get settingsPage_fingerSaved => 'Enregistré';

  @override
  String settingsPage_fingerSavedOn(String date) {
    return 'Enregistré le $date';
  }

  @override
  String get settingsPage_printerDescription => 'Imprimante connectée → ticket de test → enregistrer. Le ticket de test utilise les réglages non enregistrés du formulaire.';

  @override
  String get settingsPage_saved => 'Enregistré';

  @override
  String get settingsPage_notSaved => 'Non enregistré';

  @override
  String get settingsPage_stepSelect => 'Choisir l\'imprimante';

  @override
  String get settingsPage_stepTest => 'Ticket de test';

  @override
  String get settingsPage_stepSave => 'Enregistrer';

  @override
  String get settingsPage_usbPrinters => 'Imprimantes USB connectées';

  @override
  String get settingsPage_serialPorts => 'Ports série';

  @override
  String get settingsPage_windowsPrinters => 'Imprimantes Windows';

  @override
  String get settingsPage_connectionCom => 'COM';

  @override
  String get settingsPage_comHint => 'Le port COM de l\'armoire n\'est pas listé.';

  @override
  String get settingsPage_selected => 'Sélectionnée';

  @override
  String get settingsPage_advanced => 'Avancé';

  @override
  String get settingsPage_receiptPreview => 'Aperçu du ticket de test';

  @override
  String get settingsPage_testOkHint => 'Si le ticket est correct, enregistrez.';

  @override
  String get settingsPage_testAgain => 'Réimprimer le ticket de test';

  @override
  String get settingsPage_saveAfterTest => 'Ticket correct, enregistrer';

  @override
  String get settingsView_subtitle => 'CONFIGURATION SYSTÈME';

  @override
  String get settingsView_generalNav => 'Général';

  @override
  String get settingsView_appearanceNav => 'Apparence';

  @override
  String get settingsView_cabinNav => 'Paramètres de l\'armoire';

  @override
  String get settingsView_prescriptionNav => 'Paramètres de prescription';

  @override
  String get settingsView_developerNav => 'Développeur';

  @override
  String get settingsView_debugNav => 'Débogage';

  @override
  String get settingsView_sectionComingSoon => 'Le contenu de cette section sera bientôt disponible.';

  @override
  String get settingsMgr_sectionHint => 'Chaque paramètre est enregistré séparément. Sous chacun figurent son rôle et l\'écran concerné.';

  @override
  String get settingsMgr_saved => 'Enregistré';

  @override
  String get settingsMgr_notConnected => 'Non relié';

  @override
  String get settingsMgr_revert => 'Annuler';

  @override
  String get settingsMgr_unsavedTitle => 'Modifications non enregistrées';

  @override
  String get settingsMgr_unsavedMessage => 'Certains paramètres ne sont pas enregistrés. Si vous fermez, les modifications seront perdues.';

  @override
  String get settingsMgr_discardAndClose => 'Fermer sans enregistrer';

  @override
  String get settingsMgr_collectOrderTimeDesc => 'Dans le retrait client, les ordres dans ce délai à partir de maintenant sont listés.';

  @override
  String get settingsMgr_collectOrderTimeAffects => 'Client · Liste de retrait';

  @override
  String get settingsMgr_wasteTimeDesc => 'Un médicament retiré peut être mis au rebut/détruit dans ce délai.';

  @override
  String get settingsMgr_wasteTimeAffects => 'Client · Rebut / Destruction';

  @override
  String get settingsMgr_wasteOrderDesc => 'Si activé, l\'ordre peut être repris après un rebut.';

  @override
  String get settingsMgr_wasteOrderAffects => 'Client · Retrait';

  @override
  String get settingsMgr_accessDurationDesc => 'Aucun écran ne l\'utilise aujourd\'hui.';

  @override
  String get settingsMgr_perCellMiadLabel => 'Date de péremption par compartiment dans les tiroirs unidoses';

  @override
  String get settingsMgr_perCellMiadDesc => 'Si activé, une date de péremption distincte est saisie pour chaque compartiment lors du remplissage.';

  @override
  String get settingsMgr_perCellMiadAffects => 'Client · Remplissage';

  @override
  String get settingsMgr_managerCardDesc => 'Si activé, un mot de passe est aussi demandé lors de la connexion par carte gestionnaire.';

  @override
  String get settingsMgr_managerCardAffects => 'Client · Connexion par carte';

  @override
  String get settingsMgr_languageLabel => 'Langue';

  @override
  String get settingsMgr_languageDesc => 'Langue de l\'interface Manager. Concerne uniquement cet ordinateur et s\'applique immédiatement.';

  @override
  String get settingsMgr_languageAffects => 'Manager · tous les écrans';

  @override
  String get census_mode_allCabin => 'Toute la cabine';

  @override
  String get census_mode_byDrawer => 'Par tiroir';

  @override
  String get census_mode_byMedicine => 'Par médicament';

  @override
  String get census_hint_noMedicines => 'Aucun médicament à compter';

  @override
  String census_label_queueProgress(Object current, Object total) {
    return '$current / $total tiroirs';
  }

  @override
  String get census_action_stop => 'Arrêter';

  @override
  String get census_stop_confirmTitle => 'Voulez-vous vraiment arrêter l\'inventaire ?';

  @override
  String get census_stop_confirmMessage =>
      'Le processus d\'inventaire sera arrêté ; les comptages déjà effectués resteront enregistrés.';

  @override
  String get census_stop_confirmYes => 'Oui, arrêter';

  @override
  String get census_status_waitingPullTitle => 'En attente du tiroir';

  @override
  String get census_status_waitingPullBody => 'Veuillez tirer le tiroir';

  @override
  String get census_status_openingLidTitle => 'Ouverture de la case';

  @override
  String get census_status_openingLidBody => 'Veuillez patienter, la case s\'ouvre';

  @override
  String get census_status_openingTitle => 'Ouverture du tiroir';

  @override
  String get census_status_openingBody => 'Veuillez patienter, le tiroir s\'ouvre';

  @override
  String get census_action_nextCell => 'Case suivante';

  @override
  String get census_action_completeCensus => 'Terminer l\'inventaire';

  @override
  String get census_error_queueTitle => 'Une erreur s\'est produite pendant l\'inventaire';

  @override
  String get census_error_queueMessage =>
      'Vous pouvez retirer les médicaments du tiroir et continuer, ou terminer le processus ici.';

  @override
  String get census_error_continueNext => 'Continuer';

  @override
  String get census_error_endProcess => 'Terminer';

  @override
  String get census_label_countQty => 'Comptage';

  @override
  String get intake_screenTitle => 'Prise de Médicament';

  @override
  String get intake_phase_patientLabel => 'Sélection du Patient';

  @override
  String get intake_phase_medicineLabel => 'Sélection des Médicaments';

  @override
  String get intake_phase_executingLabel => 'Processus de Prise';

  @override
  String patientPicker_roomLabel(String room) {
    return 'Chambre $room';
  }

  @override
  String patientPicker_bedLabel(String bed) {
    return 'Lit $bed';
  }

  @override
  String intake_label_countFieldLabelIndexed(String unit, int index) {
    return 'Comptage $index ($unit)';
  }

  @override
  String get patientListPanel_filter_patientStatusLabel => 'Statut du Patient';

  @override
  String get patientListPanel_filter_orderStatusLabel => 'Statut de Commande';

  @override
  String get patientListPanel_filter_dialogTitle => 'Filtres';

  @override
  String get masterDrawer_status_devicePreparingTitle => 'Préparation';

  @override
  String get masterDrawer_status_lockOpeningTitle => 'Déverrouillage';

  @override
  String get masterDrawer_status_waitingPullTitle => 'Veuillez Tirer le Tiroir';

  @override
  String get masterDrawer_status_openingLidTitle => 'Ouverture du Compartiment';

  @override
  String get masterDrawer_status_waitingCloseTitle => 'Veuillez Fermer le Tiroir';

  @override
  String get masterDrawer_status_failedTitle => 'Un Problème est Survenu';

  @override
  String get masterDrawer_status_openingTitle => 'Ouverture du Tiroir';

  @override
  String get masterDrawer_stop_waitingCloseTitle => 'Veuillez Fermer le Tiroir Ouvert';

  @override
  String get masterDrawer_stop_waitingCloseSubtitle =>
      'Veuillez fermer le tiroir ouvert. Le processus s\'arrêtera une fois celui-ci fermé.';

  @override
  String intake_label_queueProgress(int done, int total) {
    return 'Tiroir $done/$total';
  }

  @override
  String get intake_action_stop => 'Arrêter';

  @override
  String get intake_stop_confirmTitle => 'Arrêter la Prise ?';

  @override
  String get intake_stop_confirmMessage =>
      'Le processus de prise en cours sera arrêté. Les tiroirs terminés seront conservés.';

  @override
  String get intake_stop_confirmYes => 'Oui, Arrêter';

  @override
  String intake_hint_mergedFromMultiplePrescriptions(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Combiné à partir de $countString prescriptions',
      one: 'Combiné à partir de $countString prescription',
    );
    return '$_temp0';
  }

  @override
  String get refund_hint_searchMedicine => 'Rechercher un médicament';

  @override
  String get refund_hint_selectPatientFirst => 'Sélectionnez d\'abord un patient';

  @override
  String get refund_hint_noMedicineFound => 'Aucun médicament remboursable trouvé';

  @override
  String get refund_action_nextCell => 'Cellule suivante';

  @override
  String get refund_action_completeRefund => 'Terminer le retour';

  @override
  String get refund_action_stop => 'Arrêter';

  @override
  String get refund_action_stopConfirmTitle => 'Arrêter le retour ?';

  @override
  String get refund_action_stopConfirmMessage =>
      'Les retours terminés seront conservés, les tiroirs restants ne seront pas traités.';

  @override
  String get refund_action_stopConfirmYes => 'Oui, arrêter';

  @override
  String get refund_field_maxAmount => 'Max. remboursable';

  @override
  String get refund_field_returnNote => 'Note de retour';

  @override
  String get refund_status_checking => 'Vérification en cours...';

  @override
  String get refund_status_ready => 'Prêt';

  @override
  String get refund_status_checkFailed => 'Échec de la vérification';

  @override
  String get refund_error_queueTitle => 'Erreur de retour';

  @override
  String get refund_error_continueNext => 'Continuer avec le suivant';

  @override
  String get refund_error_endProcess => 'Terminer le processus';

  @override
  String get refund_error_amountZero => 'La quantité à retourner ne peut pas être 0';

  @override
  String get refund_error_amountExceedsMax => 'Le montant du retour ne peut pas dépasser la quantité reçue';

  @override
  String refund_label_progress(int done, int total) {
    return '$done / $total tiroirs';
  }

  @override
  String get waste_hint_searchMedicine => 'Rechercher un médicament';

  @override
  String get waste_hint_selectPatientFirst => 'Sélectionnez un patient pour continuer';

  @override
  String get waste_hint_noMedicineFound => 'Aucun médicament à jeter/détruire trouvé';

  @override
  String waste_label_availableAmount(String amount) {
    return 'Quantité disponible : $amount';
  }

  @override
  String get waste_error_amountZero => 'La quantité ne peut pas être 0.';

  @override
  String get waste_error_wastageAmountExceeded => 'La quantité à gaspiller ne peut pas dépasser la quantité reçue.';

  @override
  String get waste_error_destructionAmountExceeded => 'La quantité à détruire ne peut pas dépasser la quantité reçue.';

  @override
  String get waste_success_operationCompleted => 'Opération de gaspillage/destruction réussie.';

  @override
  String get witnessDialog_title => 'Vérification du témoin';

  @override
  String get witnessDialog_usernameLabel => 'Nom d\'utilisateur';

  @override
  String get witnessDialog_usernameRequired => 'Le nom d\'utilisateur est requis';

  @override
  String get witnessDialog_passwordLabel => 'Mot de passe';

  @override
  String get witnessDialog_passwordRequired => 'Le mot de passe est requis';

  @override
  String get witnessDialog_confirmButton => 'Confirmer';

  @override
  String get witnessDialog_anyoneInfo => 'N\'importe quel utilisateur peut témoigner pour cet élément.';

  @override
  String witnessDialog_authorizedWitnesses(num count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.compact(locale: localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString témoins autorisés',
      one: '$countString témoin autorisé',
    );
    return '$_temp0';
  }

  @override
  String get witnessDialog_error_selfWitness => 'Vous ne pouvez pas témoigner de votre propre opération.';

  @override
  String witnessDialog_success_confirmed(String witnessName) {
    return '$witnessName confirmé comme témoin.';
  }

  @override
  String witnessDialog_assignedLabel(String witnessName) {
    return 'Témoin : $witnessName';
  }

  @override
  String get witnessDialog_requiredHint => 'Confirmation du témoin requise';

  @override
  String witnessDialog_autoAssigned(String witnessName) {
    return '$witnessName a été automatiquement assigné comme témoin pour cet élément.';
  }

  @override
  String get unload_hint_searchMedicine => 'Rechercher un médicament ou un code-barres';

  @override
  String get unload_hint_noMedicineFound => 'Aucun médicament trouvé';

  @override
  String get unload_action_stop => 'Arrêter';

  @override
  String get unload_action_nextCell => 'Cellule suivante';

  @override
  String get unload_action_completeUnloading => 'Terminer le déchargement';

  @override
  String get unload_stop_confirmTitle => 'Arrêter le déchargement ?';

  @override
  String get unload_stop_confirmMessage =>
      'Les tiroirs restants dans la file d\'attente ne seront pas déchargés. Voulez-vous vraiment arrêter ?';

  @override
  String get unload_stop_confirmYes => 'Oui, arrêter';

  @override
  String get unload_error_queueTitle => 'Erreur de Vidage';

  @override
  String get unload_error_continueNext => 'Continuer au tiroir suivant';

  @override
  String get unload_error_endProcess => 'Terminer le processus';

  @override
  String unload_label_queueProgress(int done, int total) {
    return 'Tiroir $done sur $total';
  }

  @override
  String get unload_label_countQty => 'Comptage';

  @override
  String get unload_label_unloadQty => 'Qté à retirer';

  @override
  String get refund_label_quantity => 'Quantité';

  @override
  String destruction_label_queueProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String get destruction_action_stop => 'Arrêter';

  @override
  String get destruction_stop_confirmTitle => 'Arrêter la destruction ?';

  @override
  String get destruction_stop_confirmMessage =>
      'Le processus de destruction sera arrêté. Les éléments déjà traités seront conservés.';

  @override
  String get destruction_stop_confirmYes => 'Oui, arrêter';

  @override
  String get destruction_label_quantity => 'Qté à détruire';

  @override
  String get destruction_action_nextCell => 'Cellule suivante';

  @override
  String get destruction_action_completeDestruction => 'Terminer la destruction';

  @override
  String get waste_hint_notAuthorized => 'Vous n\'êtes pas autorisé à détruire ce médicament';

  @override
  String get intake_action_checkEquivalent => 'Vérifier l\'équivalent';

  @override
  String get intake_hint_noEquivalentFound => 'Aucun médicament équivalent trouvé';

  @override
  String get intake_label_equivalentOptions => 'Équivalents disponibles';

  @override
  String get intake_hint_searchingOtherStations => 'Recherche dans d\'autres armoires...';

  @override
  String get intake_hint_noStockAnywhere => 'Ce médicament est introuvable dans toutes les armoires';

  @override
  String get intake_label_otherStationOptions => 'Disponible dans d\'autres armoires';

  @override
  String get intake_action_redirect => 'Rediriger';

  @override
  String intake_hint_redirectedTo(String stationName) {
    return 'Redirigé vers l\'armoire $stationName';
  }

  @override
  String get intake_status_redirected => 'Redirigé';

  @override
  String get intake_tab_prescriptions => 'Prescriptions';

  @override
  String get intake_tab_redirectedOrders => 'Commandes redirigées';

  @override
  String get intake_hint_noRedirectedOrders => 'Aucune commande redirigée';

  @override
  String intake_status_redirectedFrom(String stationName) {
    return 'Redirigé depuis $stationName';
  }

  @override
  String intake_label_redirectedBy(String userName) {
    return 'Redirigé par $userName';
  }

  @override
  String get refund_action_completeDirect => 'Retourner';

  @override
  String get refund_success_dialogTitle => 'Retour terminé';

  @override
  String get refund_success_toPharmacyMessage =>
      'Le retour a été effectué. Veuillez remettre le médicament au pharmacien.';

  @override
  String get refund_success_toReturnBoxMessage =>
      'Le retour a été effectué. Veuillez placer le médicament dans la boîte de retour.';

  @override
  String get refund_error_amountExceeded => 'La quantité à retourner ne peut pas dépasser la quantité reçue';

  @override
  String get refund_error_genericCheckFailed => 'Une erreur s\'est produite. Veuillez réessayer plus tard.';

  @override
  String get refund_error_returnDrawerNotDefined =>
      'Le tiroir de retour n\'est pas défini. Veuillez le définir dans l\'écran de conception de la cabine.';

  @override
  String get refund_error_completeFailed => 'Une erreur s\'est produite lors du retour.';

  @override
  String get cabin_returnDrawerName => 'Tiroir de retour';

  @override
  String get cabin_returnDrawerView => 'Boîte de retour';

  @override
  String get cabin_returnDrawerViewTitle => 'Ce tiroir est désigné comme boîte de retour';

  @override
  String get cabin_returnDrawerViewSubtitle =>
      'L\'attribution/le remplissage de médicaments n\'est pas disponible pour ce tiroir';

  @override
  String get cabinDesign_dialogTitle => 'Conception de l\'armoire';

  @override
  String get cabinDesign_pageSubtitle => 'Disposition, ordre des tiroirs et caméra';

  @override
  String cabinDesign_frontViewTitle(String cabin) {
    return '$cabin · vue de face';
  }

  @override
  String get cabinDesign_frontViewHint => 'Touchez un tiroir pour voir ses propriétés';

  @override
  String get cabinDesign_drawerPropsTitle => 'Propriétés du tiroir';

  @override
  String get cabinDesign_saveDesignButton => 'Enregistrer la conception';

  @override
  String get cabinDesign_stationCabinsTitle => 'Cabines de la station';

  @override
  String get cabinDesign_newCabinShort => 'Nouvelle cabine';

  @override
  String get cabinDesign_syncBadge => 'SYNCHRONISÉ';

  @override
  String get cabinDesign_basicSettings_sectionTitle => 'Paramètres de base';

  @override
  String get cabinDesign_basicSettings_nameLabel => 'Nom de l\'armoire';

  @override
  String get cabinDesign_basicSettings_stationLabel => 'Station';

  @override
  String get cabinDesign_basicSettings_comPortLabel => 'Port COM';

  @override
  String get cabinDesign_basicSettings_dvrIpLabel => 'IP DVR';

  @override
  String get cabinDesign_detail_sectionTitle => 'Détail du tiroir';

  @override
  String get cabinDesign_detail_typeLabel => 'Type';

  @override
  String cabinDesign_detail_typeKubik(int rows, int cols) {
    return 'Cubique $rows×$cols';
  }

  @override
  String get cabinDesign_detail_cellCountLabel => 'Nombre de cases';

  @override
  String get cabinDesign_detail_addressLabel => 'Adresse';

  @override
  String get cabinDesign_detail_configLabel => 'Configuration';

  @override
  String get cabinDesign_returnDrawer_toggleLabel => 'Tiroir de retour';

  @override
  String get cabinDesign_returnDrawer_toggleHint => 'Ce tiroir sera réservé aux opérations de retour';

  @override
  String cabinDesign_returnDrawer_currentInfo(String address) {
    return 'Un seul tiroir de retour peut être désigné par armoire. Actuellement : $address';
  }

  @override
  String get cabinDesign_returnDrawer_noneInfo =>
      'Un seul tiroir de retour peut être désigné par armoire. Aucun désigné pour le moment.';

  @override
  String get cabinDesign_position_sectionTitle => 'Position du tiroir';

  @override
  String get cabinDesign_position_swapHint =>
      'Échange ce tiroir avec un autre tiroir dose unitaire ou cubique de l\'armoire. Les affectations et le stock suivent le tiroir.';

  @override
  String get cabinDesign_position_swapButton => 'Échanger la position';

  @override
  String get cabinDesign_position_resetButton => 'Annuler le changement d\'ordre';

  @override
  String cabinDesign_position_selectTargetBanner(String address) {
    return 'Sélectionnez sur le visuel de l\'armoire le tiroir à échanger avec le tiroir $address.';
  }

  @override
  String get cabinDesign_position_pendingInfo =>
      'L\'ordre des tiroirs a été modifié. Enregistrez après avoir physiquement échangé les tiroirs ; l\'armoire est scannée pour vérification avant l\'enregistrement.';

  @override
  String get cabinDesign_position_connectionPendingInfo =>
      'Impossible d\'échanger les tiroirs tant qu\'une modification de connexion n\'est pas enregistrée.';

  @override
  String get cabinDesign_position_layoutMismatchError =>
      'Les tiroirs détectés lors du scan ne correspondent pas à la conception enregistrée (tiroirs manquants ou en trop). L\'échange n\'a pas été enregistré.';

  @override
  String cabinDesign_position_notSwappedError(String addresses) {
    return 'Le tiroir attendu est introuvable aux adresses $addresses. Échangez physiquement les tiroirs, puis enregistrez à nouveau.';
  }

  @override
  String get cabinDesign_position_sameTypeConfirmTitle => 'Tiroirs du même type';

  @override
  String cabinDesign_position_sameTypeConfirmMessage(String addresses) {
    return 'Les tiroirs aux adresses $addresses sont du même type : l\'échange ne peut pas être vérifié par le scan. Confirmez uniquement si vous les avez physiquement échangés ; sinon, le mauvais tiroir s\'ouvrira lors des opérations.';
  }

  @override
  String get cabinDesign_position_sameTypeConfirmButton => 'Je les ai échangés, enregistrer';

  @override
  String get cabinDesign_replace_scanButton => 'Scanner l\'armoire';

  @override
  String get cabinDesign_replace_sectionTitle => 'Remplacement de tiroir';

  @override
  String cabinDesign_replace_changeItem(String address, String oldType, String newType) {
    return '$address · $oldType → $newType';
  }

  @override
  String cabinDesign_replace_blockerWithStock(String medicineName, String quantity) {
    return '$medicineName · stock : $quantity';
  }

  @override
  String cabinDesign_replace_blockerAssignmentOnly(String medicineName) {
    return '$medicineName · pas de stock (affecté)';
  }

  @override
  String get cabinDesign_replace_blockedInfo =>
      'Le tiroir remplacé contient encore des affectations ou du stock. Videz le tiroir et supprimez ses affectations, puis scannez à nouveau l\'armoire.';

  @override
  String get cabinDesign_replace_readyInfo =>
      'Le nouveau tiroir sera appliqué à la conception de l\'armoire lors de l\'enregistrement.';

  @override
  String get cabinDesign_replace_noChangeInfo => 'Scan terminé ; aucun changement de tiroir détecté.';

  @override
  String get cabinDesign_replace_addressMismatchError =>
      'Le nombre ou les adresses des tiroirs ont changé lors du scan. Seul le remplacement du type de tiroir à la même adresse est pris en charge.';

  @override
  String get cabinDesign_replace_serumError =>
      'L\'armoire à sérum ne peut pas être remplacée ; le remplacement concerne uniquement les tiroirs dose unitaire et cubiques.';

  @override
  String get cabinDesign_replace_scanChangedError =>
      'Le scan avant l\'enregistrement diffère du résultat précédent. Veuillez scanner à nouveau l\'armoire.';

  @override
  String get cabinDesign_replace_blockedSaveError =>
      'Des affectations ou du stock ont été trouvés dans le tiroir remplacé. Videz le tiroir et supprimez ses affectations, puis scannez à nouveau.';

  @override
  String get cabinDesign_mobile_layoutSectionTitle => 'Disposition des rangées / cases';

  @override
  String get cabinDesign_mobile_rowCountLabel => 'Nombre de rangées';

  @override
  String get cabinDesign_mobile_statusLabel => 'État';

  @override
  String get cabinDesign_mobile_changedBadge => 'MODIFIÉ';

  @override
  String get cabinDesign_mobile_resetButton => 'Annuler';

  @override
  String get cabinDesign_mobile_layoutInfo =>
      'Si un tiroir modifié ou supprimé a des affectations de lit, la disposition ne peut pas être enregistrée ; supprimez d\'abord ces affectations.';

  @override
  String get cabinDesign_mobile_invalidLayoutError =>
      'Disposition invalide : 1 à 5 tiroirs, chaque tiroir avec 1 à 8 rangées et chaque rangée avec 1 à 8 cases.';

  @override
  String cabinDesign_mobile_blockedSaveError(String details) {
    return 'Des tiroirs modifiés ou supprimés ont des affectations de lit ($details). Supprimez d\'abord ces affectations, puis enregistrez à nouveau.';
  }

  @override
  String get cabinDesign_mobile_drawerCountLabel => 'Nombre de tiroirs';

  @override
  String get cabinDesign_mobile_drawerCountHint =>
      '5 tiroirs au maximum. Les tiroirs sont ajoutés et supprimés en bas.';

  @override
  String get cabinDesign_mobile_newBadge => 'NOUVEAU';

  @override
  String cabinDesign_mobile_removedInfo(int count) {
    return 'Le(s) $count dernier(s) tiroir(s) sera(ont) supprimé(s) à l\'enregistrement.';
  }

  @override
  String get cabinDesign_serum_sectionTitle => 'Disposition interne';

  @override
  String get cabinDesign_serum_manualBadge => 'CONFIGURATION MANUELLE';

  @override
  String get cabinDesign_serum_infoBanner =>
      'La disposition interne d\'une armoire à sérum n\'est pas lue depuis la carte ; définissez ici ses tiroirs et la disposition du matériel.';

  @override
  String get cabinDesign_serum_equipmentLayoutTitle => 'Disposition du matériel';

  @override
  String cabinDesign_serum_drawerBadge(int index) {
    return 'S-0$index';
  }

  @override
  String get cabinDesign_serum_topViewLabel => 'Vue de dessus';

  @override
  String cabinDesign_serum_shelfCardTitle(int index) {
    return 'Étagère $index';
  }

  @override
  String cabinDesign_serum_shelfCardSummary(int used, int total, int count) {
    return '$used/$total emplacements • $count plateaux';
  }

  @override
  String get cabinDesign_serum_lockToggleLabel => 'Verrou électromagnétique';

  @override
  String get cabinDesign_serum_takeGiveToggleLabel => 'Bouton Prendre-Rendre actif ?';

  @override
  String get cabinDesign_serum_takeGiveRequiresLockHint =>
      'Disponible uniquement sur les étagères à verrou électromagnétique.';

  @override
  String get cabinDesign_serum_addSmallButton => 'Petit';

  @override
  String get cabinDesign_serum_addMediumButton => 'Moyen';

  @override
  String get cabinDesign_serum_addLargeButton => 'Grand';

  @override
  String get cabinDesign_serum_traySizeSmallLabel => 'Petit';

  @override
  String get cabinDesign_serum_traySizeMediumLabel => 'Moyen';

  @override
  String get cabinDesign_serum_traySizeLargeLabel => 'Grand';

  @override
  String get cabinDesign_serum_traySizeOpenShelfLabel => 'Étagère ouverte';

  @override
  String get cabinDesign_serum_shelfTypeLabel => 'Type d\'étagère';

  @override
  String get cabinDesign_serum_shelfTypeTraysOption => 'Étagère à bacs';

  @override
  String get cabinDesign_serum_shelfTypeOpenOption => 'Étagère ouverte';

  @override
  String get cabinDesign_serum_openShelfInfo =>
      'Une étagère ouverte n\'a pas de bacs ; plusieurs médicaments différents peuvent y être affectés. La serrure électromagnétique et Prendre-Donner ne sont pas utilisés.';

  @override
  String cabinDesign_serum_trayListItemLabel(int index, String sizeLabel) {
    return '$index. Plateau • $sizeLabel';
  }

  @override
  String cabinDesign_serum_areaUsedLabel(int used, int total) {
    return '$used/$total emplacements utilisés';
  }

  @override
  String cabinDesign_serum_invalidLayoutError(String orderNos) {
    return 'La disposition enregistrée des étagères de cette armoire à sérum est invalide (numéros d\'étagère : $orderNos). Elle ne peut pas être modifiée tant qu\'elle n\'est pas corrigée ; veuillez contacter votre administrateur système.';
  }

  @override
  String cabinDesign_serum_incompleteLayoutError(int saved, int total) {
    return 'La disposition enregistrée de cette armoire à sérum est incomplète : $saved étagère(s) sur $total enregistrée(s). Elle ne peut pas être modifiée tant qu\'elle n\'est pas complétée ; veuillez contacter votre administrateur système.';
  }

  @override
  String get cabinDesign_serum_capacityFullWarning => 'Étagère pleine, impossible d\'ajouter un plateau';

  @override
  String get cabinDesign_serum_leftLabel => 'Gauche';

  @override
  String get cabinDesign_serum_rightLabel => 'Droite';

  @override
  String get cabinDesign_noSelectionHint => 'Sélectionnez un tiroir pour voir ses détails.';

  @override
  String get cabinDesign_scanButton => 'Scanner l\'appareil';

  @override
  String get cabinDesign_saveButton => 'Enregistrer la conception';

  @override
  String get cabinDesign_returnBadge => 'RETOUR';

  @override
  String get cabin_returnBoxLabel => 'BOÎTE DE RETOUR';

  @override
  String get unload_segment_returnDrawer => 'Tiroir de Retour';

  @override
  String get unload_segment_returnBox => 'Boîte de Retour';

  @override
  String get unload_hint_noDrawerMedicineFound => 'Aucun médicament trouvé dans le tiroir de retour';

  @override
  String get unload_hint_noBoxMedicineFound => 'Aucun médicament trouvé dans la boîte de retour';

  @override
  String get unload_fieldReturnedBy => 'Retourné Par';

  @override
  String unload_label_hospitalization(String patient) {
    return 'Hospitalisation : $patient';
  }

  @override
  String get unload_column_quantity => 'Quantité';

  @override
  String get unload_column_returnDate => 'Retourné le';

  @override
  String get unload_column_status => 'Statut';

  @override
  String get unload_status_taken => 'Pris';

  @override
  String get unload_status_inBox => 'Dans la boîte';

  @override
  String get unload_status_inDrawer => 'Dans le tiroir';

  @override
  String unload_label_takenCount(String taken, String total) {
    return '$taken / $total lignes';
  }

  @override
  String get unload_label_takenSuffix => 'pris';

  @override
  String get unload_action_startDrawerUnload => 'Démarrer le Vidage du Tiroir';

  @override
  String get unload_action_completeBoxUnload => 'Terminer le Vidage de la Boîte';

  @override
  String get unload_label_drawerInProgress => 'Vidage du Tiroir de Retour en Cours';

  @override
  String get unload_action_stopConfirmTitle => 'Arrêter le Vidage du Tiroir ?';

  @override
  String get unload_action_stopConfirmMessage =>
      'Le tiroir se fermera et le vidage ne sera pas terminé. Voulez-vous continuer ?';

  @override
  String get unload_action_stopConfirmYes => 'Oui, Arrêter';

  @override
  String get unload_action_completeDrawerUnload => 'Terminer le Vidage du Tiroir';

  @override
  String get masterDrawer_error_managerNotFound => 'Carte de gestion introuvable. Vérifiez la connexion de l\'armoire.';

  @override
  String get masterDrawer_error_managerConnectFailed =>
      'Impossible de se connecter à l\'armoire. Vérifiez la connexion et réessayez.';

  @override
  String get masterDrawer_error_lockOpenFailed => 'Le verrou du tiroir n\'a pas pu être ouvert. Vérifiez le matériel.';

  @override
  String get masterDrawer_error_lidOpenFailed =>
      'Le couvercle n\'a pas pu être ouvert. Assurez-vous que le tiroir est complètement ouvert.';

  @override
  String get masterDrawer_error_lockOpenTimeout =>
      'Le tiroir ne s\'est pas complètement ouvert à temps. Veuillez tirer le tiroir jusqu\'au bout.';

  @override
  String get masterDrawer_error_sensorCommunicationLost =>
      'La communication avec le matériel a été perdue. Vérifiez la connexion et réessayez.';

  @override
  String get masterDrawer_error_unexpectedlyClosed =>
      'Le tiroir a été fermé de manière inattendue pendant son utilisation. Veuillez le rouvrir et réessayer.';

  @override
  String get masterDrawer_error_trayUnlockFailed => 'Le verrou du plateau n\'a pas pu être libéré.';

  @override
  String get masterDrawer_error_trayBusy =>
      'Un autre plateau de cette étagère est sorti. Repoussez-le d\'abord, puis réessayez.';

  @override
  String get masterDrawer_error_traySensorLost => 'L\'état du plateau ne peut pas être lu.';

  @override
  String get masterDrawer_tray_openingTitle => 'Déverrouillage du plateau';

  @override
  String get masterDrawer_tray_openingSubtitle =>
      'Veuillez patienter, le verrou du plateau est en cours de déverrouillage.';

  @override
  String get masterDrawer_tray_waitingCloseTitle => 'Repoussez le plateau';

  @override
  String get masterDrawer_tray_waitingCloseSubtitle =>
      'Une fois le plateau repoussé, le plateau suivant est déverrouillé.';

  @override
  String get masterDrawer_status_completingTitle => 'Finalisation de votre opération';

  @override
  String get masterDrawer_status_completingSubtitle => 'Veuillez patienter';

  @override
  String get cabinDesign_cabinList_sectionTitle => 'Armoires Définies';

  @override
  String cabinDesign_cabinList_countBadge(int count) {
    return '$count Armoires';
  }

  @override
  String get cabinDesign_cabinList_addCabinButton => 'Définir une Nouvelle Armoire';

  @override
  String get cabinDesign_cabinList_noPortLabel => 'Aucun Port';

  @override
  String get cabinDesign_cabinList_passiveBadge => 'Inactif';

  @override
  String get cabinDesign_newCabin_addressLabel => 'Adresse';

  @override
  String get cabinDesign_newCabin_noAddressAvailableWarning =>
      'Aucune adresse disponible dans cette station (les 15 adresses B-P sont déjà utilisées).';

  @override
  String get cabinDesign_newCabin_saveAndScanButton => 'Enregistrer et Scanner';

  @override
  String get cabinDesign_newCabin_invalidAddressError => 'L\'adresse sélectionnée n\'est pas valide.';

  @override
  String get cabinDesign_basicSettings_rescanButton => 'Rescanner';

  @override
  String get cabinDesign_basicSettings_deactivateButton => 'Désactiver';

  @override
  String get cabinDesign_basicSettings_activateButton => 'Activer';

  @override
  String get cabinDesign_basicSettings_editButton => 'Modifier';

  @override
  String get cabinDesign_editCabin_title => 'Modifier l\'Armoire';

  @override
  String get cabinDesign_editCabin_addressLockedHint =>
      'L\'adresse de l\'armoire principale est toujours A et ne peut pas être modifiée.';

  @override
  String get cabinDesign_editCabin_comPortLockedHint =>
      'Les armoires supplémentaires partagent la ligne (port COM) de l\'armoire principale ; il ne peut pas être modifié.';

  @override
  String get cabinDesign_editCabin_verifyInfo =>
      'Si l\'adresse, le port COM ou le type change, l\'armoire est analysée sur la nouvelle connexion avant l\'enregistrement.';

  @override
  String get cabinDesign_editCabin_pendingChangesHint =>
      'Enregistrez ou annulez les modifications en attente avant de modifier.';

  @override
  String get cabinSelection_screenTitle => 'Sélectionner une Armoire';

  @override
  String get cabinSelection_continueButton => 'Continuer';

  @override
  String get cabinSelection_dataUnavailableLabel => 'Aucune Donnée';

  @override
  String get cabinOperation_changeCabinButton => 'Sélectionner une Armoire';

  @override
  String cabinOperation_serumShelfLabel(int index) {
    return 'Étagère $index';
  }

  @override
  String get cabinOperation_serumShelfNoTrays => 'Aucun plateau défini';

  @override
  String cabinOperation_openShelfTitle(int shelfNo) {
    return 'Étagère ouverte · Étagère $shelfNo';
  }

  @override
  String cabinOperation_openShelfMedicineCount(int count) {
    return '$count médicaments';
  }

  @override
  String get cabinOperation_openShelfEmpty => 'Aucun médicament n\'est encore affecté à cette étagère.';

  @override
  String cabinOperation_serumTrayTitle(int shelfNo, int stepNo) {
    return 'Étagère $shelfNo · A-$stepNo';
  }

  @override
  String get cabinOperation_serumTrayEmpty => 'Aucun médicament n\'est encore affecté à ce plateau.';

  @override
  String get cabinOperation_openShelfAddMedicine => 'Ajouter un médicament';

  @override
  String get cabinOperation_openShelfDeleteNotSupported =>
      'Cette étagère ouverte contient d\'autres médicaments ; l\'affectation d\'un seul médicament ne peut pas être supprimée pour le moment.';

  @override
  String get assignment_idle_kicker => 'CONFIGURATION DE L\'ARMOIRE';

  @override
  String get assignment_idle_title => 'Attribution de Médicaments';

  @override
  String get assignment_idle_description =>
      'Touchez une case de l\'armoire à gauche ; choisissez un médicament dans la liste pour cette case et saisissez les quantités minimale, critique et maximale. Touchez une case remplie pour modifier son attribution existante.';

  @override
  String get assignment_idle_tableTitle => 'Attributions Actuelles';

  @override
  String get assignment_idle_columnLocation => 'Emplacement';

  @override
  String get assignment_idle_columnDrug => 'Médicament';

  @override
  String get assignment_columnCell => 'Case';

  @override
  String get assignment_columnThresholds => 'Min / Crit / Max';

  @override
  String get assignment_legendAssigned => 'Attribuée';

  @override
  String get assignment_legendSelected => 'Sélectionnée';

  @override
  String get assignment_legendEmpty => 'Non attribuée';

  @override
  String get assignment_legendFaulty => 'En panne';

  @override
  String get assignment_idle_columnMin => 'Min';

  @override
  String get assignment_idle_columnCritical => 'Critique';

  @override
  String get assignment_idle_columnMax => 'Max';

  @override
  String get assignment_idle_editLink => 'Modifier';

  @override
  String assignment_idle_locationLabel(String drawer, int cell) {
    return 'Tiroir $drawer — Case $cell';
  }

  @override
  String assignment_idle_serumLocationLabel(int shelf, int tray) {
    return 'Sérum — Étagère $shelf, P-$tray';
  }

  @override
  String get assignment_edit_title => 'Modifier l\'Attribution';

  @override
  String get assignment_edit_cancelButton => 'Annuler';

  @override
  String get assignment_edit_selectDrugStep => '1 — Sélectionner un Médicament';

  @override
  String get assignment_edit_quantityStep => '2 — Saisir les Quantités';

  @override
  String get assignment_edit_searchHint => 'Rechercher un médicament...';

  @override
  String get assignment_edit_inCabinBadge => 'Dans l\'Armoire';

  @override
  String get assignment_edit_minQuantityLabel => 'Quantité Minimale';

  @override
  String get assignment_edit_minQuantityHint => 'Une commande est suggérée en dessous de ce niveau';

  @override
  String get assignment_edit_criticalQuantityLabel => 'Quantité Critique';

  @override
  String get assignment_edit_criticalQuantityHint => 'Une alerte critique est déclenchée à ce niveau';

  @override
  String get assignment_edit_maxQuantityLabel => 'Quantité Maximale';

  @override
  String get assignment_edit_maxQuantityHint => 'Capacité maximale de la case';

  @override
  String get assignment_edit_quantityMissingError => 'Saisissez les quantités min, critique et max';

  @override
  String get assignment_edit_minNotPositiveError => 'Le min doit être supérieur à 0';

  @override
  String get assignment_edit_maxBelowMinError => 'Le max ne peut pas être inférieur au min';

  @override
  String get assignment_edit_criticalOutOfRangeError => 'Le critique doit être compris entre le min et le max';

  @override
  String get assignment_edit_removeLink => 'Supprimer l\'Attribution';

  @override
  String get assignment_edit_saveButton => 'Enregistrer les Modifications';

  @override
  String get assignment_edit_titleNew => 'Nouvelle affectation';

  @override
  String get assignment_edit_titleEdit => 'Modifier l\'affectation';

  @override
  String get assignment_edit_assignedCell => 'Case affectée';

  @override
  String get assignment_edit_unassignedCell => 'Case non affectée';

  @override
  String assignment_edit_resultCount(String count) {
    return '$count résultats';
  }

  @override
  String get assignment_edit_previousPage => 'Précédent';

  @override
  String get assignment_edit_nextPage => 'Suivant';

  @override
  String assignment_edit_pageIndicator(int current, int total) {
    return 'Page $current / $total';
  }

  @override
  String get unscannedBarcode_scan_actionLabel => 'Scanner le code-barres';

  @override
  String dashboard_delayMinutesLabel(int minutes) {
    return '$minutes min';
  }

  @override
  String dashboard_delayHoursMinutesLabel(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get dashboard_upcomingTreatmentsDelayedTitle => 'En Retard';

  @override
  String get dashboard_upcomingTreatmentsDueSoonTitle => 'Dans les 20 Minutes';

  @override
  String get dashboard_upcomingTreatmentsUpcomingTitle => '20-60 Min';

  @override
  String dashboard_upcomingTreatmentsDueInMinutesLabel(int minutes) {
    return 'DANS $minutes MIN';
  }

  @override
  String get assignment_edit_equivalentMedicinesSegment => 'Médicaments équivalents';

  @override
  String get assignment_edit_allMedicinesSegment => 'Tous les médicaments';

  @override
  String get unapplied_showUnappliedTooltip => 'Afficher les non appliqués';

  @override
  String get unapplied_showOverdueTooltip => 'Afficher les retards';

  @override
  String get unapplied_tabUnapplied => 'Non administrés';

  @override
  String get unapplied_tabOverdue => 'Administrations en retard';

  @override
  String get stationStock_table_cabinNameColumn => 'Nom de l\'armoire';

  @override
  String get stationStock_table_maxQuantityColumn => 'Maximum';

  @override
  String get stationStock_table_currentQuantityColumn => 'Actuel';

  @override
  String get stationStock_table_reservedColumn => 'Réservé';

  @override
  String get stationStock_table_codeColumn => 'Code';

  @override
  String get stationStock_table_barcodeColumn => 'Code-barres';

  @override
  String get stationStock_table_remainingColumn => 'Restant';

  @override
  String get stationStock_table_fillingColumn => 'À remplir';

  @override
  String get stationStock_printButton => 'Imprimer';

  @override
  String get stationStock_printHint => 'Sélectionnez des médicaments dans la liste pour imprimer';

  @override
  String stationStock_printTitle(String stationName) {
    return 'Liste des stocks de la station — $stationName';
  }

  @override
  String get stationStock_print_idColumn => 'Id';

  @override
  String get stationStock_print_materialColumn => 'Matériel';

  @override
  String get stationStock_print_maxColumn => 'Max';

  @override
  String get stationStock_print_quantityColumn => 'Quantité';

  @override
  String get urgentPatient_intakeCompletedMessage => 'Prise en charge du patient urgent terminée';

  @override
  String get urgentPatient_intakeCompletedDescription =>
      'Vous pouvez clôturer ce patient urgent depuis l\'écran Clôturer le patient urgent.';

  @override
  String get directedOrders_table_dateColumn => 'Date';

  @override
  String get directedOrders_table_patientColumn => 'Patient';

  @override
  String get directedOrders_table_materialColumn => 'Matériel';

  @override
  String get directedOrders_table_quantityColumn => 'Quantité';

  @override
  String get directedOrders_table_targetServiceColumn => 'Service';

  @override
  String get directedOrders_table_targetStationColumn => 'Station';

  @override
  String get directedOrders_table_sentByColumn => 'Envoyé par';

  @override
  String get directedOrders_table_cancelledColumn => 'Statut d\'annulation';

  @override
  String get directedOrders_table_cancelledYes => 'Annulée';

  @override
  String get directedOrders_table_cancelledNo => 'Active';

  @override
  String get unscannedBarcodes_action_showScanned => 'Afficher les codes scannés';

  @override
  String get unscannedBarcodes_action_showDeleted => 'Afficher les codes supprimés';

  @override
  String get unscannedBarcodes_action_showUnscanned => 'Afficher les codes non scannés';

  @override
  String get unscannedBarcodes_tabUnscanned => 'Non scannés';

  @override
  String get unscannedBarcodes_tabScanned => 'Scannés';

  @override
  String get unscannedBarcodes_tabDeleted => 'Supprimés';

  @override
  String get unscannedBarcodes_action_enableWarning => 'Activer l\'alerte';

  @override
  String get unscannedBarcodes_action_disableWarning => 'Désactiver l\'alerte';

  @override
  String get unscannedBarcodes_table_scannedCountColumn => 'Codes QR scannés';

  @override
  String get unscannedBarcodes_table_missingCountColumn => 'Codes QR à scanner';

  @override
  String unscannedBarcodes_scannedCountChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boîtes scannées',
      one: '$count boîte scannée',
    );
    return '$_temp0';
  }

  @override
  String get unscannedBarcodes_table_warningColumn => 'Alerte';

  @override
  String get unscannedBarcodes_status_warningOn => 'Activée';

  @override
  String get unscannedBarcodes_status_warningOff => 'Désactivée';

  @override
  String unscannedBarcodes_alertTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count codes QR non scannés',
      one: '$count code QR non scanné',
    );
    return '$_temp0';
  }

  @override
  String get unscannedBarcodes_alertDialogTitle => 'Codes QR non scannés';

  @override
  String get unscannedBarcodes_alertDialogSubtitle =>
      'Les codes QR des médicaments que vous avez administrés n\'ont pas été scannés';

  @override
  String unscannedBarcodes_missingCountChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boîtes non scannées',
      one: '$count boîte non scannée',
    );
    return '$_temp0';
  }

  @override
  String get unscannedBarcodes_scanButton => 'Scanner le code QR';

  @override
  String get unscannedBarcodes_alertEmptyTitle => 'Plus aucun code QR non scanné';

  @override
  String get unscannedBarcodes_detailTooltip => 'Voir les détails';

  @override
  String get unscannedBarcodes_detailDialogTitle => 'Détails du code QR';

  @override
  String get unscannedBarcodes_detail_orderTimeLabel => 'Heure de l\'ordre';

  @override
  String get unscannedBarcodes_detail_prescribedQuantityLabel => 'Quantité prescrite';

  @override
  String get unscannedBarcodes_detail_appliedQuantityLabel => 'Quantité administrée';

  @override
  String get unscannedBarcodes_detail_applicationDateLabel => 'Date d\'administration';

  @override
  String get unscannedBarcodes_detail_deleteDescriptionLabel => 'Motif de suppression';

  @override
  String get unscannedBarcodes_detail_orderDescriptionLabel => 'Note de l\'ordre';

  @override
  String dashboard_expiringAlertTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count médicaments bientôt périmés',
      one: '$count médicament bientôt périmé',
    );
    return '$_temp0';
  }

  @override
  String dashboard_orderedNotLoadedAlertTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matériaux hors cabine',
      one: '$count matériau hors cabine',
    );
    return '$_temp0';
  }

  @override
  String get dashboard_expiringAlertDialogTitle => 'Médicaments bientôt périmés';

  @override
  String get dashboard_expiringAlertDialogSubtitle => 'Stocks de cabine dont la date d\'expiration approche';

  @override
  String get dashboard_expiringAlertEmptyTitle => 'Plus aucun médicament bientôt périmé';

  @override
  String get dashboard_orderedNotLoadedAlertDialogTitle => 'Matériaux hors cabine';

  @override
  String get dashboard_orderedNotLoadedAlertDialogSubtitle =>
      'Matériaux commandés sans stock dans les cabines de la station';

  @override
  String get dashboard_orderedNotLoadedAlertEmptyTitle => 'Plus aucun matériau hors cabine';

  @override
  String get urgentPatientTermination_listTitle => 'Patients urgents';

  @override
  String urgentPatient_rowTitle(String id) {
    return 'Patient urgent n°$id';
  }

  @override
  String get urgentPatient_recordOpen => 'Dossier ouvert';

  @override
  String get urgentPatient_transferHint => 'médicaments transférés';

  @override
  String get urgentPatient_sourceEyebrow => 'SOURCE · DOSSIER D\'URGENCE';

  @override
  String get urgentPatient_targetEyebrow => 'CIBLE · HOSPITALISATION RÉELLE';

  @override
  String get urgentPatient_targetTitle => 'Patient à associer';

  @override
  String urgentPatient_openedAt(String time) {
    return 'Ouvert $time';
  }

  @override
  String urgentPatient_admittedAt(String time) {
    return 'Admis $time';
  }

  @override
  String get urgentPatient_selected => 'Sélectionné';

  @override
  String get urgentPatient_footerNote => 'L\'association est irréversible et demande une confirmation. Un dossier avec des médicaments pris ne peut pas être supprimé.';

  @override
  String get urgentPatient_deleteRecord => 'Supprimer le dossier';

  @override
  String urgentPatient_matchConfirmMessage(String code, String patient) {
    return 'Le dossier d\'urgence n°$code sera associé à $patient puis clôturé. Action irréversible.';
  }

  @override
  String get urgentPatientTermination_selectHint => 'Sélectionnez un patient urgent pour continuer';

  @override
  String get urgentPatientTermination_takenMedicinesTitle => 'Médicaments pris';

  @override
  String get urgentPatientTermination_defaultPatientLabel => 'Patient urgent';

  @override
  String get urgentPatientTermination_openRecordChip => 'Dossier ouvert';

  @override
  String get urgentPatientTermination_serviceLabel => 'Service';

  @override
  String get urgentPatientTermination_sourceLabel => 'Dossier urgent';

  @override
  String urgentPatientTermination_sourceValue(String code) {
    return 'Patient urgent #$code';
  }

  @override
  String get urgentPatientTermination_targetLabel => 'Patient à associer';

  @override
  String get urgentPatientTermination_finalizeButton => 'Associer et clôturer';

  @override
  String get urgentPatientTermination_medicineTakenChip => 'Médicament pris';

  @override
  String get urgentPatientTermination_medicineNotTakenChip => 'Aucun médicament';

  @override
  String get urgentPatientTermination_noMedicineEmptyTitle => 'Aucun médicament n\'a été pris pour ce dossier urgent';

  @override
  String get urgentPatientTermination_noMedicineEmptyDescription =>
      'Le dossier ne peut pas être clôturé car aucun médicament n\'a été pris ; il peut néanmoins être supprimé.';

  @override
  String get table_inconsistency_currentColumn => 'Actuel';

  @override
  String get table_inconsistency_expectedColumn => 'Attendu';

  @override
  String get table_inconsistency_differenceColumn => 'Différence';

  @override
  String get table_inconsistency_handledByColumn => 'Traité par';

  @override
  String get table_inconsistency_dateColumn => 'Date';

  @override
  String get refillList_hint_searchList => 'Rechercher des listes';

  @override
  String get refillList_hint_noLists => 'Aucune liste de réapprovisionnement trouvée pour cette station';

  @override
  String get refillList_badge_cancelled => 'Annulée';

  @override
  String get refillList_badge_filled => 'Remplie';

  @override
  String refillList_label_plannedQuantity(String quantity, String unit) {
    return 'Objectif : $quantity $unit';
  }

  @override
  String get refillList_hint_selectListFirst => 'Sélectionnez une liste à gauche pour la remplir';

  @override
  String get refillList_hint_noRows => 'Aucun enregistrement trouvé dans cette liste';

  @override
  String get refillList_action_startFilling => 'Commencer le remplissage';

  @override
  String get refillList_column_targetQuantity => 'Quantité cible';

  @override
  String get refillList_column_filledQuantity => 'Quantité remplie';

  @override
  String get fault_cellValueSolved => 'Résolu';

  @override
  String get fault_cellValueUnsolved => 'Non résolu';

  @override
  String get fault_activeListTitle => 'CASES EN PANNE / EN MAINTENANCE';

  @override
  String get fault_activeListEmpty => 'Aucune case en panne ou en maintenance dans cette cabine';

  @override
  String get fault_assignedMedicineLabel => 'MÉDICAMENT ASSIGNÉ';

  @override
  String get fault_noAssignedMedicine => 'Aucun médicament assigné à cette case';

  @override
  String get fault_createRecordButton => 'Créer l\'enregistrement';

  @override
  String get fault_recordTypeLabel => 'TYPE D\'ENREGISTREMENT';

  @override
  String get cabinAssignmentList_actionsColumn => 'Actions';

  @override
  String get cabinAssignmentList_deleteTooltip => 'Supprimer L\'Affectation';

  @override
  String get cabinAssignmentList_replaceTooltip => 'Remplacer Le Médicament';

  @override
  String get unload_replaceMedicine_dialogTitle => 'Sélectionner Un Médicament Équivalent';

  @override
  String get unload_replaceMedicine_allMedicinesButton => 'Liste De Tous Les Médicaments';

  @override
  String get intake_qrCode_dialogTitle => 'Scanner les codes QR des médicaments';

  @override
  String intake_qrCode_fieldHint(int index) {
    return 'Code QR $index';
  }

  @override
  String get intake_qrCode_skipButton => 'Continuer sans scanner';

  @override
  String get intake_qrCode_submitErrorFallback => 'Le code QR n\'a pas pu être enregistré pour ce médicament.';

  @override
  String waste_label_groupRecordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enregistrements',
      one: '$count enregistrement',
    );
    return '$_temp0';
  }

  @override
  String get serviceSelection_screenTitle => 'Sélection du service';

  @override
  String serviceSelection_subtitle(String stationName) {
    return 'La station $stationName dessert plusieurs services. Sélectionnez le service avec lequel vous allez travailler pour continuer.';
  }

  @override
  String get serviceSelection_confirmButton => 'Confirmer';

  @override
  String get serviceSelection_loadErrorMessage =>
      'Impossible de charger les informations de service pour cette station.';

  @override
  String get serviceSelection_question => 'Pour quel service allez-vous travailler ?';

  @override
  String serviceSelection_description(String station) {
    return '$station dessert plusieurs services. Les listes de patients sont filtrées selon le service choisi.';
  }

  @override
  String get serviceSelection_changeLaterHint => 'Vous pourrez changer de service plus tard depuis l\'accueil.';

  @override
  String get serviceSelection_continue => 'Continuer';

  @override
  String serviceSelection_continueWith(String service) {
    return 'Continuer avec $service';
  }

  @override
  String get serviceSelection_primaryService => 'Service de la station';

  @override
  String get serviceSelection_servedService => 'Également desservi par cette station';

  @override
  String get stationAccess_checkingTitle => 'Vérification de vos droits';

  @override
  String get stationAccess_deniedHeading => 'Vous n\'avez pas accès à cette station';

  @override
  String stationAccess_deniedBody(String station) {
    return 'Vous n\'êtes pas affecté à $station. Contactez votre responsable de pharmacie.';
  }

  @override
  String get stationAccess_notRegisteredHeading => 'Cet appareil n\'est lié à aucune station';

  @override
  String get stationAccess_notRegisteredBody => 'L\'installation n\'a pas été faite ou a été supprimée. Un technicien doit la terminer.';

  @override
  String get stationAccess_verifyErrorHeading => 'Impossible de vérifier les droits';

  @override
  String get stationAccess_verifyErrorBody => 'Le serveur est injoignable.';

  @override
  String get stationAccess_deniedTitle => 'Aucune autorisation pour cette station';

  @override
  String get stationAccess_deniedDescription =>
      'Votre compte n\'est pas autorisé à opérer sur cette station. Aucune opération n\'est possible tant que l\'accès n\'est pas accordé.';

  @override
  String get stationAccess_contactAdminHint =>
      'Contactez votre administrateur système pour obtenir l\'accès à cette station.';

  @override
  String get stationAccess_userLabel => 'Utilisateur';

  @override
  String get stationAccess_stationLabel => 'Station';

  @override
  String get stationAccess_logoutButton => 'Se déconnecter';

  @override
  String get stationAccess_verifyErrorTitle => 'Impossible de vérifier l\'accès à la station';

  @override
  String get stationAccess_verifyErrorDescription =>
      'Impossible de récupérer les informations de la station. Vérifiez votre connexion et réessayez.';

  @override
  String get stationAccess_notRegisteredTitle => 'Cet appareil n\'est rattaché à aucune station';

  @override
  String get stationAccess_notRegisteredDescription =>
      'Aucune station correspondant à l\'adresse de cet appareil n\'a été trouvée sur le serveur. Refaites l\'installation pour utiliser cet appareil.';

  @override
  String get stationAccess_goToSetupButton => 'Aller à l\'installation';

  @override
  String dashboard_activeStationLabel(String stationName) {
    return 'Station: $stationName';
  }

  @override
  String dashboard_activeServiceLabel(String serviceName) {
    return 'Service: $serviceName';
  }

  @override
  String get dashboard_changeServiceButton => 'Changer de service';

  @override
  String get myPatients_activeHospitalizationsPanelTitle => 'Hospitalisations actives';

  @override
  String get myPatients_myPatientsPanelTitle => 'Mes patients';

  @override
  String get myPatients_servicePanelTitle => 'Patients du service';

  @override
  String get myPatients_servicePanelSubtitle => 'Patients hospitalisés du service actif · en mobile, patients affectés à l\'armoire';

  @override
  String get myPatients_myPanelSubtitle => 'Le filtre « Mes patients » de l\'écran de prise utilise cette liste';

  @override
  String get myPatients_inList => 'Dans la liste';

  @override
  String get myPatients_addAction => 'Ajouter';

  @override
  String get myPatients_removeAction => 'Retirer';

  @override
  String get myPatients_emptyTitle => 'You don\'t have any assigned patients yet.';

  @override
  String get myPatients_emptyDescription =>
      'Sorumlu olduğunuz hastaları ekleyin; tedavi planı, kabin işlemleri ve iş listesi bu hastalar üzerinden açılır.';

  @override
  String get myPatients_chip_step1 => '1. Recherchez le patient à gauche';

  @override
  String get myPatients_chip_step2 => '2. Appuyez sur le bouton vert +';

  @override
  String get myPatients_chip_step3 => '3. Le patient apparaît dans cette liste';

  @override
  String get myPatients_screenDescription =>
      'Attribuez-vous des patients parmi ceux ayant une hospitalisation active. Les patients que vous ajoutez depuis la liste de gauche apparaissent sous votre responsabilité dans les opérations de traitement et de cabine.';

  @override
  String get cabinOverview_workingCabinBadge => 'Cabinet en cours';

  @override
  String get cabinOverview_drawerCountSuffix => 'tiroirs';

  @override
  String get cabinOverview_activeDrawerBadge => 'Actif';

  @override
  String get masterDrawer_status_openedTitle => 'Tiroir ouvert';

  @override
  String get masterDrawer_status_openedSubtitle => 'Prenez le médicament, fermez le tiroir — c\'est tout.';

  @override
  String get masterDrawer_status_openedPill => 'Surveillance de la fermeture';

  @override
  String get masterDrawer_status_workingPill => 'En cours';

  @override
  String get masterDrawer_status_closureMonitoredPill => 'Détection de la fermeture';

  @override
  String get masterDrawer_status_openingSubtitle => 'Ouverture du tiroir, veuillez patienter.';

  @override
  String get masterDrawer_status_lockOpeningSubtitle => 'Déverrouillage, veuillez patienter.';

  @override
  String get masterDrawer_status_devicePreparingSubtitle => 'Préparation de l\'appareil.';

  @override
  String get masterDrawer_status_waitingPullSubtitle => 'Tirez le tiroir pour l\'ouvrir.';

  @override
  String get masterDrawer_status_openingLidSubtitle => 'Ouverture du couvercle.';

  @override
  String get masterDrawer_status_waitingCloseSubtitle =>
      'Si vous avez pris le médicament, vous pouvez fermer le tiroir.';

  @override
  String get masterDrawer_status_failedSubtitle => 'Une erreur s\'est produite, veuillez réessayer.';

  @override
  String refund_appliedDateLabel(String date) {
    return 'Date d\'application : $date';
  }

  @override
  String refund_performedByLabel(String performedBy) {
    return 'Effectué par : $performedBy';
  }

  @override
  String get refund_directReturnButton => 'İade Et';

  @override
  String get refund_directReturnSendingLabel => 'Gönderiliyor...';

  @override
  String get refund_directReturnPharmacyConfirmTitle => 'Retour à la pharmacie';

  @override
  String refund_directReturnPharmacyConfirmMessage(String medicineName, String quantity, String unit) {
    return '$quantity $unit de $medicineName seront retournés à la pharmacie. Ne remettez pas le médicament dans l\'armoire ; mettez-le de côté pour le remettre à la pharmacie. Le retour sera finalisé après votre confirmation.';
  }

  @override
  String get refund_directReturnReturnBoxConfirmTitle => 'Retour dans la boîte de retour';

  @override
  String refund_directReturnReturnBoxConfirmMessage(String medicineName, String quantity, String unit) {
    return '$quantity $unit de $medicineName seront retournés dans la boîte de retour. Ne mettez pas le médicament dans un tiroir ; déposez-le dans la boîte de retour. Le retour sera finalisé après votre confirmation.';
  }

  @override
  String get refund_directReturnConfirmButton => 'Confirmer le retour';

  @override
  String get enumCore_returnTypeNotReturnable => 'İade Yapılamaz';

  @override
  String get refund_showToDrawerTooltip => 'Afficher les retours en tiroir';

  @override
  String get refund_showToReturnBoxTooltip => 'Afficher les retours en boîte de retour';

  @override
  String get common_noPatientSelectedEmptyTitle => 'Aucun patient sélectionné';

  @override
  String get intake_selectionEmptyDescription =>
      'Le retrait des médicaments s\'effectue par patient. Lorsque vous sélectionnez un patient dans la liste de gauche, les médicaments prescrits à ce patient et disponibles au retrait s\'affichent ici.';

  @override
  String get dailyWorklist_selectionEmptyDescription =>
      'Lorsque vous sélectionnez un patient dans la liste de gauche, les administrations prévues aujourd\'hui pour ce patient s\'affichent ici.';

  @override
  String get prescriptionReview_selectionEmptyDescription =>
      'Lorsque vous sélectionnez un patient dans la liste de gauche, les prescriptions de ce patient s\'affichent ici pour examen.';

  @override
  String get rxReview_rangeAll => 'Tout';

  @override
  String get rxReview_rangeToday => 'Aujourd\'hui';

  @override
  String get rxReview_rangeLast3 => '3 derniers jours';

  @override
  String get rxReview_rangeLast7 => '7 derniers jours';

  @override
  String get rxReview_statusAll => 'Tout';

  @override
  String get rxReview_statusPending => 'En attente';

  @override
  String get rxReview_statusOverdue => 'En retard';

  @override
  String get rxReview_statusPlanned => 'Planifié';

  @override
  String get rxReview_customRange => 'Choisir les dates';

  @override
  String rxReview_dayCount(String count) {
    return '$count médicaments';
  }

  @override
  String get rxReview_filterEmptyTitle => 'Aucun élément ne correspond à ce filtre';

  @override
  String get rxReview_filterEmptyHint => 'Modifiez la période ou le statut.';

  @override
  String get refund_selectionEmptyDescription =>
      'Les retours s\'effectuent par patient. Lorsque vous sélectionnez un patient dans la liste de gauche, les médicaments administrés à ce patient et pouvant être retournés s\'affichent ici.';

  @override
  String get unappliedPrescription_selectionEmptyDescription =>
      'Lorsque vous sélectionnez un patient dans la liste de gauche, les prescriptions de ce patient non encore administrées s\'affichent ici.';

  @override
  String get wastage_selectionEmptyDescription =>
      'Les pertes et destructions s\'effectuent par patient. Lorsque vous sélectionnez un patient dans la liste de gauche, les médicaments pouvant être enregistrés en perte ou destruction pour ce patient s\'affichent ici.';

  @override
  String get refillList_selectionEmptyTitle => 'Aucune liste de remplissage sélectionnée';

  @override
  String get refillList_selectionEmptyDescription =>
      'Lorsque vous sélectionnez une liste de remplissage à gauche, les médicaments de la liste et leurs cases cibles s\'affichent ici.';

  @override
  String get enumCore_refillListItemFillStatusNotStarted => 'En attente';

  @override
  String get enumCore_refillListItemFillStatusPartial => 'Partiel';

  @override
  String get enumCore_refillListItemFillStatusCompleted => 'Terminé';

  @override
  String get refillList_column_status => 'Statut';

  @override
  String cabinExecution_queueProgress(int current, int total) {
    return 'Tiroir $current/$total';
  }

  @override
  String get cabinExecution_stopButton => 'Arrêter';

  @override
  String get cabinExecution_saveAndNextButton => 'Enregistrer et tiroir suivant';

  @override
  String get cabinExecution_saveAndFinishButton => 'Enregistrer et terminer';

  @override
  String get cabinExecution_stopConfirmTitle => 'Arrêter l\'opération ?';

  @override
  String get cabinExecution_stopConfirmMessage =>
      'Les tiroirs enregistrés sont conservés ; les saisies non enregistrées de ce tiroir seront perdues.';

  @override
  String get cabinExecution_stopConfirmYes => 'Arrêter';

  @override
  String get cabinExecution_errorTitle => 'Enregistrement impossible';

  @override
  String cabinExecution_subtitleOpen(String cabin, String drawer) {
    return '$cabin · $drawer ouvert';
  }

  @override
  String get cabinExecution_locationTitle => 'Emplacement';

  @override
  String get cabinExecution_locationSubtitle => 'Tiroirs en file';

  @override
  String get cabinExecution_cabinActive => 'Actif';

  @override
  String get cabinExecution_cabinWaiting => 'En attente';

  @override
  String get cabinExecution_drawerDetailTitle => 'Détail du tiroir';

  @override
  String get cabinExecution_legendActive => 'Actif';

  @override
  String get cabinExecution_legendCompleted => 'Terminé';

  @override
  String get cabinExecution_legendFailed => 'Échoué';

  @override
  String get cabinExecution_legendPending => 'En attente';

  @override
  String get cabinExecution_legendNotInQueue => 'Hors file';

  @override
  String get cabinExecution_unitLabel => 'Unité';

  @override
  String cabinExecution_depthLabel(String no) {
    return 'Profondeur $no';
  }

  @override
  String cabinExecution_recordedLabel(String qty) {
    return 'enregistré $qty';
  }

  @override
  String get cabinExecution_cellsTitle => 'Cases';

  @override
  String get cabinExecution_cellHeader => 'CASE';

  @override
  String get cabinExecution_expiryHeader => 'PÉREMPTION';

  @override
  String get cabinExecution_selectExpiry => 'Choisir la péremption';

  @override
  String get cabinExecution_sharedExpiryLabel => 'Une péremption pour toutes les cases';

  @override
  String cabinExecution_expiryMissingTitle(String cells) {
    return 'Péremption requise pour $cells';
  }

  @override
  String get cabinExecution_expiryMissingMessage => 'Terminer reste désactivé tant qu\'une case saisie n\'a pas de péremption. Les dates passées ne sont pas acceptées.';

  @override
  String cabinExecution_cellOfTotal(String current, String total) {
    return 'CASE $current / $total';
  }

  @override
  String get cabinExecution_expiryLabel => 'Péremption';

  @override
  String get cabinExecution_expiryRequiredLabel => 'Péremption · obligatoire';

  @override
  String cabinExecution_difference(String value) {
    return 'Écart $value';
  }

  @override
  String get cabinExecution_upcomingLids => 'COUVERCLES SUIVANTS';

  @override
  String get cabinExecution_stageWaiting => 'ATTENTE';

  @override
  String get cabinExecution_stageAction => 'ACTION';

  @override
  String get cabinExecution_stageError => 'ERREUR';

  @override
  String get cabinExecution_confirmAndSave => 'Confirmer et enregistrer';

  @override
  String intakeCheck_failedTitle(String count) {
    return '$count article(s) n\'ont pas passé le contrôle';
  }

  @override
  String get intakeCheck_failedMessage => 'Vous pouvez poursuivre uniquement avec les articles validés.';

  @override
  String get intakeCheck_checkingMessage => 'Les articles sélectionnés sont en cours de contrôle, veuillez patienter.';

  @override
  String get intakeCheck_itemSuccess => 'Contrôle réussi';

  @override
  String get intakeCheck_itemWaiting => 'Contrôle en cours…';

  @override
  String intakeCheck_continueCount(String count) {
    return 'Continuer ($count)';
  }

  @override
  String get mobileCabin_title => 'Cabine mobile';

  @override
  String mobileCabin_drawerCount(String count) {
    return '$count tiroirs';
  }

  @override
  String mobileCabin_drawerCode(String no) {
    return 'T$no';
  }

  @override
  String mobileCabin_cellCount(String count) {
    return '$count cases';
  }

  @override
  String get mobileCabin_drawerFaulty => 'En panne';

  @override
  String get mobileCabin_drawerMaintenance => 'Maintenance';

  @override
  String mobileCabin_cellsTitle(String drawer) {
    return '$drawer · cases';
  }

  @override
  String get mobileCabin_cellsTitlePlain => 'Cases';

  @override
  String get mobileCabin_cellsSubtitle => 'Touchez une case ou choisissez un patient à droite';

  @override
  String mobileCabin_cellCode(String no) {
    return 'C$no';
  }

  @override
  String get mobileCabin_cellUnassigned => 'Aucun patient';

  @override
  String get mobileCabin_cellUnassignedHint => 'Attribuez depuis l\'écran d\'affectation';

  @override
  String mobileCabin_drawerFooter(String drawer) {
    return 'TIROIR $drawer · VUE DE DESSUS · AVANT EN BAS';
  }

  @override
  String get mobileCabin_pickPatientTitle => 'Choisissez un patient';

  @override
  String get mobileCabin_pickPatientSubtitle => 'La case du patient est sélectionnée automatiquement';

  @override
  String get mobileCabin_changePatient => 'Changer de patient';

  @override
  String get rxCard_noRfid => 'Sans RFID';

  @override
  String mobileCabin_selectedSummary(String count) {
    return '$count article(s) sélectionné(s)';
  }

  @override
  String get mobileCabin_selectHint => 'Sélectionnez des médicaments pour commencer';

  @override
  String get mobileOp_stepPreScan => 'Pré-scan';

  @override
  String get mobileOp_stepDrawerOpen => 'Tiroir ouvert';

  @override
  String get mobileOp_stepCloseScan => 'Scan de fermeture';

  @override
  String get mobileOp_stepSave => 'Enregistrement';

  @override
  String get operationBanner_blocking => 'Bloquant';

  @override
  String get operationBanner_nonBlocking => 'Non bloquant';

  @override
  String get bedAssign_title => 'Attribuer un lit à la case';

  @override
  String get bedAssign_assigned => 'Attribué';

  @override
  String get bedAssign_unassigned => 'Non attribué';

  @override
  String get bedAssign_stepService => '1 · SERVICE';

  @override
  String get bedAssign_stepRoom => '2 · CHAMBRE';

  @override
  String get bedAssign_stepBed => '3 · LIT';

  @override
  String get bedAssign_infoTitle => 'Le patient du lit est lié à la case';

  @override
  String get bedAssign_infoMessage => 'À la sortie du patient la case se libère ; un nouveau patient dans le même lit la reprend.';

  @override
  String get bedAssign_empty => 'Liste vide';

  @override
  String get bedAssign_successMoved => 'Case déplacée vers le nouveau lit.';

  @override
  String mobileFault_drawerTitle(String no, String cells) {
    return 'Tiroir $no · $cells cases';
  }

  @override
  String witnessDialog_message(String medicine) {
    return '$medicine nécessite l\'approbation d\'un second utilisateur. Le témoin doit être différent de l\'opérateur.';
  }

  @override
  String get witnessDialog_messageGeneric => 'Cette opération nécessite l\'approbation d\'un second utilisateur. Le témoin doit être différent de l\'opérateur.';

  @override
  String get witnessDialog_sessionHint => 'Le témoin est aussi attribué aux autres articles qui en nécessitent un dans cette session.';

  @override
  String get witnessDialog_confirmWitness => 'Confirmer le témoin';

  @override
  String get intakeOverdue_title => 'Prise de médicament en retard';

  @override
  String get intakeOverdue_message => 'Choisissez un motif pour chaque médicament ou un motif commun.';

  @override
  String get intakeOverdue_sameToggle => 'Un motif pour tous les médicaments';

  @override
  String intakeOverdue_allMedicines(String count) {
    return 'Tous les médicaments ($count)';
  }

  @override
  String get intakeOverdue_newReason => '+ Nouveau motif';

  @override
  String get intakeOverdue_pickReason => 'Choisissez un motif';

  @override
  String get intakeOverdue_continue => 'Continuer';

  @override
  String get drawerDetail_frontSide => 'AVANT · CÔTÉ UTILISATEUR';

  @override
  String get drawerDetail_open => 'OUVERT';

  @override
  String get drawerDetail_serumEyebrow => 'ARMOIRE À SÉRUM';

  @override
  String drawerDetail_shelf(String no) {
    return 'Étagère $no';
  }

  @override
  String get drawerDetail_lockedShelf => 'Étagère verrouillée';

  @override
  String get drawerDetail_openShelf => 'Étagère ouverte';

  @override
  String get drawerDetail_takeGive => 'Prendre-Donner';

  @override
  String drawerDetail_trayLabel(String no) {
    return 'P-$no';
  }

  @override
  String get drawerDetail_legendOpenLid => 'Couvercle ouvert';

  @override
  String get drawerDetail_legendDone => 'Terminé';

  @override
  String get drawerDetail_legendQueued => 'En attente';

  @override
  String get drawerDetail_kubikInfo => 'Les couvercles s\'ouvrent un par un. Une case sans saisie est passée sans enregistrement.';

  @override
  String get drawerDetail_serumInfo => 'Un seul plateau s\'ouvre à la fois. Repoussez-le pour passer au suivant.';

  @override
  String drawerDetail_unitCode(String no) {
    return 'C$no';
  }

  @override
  String drawerDetail_drawerCode(String no) {
    return 'T$no';
  }

  @override
  String get cabinExecution_drawerTargets => 'CIBLES DE CE TIROIR';

  @override
  String get cabinExecution_targetProcessing => 'En cours';

  @override
  String get cabinExecution_targetDone => 'Terminé';

  @override
  String get cabinExecution_targetQueued => 'En attente';

  @override
  String get mobileWaste_listTitle => 'Médicaments pouvant être perdus / détruits';

  @override
  String get mobileWaste_listSubtitle => 'La quantité restante de la dose appliquée est perdue ou détruite';

  @override
  String get mobileRefund_listTitle => 'Médicaments remboursables';

  @override
  String get mobileRefund_listSubtitle => 'Les médicaments pris mais non appliqués sont retournés';

  @override
  String get mobileStock_cellsSubtitle => 'À titre informatif';

  @override
  String get mobileStock_allCabin => 'Toute la cabine';

  @override
  String get mobileStock_searchHint => 'Patient ou médicament';

  @override
  String mobileStock_medicineCount(String count) {
    return '$count méd.';
  }

  @override
  String mobileStock_tagCount(String count) {
    return '$count étiquettes';
  }

  @override
  String mobileStock_summary(String scope, String patients, String items) {
    return '$scope · $patients patients · $items articles';
  }

  @override
  String mobileStock_summaryNoRfid(String count) {
    return ' · $count articles non vérifiables par RFID';
  }

  @override
  String get census_extraStockDialogMessage => 'Saisissez le médicament trouvé en surplus pendant l\'inventaire et sa quantité.';

  @override
  String get census_extraStockAmountLabel => 'Quantité en surplus';

  @override
  String get census_extraStockAddToList => 'Ajouter à la liste';

  @override
  String get census_extraStockFailureNote => 'Une erreur de signalement n\'arrête pas l\'opération.';

  @override
  String get excessStock_runTitle => 'Résolution des incohérences';

  @override
  String get excessStock_drawerOpenSubtitle => 'La cabine est scannée à la fermeture.';

  @override
  String get excessStock_resolvedCount => 'Résolu';

  @override
  String get cabinExecution_takeGive_title => 'Vérification Prendre-Rendre';

  @override
  String cabinExecution_takeGive_instruction(int expected) {
    return 'Saisissez $expected pcs avec les boutons Prendre-Rendre de l’armoire.';
  }

  @override
  String get cabinExecution_takeGive_matched => 'La valeur correspond, vous pouvez terminer l’étape.';

  @override
  String get cabinExecution_takeGive_staleValue =>
      'La valeur précédente est affichée — saisissez à nouveau la quantité avec les boutons.';

  @override
  String get cabinExecution_takeGive_reading => 'Lecture de la valeur Prendre-Rendre…';

  @override
  String get cabinExecution_takeGive_mismatchError =>
      'La valeur Prendre-Rendre ne correspond pas à la quantité attendue. Rien n’a été enregistré ; le plateau est de nouveau déverrouillé.';

  @override
  String cabinExecution_takeGive_wrongValue(int expected) {
    return 'La quantité saisie ne correspond pas aux $expected pcs attendues.';
  }

  @override
  String cabinExecution_takeGive_enterBeforePush(int expected) {
    return 'Saisissez la quantité prise avec les boutons Prendre-Rendre avant de remettre le plateau en place (prévu : $expected pcs).';
  }

  @override
  String get cabinExecution_takeGive_continueButton => 'Continuer';

  @override
  String cabinExecution_takeGive_retryWrong(int entered, int expected) {
    return 'La quantité saisie ($entered) était différente, le plateau a été rouvert. Tirez le plateau et saisissez exactement $expected pcs avec les boutons Prendre-Rendre.';
  }

  @override
  String cabinExecution_takeGive_retryZero(int expected) {
    return 'Le plateau a été remis en place avec 0 et a été rouvert. Si vous n’avez rien pris ni rendu, appuyez sur Continuer ; sinon tirez le plateau et saisissez $expected pcs.';
  }

  @override
  String get cabinExecution_errorSkipButton => 'Passer au tiroir suivant';

  @override
  String get cabinExecution_errorAbortButton => 'Terminer l\'opération';

  @override
  String cabinEntryCard_cellBadge(String label) {
    return 'CASE $label';
  }

  @override
  String cabinEntryCard_cellPosition(int current, int total) {
    return 'Case $current/$total';
  }

  @override
  String get cabinEntryCard_miadTitle => 'Date de péremption';

  @override
  String get cabinEntryTable_miadPlaceholder => 'Choisir une date';

  @override
  String get cabinEntryCard_miadRequired => 'La date de péremption est obligatoire lorsqu\'une quantité est saisie';

  @override
  String get refillList_panelTitle => 'Listes de remplissage';

  @override
  String get refillList_panelSubtitle => 'Listes préparées par la pharmacie';

  @override
  String get refillList_assignedToLabel => 'Rempli par';

  @override
  String get refillList_dateLabel => 'Date';

  @override
  String get refillList_targetInfoHint => 'La quantité cible est indicative';

  @override
  String get refillList_tab_waiting => 'En attente';

  @override
  String get refillList_tab_completed => 'Terminées';

  @override
  String get refillList_tab_cancelled => 'Annulées';

  @override
  String refillList_listTitle(int id) {
    return 'Liste de remplissage n°$id';
  }

  @override
  String get cabinExecution_recordedQuantity => 'Quantité enregistrée';

  @override
  String common_quantityPieces(String count) {
    return '$count unités';
  }

  @override
  String common_quantityWithMeasure(String count, String dose, String unit) {
    return '$count unités  × $dose $unit';
  }

  @override
  String common_quantityRatioPieces(String current, String max) {
    return '$current/$max unités';
  }

  @override
  String common_quantityRatioWithMeasure(String current, String max, String dose, String unit) {
    return '$current/$max unités  × $dose $unit';
  }

  @override
  String get cabinEntry_takeLabel => 'À prélever';

  @override
  String get cabinEntry_blindCountHint => 'Comptez les unités dans la case et saisissez la quantité';

  @override
  String get tableCore_stationTransactionDateColumn => 'Date de transaction';

  @override
  String get tableCore_stationTransactionCabinColumn => 'Armoire';

  @override
  String get tableCore_stationTransactionTypeColumn => 'Opération';

  @override
  String get tableCore_stationTransactionCodeColumn => 'Code';

  @override
  String get tableCore_stationTransactionBarcodeColumn => 'Code-barres';

  @override
  String get tableCore_stationTransactionMaterialColumn => 'Matériel';

  @override
  String get tableCore_stationTransactionQuantityColumn => 'Quantité';

  @override
  String get tableCore_stationTransactionOrderColumn => 'Ordre';

  @override
  String get tableCore_stationTransactionCompartmentColumn => 'Compartiment';

  @override
  String get tableCore_stationTransactionPatientColumn => 'Patient';

  @override
  String get tableCore_stationTransactionProtocolCodeColumn => 'N° de protocole';

  @override
  String get tableCore_stationTransactionPerformedByColumn => 'Effectué par';

  @override
  String get tableCore_stationTransactionWitnessColumn => 'Témoin';

  @override
  String get tableCore_unorderedLoadedMaterialStationColumn => 'Station';

  @override
  String get tableCore_unorderedLoadedMaterialBarcodeColumn => 'Code-barres';

  @override
  String get tableCore_unorderedLoadedMaterialMaterialColumn => 'Article';

  @override
  String get tableCore_unorderedLoadedMaterialQuantityColumn => 'Quantité';

  @override
  String get tableCore_orderedNotLoadedMaterialStationColumn => 'Station';

  @override
  String get tableCore_orderedNotLoadedMaterialServiceColumn => 'Service';

  @override
  String get tableCore_orderedNotLoadedMaterialBarcodeColumn => 'Code-barres';

  @override
  String get tableCore_orderedNotLoadedMaterialMaterialColumn => 'Article';

  @override
  String get tableCore_orderedNotLoadedMaterialDateColumn => 'Date';

  @override
  String get tableCore_orderedNotLoadedMaterialProtocolColumn => 'Protocole';

  @override
  String get tableCore_orderedNotLoadedMaterialQuantityColumn => 'Quantité';

  @override
  String get tableCore_orderedNotLoadedMaterialPatientColumn => 'Nom et prénom';

  @override
  String get tableCore_orderedLoadedMaterialStationColumn => 'Station';

  @override
  String get tableCore_orderedLoadedMaterialCabinColumn => 'Armoire';

  @override
  String get tableCore_orderedLoadedMaterialServiceColumn => 'Service';

  @override
  String get tableCore_orderedLoadedMaterialBarcodeColumn => 'Code-barres';

  @override
  String get tableCore_orderedLoadedMaterialMaterialColumn => 'Article';

  @override
  String get tableCore_stationEmptyCompartmentStationColumn => 'Station';

  @override
  String get tableCore_stationEmptyCompartmentCabinColumn => 'Armoire';

  @override
  String get tableCore_stationEmptyCompartmentDrawerColumn => 'Tiroir';

  @override
  String get tableCore_stationEmptyCompartmentEmptyColumn => 'Vide';

  @override
  String get tableCore_stationEmptyCompartmentOccupiedColumn => 'Occupé';

  @override
  String get tableCore_stationEmptyCompartmentDetailLocationColumn => 'Emplacement';

  @override
  String get tableCore_stationEmptyCompartmentDetailCompartmentCountColumn => 'Nombre d\'emplacements';

  @override
  String get tableCore_stationEmptyCompartmentDetailStepCountColumn => 'Nombre de niveaux';

  @override
  String get report_stationEmptyCompartment_detailTooltip => 'Voir les emplacements vides';

  @override
  String get report_stationEmptyCompartment_detailDialogTitle => 'Détail des emplacements vides';

  @override
  String get report_stationEmptyCompartment_detailsSectionTitle => 'Emplacements vides';

  @override
  String get report_stationEmptyCompartment_detailsLoadError =>
      'Impossible de charger le détail des emplacements vides.';

  @override
  String get report_stationEmptyCompartment_detailsEmpty => 'Aucun emplacement vide dans ce tiroir.';

  @override
  String get tableCore_inertMaterialStationColumn => 'Station';

  @override
  String get tableCore_inertMaterialBarcodeColumn => 'Code-barres';

  @override
  String get tableCore_inertMaterialMaterialColumn => 'Article';

  @override
  String get tableCore_inertMaterialQuantityColumn => 'Quantité';

  @override
  String get tableCore_authorizationBreakdownDateColumn => 'Date';

  @override
  String get tableCore_authorizationBreakdownPatientColumn => 'Patient';

  @override
  String get tableCore_authorizationBreakdownMaterialColumn => 'Article';

  @override
  String get tableCore_authorizationBreakdownQuantityColumn => 'Quantité';

  @override
  String get tableCore_authorizationBreakdownTypeColumn => 'Type de dérogation';

  @override
  String get tableCore_authorizationBreakdownUserColumn => 'Utilisateur';

  @override
  String get tableCore_authorizationBreakdownStationColumn => 'Station';

  @override
  String get report_authorizationBreakdown_orderlessType => 'Prise sans ordonnance';

  @override
  String get report_authorizationBreakdown_freeAccessType => 'Accès libre';

  @override
  String get report_stationTransaction_detailDialogTitle => 'Détail de l\'opération';

  @override
  String get report_stationTransaction_detailTooltip => 'Voir le détail';

  @override
  String get report_stationTransaction_stepsSectionTitle => 'Détail des emplacements';

  @override
  String report_stationTransaction_stepsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Opération sur $count emplacements',
      one: 'Opération sur $count emplacement',
    );
    return '$_temp0';
  }

  @override
  String get report_stationTransaction_stepsLoadError => 'Impossible de charger le détail des emplacements.';

  @override
  String get report_stationTransaction_stepsEmpty => 'Aucun détail d\'emplacement pour cette opération.';

  @override
  String get enumCore_stationTransactionTypeRefill => 'Remplissage';

  @override
  String get enumCore_stationTransactionTypeStockOut => 'Sortie de stock';

  @override
  String get enumCore_stationTransactionTypeRefund => 'Retour';

  @override
  String get enumCore_stationTransactionTypeCountExcess => 'Excédent d\'inventaire';

  @override
  String get enumCore_stationTransactionTypeCountShortage => 'Manque d\'inventaire';

  @override
  String get enumCore_stationTransactionTypeCountConsistent => 'Inventaire conforme';

  @override
  String get enumCore_stationTransactionTypeMaterialPurchasing => 'Prélèvement';

  @override
  String get enumCore_stationTransactionTypeRefundInward => 'Retour entrant';

  @override
  String get enumCore_stationTransactionTypeWastage => 'Perte';

  @override
  String get enumCore_stationTransactionTypeUnloading => 'Déchargement';

  @override
  String get enumCore_stationTransactionTypeDestruction => 'Destruction';

  @override
  String get masterDrawer_error_lidDrawerNotOpen =>
      'Le couvercle cubique n\'a pas pu s\'ouvrir car le tiroir n\'est pas complètement ouvert. Tirez le tiroir jusqu\'au bout.';

  @override
  String get masterDrawer_error_lidNotOpened =>
      'Le couvercle cubique ne s\'est pas ouvert. Essayez de l\'ouvrir à la main.';

  @override
  String get masterDrawer_error_lidSensorLost =>
      'L\'état du couvercle cubique ne peut pas être lu. Assurez-vous que le couvercle est fermé.';

  @override
  String get masterDrawer_lid_waitingCloseTitle => 'Fermez le couvercle';

  @override
  String get masterDrawer_lid_waitingCloseSubtitle =>
      'Une fois le couvercle fermé, l\'étape est terminée et la case suivante s\'ouvre.';

  @override
  String get masterDrawer_lid_failedTitle => 'L\'opération du couvercle n\'a pas pu être terminée';

  @override
  String get masterDrawer_lid_retryButton => 'Réessayer';

  @override
  String get masterDrawer_lid_skipButton => 'Ignorer cette case';

  @override
  String get masterDrawer_lid_acknowledgeClosedButton => 'J\'ai fermé le couvercle';

  @override
  String get masterDrawer_lid_sensorLostHint => 'Si la connexion revient, l\'opération reprendra automatiquement.';

  @override
  String get qrScan_dialogTitle => 'Scanner le code QR';

  @override
  String qrScan_subtitleSingle(String operation) {
    return '$operation · Vérifiez le code QR du médicament';
  }

  @override
  String qrScan_subtitleMulti(String operation) {
    return '$operation · Scannez chaque boîte séparément';
  }

  @override
  String get qrScan_operationIntake => 'Prise de médicament';

  @override
  String get qrScan_operationUnscanned => 'Codes QR non scannés';

  @override
  String get unscannedQr_scopeMine => 'Mes prises';

  @override
  String get unscannedQr_scopeStation => 'Toute la station';

  @override
  String get unscannedQr_searchHint => 'Médicament ou patient';

  @override
  String unscannedQr_selectionLabel(String items, String codes) {
    return '$items lignes sélectionnées · $codes codes à scanner';
  }

  @override
  String get unscannedQr_scanSelected => 'Scanner la sélection';

  @override
  String get unscannedQr_header_medicine => 'Médicament';

  @override
  String get unscannedQr_header_patient => 'Patient';

  @override
  String get unscannedQr_header_intake => 'Prise';

  @override
  String get unscannedQr_header_missing => 'Manquants';

  @override
  String get unscannedQr_scan => 'Scanner';

  @override
  String get redirectedOrders_tabPending => 'En attente';

  @override
  String get redirectedOrders_tabAll => 'Tous';

  @override
  String get redirectedOrders_searchHint => 'Patient ou médicament';

  @override
  String get redirectedOrders_header_date => 'Date';

  @override
  String get redirectedOrders_header_status => 'Statut';

  @override
  String get redirectedOrders_statusPending => 'En attente';

  @override
  String get redirectedOrders_statusCancelling => 'Annulation…';

  @override
  String get redirectedOrders_statusCancelled => 'Annulé';

  @override
  String get redirectedOrders_statusReceived => 'Reçu';

  @override
  String get redirectedOrders_cancelAction => 'Annuler';

  @override
  String get redirectedOrders_cancelTitle => 'Annuler la redirection ?';

  @override
  String redirectedOrders_cancelMessage(String patient, String drug, String station) {
    return 'La redirection de $drug pour $patient sera annulée. L\'ordre redevient disponible ici et quitte la liste de $station.';
  }

  @override
  String get redirectedOrders_cancelConfirm => 'Annuler la redirection';

  @override
  String get redirectedOrders_emptyTitle => 'Aucun ordre redirigé';

  @override
  String get stationInventory_searchHint => 'Médicament, code-barres ou armoire';

  @override
  String get stationInventory_header_medicine => 'Médicament';

  @override
  String get stationInventory_header_cabin => 'Armoire';

  @override
  String get stationInventory_header_location => 'Emplacement';

  @override
  String get stationInventory_header_quantity => 'Quantité';

  @override
  String get stationInventory_emptyTitle => 'Aucune affectation à cette station';

  @override
  String get qrScan_closeTooltip => 'Fermer';

  @override
  String get qrScan_scannedCounterLabel => 'Scannés';

  @override
  String qrScan_boxCountSuffix(int total) {
    return ' / $total boîtes';
  }

  @override
  String qrScan_progressSemantics(int scanned, int total) {
    return '$scanned boîtes scannées sur $total';
  }

  @override
  String get qrScan_scanPromptTitle => 'Présentez le code QR de la boîte au lecteur';

  @override
  String get qrScan_scanPromptBody =>
      'Scannez le code QR de chaque boîte séparément. Le code apparaîtra ci-dessous une fois lu.';

  @override
  String get qrScan_readerReady => 'Lecteur prêt';

  @override
  String get qrScan_readerReadyShort => 'Prêt';

  @override
  String qrScan_multiPromptTitle(int index) {
    return 'Scannez le code QR de la boîte $index';
  }

  @override
  String get qrScan_multiPromptBody => 'Chaque boîte a un code QR unique ; ne scannez pas deux fois la même boîte.';

  @override
  String get qrScan_scannedCodeLabel => 'Code QR scanné';

  @override
  String get qrScan_scannedCodesLabel => 'Codes QR scannés';

  @override
  String get qrScan_waitingPlaceholder => 'En attente du code QR…';

  @override
  String get qrScan_successTitle => 'Code QR vérifié';

  @override
  String get qrScan_successBody =>
      'La boîte scannée correspond à ce médicament. Vérifiez les informations et confirmez.';

  @override
  String get qrScan_allScannedTitle => 'Tous les codes QR ont été scannés';

  @override
  String qrScan_allScannedBody(int count) {
    return 'Les codes QR de $count boîtes ont été vérifiés. Vérifiez la liste et confirmez.';
  }

  @override
  String get qrScan_gtinLabel => 'GTIN / Code-barres';

  @override
  String get qrScan_serialLabel => 'N° de série';

  @override
  String get qrScan_expiryLabel => 'Péremption';

  @override
  String get qrScan_lotLabel => 'N° de lot';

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
    return 'Boîte $index';
  }

  @override
  String get qrScan_duplicateRowNote => 'Scanné à nouveau';

  @override
  String qrScan_removeCodeTooltip(int index) {
    return 'Retirer le code QR de la boîte $index';
  }

  @override
  String get qrScan_mismatchTitle => 'Le code QR ne correspond pas à ce médicament';

  @override
  String get qrScan_mismatchBody =>
      'La boîte scannée appartient à un autre produit. Scannez le code QR du bon médicament.';

  @override
  String get qrScan_expectedLabel => 'Attendu';

  @override
  String get qrScan_duplicateTitle => 'Ce code QR a déjà été scanné';

  @override
  String qrScan_duplicateBody(String serial, int index, int next) {
    return 'Le n° de série $serial figure déjà comme boîte $index. Scannez une autre boîte pour la boîte $next.';
  }

  @override
  String get qrScan_unreadableTitle => 'Le code QR n\'a pas pu être lu';

  @override
  String get qrScan_unreadableBody =>
      'Le code scanné n\'est pas un code QR de médicament valide. Scannez à nouveau le code QR de la boîte.';

  @override
  String qrScan_errorCode(String code) {
    return 'Code d\'erreur : $code';
  }

  @override
  String get qrScan_submitErrorTitle => 'Les codes QR n\'ont pas pu être envoyés';

  @override
  String get qrScan_resubmitButton => 'Renvoyer';

  @override
  String get qrScan_manualEntryButton => 'Saisir manuellement';

  @override
  String get qrScan_scannerEntryButton => 'Revenir au lecteur';

  @override
  String get qrScan_manualEntryHint => 'Saisissez le code QR';

  @override
  String get qrScan_manualEntryAddButton => 'Ajouter';

  @override
  String get qrScan_rescanButton => 'Rescanner';

  @override
  String get qrScan_retryScanButton => 'Scanner à nouveau';

  @override
  String get qrScan_cancelButton => 'Annuler';

  @override
  String get qrScan_confirmButton => 'Confirmer';

  @override
  String qrScan_confirmProgress(String label, int scanned, int total) {
    return '$label ($scanned/$total)';
  }

  @override
  String get dashboard_navigationLockedWarning =>
      'Une opération de cabine est en cours. Terminez-la ou arrêtez-la d\'abord.';

  @override
  String common_unitWithMeasure(String dose, String unit) {
    return 'Unité   × $dose $unit';
  }

  @override
  String get intake_hint_overdueNotPermitted => 'Aucune autorisation pour les médicaments en retard';

  @override
  String get intake_overdue_dialogTitle => 'Prise de médicaments en retard';

  @override
  String intake_overdue_dialogSubtitle(int count) {
    return 'L\'heure d\'administration de $count médicaments sélectionnés est dépassée. Un motif doit être saisi pour chacun afin de continuer.';
  }

  @override
  String get intake_overdue_authorizedBadge => 'AUTORISÉ';

  @override
  String get intake_overdue_modeLabel => 'Méthode de saisie';

  @override
  String get intake_overdue_modeSame => 'Même motif pour tous';

  @override
  String get intake_overdue_modeEach => 'Motif par médicament';

  @override
  String intake_overdue_itemsLabel(int count) {
    return 'Médicaments à prendre ($count)';
  }

  @override
  String get intake_overdue_statusShared => 'Commun :';

  @override
  String get intake_overdue_statusEntered => 'Saisi :';

  @override
  String get intake_overdue_statusPending => 'Motif en attente';

  @override
  String get intake_overdue_tapToCustomizeHint => 'Touchez un médicament pour saisir un motif différent.';

  @override
  String get intake_overdue_sharedEditorTitle => 'Motif commun pour tous les médicaments';

  @override
  String intake_overdue_sharedEditorSubtitle(int count) {
    return 'Le motif choisi s\'applique aux $count médicaments.';
  }

  @override
  String intake_overdue_scheduledAt(String time) {
    return 'Prévu : $time';
  }

  @override
  String intake_overdue_overdueBy(int hours, int minutes) {
    return '$hours h $minutes min de retard';
  }

  @override
  String get intake_overdue_applyToRemaining => 'Appliquer aux autres';

  @override
  String get intake_overdue_presetsLabel => 'Motifs prédéfinis';

  @override
  String get intake_overdue_presetsEmpty => 'Aucun motif prédéfini pour le moment.';

  @override
  String get intake_overdue_newBadge => 'NOUVEAU';

  @override
  String get intake_overdue_orWriteNew => 'ou saisissez un nouveau motif';

  @override
  String get intake_overdue_descriptionLabel => 'Motif';

  @override
  String get intake_overdue_descriptionPlaceholder => 'Ex. : Patient en examen, administré à son retour…';

  @override
  String get intake_overdue_hintPresetSelected =>
      'Un motif prédéfini est sélectionné. La saisie annulera la sélection.';

  @override
  String intake_overdue_hintMinLength(int min) {
    return 'Saisissez au moins $min caractères.';
  }

  @override
  String get intake_overdue_hintAlreadyPreset => 'Ce motif figure déjà dans la liste prédéfinie.';

  @override
  String get intake_overdue_hintCanSave => 'Si vous l\'utilisez souvent, ajoutez-le aux motifs prédéfinis.';

  @override
  String intake_overdue_hintDefault(int min) {
    return 'Choisissez dans la liste ou saisissez un motif d\'au moins $min caractères.';
  }

  @override
  String get intake_overdue_addPreset => 'Ajouter aux prédéfinis';

  @override
  String intake_overdue_progress(int done, int total) {
    return 'Motif saisi pour $done / $total médicaments';
  }

  @override
  String get intake_overdue_progressComplete => 'Motifs saisis pour tous les médicaments';

  @override
  String get intake_overdue_auditNote => 'Les motifs sont enregistrés avec l\'utilisateur et l\'heure.';

  @override
  String get intake_overdue_cancelButton => 'Annuler';

  @override
  String get intake_overdue_confirmButton => 'Confirmer et continuer';

  @override
  String get intake_overdue_descriptionRequiredError => 'Un motif est requis pour les médicaments en retard.';

  @override
  String get cabinOperation_noEntryInstruction =>
      'Placez les articles dans le compartiment indiqué, puis appuyez sur Terminer ou fermez le tiroir.';

  @override
  String get refund_action_start => 'Démarrer le retour';

  @override
  String get refund_listTitle => 'Lignes retournables';

  @override
  String get refund_listHint => 'Les lignes sans matériel se retournent une par une sur la carte';

  @override
  String get refund_footerDrawerHint => 'les tiroirs s\'ouvriront';

  @override
  String get refund_hint_notRefundable => 'Cette ligne ne peut pas être retournée';

  @override
  String get refund_action_starting => 'Démarrage...';

  @override
  String refund_error_drawerNotResolved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tiroir introuvable pour $count articles',
      one: 'Tiroir introuvable pour $count article',
    );
    return '$_temp0 ; le retour n\'a pas été démarré.';
  }

  @override
  String get enumCore_cabinOpModeRefund => 'Retour';

  @override
  String get refund_qr_confirmButton => 'Passer au retour';

  @override
  String refund_qr_progressChip(int current, int total) {
    return 'Médicament $current/$total';
  }

  @override
  String refund_qr_notFromIntake(String serial) {
    return 'La boîte portant le numéro de série $serial n\'a pas été scannée lors de la prise de ce médicament. Supprimez la ligne et scannez la bonne boîte.';
  }

  @override
  String refund_qr_insufficientIntakeCodes(String medicine, int required, int available) {
    return '$medicine : $required boîtes à retourner, mais seulement $available scannées lors de la prise. Réduisez la quantité retournée.';
  }

  @override
  String get qrScan_operationRefund => 'Retour de médicament';

  @override
  String get movement_range_todaySegment => 'Aujourd\'hui';

  @override
  String get movement_range_last7DaysSegment => '7 derniers jours';

  @override
  String get movement_range_last30DaysSegment => '30 derniers jours';

  @override
  String get movement_range_customSegment => 'Personnalisé';

  @override
  String get movement_refreshTooltip => 'Actualiser';

  @override
  String get movement_filter_clearButton => 'Effacer les filtres';

  @override
  String get movement_kpi_totalLabel => 'Total des mouvements';

  @override
  String get movement_chart_timelineTitle => 'Mouvements dans le temps';

  @override
  String get movement_chart_typeDistributionTitle => 'Répartition par type';

  @override
  String get movement_chart_topMaterialsTitle => 'Matériels les plus mouvementés';

  @override
  String get movement_chart_cabinDistributionTitle => 'Mouvements par cabine';

  @override
  String movement_chart_tooltipTotal(int count) {
    return 'Total : $count';
  }

  @override
  String movement_chart_movementCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mouvements',
      one: '$count mouvement',
    );
    return '$_temp0';
  }

  @override
  String get movement_emptyTitle => 'Aucun mouvement trouvé';

  @override
  String get movement_emptyDescription => 'Aucun mouvement de stock pour la période et les filtres sélectionnés.';

  @override
  String movement_truncatedWarning(int count) {
    return 'Affichage des $count premiers enregistrements. Réduisez la période pour des résultats complets.';
  }

  @override
  String get movement_loadErrorMessage => 'Impossible de charger les mouvements de stock.';

  @override
  String get movement_group_all => 'Tous';

  @override
  String get movement_group_refill => 'Remplissage';

  @override
  String get movement_group_intake => 'Prélèvement';

  @override
  String get movement_group_refund => 'Retour';

  @override
  String get movement_group_waste => 'Perte / Destruction';

  @override
  String get movement_header_date => 'DATE';

  @override
  String get movement_header_type => 'OPÉRATION';

  @override
  String get movement_header_material => 'MÉDICAMENT';

  @override
  String get movement_header_location => 'EMPLACEMENT';

  @override
  String get movement_header_quantity => 'QUANTITÉ';

  @override
  String get movement_header_patient => 'PATIENT';

  @override
  String get movement_header_user => 'UTILISATEUR';

  @override
  String movement_stat_quantity(String quantity) {
    return '$quantity unités';
  }

  @override
  String movement_stat_patients(String count) {
    return '$count patients';
  }

  @override
  String get movement_chart_dailyTitle => 'Mouvements quotidiens (nombre)';

  @override
  String get movement_cabinFilterTitle => 'ARMOIRES';

  @override
  String get movement_searchHint => 'Rechercher médicament, patient ou code-barres';

  @override
  String get stationStock_drugColumn => 'Médicament';

  @override
  String get stationStock_levelColumn => 'Niveau';

  @override
  String get stationStock_levelCritical => 'Critique';

  @override
  String get stationStock_levelLow => 'Bas';

  @override
  String get stationStock_levelNormal => 'Normal';

  @override
  String get stationStock_summaryAssignedCells => 'Cases attribuées';

  @override
  String stationStock_summaryEmptyCells(String count) {
    return '$count cases vides';
  }

  @override
  String get stationStock_stockColumn => 'Stock';

  @override
  String get stationStock_fillRateColumn => 'Taux de remplissage';

  @override
  String get stationStock_minColumn => 'Min';

  @override
  String get stationStock_criticalColumn => 'Critique';

  @override
  String get stationStock_maxColumn => 'Max';

  @override
  String get stationStock_locationColumn => 'Compartiment';

  @override
  String get stationStock_patientColumn => 'Patient';

  @override
  String get stationStock_protocolNoColumn => 'N° de protocole';

  @override
  String get stationStock_bedColumn => 'Chambre / Lit';

  @override
  String get stationStock_serviceColumn => 'Service';

  @override
  String get stationStock_medicinesColumn => 'Médicaments';

  @override
  String stationStock_mobileCellLabel(int drawer, int row, int column) {
    return 'T$drawer · R$row · C$column';
  }

  @override
  String get cabinDesign_load_stationNotFoundError => 'Impossible de récupérer les informations de la station.';

  @override
  String get cabinDesign_load_noCabinsError => 'Aucune cabine n\'est définie pour cette station.';

  @override
  String get cabinDesign_load_cabinIdMissingError => 'La cabine sélectionnée n\'a pas d\'identifiant.';

  @override
  String get cabinDesign_newCabin_typeLabel => 'Type de cabine';

  @override
  String get cabinDesign_cameraList_sectionTitle => 'Caméras';

  @override
  String get cabinDesign_cameraList_addCameraButton => 'Ajouter une caméra';

  @override
  String get cabinDesign_cameraList_emptyHint => 'Aucune caméra définie.';

  @override
  String cabinDesign_cameraList_cabinCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count cabines', one: '1 cabine');
    return '$_temp0';
  }

  @override
  String get cabinDesign_cameraList_disabledBadge => 'Désactivée';

  @override
  String get cabinDesign_basicSettings_cameraNone => 'Aucune caméra attribuée';

  @override
  String cabinDesign_basicSettings_cameraAssigned(String name) {
    return 'Caméra : $name';
  }

  @override
  String get cabinDesign_basicSettings_cameraOpenButton => 'Paramètres caméra';

  @override
  String get cabinDesign_camera_newTitle => 'Nouvelle caméra';

  @override
  String get cabinDesign_camera_editTitle => 'Modifier la caméra';

  @override
  String get cabinDesign_camera_nameLabel => 'Nom de la caméra';

  @override
  String get cabinDesign_camera_hostLabel => 'Adresse IP';

  @override
  String get cabinDesign_camera_portLabel => 'Port RTSP';

  @override
  String get cabinDesign_camera_usernameLabel => 'Nom d\'utilisateur';

  @override
  String get cabinDesign_camera_passwordLabel => 'Mot de passe';

  @override
  String get cabinDesign_camera_passwordKeepHint => 'Laisser vide pour conserver le mot de passe actuel';

  @override
  String get cabinDesign_camera_streamLabel => 'Flux d\'enregistrement';

  @override
  String get cabinDesign_camera_streamMain => 'Flux principal (haute qualité)';

  @override
  String get cabinDesign_camera_streamSub => 'Flux secondaire (taille réduite)';

  @override
  String get cabinDesign_camera_cabinsLabel => 'Cabines couvertes par la caméra';

  @override
  String cabinDesign_camera_cabinAssignedTo(String name) {
    return 'Attribuée à $name';
  }

  @override
  String get cabinDesign_camera_enabledLabel => 'Enregistrer les opérations';

  @override
  String get cabinDesign_camera_enabledHint => 'Désactivée, la caméra reste définie mais n\'enregistre pas.';

  @override
  String get cabinDesign_camera_testButton => 'Tester la connexion';

  @override
  String get cabinDesign_camera_testRequiredHint => 'Effectuez un test de connexion avant d\'enregistrer.';

  @override
  String get cabinDesign_camera_testStale => 'Les paramètres ont changé. Testez à nouveau avant d\'enregistrer.';

  @override
  String cabinDesign_camera_testValid(int connectMs, String mbPerMinute) {
    return 'Test réussi · connecté en $connectMs ms · ~$mbPerMinute Mo/min';
  }

  @override
  String get cabinDesign_camera_deleteButton => 'Supprimer la caméra';

  @override
  String get cabinDesign_camera_deleteConfirmTitle => 'Supprimer la caméra ?';

  @override
  String cabinDesign_camera_deleteConfirmMessage(String name) {
    return '« $name » sera supprimée et ses cabines ne seront plus enregistrées. Les enregistrements existants sont conservés.';
  }

  @override
  String get cabinDesign_camera_testDialogTitle => 'Test de la caméra';

  @override
  String get cabinDesign_camera_testInProgress => 'Connexion à la caméra et enregistrement de test…';

  @override
  String get cabinDesign_camera_testConnectLabel => 'CONNEXION';

  @override
  String get cabinDesign_camera_testBitrateLabel => 'DÉBIT';

  @override
  String get cabinDesign_camera_testStorageLabel => 'STOCKAGE';

  @override
  String cabinDesign_camera_testStorageValue(String mb) {
    return '~$mb Mo/min';
  }

  @override
  String get cabinDesign_camera_testRefreshButton => 'Actualiser l\'image';

  @override
  String get cabinDesign_camera_testRetryButton => 'Réessayer';

  @override
  String get cabinDesign_camera_testAuthFailedError => 'La caméra a refusé le nom d\'utilisateur ou le mot de passe.';

  @override
  String get cabinDesign_camera_testUnreachableError =>
      'Impossible de joindre la caméra. Vérifiez l\'adresse IP, le port et la connexion réseau.';

  @override
  String get cabinDesign_camera_testTimeoutError => 'La caméra n\'a pas répondu à temps.';

  @override
  String get cabinDesign_camera_testFfmpegMissingError =>
      'Composant d\'enregistrement (ffmpeg) introuvable sur cet appareil.';

  @override
  String get cabinDesign_camera_passwordRequiredError => 'Saisissez le mot de passe de la caméra.';

  @override
  String get cabinDesign_camera_nameRequiredError => 'Saisissez un nom de caméra.';

  @override
  String get cabinDesign_camera_invalidHostError => 'Saisissez une adresse IP valide.';

  @override
  String cabinDesign_camera_duplicateHostError(String name) {
    return 'Cette adresse est déjà utilisée par la caméra « $name ».';
  }

  @override
  String get cabinDesign_camera_invalidPortError => 'Le port doit être compris entre 1 et 65535.';

  @override
  String get cabinDesign_camera_usernameRequiredError => 'Saisissez le nom d\'utilisateur de la caméra.';

  @override
  String get cabinDesign_camera_noCabinSelectedError => 'Sélectionnez au moins une cabine.';

  @override
  String cabinDesign_camera_cabinAlreadyAssignedError(String name) {
    return 'Certaines cabines sélectionnées sont déjà attribuées à la caméra « $name ».';
  }

  @override
  String get cabinDesign_camera_saveFailedError => 'La caméra n\'a pas pu être enregistrée.';

  @override
  String cabinDesign_cameraSetup_defaultName(int index) {
    return 'Caméra $index';
  }

  @override
  String get cabinDesign_cameraSetup_cameraSection => 'Caméra';

  @override
  String get cabinDesign_cameraSetup_credentialsSection => 'Mot de passe de la caméra';

  @override
  String get cabinDesign_cameraSetup_recordingSection => 'Paramètres d\'enregistrement';

  @override
  String get cabinDesign_cameraSetup_discoveredTitle => 'Caméras sur le réseau';

  @override
  String get cabinDesign_cameraSetup_refreshTooltip => 'Rechercher à nouveau';

  @override
  String get cabinDesign_cameraSetup_searching => 'Recherche de caméras sur le réseau…';

  @override
  String get cabinDesign_cameraSetup_emptyTitle => 'Aucune caméra trouvée sur le réseau';

  @override
  String get cabinDesign_cameraSetup_emptyHint =>
      'Vérifiez que la caméra est alimentée et reliée au réseau de cet ordinateur, puis relancez la recherche. Une caméra peut mettre 1 à 2 minutes à apparaître après sa mise sous tension. Vous pouvez aussi saisir son adresse IP.';

  @override
  String get cabinDesign_cameraSetup_manualEntryButton => 'Saisir l\'adresse IP';

  @override
  String get cabinDesign_cameraSetup_backToListButton => 'Retour à la liste des caméras';

  @override
  String get cabinDesign_cameraSetup_checkButton => 'Vérifier';

  @override
  String get cabinDesign_cameraSetup_selectCameraHint =>
      'Sélectionnez une caméra dans la liste, ou saisissez son adresse IP et vérifiez-la.';

  @override
  String get cabinDesign_cameraSetup_statusNew => 'Nouvelle';

  @override
  String get cabinDesign_cameraSetup_statusReady => 'Activée';

  @override
  String cabinDesign_cameraSetup_statusDefinedAs(String name) {
    return 'Définie : $name';
  }

  @override
  String get cabinDesign_cameraSetup_statusOtherNetwork => 'Autre réseau';

  @override
  String cabinDesign_cameraSetup_differentSubnetError(String ip) {
    return 'La caméra ($ip) est sur un autre réseau que cet ordinateur. Branchez-la sur la carte réseau réservée à la caméra, ou donnez à cet ordinateur une adresse du même réseau.';
  }

  @override
  String get cabinDesign_cameraSetup_duplicateIpWarning =>
      'Plusieurs appareils utilisent cette adresse IP. Attribuez une autre adresse à cette caméra ci-dessous, ou branchez les caméras une par une.';

  @override
  String get cabinDesign_cameraSetup_newCameraInfo =>
      'Cette caméra est configurée pour la première fois. Le mot de passe choisi devient celui de l\'administrateur de la caméra ; conservez-le dans les registres de l\'établissement. Pour l\'enregistrement, PharMed crée sur la caméra un compte distinct limité au visionnage.';

  @override
  String get cabinDesign_cameraSetup_existingCameraInfo =>
      'Cette caméra a déjà été activée. Saisissez son compte administrateur ; PharMed créera un compte distinct en lecture seule pour l\'enregistrement.';

  @override
  String get cabinDesign_cameraSetup_manualCameraInfo =>
      'Cet appareil ne prend pas en charge la configuration automatique. Saisissez un compte de la caméra autorisé à voir la vidéo.';

  @override
  String get cabinDesign_cameraSetup_adminPasswordLabel => 'Mot de passe administrateur';

  @override
  String get cabinDesign_cameraSetup_adminPasswordConfirmLabel => 'Mot de passe (confirmation)';

  @override
  String get cabinDesign_cameraSetup_adminUsernameLabel => 'Nom d\'utilisateur administrateur';

  @override
  String get cabinDesign_cameraSetup_ruleLength => '8 à 16 caractères';

  @override
  String get cabinDesign_cameraSetup_ruleVariety => 'Au moins deux parmi : chiffres, minuscules, majuscules, symboles';

  @override
  String get cabinDesign_cameraSetup_ruleCharacters => 'Pas d\'espaces ni de lettres accentuées';

  @override
  String get cabinDesign_cameraSetup_ruleNoUsername => 'Ne contient pas « admin »';

  @override
  String get cabinDesign_cameraSetup_ruleMatch => 'Les mots de passe correspondent';

  @override
  String get cabinDesign_cameraSetup_changeIpLabel => 'Changer l\'adresse IP';

  @override
  String get cabinDesign_cameraSetup_changeIpHint =>
      'La caméra reçoit une adresse fixe sur ce réseau et redémarre (environ 1 minute).';

  @override
  String cabinDesign_cameraSetup_defaultIpWarning(String ip) {
    return 'La caméra est à son adresse d\'usine ($ip). Si une autre caméra doit être ajoutée, attribuez-lui une autre adresse.';
  }

  @override
  String get cabinDesign_cameraSetup_currentIpLabel => 'IP actuelle';

  @override
  String get cabinDesign_cameraSetup_newIpLabel => 'Nouvelle adresse IP';

  @override
  String get cabinDesign_cameraSetup_advancedTitle => 'Avancé';

  @override
  String cabinDesign_cameraSetup_connectionSummary(String username) {
    return 'Compte d\'enregistrement : $username';
  }

  @override
  String get cabinDesign_cameraSetup_reconfigureButton => 'Reconfigurer la connexion';

  @override
  String get cabinDesign_cameraSetup_reconfigureHint =>
      'Si la caméra a été remplacée, son mot de passe modifié ou si elle a été réinitialisée.';

  @override
  String get cabinDesign_cameraSetup_cancelReconfigureButton => 'Annuler';

  @override
  String get cabinDesign_cameraSetup_setupButton => 'Configurer et enregistrer';

  @override
  String get cabinDesign_cameraSetup_stepCheck => 'Vérification de la caméra';

  @override
  String get cabinDesign_cameraSetup_stepActivate => 'Activation de la caméra';

  @override
  String get cabinDesign_cameraSetup_stepAccount => 'Préparation du compte d\'enregistrement';

  @override
  String get cabinDesign_cameraSetup_stepChangeIp => 'Changement d\'adresse IP et redémarrage';

  @override
  String get cabinDesign_cameraSetup_stepVerify => 'Vérification de l\'image';

  @override
  String get cabinDesign_cameraSetup_stepSave => 'Enregistrement';

  @override
  String get cabinDesign_cameraSetup_discoveryFailedError =>
      'La recherche réseau a échoué. Si l\'outil SADP est ouvert, fermez-le et réessayez, ou saisissez l\'adresse IP.';

  @override
  String get cabinDesign_cameraSetup_unreachableError =>
      'La caméra est injoignable. Vérifiez qu\'elle est alimentée et sur le même réseau que cet ordinateur.';

  @override
  String get cabinDesign_cameraSetup_notSupportedError =>
      'Cet appareil ne prend pas en charge la configuration automatique.';

  @override
  String get cabinDesign_cameraSetup_alreadyActivatedError =>
      'La caméra est déjà activée. Saisissez le nom d\'utilisateur et le mot de passe administrateur.';

  @override
  String get cabinDesign_cameraSetup_notActivatedError =>
      'La caméra n\'est pas activée (elle a peut-être été réinitialisée). Définissez un nouveau mot de passe administrateur.';

  @override
  String get cabinDesign_cameraSetup_passwordRejectedError =>
      'La caméra a refusé ce mot de passe. Choisissez-en un plus robuste.';

  @override
  String get cabinDesign_cameraSetup_authFailedError =>
      'La caméra n\'a pas accepté le nom d\'utilisateur ou le mot de passe administrateur.';

  @override
  String get cabinDesign_cameraSetup_accountLockedError =>
      'Les connexions à la caméra sont temporairement bloquées après trop d\'échecs. Patientez quelques minutes puis réessayez.';

  @override
  String cabinDesign_cameraSetup_ipInUseError(String ip) {
    return 'Un autre appareil du réseau utilise $ip. Choisissez une autre adresse.';
  }

  @override
  String cabinDesign_cameraSetup_ipChangeTimeoutError(String ip) {
    return 'La caméra ne répond pas à $ip. Attendez la fin du redémarrage, puis relancez la recherche.';
  }

  @override
  String get cabinDesign_cameraSetup_unexpectedError =>
      'La caméra a renvoyé une réponse inattendue. Réessayez ; si le problème persiste, réinitialisez la caméra.';

  @override
  String get cabinDesign_cameraSetup_invalidIpError => 'Saisissez une adresse IP valide.';

  @override
  String get cabinDesign_cameraSetup_ipNotInSubnetError =>
      'La nouvelle adresse doit être sur le même réseau que la caméra.';

  @override
  String cabinDesign_cameraSetup_ipTakenByCameraError(String name) {
    return 'Cette adresse est utilisée par la caméra « $name ».';
  }

  @override
  String get cabinDesign_cameraSetup_reconfigureRequiredError =>
      'Les informations de connexion de la caméra sont absentes sur cet ordinateur. Utilisez « Reconfigurer la connexion ».';

  @override
  String get common_closeButton => 'Fermer';

  @override
  String get settingsView_fingerprintNav => 'Empreinte digitale';

  @override
  String get settingsView_printerNav => 'Imprimante';

  @override
  String get fingerprint_settings_title => 'Connexion par empreinte digitale';

  @override
  String get fingerprint_settings_description =>
      'Enregistrez vos empreintes sur votre compte pour vous connecter à l\'armoire sans saisir de mot de passe. Enregistrez les doigts de votre choix ; un seul doigt suffit.';

  @override
  String fingerprint_settings_enrolledCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doigts enregistrés',
      one: '$count doigt enregistré',
    );
    return '$_temp0';
  }

  @override
  String get fingerprint_settings_noneEnrolled => 'Vous n\'avez encore aucune empreinte enregistrée';

  @override
  String get fingerprint_settings_enrollButton => 'Enregistrer des empreintes';

  @override
  String get fingerprint_settings_manageButton => 'Gérer les empreintes';

  @override
  String get fingerprint_settings_loginRequired => 'Connectez-vous d\'abord pour enregistrer des empreintes.';

  @override
  String get fingerprint_settings_simulatedNotice =>
      'Le service d\'empreintes n\'est pas encore prêt. L\'enregistrement fonctionne en mode test ; aucune donnée n\'est envoyée au serveur.';

  @override
  String get printer_settings_title => 'Imprimante de reçus';

  @override
  String get printer_settings_description =>
      'Configurez l\'imprimante thermique qui imprime un reçu après les opérations de retrait, de retour et de perte/destruction de médicaments. Ce réglage ne s\'applique qu\'à ce kiosque.';

  @override
  String get printer_settings_connectionLabel => 'Type de connexion';

  @override
  String get printer_settings_connectionSerial => 'Port série';

  @override
  String get printer_settings_connectionSpooler => 'Imprimante Windows';

  @override
  String get printer_settings_portLabel => 'Port';

  @override
  String get printer_settings_printerLabel => 'Imprimante';

  @override
  String get printer_settings_baudLabel => 'Débit en bauds';

  @override
  String get printer_settings_selectPlaceholder => 'Sélectionner';

  @override
  String get printer_settings_noPortsWarning =>
      'Aucun port série trouvé. Vérifiez que le convertisseur est branché puis actualisez la liste.';

  @override
  String get printer_settings_noPrintersWarning => 'Aucune imprimante Windows installée.';

  @override
  String get printer_settings_connectionUsb => 'USB';

  @override
  String get printer_settings_usbPrinterLabel => 'Imprimante USB';

  @override
  String printer_settings_usbDeviceLabel(String deviceId) {
    return 'Imprimante de reçus (USB · $deviceId)';
  }

  @override
  String get printer_settings_noUsbPrintersWarning =>
      'Aucune imprimante USB trouvée. Vérifiez que l\'imprimante est allumée et que son câble USB est branché, puis actualisez la liste.';

  @override
  String get printer_settings_showAdvancedButton => 'Paramètres de connexion avancés';

  @override
  String get printer_settings_hideAdvancedButton => 'Masquer les paramètres avancés';

  @override
  String get printer_settings_refreshTooltip => 'Actualiser la liste';

  @override
  String get printer_settings_saveButton => 'Enregistrer';

  @override
  String get printer_settings_testButton => 'Imprimer un reçu de test';

  @override
  String get printer_settings_removeButton => 'Retirer l\'imprimante';

  @override
  String get printer_settings_savedMessage => 'Réglage de l\'imprimante enregistré.';

  @override
  String get printer_settings_removedMessage => 'Imprimante retirée.';

  @override
  String get printer_settings_testSuccessMessage => 'Reçu de test envoyé à l\'imprimante.';

  @override
  String get printer_settings_notConfiguredNotice =>
      'Aucune imprimante n\'est configurée sur ce kiosque. Les reçus ne seront pas imprimés après les opérations.';

  @override
  String get printer_settings_unsavedNotice =>
      'Des modifications ne sont pas enregistrées. Le reçu de test utilise le réglage sélectionné.';

  @override
  String printer_settings_mockNotice(String path) {
    return 'Mode développement : les reçus ne sont pas envoyés à l\'imprimante ; ils sont enregistrés en PNG dans $path.';
  }

  @override
  String get printer_error_notConfigured =>
      'Aucune imprimante n\'est configurée. Choisissez la connexion dans Réglages › Imprimante.';

  @override
  String get printer_error_connectionFailed =>
      'Impossible de se connecter à l\'imprimante. Vérifiez qu\'elle est allumée, que son câble est branché et la sélection dans Paramètres › Imprimante.';

  @override
  String get printer_error_writeFailed => 'Le reçu n\'a pas pu être envoyé à l\'imprimante.';

  @override
  String get printer_error_timeout => 'L\'imprimante n\'a pas répondu à temps.';

  @override
  String get printer_error_renderFailed => 'Le reçu n\'a pas pu être préparé.';

  @override
  String get printer_error_invalidDocument => 'Il n\'y a rien à imprimer.';

  @override
  String get printer_error_unexpected => 'Une erreur inattendue s\'est produite lors de l\'impression du reçu.';

  @override
  String get printer_testReceipt_title => 'Test d\'imprimante';

  @override
  String get printer_testReceipt_charsetLabel => 'Test des caractères';

  @override
  String get printer_testReceipt_barcodeLabel => 'Test des codes-barres';

  @override
  String get printer_receipt_intakeTitle => 'REÇU DE RETRAIT DE MÉDICAMENTS';

  @override
  String get printer_receipt_refundTitle => 'REÇU DE RETOUR DE MÉDICAMENTS';

  @override
  String get printer_receipt_wastageTitle => 'REÇU DE PERTE';

  @override
  String get printer_receipt_destructionTitle => 'REÇU DE DESTRUCTION';

  @override
  String get printer_receipt_serviceLabel => 'Service';

  @override
  String get printer_receipt_roomBedLabel => 'Chambre / Lit';

  @override
  String get printer_receipt_operatorLabel => 'Effectué par';

  @override
  String get printer_receipt_medicineListTitle => 'LISTE DES MÉDICAMENTS';

  @override
  String get printer_receipt_returnDrawerLocation => 'Tiroir de retour';

  @override
  String get printer_receipt_itemCountLabel => 'Total des articles';

  @override
  String get printer_receipt_inventoryTitle => 'LISTE D\'INVENTAIRE DE LA STATION';

  @override
  String get printer_receipt_cabinStockTitle => 'LISTE DU STOCK DE L\'ARMOIRE';

  @override
  String get printer_receipt_cabinLabel => 'Armoire';

  @override
  String get printer_printButton => 'Imprimer';

  @override
  String get printer_sentMessage => 'Envoyé à l\'imprimante.';

  @override
  String get fingerprint_enroll_screenTitle => 'Enregistrement des empreintes';

  @override
  String get fingerprint_enroll_passwordTitle => 'Vérifiez votre identité';

  @override
  String fingerprint_enroll_passwordDescription(String name) {
    return '$name, saisissez votre mot de passe pour continuer.';
  }

  @override
  String get fingerprint_enroll_passwordLabel => 'Mot de passe';

  @override
  String get fingerprint_enroll_passwordRequired => 'Le mot de passe ne peut pas être vide';

  @override
  String get fingerprint_enroll_verifyButton => 'Vérifier';

  @override
  String get fingerprint_enroll_passwordWrong => 'Le mot de passe n\'a pas pu être vérifié';

  @override
  String get fingerprint_enroll_consentTitle => 'Information sur les données biométriques';

  @override
  String get fingerprint_enroll_consentBody =>
      'Votre empreinte sera traitée uniquement pour vérifier votre identité dans ce système. L\'image du lecteur n\'est pas conservée ; un gabarit extrait de celle-ci est envoyé au serveur via une connexion chiffrée et associé à votre compte. Vous pouvez supprimer vos doigts enregistrés à tout moment ou demander à votre administrateur de supprimer toutes vos données biométriques. L\'enregistrement est facultatif ; la connexion par mot de passe et par badge reste toujours disponible.';

  @override
  String get fingerprint_enroll_consentCheckbox =>
      'J\'ai lu ce texte et je consens explicitement au traitement de mon empreinte à cette fin.';

  @override
  String get fingerprint_enroll_continueButton => 'Continuer';

  @override
  String get fingerprint_enroll_leftHand => 'Main gauche';

  @override
  String get fingerprint_enroll_rightHand => 'Main droite';

  @override
  String get fingerprint_enroll_statusEnrolled => 'Enregistré';

  @override
  String get fingerprint_enroll_statusReady => 'Prêt à enregistrer';

  @override
  String get fingerprint_enroll_statusNotEnrolled => 'Non enregistré';

  @override
  String get fingerprint_enroll_selectFingerHint => 'Sélectionnez le doigt à enregistrer';

  @override
  String fingerprint_enroll_sampleProgress(int current, int total) {
    return 'Lecture $current sur $total';
  }

  @override
  String get fingerprint_enroll_placeFinger => 'Posez votre doigt sur le lecteur';

  @override
  String get fingerprint_enroll_liftFinger => 'Retirez votre doigt';

  @override
  String get fingerprint_enroll_fingerReady => 'Lectures terminées. N\'oubliez pas d\'enregistrer.';

  @override
  String get fingerprint_enroll_startButton => 'Démarrer la lecture';

  @override
  String get fingerprint_enroll_retakeButton => 'Relire';

  @override
  String get fingerprint_enroll_cancelButton => 'Annuler';

  @override
  String get fingerprint_enroll_discardDraftButton => 'Supprimer les lectures';

  @override
  String get fingerprint_enroll_deleteButton => 'Supprimer l\'enregistrement';

  @override
  String fingerprint_enroll_enrolledAt(String date) {
    return 'Enregistré le $date';
  }

  @override
  String fingerprint_enroll_qualityLabel(int quality) {
    return 'Qualité : $quality';
  }

  @override
  String get fingerprint_enroll_saveButton => 'Enregistrer';

  @override
  String fingerprint_enroll_pendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count doigts en attente d\'enregistrement',
      one: '$count doigt en attente d\'enregistrement',
    );
    return '$_temp0';
  }

  @override
  String get fingerprint_enroll_saveSuccess => 'Vos empreintes ont été enregistrées';

  @override
  String get fingerprint_enroll_livenessOffWarning => 'Ce lecteur ne détecte pas les faux doigts.';

  @override
  String get fingerprint_enroll_scannerRetryButton => 'Réessayer';

  @override
  String get fingerprint_enroll_stepPassword => 'Vérification du mot de passe';

  @override
  String get fingerprint_enroll_stepConsent => 'Consentement';

  @override
  String get fingerprint_enroll_stepFingers => 'Lecture du doigt';

  @override
  String get fingerprint_enroll_consentConfirmButton => 'Accepter et continuer';

  @override
  String get fingerprint_enroll_backButton => 'Retour';

  @override
  String get fingerprint_enroll_otherFingerButton => 'Choisir un autre doigt';

  @override
  String get fingerprint_enroll_finishButton => 'Terminer';

  @override
  String fingerprint_enroll_sampleDoneLabel(String index, String quality) {
    return 'Lecture $index · qualité $quality';
  }

  @override
  String fingerprint_enroll_samplePendingLabel(String index) {
    return 'Lecture $index · en attente';
  }

  @override
  String get fingerprint_enroll_legendSelected => 'Sélectionné';

  @override
  String get fingerprint_enroll_retryHint => 'Posez le doigt entièrement et à plat sur le lecteur.';

  @override
  String get fingerprint_enroll_retryButton => 'Relire';

  @override
  String get fingerprint_finger_rightThumb => 'Pouce droit';

  @override
  String get fingerprint_finger_rightIndex => 'Index droit';

  @override
  String get fingerprint_finger_rightMiddle => 'Majeur droit';

  @override
  String get fingerprint_finger_rightRing => 'Annulaire droit';

  @override
  String get fingerprint_finger_rightLittle => 'Auriculaire droit';

  @override
  String get fingerprint_finger_leftThumb => 'Pouce gauche';

  @override
  String get fingerprint_finger_leftIndex => 'Index gauche';

  @override
  String get fingerprint_finger_leftMiddle => 'Majeur gauche';

  @override
  String get fingerprint_finger_leftRing => 'Annulaire gauche';

  @override
  String get fingerprint_finger_leftLittle => 'Auriculaire gauche';

  @override
  String get fingerprint_finger_thumbShort => 'Pouce';

  @override
  String get fingerprint_finger_indexShort => 'Index';

  @override
  String get fingerprint_finger_middleShort => 'Majeur';

  @override
  String get fingerprint_finger_ringShort => 'Annulaire';

  @override
  String get fingerprint_finger_littleShort => 'Auriculaire';

  @override
  String get fingerprint_error_libraryNotFound => 'Logiciel du lecteur introuvable';

  @override
  String get fingerprint_error_deviceNotFound => 'Lecteur d\'empreintes introuvable';

  @override
  String get fingerprint_error_deviceDisconnected => 'Le lecteur a été déconnecté';

  @override
  String get fingerprint_error_notOpen => 'Le lecteur n\'est pas prêt';

  @override
  String get fingerprint_error_busy => 'Le lecteur est occupé';

  @override
  String get fingerprint_error_timeout => 'Aucun doigt détecté';

  @override
  String get fingerprint_error_cancelled => 'Lecture annulée';

  @override
  String get fingerprint_error_fingerOnSensor => 'Retirez votre doigt puis reposez-le';

  @override
  String get fingerprint_error_fakeFinger => 'Le doigt n\'a pas pu être vérifié, réessayez';

  @override
  String get fingerprint_error_lowQuality => 'Qualité insuffisante : centrez votre doigt et appuyez légèrement';

  @override
  String get fingerprint_error_extractionFailed => 'L\'empreinte n\'a pas pu être traitée, réessayez';

  @override
  String get fingerprint_error_sensorDirty => 'Nettoyez la surface du lecteur';

  @override
  String get fingerprint_error_unexpected => 'Une erreur inattendue du lecteur est survenue';

  @override
  String get fingerprint_login_divider => 'ou empreinte';

  @override
  String get fingerprint_login_opening => 'Préparation du lecteur d\'empreintes…';

  @override
  String get fingerprint_login_hint => 'Posez votre doigt sur le lecteur pour vous connecter';

  @override
  String get fingerprint_login_checking => 'Vérification de l\'empreinte…';

  @override
  String get fingerprint_login_success => 'Connexion réussie';

  @override
  String get fingerprint_login_serviceUnavailable => 'Le service de connexion par empreinte n\'est pas encore prêt';

  @override
  String get fingerprint_login_scannerUnavailable => 'Lecteur d\'empreintes indisponible';

  @override
  String fingerprint_login_cooldown(int seconds) {
    return 'Trop de tentatives échouées. Réessayez dans $seconds s.';
  }

  @override
  String get fingerprint_login_idle => 'Lecteur d\'empreintes en pause';

  @override
  String get fingerprint_login_resumeButton => 'Écouter';

  @override
  String get fingerprint_tile_openingTitle => 'Ouverture du lecteur';

  @override
  String get fingerprint_tile_openingHint => 'Cela peut prendre quelques secondes.';

  @override
  String get fingerprint_tile_liftHint => 'Le capteur doit être libre pour commencer la lecture.';

  @override
  String get fingerprint_tile_listeningTitle => 'Posez votre doigt';

  @override
  String get fingerprint_tile_listeningHint => 'Posez votre doigt enregistré sur le lecteur.';

  @override
  String get fingerprint_tile_checkingTitle => 'Vérification';

  @override
  String get fingerprint_tile_checkingHint => 'Veuillez garder votre doigt sur le lecteur.';

  @override
  String get fingerprint_tile_successHint => 'Ouverture de la session…';

  @override
  String get fingerprint_tile_cooldownTitle => 'Trop de tentatives';

  @override
  String fingerprint_tile_cooldownHint(String seconds) {
    return 'Vous pourrez réessayer dans $seconds s.';
  }

  @override
  String get fingerprint_tile_idleTitle => 'Écoute arrêtée';

  @override
  String get fingerprint_tile_idleHint => 'Aucun doigt détecté depuis longtemps.';

  @override
  String get fingerprint_tile_unavailableTitle => 'Lecteur indisponible';

  @override
  String get fingerprint_tile_unavailableHint => 'Vérifiez le branchement du câble.';

  @override
  String get cabinSelection_stripTitle => 'Cabines';

  @override
  String get cabinSelection_areaTitle => 'Zone des armoires';

  @override
  String get cabinSelection_allCabins => 'Toutes les armoires';

  @override
  String cabinSelection_drawerCount(String count) {
    return '$count tiroirs';
  }

  @override
  String cabinSelection_interiorTitle(String cabin) {
    return '$cabin · disposition';
  }

  @override
  String get cabinSelection_interiorTitleNoCabin => 'Disposition';

  @override
  String get cabinSelection_interiorHint => 'Touchez une case pour sélectionner · le titre du tiroir pour tout';

  @override
  String get cabinSelection_interiorHintDrawer => 'Touchez un tiroir pour sélectionner';

  @override
  String get cabinSelection_legendAssigned => 'Affecté';

  @override
  String get cabinSelection_legendSelected => 'Sélectionné';

  @override
  String get cabinSelection_legendEmpty => 'Non affecté';

  @override
  String get cabinSelection_legendFaulty => 'En panne';

  @override
  String cabinSelection_summaryItems(String count) {
    return '$count lignes';
  }

  @override
  String cabinSelection_summaryDrawers(String count) {
    return '$count tiroirs';
  }

  @override
  String cabinSelection_summaryCabins(String count) {
    return '$count armoires';
  }

  @override
  String get cabinSelection_clearSelection => 'Effacer la sélection';

  @override
  String cabinAssignmentList_footer(String count) {
    return '$count lignes';
  }

  @override
  String get cabinAssignmentList_limitsColumn => 'Min/Crit/Max';

  @override
  String get cabinAssignmentList_levelColumn => 'Niveau';

  @override
  String get cabinAssignmentList_levelCritical => 'Critique';

  @override
  String get cabinAssignmentList_levelLow => 'Bas';

  @override
  String get cabinAssignmentList_levelNormal => 'Normal';

  @override
  String get cabinSelection_stripHint => 'Touchez une cabine pour voir son agencement';

  @override
  String cabinSelection_selectedCountBadge(int count) {
    return '$count sélectionné(s)';
  }

  @override
  String get cabinAssignmentList_cabinColumn => 'Cabine';

  @override
  String get unload_hint_noReturnDrawerInCabin => 'Aucun tiroir de retour n\'est défini dans cette cabine';

  @override
  String get dateFilter_startTime => 'Heure de début';

  @override
  String get dateFilter_endTime => 'Heure de fin';

  @override
  String get tableCore_stationTransactionTimeColumn => 'Heure';

  @override
  String get tableCore_stationTransactionBeforeQuantityColumn => 'Quantité avant';

  @override
  String get tableCore_stationTransactionRfidTagColumn => 'N° d\'étiquette RFID';

  @override
  String get authorization_table_isActiveColumn => 'Actif';

  @override
  String get patientInventory_table_tcNoColumn => 'N° d\'identité';

  @override
  String get patientInventory_table_genderColumn => 'Sexe';

  @override
  String get patientInventory_table_birthDateColumn => 'Date de naissance';

  @override
  String get patientInventory_table_medicineCodeColumn => 'N° du médicament';

  @override
  String get tableCore_unorderedLoadedMaterialMedicineCodeColumn => 'N° du médicament';

  @override
  String get hospitalStock_table_barcodeColumn => 'Code-barres';

  @override
  String get tableCore_stockTransactionMedicineCodeColumn => 'N° du médicament';

  @override
  String report_materialUsage_totalQuantityLabel(String total) {
    return 'Quantité totale : $total';
  }

  @override
  String get report_materialUsage_totalLabel => 'Total';

  @override
  String get refillList_form_addSectionTitle => 'Ajouter des médicaments';

  @override
  String refillList_form_listSectionTitle(int count) {
    return 'Médicaments de la liste ($count)';
  }

  @override
  String get refillList_form_searchHint => 'Rechercher par nom ou code-barres';

  @override
  String get refillList_form_selectAll => 'Tout sélectionner';

  @override
  String refillList_form_addSelectedButton(int count) {
    return 'Ajouter la sélection ($count)';
  }

  @override
  String get refillList_form_emptyListHint =>
      'Aucun médicament dans la liste. Cochez des médicaments à gauche puis appuyez sur « Ajouter la sélection ».';

  @override
  String get refillList_form_noCandidates => 'Aucun médicament trouvé pour ce type';

  @override
  String get refillList_form_clearListButton => 'Vider la liste';

  @override
  String refillList_form_totalLabel(int count, String quantity) {
    return '$count médicaments · Remplissage total : $quantity';
  }

  @override
  String refillList_form_currentStockLabel(String quantity) {
    return 'Actuel : $quantity';
  }

  @override
  String get refillList_form_inListBadge => 'Dans la liste';

  @override
  String refillList_form_suggestedLabel(String quantity) {
    return 'Suggéré : $quantity';
  }

  @override
  String get refillList_form_removeTooltip => 'Retirer de la liste';

  @override
  String get refillList_printTooltip => 'Imprimer';

  @override
  String get refillList_print_noDetails => 'Cette liste ne contient aucun médicament à imprimer';

  @override
  String get refillList_print_stationLabel => 'Station';

  @override
  String get refillList_print_fillingColumn => 'Remplissage';

  @override
  String get refillList_print_currentColumn => 'Actuel';

  @override
  String get cabinDesign_serum_lidCountLabel => 'Nombre de portes';

  @override
  String get cabinDesign_serum_lidCountHint =>
      'Il s\'agit d\'une armoire à sérum autonome. Le nombre de portes ne peut pas être lu depuis la carte ; sélectionnez le nombre de portes de l\'armoire et poursuivez l\'enregistrement.';

  @override
  String cabinDesign_serum_lidLabel(int lidNo) {
    return 'Porte sérum $lidNo';
  }

  @override
  String get cabinDesign_serum_addLidButton => 'Ajouter une porte';

  @override
  String cabinDesign_serum_lidLimitError(int max) {
    return 'Une armoire à sérum peut avoir au maximum $max portes.';
  }

  @override
  String get cabinDesign_serum_removeLidButton => 'Supprimer la porte';

  @override
  String cabinDesign_serum_removeLidConfirm(String lidName) {
    return 'Supprimer $lidName ? La disposition des étagères et plateaux de la porte sera également supprimée.';
  }

  @override
  String cabinDesign_serum_removeLastLidConfirm(String cabinName) {
    return 'C\'est la dernière porte de l\'armoire. La supprimer supprimera aussi l\'armoire « $cabinName ». Confirmez-vous ?';
  }

  @override
  String get cabinDesign_serum_lidHasAssignmentsError =>
      'Cette porte a des affectations de médicaments ; supprimez-les avant de la supprimer.';

  @override
  String cabinOperation_openShelfDeleteRemovedOthersWarning(int count) {
    return 'L\'affectation a été supprimée, mais le service a aussi supprimé les affectations de $count autre(s) médicament(s) au même emplacement. Un service de suppression unitaire est nécessaire ; veuillez en informer votre administrateur système.';
  }

  @override
  String common_stockWithMeasure(String amount, String unit, String count) {
    return '$amount $unit ($count unités)';
  }

  @override
  String get cabinOperation_openBottle_dialogTitle => 'Flacon entamé';

  @override
  String cabinOperation_openBottle_dialogMessage(String medicine, String amount, String unit) {
    return '$medicine : Selon le stock enregistré, l\'un des flacons contient $amount $unit. Ce flacon sera inclus dans l\'opération. Confirmez-vous ?';
  }

  @override
  String get report_refund_patientTypeTooltip => 'Liste des retours patients';

  @override
  String get report_refund_refundTypeTooltip => 'Liste des retours';

  @override
  String get report_refund_missingTypeTooltip => 'Liste des retours manquants';

  @override
  String get report_refund_pharmacyTypeTooltip => 'Liste des retours à la pharmacie';

  @override
  String get report_refund_tabPatient => 'Retour patient';

  @override
  String get report_refund_tabRefund => 'Retour';

  @override
  String get report_refund_tabMissing => 'Retour manquant';

  @override
  String get report_refund_tabPharmacy => 'Retour à la pharmacie';

  @override
  String get report_refund_cabinColumn => 'Armoire';

  @override
  String get report_refund_returnFormColumn => 'Mode de retour';

  @override
  String get report_refund_materialCodeColumn => 'Code article';

  @override
  String get report_refund_barcodeColumn => 'Code-barres';

  @override
  String get report_refund_materialNameColumn => 'Nom de l\'article';

  @override
  String get report_refund_quantityColumn => 'Quantité retournée';

  @override
  String get report_refund_descriptionColumn => 'Description';

  @override
  String get report_refund_patientCodeColumn => 'Code patient';

  @override
  String get report_refund_patientTcNoColumn => 'N° d\'identité du patient';

  @override
  String get report_refund_patientNameColumn => 'Nom du patient';

  @override
  String get report_refund_operationDateColumn => 'Date de l\'opération';

  @override
  String get report_refund_refundDateColumn => 'Date de retour';

  @override
  String get report_refund_refundReceiveDateColumn => 'Date de réception du retour';

  @override
  String get report_refund_collectUserColumn => 'Retiré de l\'armoire par';

  @override
  String get report_refund_pharmacyReceiveUserColumn => 'Reçu à la pharmacie par';

  @override
  String get report_refund_refundUserColumn => 'Retourné par';

  @override
  String intake_hint_redirectedFrom(String stationName) {
    return 'Redirigé depuis $stationName';
  }

  @override
  String get cabinDesign_serum_compartmentLabel => 'Compartiments';

  @override
  String get cabinDesign_serum_compartmentDecreaseTooltip => 'Retirer un compartiment';

  @override
  String get cabinDesign_serum_compartmentIncreaseTooltip => 'Ajouter un compartiment';

  @override
  String get cabinDesign_serum_compartmentsHint =>
      'Les plateaux d\'une étagère sans verrou peuvent être divisés de l\'avant vers l\'arrière. Chaque compartiment contient un médicament.';

  @override
  String get cabinDesign_serum_compartmentsRequireUnlockHint =>
      'Les compartiments ne sont disponibles que sur les étagères sans verrou.';

  @override
  String get cabinDesign_serum_frontLabel => 'Avant';

  @override
  String get cabinDesign_serum_backLabel => 'Arrière';

  @override
  String cabinOperation_trayCompartmentLabel(String no) {
    return 'Compartiment $no';
  }

  @override
  String get cabinOperation_trayCompartmentFrontTag => 'Avant';

  @override
  String get cabinOperation_trayCompartmentBackTag => 'Arrière';

  @override
  String cabinOperation_trayCompartmentFill(String filled, String total) {
    return '$filled/$total compartiments';
  }

  @override
  String get cabinOperation_trayCompartmentsAssignHint =>
      'Sélectionnez un compartiment pour attribuer ou modifier son médicament. Le compartiment 1 est à l\'avant.';

  @override
  String get cabinOperation_trayCompartmentsSelectHint =>
      'Sélectionnez les compartiments à traiter. Le compartiment 1 est à l\'avant.';

  @override
  String cabinOperation_shelfSelectMessage(String count) {
    return 'Il y a $count médicaments ici. Sélectionnez ceux à inclure dans cette opération.';
  }

  @override
  String get cabinOperation_shelfAssignMessage => 'Sélectionnez un médicament à modifier ou ajoutez-en un nouveau.';

  @override
  String cabinOperation_applySelection(String count) {
    return 'Appliquer la sélection ($count)';
  }

  @override
  String cabinOperation_stockCount(String count) {
    return 'Stock $count';
  }

  @override
  String get cabinOperation_stockNormal => 'Normal';

  @override
  String get cabinOperation_stockLow => 'Bas';

  @override
  String get cabinOperation_stockCritical => 'Critique';

  @override
  String get cabinOperation_stockEmpty => 'Rupture';

  @override
  String get cabinOperation_notSelectable => 'non sélectionnable';

  @override
  String assignment_idle_serumCompartmentLocationLabel(String shelf, String tray, String compartment) {
    return 'Sérum — Étagère $shelf, P-$tray, Compartiment $compartment';
  }

  @override
  String assignment_serumCompartmentTargetLabel(String shelf, String tray, String compartment) {
    return 'Étagère $shelf · P-$tray · Compartiment $compartment';
  }

  @override
  String get user_newPasswordLabel => 'Nouveau mot de passe';

  @override
  String get user_newPasswordHint => 'Laisser vide pour conserver le mot de passe actuel';

  @override
  String excessStock_alertTooltip(int count) {
    return '$count incohérence(s) d\'armoire (stock excédentaire)';
  }

  @override
  String get excessStock_dialogTitle => 'Incohérences de l\'armoire';

  @override
  String get excessStock_dialogSubtitle => 'Médicaments placés dans l\'armoire hors opération. Sélectionnez ceux à résoudre ; à l\'ouverture du tiroir, retirez le médicament et fermez le tiroir.';

  @override
  String get excessStock_emptyTitle => 'Aucune incohérence à résoudre';

  @override
  String excessStock_location(int drawer, int cell) {
    return 'Tiroir $drawer · Case $cell';
  }

  @override
  String get excessStock_selectAll => 'Tout sélectionner';

  @override
  String excessStock_resolveButton(int count) {
    return 'Résoudre la sélection ($count)';
  }

  @override
  String get excessStock_noTag => 'Pas d\'étiquette, vérification RFID impossible';

  @override
  String excessStock_drawerProgress(int current, int total) {
    return 'Tiroir $current/$total';
  }

  @override
  String get excessStock_hint_scanning => 'Analyse de l\'armoire, veuillez patienter';

  @override
  String get excessStock_hint_drawerOpen => 'Retirez les médicaments listés du tiroir et fermez-le';

  @override
  String get excessStock_hint_verifying => 'Tiroir fermé, analyse de l\'armoire';

  @override
  String excessStock_hint_stillPresent(int count) {
    return '$count médicament(s) toujours détecté(s) dans l\'armoire. Ouvrez le tiroir et retirez-les, ou laissez ces enregistrements et continuez';
  }

  @override
  String get excessStock_action_reopen => 'Ouvrir le tiroir et retirer';

  @override
  String get excessStock_action_skip => 'Laisser et continuer';

  @override
  String get excessStock_action_back => 'Retour à la liste';

  @override
  String get excessStock_status_pending => 'À retirer';

  @override
  String get excessStock_status_removed => 'Retiré';

  @override
  String get excessStock_status_stillPresent => 'Toujours dans l\'armoire';

  @override
  String get excessStock_status_skipped => 'Laissé';

  @override
  String get excessStock_doneTitle => 'Résolution des incohérences terminée';

  @override
  String excessStock_doneSummary(int resolved, int skipped) {
    return '$resolved enregistrement(s) résolu(s), $skipped laissé(s).';
  }

  @override
  String excessStock_unlocated(int count) {
    return 'Le tiroir de $count enregistrement(s) est introuvable ; résolvez-les dans le manager.';
  }

  @override
  String get excessStock_action_end => 'Terminer l\'opération';

  @override
  String get excessStock_hint_endAfterStep => 'Fin de l\'opération ; fermez le tiroir s\'il est ouvert';
}
