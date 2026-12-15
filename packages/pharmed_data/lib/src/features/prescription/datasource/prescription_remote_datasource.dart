import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

class PrescriptionRemoteDataSource extends BaseRemoteDataSource {
  PrescriptionRemoteDataSource({required super.apiManager});

  static const String _base = '/Prescription';
  static const String _detail = '/Prescription/detail/bulk';
  static const String _unapplied = '$_base/uncollectedPrescriptionMaster';

  @override
  String get logSwreq => 'SWREQ-DATA-PRESCRIPTION-001';

  @override
  String get logUnit => 'SW-UNIT-PRESCRIPTION';

  Future<Result<PrescriptionDto?>> createPrescription(PrescriptionDto dto) {
    return postRequest<PrescriptionDto?>(
      path: _base,
      body: dto.toJson(),
      parser: BaseRemoteDataSource.singleParser(PrescriptionDto.fromJson),
      successLog: 'Prescription created',
      envelope: ResponseEnvelope.apiResponse,
    );
  }

  Future<Result<PrescriptionItemDto?>> getPrescriptionDetail(int prescriptionId) {
    return fetchRequest(
      path: '$_base/detail/$prescriptionId',
      parser: BaseRemoteDataSource.singleParser(PrescriptionItemDto.fromJson),
      successLog: 'Prescription items fetched',
      emptyLog: 'No prescription items',
    );
  }

  Future<Result<void>> createPrescriptionDetail(List<PrescriptionItemDto> items) {
    final body = {'prescriptionDetails': items.map((e) => e.toJson()).toList()};

    return postRequest<void>(
      path: _detail,
      body: body,
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Prescription items created',
    );
  }

  Future<Result<ApiResponse<List<PrescriptionItemDto>>?>> getUnscannedBarcodes({PagedQueryParams? params}) async {
    return await fetchRequest(
      path: '/Prescription/detail/unReadQrCodeCurrentStation',
      skip: params?.skip,
      take: params?.take,
      startDate: params?.startDate,
      endDate: params?.endDate,
      searchQuery: params?.searchQuery,
      searchFields: ['barcode', 'medicine.name'],
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(PrescriptionItemDto.fromJson),
    );
  }

  Future<Result<ApiResponse<List<PrescriptionItemDto>>?>> getUnscannedBarcodesWithStationId({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    return await fetchRequest(
      path: '/Prescription/detail/unReadQrCodeByStation/$stationId',
      skip: params?.skip,
      take: params?.take,
      startDate: params?.startDate,
      endDate: params?.endDate,
      searchQuery: params?.searchQuery,
      searchFields: ['barcode', 'material.name'],
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(PrescriptionItemDto.fromJson),
    );
  }

  Future<Result<ApiResponse<List<PrescriptionItemDto>>?>> getScannedBarcodes({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    return await fetchRequest<ApiResponse<List<PrescriptionItemDto>>>(
      path: '/Prescription/detail/readQrCode',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: ['barcode', 'material.name'],
      query: {'stationId': stationId},
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(PrescriptionItemDto.fromJson),
    );
  }

  Future<Result<ApiResponse<List<PrescriptionItemDto>>?>> getDeletedBarcodes({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    return await fetchRequest<ApiResponse<List<PrescriptionItemDto>>>(
      path: '/Prescription/detail/QrCodeDelete',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: ['barcode', 'material.name'],
      query: {'stationId': stationId},
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(PrescriptionItemDto.fromJson),
    );
  }

  Future<Result<void>> scanBarcode({required int prescriptionItemId, required String qrCode}) {
    return putRequest<void>(
      path: '/Prescription/detail/$prescriptionItemId/qrCode?qrCode=$qrCode',
      //query: {'qrCode': qrCode},
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'QR marked as scanned',
    );
  }

  /// Yatış bazlı uygulanmamış reçeteler. Her satır yatışın bekleyen
  /// reçetelerini (`prescriptions`) ve kalemlerini (`details`) birlikte taşır.
  Future<Result<ApiResponse<List<UnappliedHospitalizationDto>>?>> getUnappliedPrescriptions({
    PagedQueryParams? params,
  }) async {
    return await fetchRequest<ApiResponse<List<UnappliedHospitalizationDto>>>(
      path: _unapplied,
      // Bu endpoint tarih aralığını DevExtreme filtresiyle değil query parametresiyle
      // alır; servis reçete tarihine (prescriptions[].prescriptionDate) göre süzer.
      query: {
        if (params?.startDate != null) 'startDate': params!.startDate!.toIso8601String(),
        if (params?.endDate != null) 'endDate': params!.endDate!.toIso8601String(),
      },
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: ['patientHospitalization.patient.name'],
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(UnappliedHospitalizationDto.fromJson),
      successLog: 'Unapplied prescriptions fetched',
      emptyLog: 'No unapplied prescriptions',
    );
  }

  /// Geciken uygulamalar — reçete değil reçete KALEMİ (prescription detail)
  /// listesi döner; hasta/servis bilgisi `prescription.patientHospitalization`
  /// altındadır.
  Future<Result<ApiResponse<List<PrescriptionItemDto>>?>> getOverduePrescripitons({PagedQueryParams? params}) async {
    return await fetchRequest<ApiResponse<List<PrescriptionItemDto>>>(
      path: '/Prescription/detail/overdueApplications',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      startDate: params?.startDate,
      endDate: params?.endDate,
      searchFields: ['prescription.patientHospitalization.patient.name', 'material.name'],
      // Geciken uygulamalar uygulama zamanına göre filtrelenir — planlanan
      // saat (time) eski günlerde kalabildiği için yeni uygulamalar görünmüyordu.
      dateField: 'applicationDate',
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(PrescriptionItemDto.fromJson),
      successLog: 'Overdue applications fetched',
      emptyLog: 'No overdue applications',
    );
  }

  Future<Result<ApiResponse<List<PrescriptionItemMovementDto>>?>> getCurrentStationDrugActivity({
    PagedQueryParams? params,
  }) async {
    return await fetchRequest<ApiResponse<List<PrescriptionItemMovementDto>>>(
      path: '$_base/detail/materialActivityCurrentStation',
      skip: params?.skip,
      take: params?.take,
      startDate: params?.startDate,
      endDate: params?.endDate,
      dateField: 'createdDate',
      filters: params?.filters,
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(PrescriptionItemMovementDto.fromJson),
    );
  }

  Future<Result<List<PrescriptionDto>?>> getPatientPrescriptions(int hospitalizationId) async {
    return await fetchRequest(
      path: '$_base/prescription/$hospitalizationId',
      parser: BaseRemoteDataSource.listParser(PrescriptionDto.fromJson),
      successLog: 'Unapplied prescription detail fetched',
      emptyLog: 'No unapplied prescription detail',
    );
  }

  Future<Result<void>> checkPrescriptionRequests(int prescriptionId, List<int> ids) async {
    return await putBulkRequest(path: '$_base/detail/$prescriptionId/approveBulkCheck', body: ids);
  }

  Future<Result<void>> approvePrescriptionRequests(int prescriptionId, List<int> ids) async {
    return await putBulkRequest(path: '$_base/detail/$prescriptionId/approveBulk', body: ids);
  }

  Future<Result<void>> cancelPrescriptionRequests(int prescriptionId, List<int> ids) async {
    return await putBulkRequest(path: '$_base/detail/$prescriptionId/cancelBulk', body: ids);
  }

  Future<Result<void>> rejectPrescriptionRequests(int prescriptionId, List<int> ids) async {
    return await putBulkRequest(path: '$_base/detail/$prescriptionId/rejectBulk', body: ids);
  }

  Future<Result<void>> rejectApprovedRequests(int prescriptionId, List<int> ids) async {
    return await putBulkRequest(path: '$_base/detail/$prescriptionId/rejectBulk', body: ids);
  }

  Future<Result<void>> updatePrescriptionItem(PrescriptionItemDto dto) {
    final body = {
      'id': dto.id,
      'prescriptionId': dto.prescriptionId,
      'dosePiece': dto.dosePiece,
      'firstDoseEmergency': dto.firstDoseEmergency,
      'askDoctor': dto.askDoctor,
      'inCaseOfNecessity': dto.inCaseOfNecessity,
      'time': dto.time?.toIso8601String(),
      'description': dto.description,
    };

    return putRequest(
      path: '$_base/detail/${dto.prescriptionId}',
      body: body,
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Other request created',
    );
  }

  Future<Result<void>> deletePrescription(int prescriptionId) {
    return postRequest<void>(
      path: '$_base/detail/$prescriptionId',
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Prescription deleted',
    );
  }

  Future<Result<void>> deleteUnscannedBarcode({required int prescriptionItemId, required String description}) {
    return deleteRequest<void>(
      path: '/Prescription/detail/unreadqrcode/$prescriptionItemId',
      body: {'PrescriptionDetailId': prescriptionItemId, 'DeleteNote': description},
      parser: BaseRemoteDataSource.voidParser(),
      envelope: ResponseEnvelope.raw,
    );
  }

  Future<Result<void>> toggleWarning(int id) {
    return putRequest(path: '$_base/detail/unReadQrCodeWarning/$id', parser: BaseRemoteDataSource.voidParser());
  }

  Future<Result<List<PrescriptionItemDto>?>> getDrugActivity() async {
    return await fetchRequest(
      path: '$_base/detail/materialActivity',
      parser: BaseRemoteDataSource.listParser(PrescriptionItemDto.fromJson),
    );
  }

  Future<Result<List<PrescriptionItemDto>?>> getEmergencyPatientMedicines(int hospitalizationId) async {
    return await fetchRequest(
      path: '$_base/detail/$hospitalizationId/urgent',
      parser: BaseRemoteDataSource.listParser(PrescriptionItemDto.fromJson),
    );
  }

  Future<Result<List<PrescriptionItemDto>?>> getDailyJobList(int hospitalizationId) async {
    return await fetchRequest(
      path: '/MyPatient/dailyJobList',
      query: {'patientHospitalizationId': hospitalizationId},
      parser: BaseRemoteDataSource.listParser(PrescriptionItemDto.fromJson),
    );
  }

  Future<Result<ApiResponse<List<PrescriptionItemDto>>?>> getPatientPrescriptionHistory(
    int patientId, {
    PagedQueryParams? params,
  }) async {
    return await fetchRequest(
      path: '$_base/prescriptionByPatientId/$patientId',
      skip: params?.skip,
      take: params?.take,
      startDate: params?.startDate,
      endDate: params?.endDate,
      dateField: 'prescription.prescriptionDate',
      filters: params?.filters,
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(PrescriptionItemDto.fromJson),
    );
  }

  Future<Result<void>> assignRfidTag({required int prescriptionItemId, required String epc}) async {
    final path = '$_base/detail/$prescriptionItemId/rfidCardTag/$epc';
    return await putRequest(path: path, parser: BaseRemoteDataSource.voidParser());
  }

  /// RFID etiketinin bağlı olduğu reçete satırını getirir (#467).
  /// Etiket hiçbir satıra bağlı değilse `null` (boş veri) ya da 404 döner.
  Future<Result<PrescriptionItemDto?>> getPrescriptionItemByRfidTag(String epc) {
    return fetchRequest(
      path: '$_base/detail/byRfidTag/${Uri.encodeComponent(epc)}',
      parser: BaseRemoteDataSource.singleParser(PrescriptionItemDto.fromJson),
      successLog: 'RFID etiketinin reçete satırı getirildi',
      emptyLog: 'RFID etiketi bir reçete satırına bağlı değil',
    );
  }

  Future<Result<void>> deleteRfidTag({required int prescriptionItemId}) async {
    final path = '$_base/detail/$prescriptionItemId/rfidCardTag';
    return await deleteRequest(path: path, parser: BaseRemoteDataSource.voidParser());
  }

  Future<Result<List<PrescriptionItemMovementDto>?>> getPrescriptionItemMovements(int prescriptionItemId) async {
    return await fetchRequest(
      path: '$_base/detail/history/$prescriptionItemId',
      parser: BaseRemoteDataSource.listParser(PrescriptionItemMovementDto.fromJson),
    );
  }

  Future<Result<void>> scanQrCodes(Map<String, dynamic> body) {
    return postRequest(
      path: '/Prescription/detail/collectQrCodes',
      body: body,
      parser: BaseRemoteDataSource.voidParser(),
    );
  }
}
