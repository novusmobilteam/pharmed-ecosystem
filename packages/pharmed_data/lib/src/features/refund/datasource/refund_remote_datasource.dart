import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';

class RefundRemoteDataSource extends BaseRemoteDataSource {
  RefundRemoteDataSource({required super.apiManager});

  @override
  String get logSwreq => 'SWREQ-DATA-REFUND-001';

  @override
  String get logUnit => 'SW-UNIT-REFUND';

  Future<Result<List<CabinTargetedPrescriptionItemDto>>> getMasterRefundables({required int hospitalizationId}) async {
    final res = await fetchRequest(
      path: '/Prescription/detail/getReturn/$hospitalizationId',
      parser: BaseRemoteDataSource.listParser(CabinTargetedPrescriptionItemDto.fromJson),
    );
    return res.when(ok: (data) => Result.ok(data ?? const <CabinTargetedPrescriptionItemDto>[]), error: Result.error);
  }

  Future<Result<List<PrescriptionItemDto>>> getMobileRefundables({required int hospitalizationId}) async {
    final res = await fetchRequest(
      path: '/Prescription/detail/getReturnMobileCabin/$hospitalizationId',
      parser: BaseRemoteDataSource.listParser(PrescriptionItemDto.fromJson),
    );
    return res.when(ok: (data) => Result.ok(data ?? const <PrescriptionItemDto>[]), error: Result.error);
  }

  Future<Result<CabinTargetedPrescriptionItemDto?>> checkMasterRefundStatus({
    required int id,
    required double quantity,
  }) async {
    final res = await postRequest(
      path: '/Prescription/detail/$id/refundControl',
      parser: (json) {
        final detail = (json as Map<String, dynamic>)['detail'];
        return detail != null ? CabinTargetedPrescriptionItemDto.fromJson(detail) : null;
      },
      query: {'id': id, 'quantity': quantity},
    );
    return res.when(ok: (data) => Result.ok(data), error: Result.error);
  }

  Future<Result<void>> checkMobileRefundStatus({required int id, required double quantity}) async {
    return postRequest(
      path: '/Prescription/detail/$id/refundControlMobile',
      query: {'id': id, 'quantity': quantity},
      parser: BaseRemoteDataSource.voidParser(),
    );
  }

  Future<Result<void>> refundMobile({required int id, required double quantity}) async {
    return await postRequest(
      path: '/Prescription/detail/$id/refundMobilePharmacy',
      idempotent: true,
      parser: BaseRemoteDataSource.voidParser(),
      query: {'id': id, 'quantity': quantity},
    );
  }

  Future<Result<int?>> refundToBox({required int id, required double quantity}) async {
    return await postRequest(
      path: '/Prescription/detail/$id/refundReturnBox',
      idempotent: true,
      parser: BaseRemoteDataSource.operationIdParser(),
      envelope: ResponseEnvelope.apiResponseRoot,
      query: {'id': id, 'quantity': quantity},
    );
  }

  Future<Result<int?>> refundToPharmacy({required int id, required double quantity}) async {
    return await postRequest(
      path: '/Prescription/detail/$id/refundPharmacy',
      idempotent: true,
      parser: BaseRemoteDataSource.operationIdParser(),
      envelope: ResponseEnvelope.apiResponseRoot,
      query: {'id': id, 'quantity': quantity},
    );
  }

  Future<Result<int?>> refundToOrigin({
    required int id,
    required double quantity,
    required int cabinDrawerDetailId,
  }) async {
    return await postRequest(
      path: '/Prescription/detail/$id/refundInstead', // instead :D
      idempotent: true,
      parser: BaseRemoteDataSource.operationIdParser(),
      envelope: ResponseEnvelope.apiResponseRoot,
      query: {'id': id, 'quantity': quantity, 'cabinDrawrDetailId': cabinDrawerDetailId},
    );
  }

  Future<Result<int?>> refundToDrawer({required int id, required double quantity}) async {
    return await postRequest(
      path: '/Prescription/detail/$id/refundDrawr',
      idempotent: true,
      parser: BaseRemoteDataSource.operationIdParser(),
      envelope: ResponseEnvelope.apiResponseRoot,
      query: {'id': id, 'quantity': quantity},
    );
  }

  Future<Result<ApiResponse<List<RefundDTO>>?>> getPharmacyRefunds({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    return await fetchRequest(
      path: '/RefundWasteDescrutionTransaction/refundApprovedPharmacy/$stationId',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      startDate: params?.startDate,
      endDate: params?.endDate,

      dateField: 'createdDate',
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(RefundDTO.fromJson),
    );
  }

  Future<Result<void>> completePharmacyRefund(int id) async {
    return await postRequest(
      path: '/RefundWasteDescrutionTransaction/approve/$id',
      idempotent: true,
      parser: BaseRemoteDataSource.voidParser(),
    );
  }

  Future<Result<ApiResponse<List<RefundDTO>>?>> getCompletedPharmacyRefunds({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    return await fetchRequest(
      path: '/RefundWasteDescrutionTransaction/refundApprovelPharmacy/$stationId',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      startDate: params?.startDate,
      endDate: params?.endDate,
      dateField: 'createdDate',
      envelope: ResponseEnvelope.raw,
      parser: BaseRemoteDataSource.apiResponseListParser(RefundDTO.fromJson),
    );
  }

  Future<Result<ApiResponse<List<RefundDTO>>?>> getDrawerRefunds({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    return await fetchRequest(
      path: '/RefundWasteDescrutionTransaction/refundDrawr',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      startDate: params?.startDate,
      endDate: params?.endDate,
      dateField: 'createdDate',
      query: {'stationId': stationId},
      parser: BaseRemoteDataSource.apiResponseListParser(RefundDTO.fromJson),
    );
  }

  Future<Result<void>> deletePharmacyRefund(int refundId, String? description) {
    return postRequest(
      path: '/RefundWasteDescrutionTransaction/delete',
      parser: BaseRemoteDataSource.voidParser(),
      body: {'refundWasteDescrutionTransactionId': refundId, 'deleteNote': description},
      successLog: 'Refund deleted',
    );
  }

  Future<Result<ApiResponse<List<RefundDTO>>?>> getReturnBoxRefunds({
    PagedQueryParams? params,
    required int stationId,
  }) async {
    return await fetchRequest(
      path: '/RefundWasteDescrutionTransaction/refundReturnBox',
      skip: params?.skip,
      take: params?.take,
      searchQuery: params?.searchQuery,
      searchFields: params?.searchFields,
      startDate: params?.startDate,
      endDate: params?.endDate,
      dateField: 'createdDate',
      query: {'stationId': stationId},
      parser: BaseRemoteDataSource.apiResponseListParser(RefundDTO.fromJson),
    );
  }
}
