// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'sim_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class SimLocalizationsFr extends SimLocalizations {
  SimLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get app_displayName => 'Registre des patients';

  @override
  String get language_menuTooltip => 'Langue';

  @override
  String get common_cancelButton => 'Annuler';

  @override
  String get common_saveButton => 'Enregistrer';

  @override
  String get common_closeButton => 'Fermer';

  @override
  String get common_retryButton => 'Réessayer';

  @override
  String get common_refreshTooltip => 'Actualiser';

  @override
  String get common_requiredFieldError => 'Champ obligatoire';

  @override
  String get common_descriptionLabel => 'Description';

  @override
  String get common_noPrescriptions => 'Aucune ordonnance.';

  @override
  String get common_itemsTooltip => 'Lignes';

  @override
  String common_hospitalizationTitle(Object code) {
    return 'Hospitalisation $code';
  }

  @override
  String common_prescriptionTitle(Object code) {
    return 'Ordonnance $code';
  }

  @override
  String common_placeLabel(String service, String room, String bed) {
    return '$service · Chambre $room / Lit $bed';
  }

  @override
  String common_transferFailedError(String message) {
    return 'Non transféré : $message';
  }

  @override
  String common_pharmedCheckFailedError(String message) {
    return 'Échec de la vérification PharMed : $message';
  }

  @override
  String common_hospitalizationsLoadError(String message) {
    return 'Impossible de charger les hospitalisations : $message';
  }

  @override
  String common_prescriptionsLoadError(String message) {
    return 'Impossible de charger les ordonnances : $message';
  }

  @override
  String common_itemsLoadError(String message) {
    return 'Impossible de charger les lignes : $message';
  }

  @override
  String common_prescriptionItemsLoadError(String message) {
    return 'Impossible de charger les lignes d\'ordonnance : $message';
  }

  @override
  String get common_unexpectedError => 'État inattendu';

  @override
  String common_serviceFallback(Object id) {
    return 'Service #$id';
  }

  @override
  String common_doctorFallback(Object id) {
    return 'Médecin #$id';
  }

  @override
  String get enumCore_genderFemale => 'Femme';

  @override
  String get enumCore_genderMale => 'Homme';

  @override
  String get enumCore_genderUnknown => 'Non précisé';

  @override
  String get enumCore_requestTypeNormal => 'Normal';

  @override
  String get enumCore_requestTypeEmergency => 'Urgent';

  @override
  String get login_subtitle => 'Connectez-vous avec votre compte PharMed';

  @override
  String get login_usernameLabel => 'Nom d\'utilisateur / e-mail';

  @override
  String get login_passwordLabel => 'Mot de passe';

  @override
  String get login_showPasswordTooltip => 'Afficher';

  @override
  String get login_hidePasswordTooltip => 'Masquer';

  @override
  String get login_missingCredentialsError => 'Saisissez le nom d\'utilisateur et le mot de passe.';

  @override
  String get login_signInButton => 'Se connecter';

  @override
  String login_versionLabel(String version, String flavor) {
    return 'Version $version · $flavor';
  }

  @override
  String get patients_logoutTooltip => 'Se déconnecter';

  @override
  String get patients_recordsTab => 'Dossiers';

  @override
  String get patients_pharmedTab => 'Patients PharMed';

  @override
  String get patients_newRecordButton => 'Nouveau dossier';

  @override
  String get patients_recordIdLabel => 'Id du dossier';

  @override
  String get patients_pharmedIdLabel => 'Id patient PharMed';

  @override
  String get patients_transferButton => 'Transférer vers PharMed';

  @override
  String get patients_transferConfirmButton => 'Transférer';

  @override
  String get patients_editButton => 'Modifier';

  @override
  String get patients_deleteButton => 'Supprimer';

  @override
  String get patients_deleteDialogTitle => 'Supprimer le dossier';

  @override
  String patients_deleteDialogBody(String name, String tcNo) {
    return 'Le dossier de $name (TC $tcNo) sera supprimé. Un patient déjà transféré vers PharMed n\'est pas affecté.';
  }

  @override
  String patients_transferDialogBody(String name, String tcNo) {
    return '$name (TC $tcNo) sera créé comme nouveau patient dans PharMed.';
  }

  @override
  String patients_savedMessage(String name) {
    return '$name enregistré.';
  }

  @override
  String patients_updatedMessage(String name) {
    return '$name mis à jour.';
  }

  @override
  String patients_deletedMessage(String name) {
    return '$name supprimé.';
  }

  @override
  String patients_deleteFailedError(String message) {
    return 'Suppression impossible : $message';
  }

  @override
  String patients_transferredMessage(String name) {
    return '$name transféré vers PharMed.';
  }

  @override
  String get patients_status_noTcNo => 'Pas de numéro d\'identité TC ; transfert impossible.';

  @override
  String get patients_status_checking => 'Vérification du TC dans PharMed…';

  @override
  String patients_status_inPharmed(String matches) {
    return 'Enregistré dans PharMed : $matches';
  }

  @override
  String get patients_status_notInPharmed => 'Aucun patient avec ce TC dans PharMed.';

  @override
  String get patientBrowser_searchHint => 'Rechercher par nom du patient';

  @override
  String get patientBrowser_noPatients => 'Aucun patient.';

  @override
  String patientBrowser_noResults(String query) {
    return 'Aucun patient trouvé pour « $query ».';
  }

  @override
  String get patientBrowser_nameColumn => 'Nom complet';

  @override
  String get patientBrowser_tcNoColumn => 'N° d\'identité TC';

  @override
  String get patientBrowser_protocolNoColumn => 'N° de protocole';

  @override
  String get patientBrowser_birthDateColumn => 'Date de naissance';

  @override
  String get patientBrowser_genderColumn => 'Sexe';

  @override
  String patientBrowser_totalCount(int count) {
    return 'Total des patients : $count';
  }

  @override
  String get patientBrowser_prevPageTooltip => 'Page précédente';

  @override
  String get patientBrowser_nextPageTooltip => 'Page suivante';

  @override
  String get patient_protocolNoLabel => 'N° de protocole';

  @override
  String get patient_birthDateLabel => 'Date de naissance';

  @override
  String get patient_genderLabel => 'Sexe';

  @override
  String get patient_weightLabel => 'Poids';

  @override
  String get patient_phoneLabel => 'Téléphone';

  @override
  String get patient_motherNameLabel => 'Nom de la mère';

  @override
  String get patient_fatherNameLabel => 'Nom du père';

  @override
  String get patient_addressLabel => 'Adresse';

  @override
  String get patientDetail_emptyHint => 'Sélectionnez un patient dans la liste pour voir les détails.';

  @override
  String get patientDetail_infoTab => 'Informations';

  @override
  String get patientDetail_clinicalTab => 'Hospitalisations et ordonnances';

  @override
  String patientDetail_subtitle(String tcNo, String protocolNo) {
    return 'TC $tcNo · Protocole $protocolNo';
  }

  @override
  String patientDetail_loadError(String message) {
    return 'Impossible de charger les détails : $message';
  }

  @override
  String get patientForm_newTitle => 'Nouveau dossier';

  @override
  String get patientForm_editTitle => 'Modifier le dossier';

  @override
  String get patientForm_fillSampleButton => 'Remplir avec un exemple';

  @override
  String get patientForm_nameLabel => 'Prénom *';

  @override
  String get patientForm_surnameLabel => 'Nom *';

  @override
  String get patientForm_tcNoLabel => 'N° d\'identité TC *';

  @override
  String get patientForm_invalidTcNoError => 'Saisissez un numéro d\'identité TC valide';

  @override
  String get patientForm_weightKgLabel => 'Poids (kg)';

  @override
  String patientSource_duplicateTcNoError(String name, Object id) {
    return 'Un dossier avec ce numéro d\'identité TC existe déjà : $name (Id du dossier $id).';
  }

  @override
  String get transfer_noTcNoError => 'Un dossier sans numéro d\'identité TC ne peut pas être transféré.';

  @override
  String transfer_patientExistsError(String name, Object id) {
    return 'Un patient avec ce TC existe déjà dans PharMed : $name (Id PharMed $id).';
  }

  @override
  String get transfer_patientIdMissingError => 'Le patient a été transféré mais son id PharMed n\'a pas pu être lu.';

  @override
  String get transfer_hospitalizationNoCodeError => 'Une hospitalisation sans code ne peut pas être transférée.';

  @override
  String transfer_hospitalizationMissingFieldsError(String fields) {
    return 'Il manque $fields à l\'hospitalisation ; transfert impossible.';
  }

  @override
  String get transfer_fieldPhysicalService => 'service physique';

  @override
  String get transfer_fieldInpatientService => 'service d\'hospitalisation';

  @override
  String get transfer_fieldDoctor => 'médecin';

  @override
  String get transfer_hospitalizationNotFoundError =>
      'L\'hospitalisation a été transférée mais introuvable dans PharMed.';

  @override
  String get transfer_prescriptionNoCodeError => 'Une ordonnance sans code ne peut pas être transférée.';

  @override
  String get transfer_prescriptionNoItemsError => 'Une ordonnance sans lignes ne peut pas être transférée.';

  @override
  String get transfer_itemWithoutTimesError =>
      'Une ligne n\'a pas d\'heure d\'administration ; l\'ordonnance ne peut pas être transférée.';

  @override
  String get transfer_prescriptionIdMissingError =>
      'L\'ordonnance a été transférée mais PharMed n\'a renvoyé aucun id.';

  @override
  String get demoClinical_prescriptionIdMissingError => 'L\'ordonnance a été créée mais aucun id n\'a été renvoyé.';

  @override
  String get clinical_admitButton => 'Ouvrir une hospitalisation';

  @override
  String get clinical_transferAllButton => 'Tout transférer';

  @override
  String get clinical_allTransferredLabel => 'Tout est dans PharMed';

  @override
  String get clinical_transferAllSuccess => 'Patient, hospitalisations et ordonnances transférés vers PharMed.';

  @override
  String get clinical_emptyText =>
      'Aucune hospitalisation pour ce dossier.\nOuvrez une hospitalisation avant de rédiger une ordonnance.';

  @override
  String clinical_admittedMessage(Object code) {
    return 'Hospitalisation ouverte (code $code).';
  }

  @override
  String clinical_prescriptionSavedMessage(Object code) {
    return 'Ordonnance enregistrée (code $code).';
  }

  @override
  String get clinical_writePrescriptionButton => 'Rédiger une ordonnance';

  @override
  String get clinical_transferHospitalizationButton => 'Transférer l\'hospitalisation';

  @override
  String clinical_hospitalizationTransferredMessage(Object code) {
    return 'Hospitalisation $code transférée vers PharMed.';
  }

  @override
  String clinical_prescriptionTransferredMessage(Object code) {
    return 'Ordonnance $code transférée vers PharMed.';
  }

  @override
  String get clinical_inPharmedTooltip => 'Dans PharMed';

  @override
  String get clinical_transferPrescriptionTooltip => 'Transférer l\'ordonnance';

  @override
  String get clinical_notTransferredChip => 'Non transféré';

  @override
  String clinical_pharmedRegisteredTooltip(Object id) {
    return 'Enregistré dans PharMed (Id $id)';
  }

  @override
  String get clinical_notInPharmedTooltip => 'Absent de PharMed';

  @override
  String get clinical_busy_transferPatient => 'Transfert du patient…';

  @override
  String get clinical_busy_transferHospitalization => 'Transfert de l\'hospitalisation…';

  @override
  String get clinical_busy_transferPrescription => 'Transfert de l\'ordonnance…';

  @override
  String get clinical_busy_transferAll => 'Transfert de l\'ensemble…';

  @override
  String get clinical_otherOperationError => 'Une autre opération est en cours.';

  @override
  String clinical_hospitalizationPrefixedError(Object code, String message) {
    return 'Hospitalisation $code : $message';
  }

  @override
  String clinical_prescriptionPrefixedError(Object code, String message) {
    return 'Ordonnance $code : $message';
  }

  @override
  String get pharmedClinical_readOnlyLabel => 'Dossiers PharMed';

  @override
  String get pharmedClinical_emptyText => 'Aucune hospitalisation pour ce patient dans PharMed.';

  @override
  String pharmedClinical_dischargedLabel(String date) {
    return 'Sortie le $date';
  }

  @override
  String pharmedClinical_itemCount(int count) {
    return '$count ligne(s)';
  }

  @override
  String pharmedClinical_itemsDialogTitle(Object code) {
    return 'Ordonnance PharMed $code';
  }

  @override
  String get admission_info =>
      'L\'hospitalisation est ouverte dans ce système. Le transfert vers PharMed se fait séparément.';

  @override
  String get admission_physicalServiceLabel => 'Service physique *';

  @override
  String get admission_inpatientServiceLabel => 'Service d\'hospitalisation *';

  @override
  String get admission_roomLabel => 'Chambre *';

  @override
  String get admission_roomLoadingLabel => 'Chambre (chargement…)';

  @override
  String get admission_bedLabel => 'Lit *';

  @override
  String get admission_bedLoadingLabel => 'Lit (chargement…)';

  @override
  String get admission_doctorLabel => 'Médecin *';

  @override
  String get admission_dateLabel => 'Date d\'hospitalisation';

  @override
  String get admission_babyCheckbox => 'Bébé';

  @override
  String get admissionEdit_button => 'Modifier l\'hospitalisation';

  @override
  String get admissionEdit_title => 'Modifier l\'hospitalisation';

  @override
  String get admissionEdit_info =>
      'Changez le service, la chambre ou le lit. La modification est enregistrée dans ce système.';

  @override
  String get admissionEdit_infoInPharmed =>
      'Changez le service, la chambre ou le lit. Cette hospitalisation est dans PharMed ; la modification y est aussi transférée.';

  @override
  String admissionEdit_savedMessage(Object code) {
    return 'Hospitalisation $code mise à jour.';
  }

  @override
  String admissionEdit_syncedMessage(Object code) {
    return 'Hospitalisation $code mise à jour dans PharMed.';
  }

  @override
  String admissionEdit_syncFailedError(Object code, String message) {
    return 'Hospitalisation $code mise à jour ici mais pas dans PharMed : $message';
  }

  @override
  String get admissionEdit_outOfSyncWarning =>
      'L\'hospitalisation dans PharMed a un service, une chambre, un lit ou un médecin différent.';

  @override
  String get admissionEdit_syncButton => 'Transférer la mise à jour';

  @override
  String get admissionEdit_noIdError => 'L\'hospitalisation n\'a pas d\'id ; mise à jour impossible.';

  @override
  String get clinical_busy_syncHospitalization => 'Mise à jour de l\'hospitalisation dans PharMed…';

  @override
  String get pharmedEdit_info => 'L\'hospitalisation est mise à jour dans PharMed.';

  @override
  String get pharmedEdit_infoMirrored =>
      'L\'hospitalisation est mise à jour dans PharMed ; la modification est aussi appliquée au dossier de ce système.';

  @override
  String pharmedEdit_mirroredMessage(Object code) {
    return 'Hospitalisation $code mise à jour dans PharMed et dans ce système.';
  }

  @override
  String pharmedEdit_mirrorFailedError(Object code, String message) {
    return 'Hospitalisation $code mise à jour dans PharMed mais pas dans ce système : $message';
  }

  @override
  String get pharmedEdit_outOfSyncWarning =>
      'Le dossier de ce système a un service, une chambre, un lit ou un médecin différent.';

  @override
  String get pharmedEdit_mirrorButton => 'Appliquer à ce système';

  @override
  String pharmedEdit_mirrorSuccess(Object code) {
    return 'Hospitalisation $code appliquée à ce système.';
  }

  @override
  String pharmedEdit_mirrorCheckError(String message) {
    return 'Impossible de vérifier le dossier de ce système : $message';
  }

  @override
  String prescriptionForm_header(String name, Object code, String service, String date) {
    return '$name · Hospitalisation $code · $service · $date';
  }

  @override
  String get prescriptionForm_doctorRequiredError => 'Sélectionnez un médecin.';

  @override
  String get prescriptionForm_addItemButton => 'Ajouter une ligne';

  @override
  String get prescriptionForm_saveButton => 'Enregistrer l\'ordonnance';

  @override
  String get prescriptionForm_medicineLabel => 'Médicament *';

  @override
  String get prescriptionForm_doseLabel => 'Dose *';

  @override
  String get prescriptionForm_requestTypeLabel => 'Demande';

  @override
  String get prescriptionForm_removeItemTooltip => 'Supprimer la ligne';

  @override
  String prescriptionForm_timesLabel(int count, int max) {
    return 'Heures ($count/$max) :';
  }

  @override
  String get prescriptionForm_addTimeChip => 'Heure';

  @override
  String get prescriptionForm_itemInvalidError =>
      'Un médicament, une dose supérieure à 0 et au moins une heure sont requis.';

  @override
  String get prescription_firstDoseEmergencyFlag => 'Première dose urgente';

  @override
  String get prescription_askDoctorFlag => 'Demander au médecin';

  @override
  String get prescription_whenNeededFlag => 'Si besoin';

  @override
  String get prescriptionItems_empty => 'Aucune ligne.';

  @override
  String prescriptionItems_medicineFallback(Object id) {
    return 'Médicament $id';
  }

  @override
  String get prescriptionItems_noTimes => 'Aucune heure';

  @override
  String get prescriptionItems_doseCaption => 'dose';
}
