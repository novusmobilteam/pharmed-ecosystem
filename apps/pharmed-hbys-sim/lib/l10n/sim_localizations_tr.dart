// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'sim_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class SimLocalizationsTr extends SimLocalizations {
  SimLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get app_displayName => 'Hasta Kayıt';

  @override
  String get language_menuTooltip => 'Dil';

  @override
  String get common_cancelButton => 'Vazgeç';

  @override
  String get common_saveButton => 'Kaydet';

  @override
  String get common_closeButton => 'Kapat';

  @override
  String get common_retryButton => 'Tekrar dene';

  @override
  String get common_refreshTooltip => 'Yenile';

  @override
  String get common_requiredFieldError => 'Zorunlu alan';

  @override
  String get common_descriptionLabel => 'Açıklama';

  @override
  String get common_noPrescriptions => 'Reçete yok.';

  @override
  String get common_itemsTooltip => 'Kalemler';

  @override
  String common_hospitalizationTitle(Object code) {
    return 'Yatış $code';
  }

  @override
  String common_prescriptionTitle(Object code) {
    return 'Reçete $code';
  }

  @override
  String common_placeLabel(String service, String room, String bed) {
    return '$service · Oda $room / Yatak $bed';
  }

  @override
  String common_transferFailedError(String message) {
    return 'Aktarılmadı: $message';
  }

  @override
  String common_pharmedCheckFailedError(String message) {
    return 'PharMed kontrolü yapılamadı: $message';
  }

  @override
  String common_hospitalizationsLoadError(String message) {
    return 'Yatışlar alınamadı: $message';
  }

  @override
  String common_prescriptionsLoadError(String message) {
    return 'Reçeteler alınamadı: $message';
  }

  @override
  String common_itemsLoadError(String message) {
    return 'Kalemler alınamadı: $message';
  }

  @override
  String common_prescriptionItemsLoadError(String message) {
    return 'Reçete kalemleri alınamadı: $message';
  }

  @override
  String get common_unexpectedError => 'Beklenmeyen durum';

  @override
  String common_serviceFallback(Object id) {
    return 'Servis #$id';
  }

  @override
  String common_doctorFallback(Object id) {
    return 'Doktor #$id';
  }

  @override
  String get enumCore_genderFemale => 'Kadın';

  @override
  String get enumCore_genderMale => 'Erkek';

  @override
  String get enumCore_genderUnknown => 'Belirtilmemiş';

  @override
  String get enumCore_requestTypeNormal => 'Normal';

  @override
  String get enumCore_requestTypeEmergency => 'Acil';

  @override
  String get login_subtitle => 'PharMed hesabınızla giriş yapın';

  @override
  String get login_usernameLabel => 'Kullanıcı adı / e-posta';

  @override
  String get login_passwordLabel => 'Şifre';

  @override
  String get login_showPasswordTooltip => 'Göster';

  @override
  String get login_hidePasswordTooltip => 'Gizle';

  @override
  String get login_missingCredentialsError => 'Kullanıcı adı ve şifre girin.';

  @override
  String get login_signInButton => 'Giriş yap';

  @override
  String login_versionLabel(String version, String flavor) {
    return 'Sürüm $version · $flavor';
  }

  @override
  String get patients_logoutTooltip => 'Çıkış';

  @override
  String get patients_recordsTab => 'Kayıtlar';

  @override
  String get patients_pharmedTab => 'PharMed hastaları';

  @override
  String get patients_newRecordButton => 'Yeni kayıt';

  @override
  String get patients_recordIdLabel => 'Kayıt Id';

  @override
  String get patients_pharmedIdLabel => 'PharMed Hasta Id';

  @override
  String get patients_transferButton => 'PharMed\'e aktar';

  @override
  String get patients_transferConfirmButton => 'Aktar';

  @override
  String get patients_editButton => 'Düzenle';

  @override
  String get patients_deleteButton => 'Sil';

  @override
  String get patients_deleteDialogTitle => 'Kaydı sil';

  @override
  String patients_deleteDialogBody(String name, String tcNo) {
    return '$name (TC $tcNo) kaydı silinecek. PharMed\'e aktarılmış hasta etkilenmez.';
  }

  @override
  String patients_transferDialogBody(String name, String tcNo) {
    return '$name (TC $tcNo) PharMed\'de yeni hasta olarak oluşturulacak.';
  }

  @override
  String patients_savedMessage(String name) {
    return '$name kaydedildi.';
  }

  @override
  String patients_updatedMessage(String name) {
    return '$name güncellendi.';
  }

  @override
  String patients_deletedMessage(String name) {
    return '$name silindi.';
  }

  @override
  String patients_deleteFailedError(String message) {
    return 'Silinemedi: $message';
  }

  @override
  String patients_transferredMessage(String name) {
    return '$name PharMed\'e aktarıldı.';
  }

  @override
  String get patients_status_noTcNo => 'TC kimlik numarası yok; aktarılamaz.';

  @override
  String get patients_status_checking => 'PharMed\'de TC kontrol ediliyor…';

  @override
  String patients_status_inPharmed(String matches) {
    return 'PharMed\'de kayıtlı: $matches';
  }

  @override
  String get patients_status_notInPharmed => 'PharMed\'de bu TC ile hasta yok.';

  @override
  String get patientBrowser_searchHint => 'Hasta adına göre ara';

  @override
  String get patientBrowser_noPatients => 'Hasta yok.';

  @override
  String patientBrowser_noResults(String query) {
    return '\"$query\" için hasta bulunamadı.';
  }

  @override
  String get patientBrowser_nameColumn => 'Ad Soyad';

  @override
  String get patientBrowser_tcNoColumn => 'TC Kimlik No';

  @override
  String get patientBrowser_protocolNoColumn => 'Protokol No';

  @override
  String get patientBrowser_birthDateColumn => 'Doğum Tarihi';

  @override
  String get patientBrowser_genderColumn => 'Cinsiyet';

  @override
  String patientBrowser_totalCount(int count) {
    return 'Toplam $count hasta';
  }

  @override
  String get patientBrowser_prevPageTooltip => 'Önceki sayfa';

  @override
  String get patientBrowser_nextPageTooltip => 'Sonraki sayfa';

  @override
  String get patient_protocolNoLabel => 'Protokol No';

  @override
  String get patient_birthDateLabel => 'Doğum Tarihi';

  @override
  String get patient_genderLabel => 'Cinsiyet';

  @override
  String get patient_weightLabel => 'Kilo';

  @override
  String get patient_phoneLabel => 'Telefon';

  @override
  String get patient_motherNameLabel => 'Anne Adı';

  @override
  String get patient_fatherNameLabel => 'Baba Adı';

  @override
  String get patient_addressLabel => 'Adres';

  @override
  String get patientDetail_emptyHint => 'Detayını görmek için listeden bir hasta seçin.';

  @override
  String get patientDetail_infoTab => 'Bilgiler';

  @override
  String get patientDetail_clinicalTab => 'Yatışlar ve reçeteler';

  @override
  String patientDetail_subtitle(String tcNo, String protocolNo) {
    return 'TC $tcNo · Protokol $protocolNo';
  }

  @override
  String patientDetail_loadError(String message) {
    return 'Detay alınamadı: $message';
  }

  @override
  String get patientForm_newTitle => 'Yeni kayıt';

  @override
  String get patientForm_editTitle => 'Kaydı düzenle';

  @override
  String get patientForm_fillSampleButton => 'Örnek veri doldur';

  @override
  String get patientForm_nameLabel => 'Ad *';

  @override
  String get patientForm_surnameLabel => 'Soyad *';

  @override
  String get patientForm_tcNoLabel => 'TC Kimlik No *';

  @override
  String get patientForm_invalidTcNoError => 'Geçerli bir TC kimlik no girin';

  @override
  String get patientForm_weightKgLabel => 'Kilo (kg)';

  @override
  String patientSource_duplicateTcNoError(String name, Object id) {
    return 'Bu TC kimlik numarasıyla kayıt zaten var: $name (Kayıt Id $id).';
  }

  @override
  String get transfer_noTcNoError => 'TC kimlik numarası olmayan kayıt aktarılamaz.';

  @override
  String transfer_patientExistsError(String name, Object id) {
    return 'PharMed\'de bu TC ile hasta zaten var: $name (PharMed Id $id).';
  }

  @override
  String get transfer_patientIdMissingError => 'Hasta aktarıldı ancak PharMed id\'si alınamadı.';

  @override
  String get transfer_hospitalizationNoCodeError => 'Yatış kodu olmayan yatış aktarılamaz.';

  @override
  String transfer_hospitalizationMissingFieldsError(String fields) {
    return 'Yatışta $fields eksik; aktarılamaz.';
  }

  @override
  String get transfer_fieldPhysicalService => 'fiziksel servis';

  @override
  String get transfer_fieldInpatientService => 'yatan servis';

  @override
  String get transfer_fieldDoctor => 'doktor';

  @override
  String get transfer_hospitalizationNotFoundError => 'Yatış aktarıldı ancak PharMed\'de bulunamadı.';

  @override
  String get transfer_prescriptionNoCodeError => 'Reçete kodu olmayan reçete aktarılamaz.';

  @override
  String get transfer_prescriptionNoItemsError => 'Kalemi olmayan reçete aktarılamaz.';

  @override
  String get transfer_itemWithoutTimesError => 'Uygulama saati olmayan kalem var; reçete aktarılamaz.';

  @override
  String get transfer_prescriptionIdMissingError => 'Reçete aktarıldı ancak PharMed id\'si dönmedi.';

  @override
  String get demoClinical_prescriptionIdMissingError => 'Reçete oluşturuldu ancak id dönmedi.';

  @override
  String get clinical_admitButton => 'Yatış aç';

  @override
  String get clinical_transferAllButton => 'Hepsini aktar';

  @override
  String get clinical_allTransferredLabel => 'Hepsi PharMed\'de';

  @override
  String get clinical_transferAllSuccess => 'Hasta, yatışlar ve reçeteler PharMed\'e aktarıldı.';

  @override
  String get clinical_emptyText => 'Bu kayıt için yatış yok.\nReçete yazmak için önce yatış açın.';

  @override
  String clinical_admittedMessage(Object code) {
    return 'Yatış açıldı (kod $code).';
  }

  @override
  String clinical_prescriptionSavedMessage(Object code) {
    return 'Reçete kaydedildi (kod $code).';
  }

  @override
  String get clinical_writePrescriptionButton => 'Reçete yaz';

  @override
  String get clinical_transferHospitalizationButton => 'Yatışı aktar';

  @override
  String clinical_hospitalizationTransferredMessage(Object code) {
    return 'Yatış $code PharMed\'e aktarıldı.';
  }

  @override
  String clinical_prescriptionTransferredMessage(Object code) {
    return 'Reçete $code PharMed\'e aktarıldı.';
  }

  @override
  String get clinical_inPharmedTooltip => 'PharMed\'de';

  @override
  String get clinical_transferPrescriptionTooltip => 'Reçeteyi aktar';

  @override
  String get clinical_notTransferredChip => 'Aktarılmadı';

  @override
  String clinical_pharmedRegisteredTooltip(Object id) {
    return 'PharMed\'de kayıtlı (Id $id)';
  }

  @override
  String get clinical_notInPharmedTooltip => 'PharMed\'de yok';

  @override
  String get clinical_busy_transferPatient => 'Hasta aktarılıyor…';

  @override
  String get clinical_busy_transferHospitalization => 'Yatış aktarılıyor…';

  @override
  String get clinical_busy_transferPrescription => 'Reçete aktarılıyor…';

  @override
  String get clinical_busy_transferAll => 'Hepsi aktarılıyor…';

  @override
  String get clinical_otherOperationError => 'Başka bir işlem sürüyor.';

  @override
  String clinical_hospitalizationPrefixedError(Object code, String message) {
    return 'Yatış $code: $message';
  }

  @override
  String clinical_prescriptionPrefixedError(Object code, String message) {
    return 'Reçete $code: $message';
  }

  @override
  String get pharmedClinical_readOnlyLabel => 'PharMed kayıtları';

  @override
  String get pharmedClinical_emptyText => 'PharMed\'de bu hastaya ait yatış yok.';

  @override
  String pharmedClinical_dischargedLabel(String date) {
    return 'Taburcu $date';
  }

  @override
  String pharmedClinical_itemCount(int count) {
    return '$count kalem';
  }

  @override
  String pharmedClinical_itemsDialogTitle(Object code) {
    return 'PharMed reçetesi $code';
  }

  @override
  String get admission_info => 'Yatış bu sistemde açılır. PharMed\'e aktarım ayrıca yapılır.';

  @override
  String get admission_physicalServiceLabel => 'Fiziksel servis *';

  @override
  String get admission_inpatientServiceLabel => 'Yatan servis *';

  @override
  String get admission_roomLabel => 'Oda *';

  @override
  String get admission_roomLoadingLabel => 'Oda (yükleniyor…)';

  @override
  String get admission_bedLabel => 'Yatak *';

  @override
  String get admission_bedLoadingLabel => 'Yatak (yükleniyor…)';

  @override
  String get admission_doctorLabel => 'Doktor *';

  @override
  String get admission_dateLabel => 'Yatış tarihi';

  @override
  String get admission_babyCheckbox => 'Bebek';

  @override
  String get admissionEdit_button => 'Yatışı düzenle';

  @override
  String get admissionEdit_title => 'Yatışı düzenle';

  @override
  String get admissionEdit_info => 'Servis, oda ya da yatak değişikliği. Değişiklik bu sistemde kaydedilir.';

  @override
  String get admissionEdit_infoInPharmed =>
      'Servis, oda ya da yatak değişikliği. Yatış PharMed\'de; değişiklik PharMed\'e de aktarılır.';

  @override
  String admissionEdit_savedMessage(Object code) {
    return 'Yatış $code güncellendi.';
  }

  @override
  String admissionEdit_syncedMessage(Object code) {
    return 'Yatış $code PharMed\'de güncellendi.';
  }

  @override
  String admissionEdit_syncFailedError(Object code, String message) {
    return 'Yatış $code burada güncellendi ancak PharMed\'e aktarılamadı: $message';
  }

  @override
  String get admissionEdit_outOfSyncWarning => 'PharMed\'deki yatışın servis, oda, yatak ya da doktoru farklı.';

  @override
  String get admissionEdit_syncButton => 'Güncellemeyi aktar';

  @override
  String get admissionEdit_noIdError => 'Yatışın id\'si yok; güncellenemez.';

  @override
  String get clinical_busy_syncHospitalization => 'Yatış PharMed\'de güncelleniyor…';

  @override
  String get pharmedEdit_info => 'Yatış PharMed\'de güncellenir.';

  @override
  String get pharmedEdit_infoMirrored => 'Yatış PharMed\'de güncellenir; değişiklik bu sistemdeki kayda da yansıtılır.';

  @override
  String pharmedEdit_mirroredMessage(Object code) {
    return 'Yatış $code PharMed\'de ve bu sistemde güncellendi.';
  }

  @override
  String pharmedEdit_mirrorFailedError(Object code, String message) {
    return 'Yatış $code PharMed\'de güncellendi ancak bu sisteme yansıtılamadı: $message';
  }

  @override
  String get pharmedEdit_outOfSyncWarning => 'Bu sistemdeki kaydın servis, oda, yatak ya da doktoru farklı.';

  @override
  String get pharmedEdit_mirrorButton => 'Bu sisteme yansıt';

  @override
  String pharmedEdit_mirrorSuccess(Object code) {
    return 'Yatış $code bu sisteme yansıtıldı.';
  }

  @override
  String pharmedEdit_mirrorCheckError(String message) {
    return 'Bu sistemdeki kayıt kontrol edilemedi: $message';
  }

  @override
  String prescriptionForm_header(String name, Object code, String service, String date) {
    return '$name · Yatış $code · $service · $date';
  }

  @override
  String get prescriptionForm_doctorRequiredError => 'Doktor seçin.';

  @override
  String get prescriptionForm_addItemButton => 'Kalem ekle';

  @override
  String get prescriptionForm_saveButton => 'Reçeteyi kaydet';

  @override
  String get prescriptionForm_medicineLabel => 'İlaç *';

  @override
  String get prescriptionForm_doseLabel => 'Doz *';

  @override
  String get prescriptionForm_requestTypeLabel => 'İstem';

  @override
  String get prescriptionForm_removeItemTooltip => 'Kalemi sil';

  @override
  String prescriptionForm_timesLabel(int count, int max) {
    return 'Saatler ($count/$max):';
  }

  @override
  String get prescriptionForm_addTimeChip => 'Saat';

  @override
  String get prescriptionForm_itemInvalidError => 'İlaç, 0\'dan büyük doz ve en az bir saat gerekli.';

  @override
  String get prescription_firstDoseEmergencyFlag => 'İlk doz acil';

  @override
  String get prescription_askDoctorFlag => 'Doktora sor';

  @override
  String get prescription_whenNeededFlag => 'Gerektiğinde';

  @override
  String get prescriptionItems_empty => 'Kalem yok.';

  @override
  String prescriptionItems_medicineFallback(Object id) {
    return 'İlaç $id';
  }

  @override
  String get prescriptionItems_noTimes => 'Saat yok';

  @override
  String get prescriptionItems_doseCaption => 'doz';
}
