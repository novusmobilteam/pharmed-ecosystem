// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'sim_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SimLocalizationsEn extends SimLocalizations {
  SimLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get app_displayName => 'Patient Registry';

  @override
  String get language_menuTooltip => 'Language';

  @override
  String get common_cancelButton => 'Cancel';

  @override
  String get common_saveButton => 'Save';

  @override
  String get common_closeButton => 'Close';

  @override
  String get common_retryButton => 'Retry';

  @override
  String get common_refreshTooltip => 'Refresh';

  @override
  String get common_requiredFieldError => 'Required field';

  @override
  String get common_descriptionLabel => 'Description';

  @override
  String get common_noPrescriptions => 'No prescriptions.';

  @override
  String get common_itemsTooltip => 'Items';

  @override
  String common_hospitalizationTitle(Object code) {
    return 'Admission $code';
  }

  @override
  String common_prescriptionTitle(Object code) {
    return 'Prescription $code';
  }

  @override
  String common_placeLabel(String service, String room, String bed) {
    return '$service · Room $room / Bed $bed';
  }

  @override
  String common_transferFailedError(String message) {
    return 'Not transferred: $message';
  }

  @override
  String common_pharmedCheckFailedError(String message) {
    return 'PharMed check failed: $message';
  }

  @override
  String common_hospitalizationsLoadError(String message) {
    return 'Could not load admissions: $message';
  }

  @override
  String common_prescriptionsLoadError(String message) {
    return 'Could not load prescriptions: $message';
  }

  @override
  String common_itemsLoadError(String message) {
    return 'Could not load items: $message';
  }

  @override
  String common_prescriptionItemsLoadError(String message) {
    return 'Could not load prescription items: $message';
  }

  @override
  String get common_unexpectedError => 'Unexpected state';

  @override
  String common_serviceFallback(Object id) {
    return 'Service #$id';
  }

  @override
  String common_doctorFallback(Object id) {
    return 'Doctor #$id';
  }

  @override
  String get enumCore_genderFemale => 'Female';

  @override
  String get enumCore_genderMale => 'Male';

  @override
  String get enumCore_genderUnknown => 'Not specified';

  @override
  String get enumCore_requestTypeNormal => 'Normal';

  @override
  String get enumCore_requestTypeEmergency => 'Urgent';

  @override
  String get login_subtitle => 'Sign in with your PharMed account';

  @override
  String get login_usernameLabel => 'Username / e-mail';

  @override
  String get login_passwordLabel => 'Password';

  @override
  String get login_showPasswordTooltip => 'Show';

  @override
  String get login_hidePasswordTooltip => 'Hide';

  @override
  String get login_missingCredentialsError => 'Enter username and password.';

  @override
  String get login_signInButton => 'Sign in';

  @override
  String login_versionLabel(String version, String flavor) {
    return 'Version $version · $flavor';
  }

  @override
  String get patients_logoutTooltip => 'Sign out';

  @override
  String get patients_recordsTab => 'Records';

  @override
  String get patients_pharmedTab => 'PharMed patients';

  @override
  String get patients_newRecordButton => 'New record';

  @override
  String get patients_recordIdLabel => 'Record Id';

  @override
  String get patients_pharmedIdLabel => 'PharMed Patient Id';

  @override
  String get patients_transferButton => 'Transfer to PharMed';

  @override
  String get patients_transferConfirmButton => 'Transfer';

  @override
  String get patients_editButton => 'Edit';

  @override
  String get patients_deleteButton => 'Delete';

  @override
  String get patients_deleteDialogTitle => 'Delete record';

  @override
  String patients_deleteDialogBody(String name, String tcNo) {
    return 'The record of $name (TC $tcNo) will be deleted. A patient already transferred to PharMed is not affected.';
  }

  @override
  String patients_transferDialogBody(String name, String tcNo) {
    return '$name (TC $tcNo) will be created as a new patient in PharMed.';
  }

  @override
  String patients_savedMessage(String name) {
    return '$name saved.';
  }

  @override
  String patients_updatedMessage(String name) {
    return '$name updated.';
  }

  @override
  String patients_deletedMessage(String name) {
    return '$name deleted.';
  }

  @override
  String patients_deleteFailedError(String message) {
    return 'Could not delete: $message';
  }

  @override
  String patients_transferredMessage(String name) {
    return '$name transferred to PharMed.';
  }

  @override
  String get patients_status_noTcNo => 'No TC identity number; cannot be transferred.';

  @override
  String get patients_status_checking => 'Checking TC in PharMed…';

  @override
  String patients_status_inPharmed(String matches) {
    return 'Registered in PharMed: $matches';
  }

  @override
  String get patients_status_notInPharmed => 'No patient with this TC in PharMed.';

  @override
  String get patientBrowser_searchHint => 'Search by patient name';

  @override
  String get patientBrowser_noPatients => 'No patients.';

  @override
  String patientBrowser_noResults(String query) {
    return 'No patients found for \"$query\".';
  }

  @override
  String get patientBrowser_nameColumn => 'Full Name';

  @override
  String get patientBrowser_tcNoColumn => 'TC Identity No';

  @override
  String get patientBrowser_protocolNoColumn => 'Protocol No';

  @override
  String get patientBrowser_birthDateColumn => 'Date of Birth';

  @override
  String get patientBrowser_genderColumn => 'Gender';

  @override
  String patientBrowser_totalCount(int count) {
    return 'Total patients: $count';
  }

  @override
  String get patientBrowser_prevPageTooltip => 'Previous page';

  @override
  String get patientBrowser_nextPageTooltip => 'Next page';

  @override
  String get patient_protocolNoLabel => 'Protocol No';

  @override
  String get patient_birthDateLabel => 'Date of Birth';

  @override
  String get patient_genderLabel => 'Gender';

  @override
  String get patient_weightLabel => 'Weight';

  @override
  String get patient_phoneLabel => 'Phone';

  @override
  String get patient_motherNameLabel => 'Mother\'s Name';

  @override
  String get patient_fatherNameLabel => 'Father\'s Name';

  @override
  String get patient_addressLabel => 'Address';

  @override
  String get patientDetail_emptyHint => 'Select a patient from the list to see details.';

  @override
  String get patientDetail_infoTab => 'Details';

  @override
  String get patientDetail_clinicalTab => 'Admissions and prescriptions';

  @override
  String patientDetail_subtitle(String tcNo, String protocolNo) {
    return 'TC $tcNo · Protocol $protocolNo';
  }

  @override
  String patientDetail_loadError(String message) {
    return 'Could not load details: $message';
  }

  @override
  String get patientForm_newTitle => 'New record';

  @override
  String get patientForm_editTitle => 'Edit record';

  @override
  String get patientForm_fillSampleButton => 'Fill sample data';

  @override
  String get patientForm_nameLabel => 'First name *';

  @override
  String get patientForm_surnameLabel => 'Last name *';

  @override
  String get patientForm_tcNoLabel => 'TC Identity No *';

  @override
  String get patientForm_invalidTcNoError => 'Enter a valid TC identity number';

  @override
  String get patientForm_weightKgLabel => 'Weight (kg)';

  @override
  String patientSource_duplicateTcNoError(String name, Object id) {
    return 'A record with this TC identity number already exists: $name (Record Id $id).';
  }

  @override
  String get transfer_noTcNoError => 'A record without a TC identity number cannot be transferred.';

  @override
  String transfer_patientExistsError(String name, Object id) {
    return 'A patient with this TC already exists in PharMed: $name (PharMed Id $id).';
  }

  @override
  String get transfer_patientIdMissingError => 'The patient was transferred but its PharMed id could not be read.';

  @override
  String get transfer_hospitalizationNoCodeError => 'An admission without an admission code cannot be transferred.';

  @override
  String transfer_hospitalizationMissingFieldsError(String fields) {
    return 'The admission is missing $fields; it cannot be transferred.';
  }

  @override
  String get transfer_fieldPhysicalService => 'physical service';

  @override
  String get transfer_fieldInpatientService => 'inpatient service';

  @override
  String get transfer_fieldDoctor => 'doctor';

  @override
  String get transfer_hospitalizationNotFoundError => 'The admission was transferred but not found in PharMed.';

  @override
  String get transfer_prescriptionNoCodeError => 'A prescription without a prescription code cannot be transferred.';

  @override
  String get transfer_prescriptionNoItemsError => 'A prescription without items cannot be transferred.';

  @override
  String get transfer_itemWithoutTimesError =>
      'An item has no administration time; the prescription cannot be transferred.';

  @override
  String get transfer_prescriptionIdMissingError => 'The prescription was transferred but PharMed returned no id.';

  @override
  String get demoClinical_prescriptionIdMissingError => 'The prescription was created but no id was returned.';

  @override
  String get clinical_admitButton => 'Open admission';

  @override
  String get clinical_transferAllButton => 'Transfer all';

  @override
  String get clinical_allTransferredLabel => 'All in PharMed';

  @override
  String get clinical_transferAllSuccess => 'Patient, admissions and prescriptions transferred to PharMed.';

  @override
  String get clinical_emptyText => 'No admissions for this record.\nOpen an admission before writing a prescription.';

  @override
  String clinical_admittedMessage(Object code) {
    return 'Admission opened (code $code).';
  }

  @override
  String clinical_prescriptionSavedMessage(Object code) {
    return 'Prescription saved (code $code).';
  }

  @override
  String get clinical_writePrescriptionButton => 'Write prescription';

  @override
  String get clinical_transferHospitalizationButton => 'Transfer admission';

  @override
  String clinical_hospitalizationTransferredMessage(Object code) {
    return 'Admission $code transferred to PharMed.';
  }

  @override
  String clinical_prescriptionTransferredMessage(Object code) {
    return 'Prescription $code transferred to PharMed.';
  }

  @override
  String get clinical_inPharmedTooltip => 'In PharMed';

  @override
  String get clinical_transferPrescriptionTooltip => 'Transfer prescription';

  @override
  String get clinical_notTransferredChip => 'Not transferred';

  @override
  String clinical_pharmedRegisteredTooltip(Object id) {
    return 'Registered in PharMed (Id $id)';
  }

  @override
  String get clinical_notInPharmedTooltip => 'Not in PharMed';

  @override
  String get clinical_busy_transferPatient => 'Transferring patient…';

  @override
  String get clinical_busy_transferHospitalization => 'Transferring admission…';

  @override
  String get clinical_busy_transferPrescription => 'Transferring prescription…';

  @override
  String get clinical_busy_transferAll => 'Transferring everything…';

  @override
  String get clinical_otherOperationError => 'Another operation is in progress.';

  @override
  String clinical_hospitalizationPrefixedError(Object code, String message) {
    return 'Admission $code: $message';
  }

  @override
  String clinical_prescriptionPrefixedError(Object code, String message) {
    return 'Prescription $code: $message';
  }

  @override
  String get pharmedClinical_readOnlyLabel => 'PharMed records';

  @override
  String get pharmedClinical_emptyText => 'No admissions for this patient in PharMed.';

  @override
  String pharmedClinical_dischargedLabel(String date) {
    return 'Discharged $date';
  }

  @override
  String pharmedClinical_itemCount(int count) {
    return '$count item(s)';
  }

  @override
  String pharmedClinical_itemsDialogTitle(Object code) {
    return 'PharMed prescription $code';
  }

  @override
  String get admission_info => 'The admission is opened in this system. Transfer to PharMed is done separately.';

  @override
  String get admission_physicalServiceLabel => 'Physical service *';

  @override
  String get admission_inpatientServiceLabel => 'Inpatient service *';

  @override
  String get admission_roomLabel => 'Room *';

  @override
  String get admission_roomLoadingLabel => 'Room (loading…)';

  @override
  String get admission_bedLabel => 'Bed *';

  @override
  String get admission_bedLoadingLabel => 'Bed (loading…)';

  @override
  String get admission_doctorLabel => 'Doctor *';

  @override
  String get admission_dateLabel => 'Admission date';

  @override
  String get admission_babyCheckbox => 'Baby';

  @override
  String get admissionEdit_button => 'Edit admission';

  @override
  String get admissionEdit_title => 'Edit admission';

  @override
  String get admissionEdit_info => 'Change the service, room or bed. The change is saved in this system.';

  @override
  String get admissionEdit_infoInPharmed =>
      'Change the service, room or bed. This admission is in PharMed; the change is sent to PharMed as well.';

  @override
  String admissionEdit_savedMessage(Object code) {
    return 'Admission $code updated.';
  }

  @override
  String admissionEdit_syncedMessage(Object code) {
    return 'Admission $code updated in PharMed.';
  }

  @override
  String admissionEdit_syncFailedError(Object code, String message) {
    return 'Admission $code was updated here but not in PharMed: $message';
  }

  @override
  String get admissionEdit_outOfSyncWarning => 'The admission in PharMed has a different service, room, bed or doctor.';

  @override
  String get admissionEdit_syncButton => 'Transfer update';

  @override
  String get admissionEdit_noIdError => 'The admission has no id; it cannot be updated.';

  @override
  String get clinical_busy_syncHospitalization => 'Updating admission in PharMed…';

  @override
  String get pharmedEdit_info => 'The admission is updated in PharMed.';

  @override
  String get pharmedEdit_infoMirrored =>
      'The admission is updated in PharMed; the change is applied to this system\'s record as well.';

  @override
  String pharmedEdit_mirroredMessage(Object code) {
    return 'Admission $code updated in PharMed and in this system.';
  }

  @override
  String pharmedEdit_mirrorFailedError(Object code, String message) {
    return 'Admission $code was updated in PharMed but not in this system: $message';
  }

  @override
  String get pharmedEdit_outOfSyncWarning =>
      'This system\'s record of the admission has a different service, room, bed or doctor.';

  @override
  String get pharmedEdit_mirrorButton => 'Apply to this system';

  @override
  String pharmedEdit_mirrorSuccess(Object code) {
    return 'Admission $code applied to this system.';
  }

  @override
  String pharmedEdit_mirrorCheckError(String message) {
    return 'Could not check this system\'s record: $message';
  }

  @override
  String prescriptionForm_header(String name, Object code, String service, String date) {
    return '$name · Admission $code · $service · $date';
  }

  @override
  String get prescriptionForm_doctorRequiredError => 'Select a doctor.';

  @override
  String get prescriptionForm_addItemButton => 'Add item';

  @override
  String get prescriptionForm_saveButton => 'Save prescription';

  @override
  String get prescriptionForm_medicineLabel => 'Medicine *';

  @override
  String get prescriptionForm_doseLabel => 'Dose *';

  @override
  String get prescriptionForm_requestTypeLabel => 'Request';

  @override
  String get prescriptionForm_removeItemTooltip => 'Remove item';

  @override
  String prescriptionForm_timesLabel(int count, int max) {
    return 'Times ($count/$max):';
  }

  @override
  String get prescriptionForm_addTimeChip => 'Time';

  @override
  String get prescriptionForm_itemInvalidError => 'Medicine, a dose greater than 0 and at least one time are required.';

  @override
  String get prescription_firstDoseEmergencyFlag => 'First dose urgent';

  @override
  String get prescription_askDoctorFlag => 'Ask the doctor';

  @override
  String get prescription_whenNeededFlag => 'When needed';

  @override
  String get prescriptionItems_empty => 'No items.';

  @override
  String prescriptionItems_medicineFallback(Object id) {
    return 'Medicine $id';
  }

  @override
  String get prescriptionItems_noTimes => 'No times';

  @override
  String get prescriptionItems_doseCaption => 'dose';
}
