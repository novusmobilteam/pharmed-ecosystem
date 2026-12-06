import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'sim_localizations_en.dart';
import 'sim_localizations_fr.dart';
import 'sim_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of SimLocalizations
/// returned by `SimLocalizations.of(context)`.
///
/// Applications need to include `SimLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/sim_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: SimLocalizations.localizationsDelegates,
///   supportedLocales: SimLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the SimLocalizations.supportedLocales
/// property.
abstract class SimLocalizations {
  SimLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static SimLocalizations of(BuildContext context) {
    return Localizations.of<SimLocalizations>(context, SimLocalizations)!;
  }

  static const LocalizationsDelegate<SimLocalizations> delegate = _SimLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('fr'), Locale('tr')];

  /// No description provided for @app_displayName.
  ///
  /// In en, this message translates to:
  /// **'Patient Registry'**
  String get app_displayName;

  /// No description provided for @language_menuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language_menuTooltip;

  /// No description provided for @common_cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancelButton;

  /// No description provided for @common_saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get common_saveButton;

  /// No description provided for @common_closeButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get common_closeButton;

  /// No description provided for @common_retryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get common_retryButton;

  /// No description provided for @common_refreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get common_refreshTooltip;

  /// No description provided for @common_requiredFieldError.
  ///
  /// In en, this message translates to:
  /// **'Required field'**
  String get common_requiredFieldError;

  /// No description provided for @common_descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get common_descriptionLabel;

  /// No description provided for @common_noPrescriptions.
  ///
  /// In en, this message translates to:
  /// **'No prescriptions.'**
  String get common_noPrescriptions;

  /// No description provided for @common_itemsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get common_itemsTooltip;

  /// No description provided for @common_hospitalizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Admission {code}'**
  String common_hospitalizationTitle(Object code);

  /// No description provided for @common_prescriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Prescription {code}'**
  String common_prescriptionTitle(Object code);

  /// No description provided for @common_placeLabel.
  ///
  /// In en, this message translates to:
  /// **'{service} · Room {room} / Bed {bed}'**
  String common_placeLabel(String service, String room, String bed);

  /// No description provided for @common_transferFailedError.
  ///
  /// In en, this message translates to:
  /// **'Not transferred: {message}'**
  String common_transferFailedError(String message);

  /// No description provided for @common_pharmedCheckFailedError.
  ///
  /// In en, this message translates to:
  /// **'PharMed check failed: {message}'**
  String common_pharmedCheckFailedError(String message);

  /// No description provided for @common_hospitalizationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load admissions: {message}'**
  String common_hospitalizationsLoadError(String message);

  /// No description provided for @common_prescriptionsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load prescriptions: {message}'**
  String common_prescriptionsLoadError(String message);

  /// No description provided for @common_itemsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load items: {message}'**
  String common_itemsLoadError(String message);

  /// No description provided for @common_prescriptionItemsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load prescription items: {message}'**
  String common_prescriptionItemsLoadError(String message);

  /// No description provided for @common_unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'Unexpected state'**
  String get common_unexpectedError;

  /// No description provided for @common_serviceFallback.
  ///
  /// In en, this message translates to:
  /// **'Service #{id}'**
  String common_serviceFallback(Object id);

  /// No description provided for @common_doctorFallback.
  ///
  /// In en, this message translates to:
  /// **'Doctor #{id}'**
  String common_doctorFallback(Object id);

  /// No description provided for @enumCore_genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get enumCore_genderFemale;

  /// No description provided for @enumCore_genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get enumCore_genderMale;

  /// No description provided for @enumCore_genderUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get enumCore_genderUnknown;

  /// No description provided for @enumCore_requestTypeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get enumCore_requestTypeNormal;

  /// No description provided for @enumCore_requestTypeEmergency.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get enumCore_requestTypeEmergency;

  /// No description provided for @login_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your PharMed account'**
  String get login_subtitle;

  /// No description provided for @login_usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username / e-mail'**
  String get login_usernameLabel;

  /// No description provided for @login_passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get login_passwordLabel;

  /// No description provided for @login_showPasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get login_showPasswordTooltip;

  /// No description provided for @login_hidePasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get login_hidePasswordTooltip;

  /// No description provided for @login_missingCredentialsError.
  ///
  /// In en, this message translates to:
  /// **'Enter username and password.'**
  String get login_missingCredentialsError;

  /// No description provided for @login_signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get login_signInButton;

  /// No description provided for @login_versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · {flavor}'**
  String login_versionLabel(String version, String flavor);

  /// No description provided for @patients_logoutTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get patients_logoutTooltip;

  /// No description provided for @patients_recordsTab.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get patients_recordsTab;

  /// No description provided for @patients_pharmedTab.
  ///
  /// In en, this message translates to:
  /// **'PharMed patients'**
  String get patients_pharmedTab;

  /// No description provided for @patients_newRecordButton.
  ///
  /// In en, this message translates to:
  /// **'New record'**
  String get patients_newRecordButton;

  /// No description provided for @patients_recordIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Record Id'**
  String get patients_recordIdLabel;

  /// No description provided for @patients_pharmedIdLabel.
  ///
  /// In en, this message translates to:
  /// **'PharMed Patient Id'**
  String get patients_pharmedIdLabel;

  /// No description provided for @patients_transferButton.
  ///
  /// In en, this message translates to:
  /// **'Transfer to PharMed'**
  String get patients_transferButton;

  /// No description provided for @patients_transferConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get patients_transferConfirmButton;

  /// No description provided for @patients_editButton.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get patients_editButton;

  /// No description provided for @patients_deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get patients_deleteButton;

  /// No description provided for @patients_deleteDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete record'**
  String get patients_deleteDialogTitle;

  /// No description provided for @patients_deleteDialogBody.
  ///
  /// In en, this message translates to:
  /// **'The record of {name} (TC {tcNo}) will be deleted. A patient already transferred to PharMed is not affected.'**
  String patients_deleteDialogBody(String name, String tcNo);

  /// No description provided for @patients_transferDialogBody.
  ///
  /// In en, this message translates to:
  /// **'{name} (TC {tcNo}) will be created as a new patient in PharMed.'**
  String patients_transferDialogBody(String name, String tcNo);

  /// No description provided for @patients_savedMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} saved.'**
  String patients_savedMessage(String name);

  /// No description provided for @patients_updatedMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} updated.'**
  String patients_updatedMessage(String name);

  /// No description provided for @patients_deletedMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} deleted.'**
  String patients_deletedMessage(String name);

  /// No description provided for @patients_deleteFailedError.
  ///
  /// In en, this message translates to:
  /// **'Could not delete: {message}'**
  String patients_deleteFailedError(String message);

  /// No description provided for @patients_transferredMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} transferred to PharMed.'**
  String patients_transferredMessage(String name);

  /// No description provided for @patients_status_noTcNo.
  ///
  /// In en, this message translates to:
  /// **'No TC identity number; cannot be transferred.'**
  String get patients_status_noTcNo;

  /// No description provided for @patients_status_checking.
  ///
  /// In en, this message translates to:
  /// **'Checking TC in PharMed…'**
  String get patients_status_checking;

  /// No description provided for @patients_status_inPharmed.
  ///
  /// In en, this message translates to:
  /// **'Registered in PharMed: {matches}'**
  String patients_status_inPharmed(String matches);

  /// No description provided for @patients_status_notInPharmed.
  ///
  /// In en, this message translates to:
  /// **'No patient with this TC in PharMed.'**
  String get patients_status_notInPharmed;

  /// No description provided for @patientBrowser_searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by patient name'**
  String get patientBrowser_searchHint;

  /// No description provided for @patientBrowser_noPatients.
  ///
  /// In en, this message translates to:
  /// **'No patients.'**
  String get patientBrowser_noPatients;

  /// No description provided for @patientBrowser_noResults.
  ///
  /// In en, this message translates to:
  /// **'No patients found for \"{query}\".'**
  String patientBrowser_noResults(String query);

  /// No description provided for @patientBrowser_nameColumn.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get patientBrowser_nameColumn;

  /// No description provided for @patientBrowser_tcNoColumn.
  ///
  /// In en, this message translates to:
  /// **'TC Identity No'**
  String get patientBrowser_tcNoColumn;

  /// No description provided for @patientBrowser_protocolNoColumn.
  ///
  /// In en, this message translates to:
  /// **'Protocol No'**
  String get patientBrowser_protocolNoColumn;

  /// No description provided for @patientBrowser_birthDateColumn.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get patientBrowser_birthDateColumn;

  /// No description provided for @patientBrowser_genderColumn.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get patientBrowser_genderColumn;

  /// No description provided for @patientBrowser_totalCount.
  ///
  /// In en, this message translates to:
  /// **'Total patients: {count}'**
  String patientBrowser_totalCount(int count);

  /// No description provided for @patientBrowser_prevPageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get patientBrowser_prevPageTooltip;

  /// No description provided for @patientBrowser_nextPageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get patientBrowser_nextPageTooltip;

  /// No description provided for @patient_protocolNoLabel.
  ///
  /// In en, this message translates to:
  /// **'Protocol No'**
  String get patient_protocolNoLabel;

  /// No description provided for @patient_birthDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get patient_birthDateLabel;

  /// No description provided for @patient_genderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get patient_genderLabel;

  /// No description provided for @patient_weightLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get patient_weightLabel;

  /// No description provided for @patient_phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get patient_phoneLabel;

  /// No description provided for @patient_motherNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Mother\'s Name'**
  String get patient_motherNameLabel;

  /// No description provided for @patient_fatherNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Father\'s Name'**
  String get patient_fatherNameLabel;

  /// No description provided for @patient_addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get patient_addressLabel;

  /// No description provided for @patientDetail_emptyHint.
  ///
  /// In en, this message translates to:
  /// **'Select a patient from the list to see details.'**
  String get patientDetail_emptyHint;

  /// No description provided for @patientDetail_infoTab.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get patientDetail_infoTab;

  /// No description provided for @patientDetail_clinicalTab.
  ///
  /// In en, this message translates to:
  /// **'Admissions and prescriptions'**
  String get patientDetail_clinicalTab;

  /// No description provided for @patientDetail_subtitle.
  ///
  /// In en, this message translates to:
  /// **'TC {tcNo} · Protocol {protocolNo}'**
  String patientDetail_subtitle(String tcNo, String protocolNo);

  /// No description provided for @patientDetail_loadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load details: {message}'**
  String patientDetail_loadError(String message);

  /// No description provided for @patientForm_newTitle.
  ///
  /// In en, this message translates to:
  /// **'New record'**
  String get patientForm_newTitle;

  /// No description provided for @patientForm_editTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit record'**
  String get patientForm_editTitle;

  /// No description provided for @patientForm_fillSampleButton.
  ///
  /// In en, this message translates to:
  /// **'Fill sample data'**
  String get patientForm_fillSampleButton;

  /// No description provided for @patientForm_nameLabel.
  ///
  /// In en, this message translates to:
  /// **'First name *'**
  String get patientForm_nameLabel;

  /// No description provided for @patientForm_surnameLabel.
  ///
  /// In en, this message translates to:
  /// **'Last name *'**
  String get patientForm_surnameLabel;

  /// No description provided for @patientForm_tcNoLabel.
  ///
  /// In en, this message translates to:
  /// **'TC Identity No *'**
  String get patientForm_tcNoLabel;

  /// No description provided for @patientForm_invalidTcNoError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid TC identity number'**
  String get patientForm_invalidTcNoError;

  /// No description provided for @patientForm_weightKgLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get patientForm_weightKgLabel;

  /// No description provided for @patientSource_duplicateTcNoError.
  ///
  /// In en, this message translates to:
  /// **'A record with this TC identity number already exists: {name} (Record Id {id}).'**
  String patientSource_duplicateTcNoError(String name, Object id);

  /// No description provided for @transfer_noTcNoError.
  ///
  /// In en, this message translates to:
  /// **'A record without a TC identity number cannot be transferred.'**
  String get transfer_noTcNoError;

  /// No description provided for @transfer_patientExistsError.
  ///
  /// In en, this message translates to:
  /// **'A patient with this TC already exists in PharMed: {name} (PharMed Id {id}).'**
  String transfer_patientExistsError(String name, Object id);

  /// No description provided for @transfer_patientIdMissingError.
  ///
  /// In en, this message translates to:
  /// **'The patient was transferred but its PharMed id could not be read.'**
  String get transfer_patientIdMissingError;

  /// No description provided for @transfer_hospitalizationNoCodeError.
  ///
  /// In en, this message translates to:
  /// **'An admission without an admission code cannot be transferred.'**
  String get transfer_hospitalizationNoCodeError;

  /// No description provided for @transfer_hospitalizationMissingFieldsError.
  ///
  /// In en, this message translates to:
  /// **'The admission is missing {fields}; it cannot be transferred.'**
  String transfer_hospitalizationMissingFieldsError(String fields);

  /// No description provided for @transfer_fieldPhysicalService.
  ///
  /// In en, this message translates to:
  /// **'physical service'**
  String get transfer_fieldPhysicalService;

  /// No description provided for @transfer_fieldInpatientService.
  ///
  /// In en, this message translates to:
  /// **'inpatient service'**
  String get transfer_fieldInpatientService;

  /// No description provided for @transfer_fieldDoctor.
  ///
  /// In en, this message translates to:
  /// **'doctor'**
  String get transfer_fieldDoctor;

  /// No description provided for @transfer_hospitalizationNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'The admission was transferred but not found in PharMed.'**
  String get transfer_hospitalizationNotFoundError;

  /// No description provided for @transfer_prescriptionNoCodeError.
  ///
  /// In en, this message translates to:
  /// **'A prescription without a prescription code cannot be transferred.'**
  String get transfer_prescriptionNoCodeError;

  /// No description provided for @transfer_prescriptionNoItemsError.
  ///
  /// In en, this message translates to:
  /// **'A prescription without items cannot be transferred.'**
  String get transfer_prescriptionNoItemsError;

  /// No description provided for @transfer_itemWithoutTimesError.
  ///
  /// In en, this message translates to:
  /// **'An item has no administration time; the prescription cannot be transferred.'**
  String get transfer_itemWithoutTimesError;

  /// No description provided for @transfer_prescriptionIdMissingError.
  ///
  /// In en, this message translates to:
  /// **'The prescription was transferred but PharMed returned no id.'**
  String get transfer_prescriptionIdMissingError;

  /// No description provided for @demoClinical_prescriptionIdMissingError.
  ///
  /// In en, this message translates to:
  /// **'The prescription was created but no id was returned.'**
  String get demoClinical_prescriptionIdMissingError;

  /// No description provided for @clinical_admitButton.
  ///
  /// In en, this message translates to:
  /// **'Open admission'**
  String get clinical_admitButton;

  /// No description provided for @clinical_transferAllButton.
  ///
  /// In en, this message translates to:
  /// **'Transfer all'**
  String get clinical_transferAllButton;

  /// No description provided for @clinical_allTransferredLabel.
  ///
  /// In en, this message translates to:
  /// **'All in PharMed'**
  String get clinical_allTransferredLabel;

  /// No description provided for @clinical_transferAllSuccess.
  ///
  /// In en, this message translates to:
  /// **'Patient, admissions and prescriptions transferred to PharMed.'**
  String get clinical_transferAllSuccess;

  /// No description provided for @clinical_emptyText.
  ///
  /// In en, this message translates to:
  /// **'No admissions for this record.\nOpen an admission before writing a prescription.'**
  String get clinical_emptyText;

  /// No description provided for @clinical_admittedMessage.
  ///
  /// In en, this message translates to:
  /// **'Admission opened (code {code}).'**
  String clinical_admittedMessage(Object code);

  /// No description provided for @clinical_prescriptionSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Prescription saved (code {code}).'**
  String clinical_prescriptionSavedMessage(Object code);

  /// No description provided for @clinical_writePrescriptionButton.
  ///
  /// In en, this message translates to:
  /// **'Write prescription'**
  String get clinical_writePrescriptionButton;

  /// No description provided for @clinical_transferHospitalizationButton.
  ///
  /// In en, this message translates to:
  /// **'Transfer admission'**
  String get clinical_transferHospitalizationButton;

  /// No description provided for @clinical_hospitalizationTransferredMessage.
  ///
  /// In en, this message translates to:
  /// **'Admission {code} transferred to PharMed.'**
  String clinical_hospitalizationTransferredMessage(Object code);

  /// No description provided for @clinical_prescriptionTransferredMessage.
  ///
  /// In en, this message translates to:
  /// **'Prescription {code} transferred to PharMed.'**
  String clinical_prescriptionTransferredMessage(Object code);

  /// No description provided for @clinical_inPharmedTooltip.
  ///
  /// In en, this message translates to:
  /// **'In PharMed'**
  String get clinical_inPharmedTooltip;

  /// No description provided for @clinical_transferPrescriptionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Transfer prescription'**
  String get clinical_transferPrescriptionTooltip;

  /// No description provided for @clinical_notTransferredChip.
  ///
  /// In en, this message translates to:
  /// **'Not transferred'**
  String get clinical_notTransferredChip;

  /// No description provided for @clinical_pharmedRegisteredTooltip.
  ///
  /// In en, this message translates to:
  /// **'Registered in PharMed (Id {id})'**
  String clinical_pharmedRegisteredTooltip(Object id);

  /// No description provided for @clinical_notInPharmedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Not in PharMed'**
  String get clinical_notInPharmedTooltip;

  /// No description provided for @clinical_busy_transferPatient.
  ///
  /// In en, this message translates to:
  /// **'Transferring patient…'**
  String get clinical_busy_transferPatient;

  /// No description provided for @clinical_busy_transferHospitalization.
  ///
  /// In en, this message translates to:
  /// **'Transferring admission…'**
  String get clinical_busy_transferHospitalization;

  /// No description provided for @clinical_busy_transferPrescription.
  ///
  /// In en, this message translates to:
  /// **'Transferring prescription…'**
  String get clinical_busy_transferPrescription;

  /// No description provided for @clinical_busy_transferAll.
  ///
  /// In en, this message translates to:
  /// **'Transferring everything…'**
  String get clinical_busy_transferAll;

  /// No description provided for @clinical_otherOperationError.
  ///
  /// In en, this message translates to:
  /// **'Another operation is in progress.'**
  String get clinical_otherOperationError;

  /// No description provided for @clinical_hospitalizationPrefixedError.
  ///
  /// In en, this message translates to:
  /// **'Admission {code}: {message}'**
  String clinical_hospitalizationPrefixedError(Object code, String message);

  /// No description provided for @clinical_prescriptionPrefixedError.
  ///
  /// In en, this message translates to:
  /// **'Prescription {code}: {message}'**
  String clinical_prescriptionPrefixedError(Object code, String message);

  /// No description provided for @pharmedClinical_readOnlyLabel.
  ///
  /// In en, this message translates to:
  /// **'PharMed records'**
  String get pharmedClinical_readOnlyLabel;

  /// No description provided for @pharmedClinical_emptyText.
  ///
  /// In en, this message translates to:
  /// **'No admissions for this patient in PharMed.'**
  String get pharmedClinical_emptyText;

  /// No description provided for @pharmedClinical_dischargedLabel.
  ///
  /// In en, this message translates to:
  /// **'Discharged {date}'**
  String pharmedClinical_dischargedLabel(String date);

  /// No description provided for @pharmedClinical_itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} item(s)'**
  String pharmedClinical_itemCount(int count);

  /// No description provided for @pharmedClinical_itemsDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'PharMed prescription {code}'**
  String pharmedClinical_itemsDialogTitle(Object code);

  /// No description provided for @admission_info.
  ///
  /// In en, this message translates to:
  /// **'The admission is opened in this system. Transfer to PharMed is done separately.'**
  String get admission_info;

  /// No description provided for @admission_physicalServiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Physical service *'**
  String get admission_physicalServiceLabel;

  /// No description provided for @admission_inpatientServiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Inpatient service *'**
  String get admission_inpatientServiceLabel;

  /// No description provided for @admission_roomLabel.
  ///
  /// In en, this message translates to:
  /// **'Room *'**
  String get admission_roomLabel;

  /// No description provided for @admission_roomLoadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Room (loading…)'**
  String get admission_roomLoadingLabel;

  /// No description provided for @admission_bedLabel.
  ///
  /// In en, this message translates to:
  /// **'Bed *'**
  String get admission_bedLabel;

  /// No description provided for @admission_bedLoadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Bed (loading…)'**
  String get admission_bedLoadingLabel;

  /// No description provided for @admission_doctorLabel.
  ///
  /// In en, this message translates to:
  /// **'Doctor *'**
  String get admission_doctorLabel;

  /// No description provided for @admission_dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Admission date'**
  String get admission_dateLabel;

  /// No description provided for @admission_babyCheckbox.
  ///
  /// In en, this message translates to:
  /// **'Baby'**
  String get admission_babyCheckbox;

  /// No description provided for @admissionEdit_button.
  ///
  /// In en, this message translates to:
  /// **'Edit admission'**
  String get admissionEdit_button;

  /// No description provided for @admissionEdit_title.
  ///
  /// In en, this message translates to:
  /// **'Edit admission'**
  String get admissionEdit_title;

  /// No description provided for @admissionEdit_info.
  ///
  /// In en, this message translates to:
  /// **'Change the service, room or bed. The change is saved in this system.'**
  String get admissionEdit_info;

  /// No description provided for @admissionEdit_infoInPharmed.
  ///
  /// In en, this message translates to:
  /// **'Change the service, room or bed. This admission is in PharMed; the change is sent to PharMed as well.'**
  String get admissionEdit_infoInPharmed;

  /// No description provided for @admissionEdit_savedMessage.
  ///
  /// In en, this message translates to:
  /// **'Admission {code} updated.'**
  String admissionEdit_savedMessage(Object code);

  /// No description provided for @admissionEdit_syncedMessage.
  ///
  /// In en, this message translates to:
  /// **'Admission {code} updated in PharMed.'**
  String admissionEdit_syncedMessage(Object code);

  /// No description provided for @admissionEdit_syncFailedError.
  ///
  /// In en, this message translates to:
  /// **'Admission {code} was updated here but not in PharMed: {message}'**
  String admissionEdit_syncFailedError(Object code, String message);

  /// No description provided for @admissionEdit_outOfSyncWarning.
  ///
  /// In en, this message translates to:
  /// **'The admission in PharMed has a different service, room, bed or doctor.'**
  String get admissionEdit_outOfSyncWarning;

  /// No description provided for @admissionEdit_syncButton.
  ///
  /// In en, this message translates to:
  /// **'Transfer update'**
  String get admissionEdit_syncButton;

  /// No description provided for @admissionEdit_noIdError.
  ///
  /// In en, this message translates to:
  /// **'The admission has no id; it cannot be updated.'**
  String get admissionEdit_noIdError;

  /// No description provided for @clinical_busy_syncHospitalization.
  ///
  /// In en, this message translates to:
  /// **'Updating admission in PharMed…'**
  String get clinical_busy_syncHospitalization;

  /// No description provided for @pharmedEdit_info.
  ///
  /// In en, this message translates to:
  /// **'The admission is updated in PharMed.'**
  String get pharmedEdit_info;

  /// No description provided for @pharmedEdit_infoMirrored.
  ///
  /// In en, this message translates to:
  /// **'The admission is updated in PharMed; the change is applied to this system\'s record as well.'**
  String get pharmedEdit_infoMirrored;

  /// No description provided for @pharmedEdit_mirroredMessage.
  ///
  /// In en, this message translates to:
  /// **'Admission {code} updated in PharMed and in this system.'**
  String pharmedEdit_mirroredMessage(Object code);

  /// No description provided for @pharmedEdit_mirrorFailedError.
  ///
  /// In en, this message translates to:
  /// **'Admission {code} was updated in PharMed but not in this system: {message}'**
  String pharmedEdit_mirrorFailedError(Object code, String message);

  /// No description provided for @pharmedEdit_outOfSyncWarning.
  ///
  /// In en, this message translates to:
  /// **'This system\'s record of the admission has a different service, room, bed or doctor.'**
  String get pharmedEdit_outOfSyncWarning;

  /// No description provided for @pharmedEdit_mirrorButton.
  ///
  /// In en, this message translates to:
  /// **'Apply to this system'**
  String get pharmedEdit_mirrorButton;

  /// No description provided for @pharmedEdit_mirrorSuccess.
  ///
  /// In en, this message translates to:
  /// **'Admission {code} applied to this system.'**
  String pharmedEdit_mirrorSuccess(Object code);

  /// No description provided for @pharmedEdit_mirrorCheckError.
  ///
  /// In en, this message translates to:
  /// **'Could not check this system\'s record: {message}'**
  String pharmedEdit_mirrorCheckError(String message);

  /// No description provided for @prescriptionForm_header.
  ///
  /// In en, this message translates to:
  /// **'{name} · Admission {code} · {service} · {date}'**
  String prescriptionForm_header(String name, Object code, String service, String date);

  /// No description provided for @prescriptionForm_doctorRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Select a doctor.'**
  String get prescriptionForm_doctorRequiredError;

  /// No description provided for @prescriptionForm_addItemButton.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get prescriptionForm_addItemButton;

  /// No description provided for @prescriptionForm_saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save prescription'**
  String get prescriptionForm_saveButton;

  /// No description provided for @prescriptionForm_medicineLabel.
  ///
  /// In en, this message translates to:
  /// **'Medicine *'**
  String get prescriptionForm_medicineLabel;

  /// No description provided for @prescriptionForm_doseLabel.
  ///
  /// In en, this message translates to:
  /// **'Dose *'**
  String get prescriptionForm_doseLabel;

  /// No description provided for @prescriptionForm_requestTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get prescriptionForm_requestTypeLabel;

  /// No description provided for @prescriptionForm_removeItemTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get prescriptionForm_removeItemTooltip;

  /// No description provided for @prescriptionForm_timesLabel.
  ///
  /// In en, this message translates to:
  /// **'Times ({count}/{max}):'**
  String prescriptionForm_timesLabel(int count, int max);

  /// No description provided for @prescriptionForm_addTimeChip.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get prescriptionForm_addTimeChip;

  /// No description provided for @prescriptionForm_itemInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Medicine, a dose greater than 0 and at least one time are required.'**
  String get prescriptionForm_itemInvalidError;

  /// No description provided for @prescription_firstDoseEmergencyFlag.
  ///
  /// In en, this message translates to:
  /// **'First dose urgent'**
  String get prescription_firstDoseEmergencyFlag;

  /// No description provided for @prescription_askDoctorFlag.
  ///
  /// In en, this message translates to:
  /// **'Ask the doctor'**
  String get prescription_askDoctorFlag;

  /// No description provided for @prescription_whenNeededFlag.
  ///
  /// In en, this message translates to:
  /// **'When needed'**
  String get prescription_whenNeededFlag;

  /// No description provided for @prescriptionItems_empty.
  ///
  /// In en, this message translates to:
  /// **'No items.'**
  String get prescriptionItems_empty;

  /// No description provided for @prescriptionItems_medicineFallback.
  ///
  /// In en, this message translates to:
  /// **'Medicine {id}'**
  String prescriptionItems_medicineFallback(Object id);

  /// No description provided for @prescriptionItems_noTimes.
  ///
  /// In en, this message translates to:
  /// **'No times'**
  String get prescriptionItems_noTimes;

  /// No description provided for @prescriptionItems_doseCaption.
  ///
  /// In en, this message translates to:
  /// **'dose'**
  String get prescriptionItems_doseCaption;
}

class _SimLocalizationsDelegate extends LocalizationsDelegate<SimLocalizations> {
  const _SimLocalizationsDelegate();

  @override
  Future<SimLocalizations> load(Locale locale) {
    return SynchronousFuture<SimLocalizations>(lookupSimLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'fr', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_SimLocalizationsDelegate old) => false;
}

SimLocalizations lookupSimLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return SimLocalizationsEn();
    case 'fr':
      return SimLocalizationsFr();
    case 'tr':
      return SimLocalizationsTr();
  }

  throw FlutterError(
    'SimLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
