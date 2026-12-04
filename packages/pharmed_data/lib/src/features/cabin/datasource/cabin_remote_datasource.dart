import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/src/network/base_remote_datasource.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

class CabinRemoteDataSource extends BaseRemoteDataSource {
  CabinRemoteDataSource({required super.apiManager});

  final String _base = '/Cabin';

  String get logSwreq => 'SWREQ-DATA-CABIN-001';

  String get logUnit => 'SW-UNIT-CABIN';

  Future<Result<List<CabinDTO>>> getCabins() async {
    final res = await fetchRequest<List<CabinDTO>>(
      path: '$_base',
      parser: BaseRemoteDataSource.listParser(CabinDTO.fromJson),
      successLog: 'Kabinler getirildi',
      emptyLog: 'Kabin bulunamadı',
    );

    MedLogger.info(
      unit: LogUnit.data,
      message: 'getCabins raw response',
      context: {'json': res.data.toString()},
      swreq: '',
    );

    return res.when(ok: (data) => Result.ok(data ?? []), error: Result.error);
  }

  Future<Result<CabinDTO?>> getCabin(int cabinId) async {
    final res = await fetchRequest<CabinDTO>(
      path: '$_base/$cabinId',
      parser: BaseRemoteDataSource.singleParser(CabinDTO.fromJson),
      successLog: 'Kabin-$cabinId getirildi',
      emptyLog: 'Kabin bulunamadı',
    );

    return res.when(ok: (data) => Result.ok(data), error: Result.error);
  }

  Future<Result<List<CabinDTO>>> getCabinsByStation(int stationId) async {
    final res = await fetchRequest<List<CabinDTO>>(
      path: '$_base/station/$stationId',
      parser: BaseRemoteDataSource.listParser(CabinDTO.fromJson),
      successLog: 'İstasyon bazlı kabinler getirildi',
      emptyLog: 'Bu istasyon için kabin bulunamadı',
    );

    return res.when(ok: (data) => Result.ok(data ?? []), error: Result.error);
  }

  Future<Result<CabinDTO?>> createCabin(CabinDTO dto) {
    return postRequest(
      path: _base,
      body: dto.toJson(),
      parser: BaseRemoteDataSource.singleParser(CabinDTO.fromJson),
      successLog: 'Kabin oluşturuldu',
    );
  }

  Future<Result<void>> updateCabin(CabinDTO dto) {
    return putRequest(
      path: '$_base/${dto.id}',
      body: dto.toJson(),
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Kabin güncellendi',
    );
  }

  Future<Result<void>> deleteCabin(int id) {
    return deleteRequest<void>(
      path: '$_base/$id',
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Kabin silindi',
    );
  }

  Future<Result<List<DrawerConfigDTO>>> getDrawerConfigs() async {
    final res = await fetchRequest<List<DrawerConfigDTO>>(
      path: '/DrawrDetail',
      parser: BaseRemoteDataSource.listParser(DrawerConfigDTO.fromJson),
      successLog: 'Kabin konfigürasyonları getirildi',
      emptyLog: 'Konfigürasyon bulunamadı',
    );

    return res.when(ok: (data) => Result.ok(data ?? const <DrawerConfigDTO>[]), error: Result.error);
  }

  Future<Result<List<DrawerTypeDTO>>> getDrawerTypes() async {
    final res = await fetchRequest<List<DrawerTypeDTO>>(
      path: '/Drawr',
      parser: BaseRemoteDataSource.listParser(DrawerTypeDTO.fromJson),
      successLog: 'Çekmece tipleri getirildi',
      emptyLog: 'Çekmece tipi bulunamadı',
    );

    return res.when(ok: (data) => Result.ok(data ?? const <DrawerTypeDTO>[]), error: Result.error);
  }

  Future<Result<void>> createDrawerSlots(List<DrawerSlotDTO> dtos) async {
    return postBulkRequest(path: '/CabinDesign/bulk', body: dtos.map((d) => d.toJson()).toList(), parser: null);
  }

  /// [#203/#205] Tek bir çekmece kaydını (DrawerSlot / CabinDesign) siler —
  /// bağımsız serum kabininde kapak silme.
  Future<Result<void>> deleteDrawerSlot(int id) {
    return deleteRequest<void>(
      path: '/CabinDesign/$id',
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Çekmece kaydı silindi',
    );
  }

  Future<Result<List<DrawerSlotDTO>>> getCabinSlots(int cabinId) async {
    final res = await fetchRequest<List<DrawerSlotDTO>>(
      path: '/CabinDesign/cabin/$cabinId',
      parser: BaseRemoteDataSource.listParser(DrawerSlotDTO.fromJson),
      successLog: 'Cabin Layout fetched',
      emptyLog: 'No Layout data',
    );

    return res.when(ok: (list) => Result.ok(list ?? const <DrawerSlotDTO>[]), error: Result.error);
  }

  Future<Result<List<MobileDrawerSlotDTO>>> getMobileCabinSlots(int cabinId) async {
    final res = await fetchRequest<List<MobileDrawerSlotDTO>>(
      path: '/CabinDesign/drawCabinMobile/$cabinId',
      parser: BaseRemoteDataSource.listParser(MobileDrawerSlotDTO.fromJson),
      successLog: 'Mobil kabin layout getirildi',
      emptyLog: 'Mobil kabin layout bulunamadı',
    );
    return res.when(ok: (list) => Result.ok(list ?? const []), error: Result.error);
  }

  Future<Result<void>> updateDrawerSlots(List<DrawerSlotDTO> dtos) {
    return putBulkRequest(path: '/CabinDesign/bulk', body: dtos.map((d) => d.toJson()).toList(), parser: null);
  }

  Future<Result<List<DrawerSlotDTO>>> getSerumCabins() async {
    final res = await fetchRequest<List<DrawerSlotDTO>>(
      path: '/CabinDrawr/serum',
      parser: BaseRemoteDataSource.listParser(DrawerSlotDTO.fromJson),
      successLog: 'Serum kabinleri getirildi',
      emptyLog: 'Serum kabini bulunamadı',
    );

    return res.when(ok: (list) => Result.ok(list ?? const <DrawerSlotDTO>[]), error: Result.error);
  }

  /// Serum kabininin kayıtlı raf/avadanlık yerleşimi. Kayıt yoksa null dönebilir.
  Future<Result<SerumLayoutDTO?>> getSerumLayout(int slotId) {
    return fetchRequest<SerumLayoutDTO>(
      path: '/CabinDrawr/serum/details',
      query: {'cabinDesignId': slotId},
      parser: BaseRemoteDataSource.singleParser(SerumLayoutDTO.fromJson),
      successLog: 'Serum yerleşimi getirildi',
      emptyLog: 'Serum yerleşimi bulunamadı',
    );
  }

  /// Serum yerleşiminin ilk kaydı (id'siz).
  Future<Result<void>> createSerumLayout(SerumLayoutDTO dto) {
    return postRequest(
      path: '/CabinDrawr/serum',
      body: dto.toJson(),
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Serum yerleşimi kaydedildi',
    );
  }

  /// Serum yerleşiminin güncellemesi (mevcut id'lerle).
  Future<Result<void>> updateSerumLayout(SerumLayoutDTO dto) {
    return putRequest(
      path: '/CabinDrawr/serum',
      body: dto.toJson(),
      parser: BaseRemoteDataSource.voidParser(),
      successLog: 'Serum yerleşimi güncellendi',
    );
  }

  Future<Result<void>> createMobileDrawerSlots(List<MobileDrawerRequestDTO> drawers) {
    return postBulkRequest(
      path: '/CabinDesign/mobileBulk',
      body: drawers.map((d) => d.toJson()).toList(),
      parser: null,
    );
  }

  /// [#408] Master'daki PUT /CabinDesign/bulk mantığı: mevcut kayıtlar
  /// id'leriyle, yeni satır/gözler id 0 ile gönderilir.
  /// Null alanlar (yeni satır/gözlerin createdDate'i vb.) gönderilmez.
  Future<Result<void>> updateMobileDrawerSlots(List<MobileDrawerSlotDTO> drawers) {
    return putBulkRequest(
      path: '/CabinDesign/mobile/bulk',
      body: drawers.map((d) => _withoutNulls(d.toJson())!).toList(),
      parser: null,
    );
  }

  static Object? _withoutNulls(Object? value) => switch (value) {
    final Map<String, dynamic> m => {
      for (final e in m.entries)
        if (e.value != null) e.key: _withoutNulls(e.value),
    },
    final List<dynamic> l => [for (final v in l) _withoutNulls(v)],
    _ => value,
  };

  Future<Result<List<DrawerUnitDTO>>> getDrawerUnits(int slotId) async {
    final res = await fetchRequest<List<DrawerUnitDTO>>(
      path: '/CabinDesign/cabinDrawr/$slotId',
      parser: BaseRemoteDataSource.listParser(DrawerUnitDTO.fromJson),
    );

    return res.when(ok: (list) => Result.ok(list ?? const <DrawerUnitDTO>[]), error: Result.error);
  }

  /// Verilen [id] (DrawerSlot.id) iade çekmecesi olarak işaretlenir.
  /// Kabin başına tek iade çekmecesi olduğu varsayımıyla, backend'in
  /// önceki işaretli slot'u otomatik kaldırdığı varsayılıyor (teyit
  /// edilmeli — bkz. aşağıdaki soru).
  Future<Result<void>> updateReturnDrawer(int id, bool status) {
    return putRequest(
      path: '/CabinDesign/updateReturnDrawer/$id?isReturnDrawerHere=$status',
      parser: BaseRemoteDataSource.voidParser(),
    );
  }

  /// Aynı kabindeki iki fiziksel çekmecenin (DrawerSlot) sırasını takas eder.
  /// Atama/stok kayıtları slot'a bağlı olduğu için çekmeceyle birlikte taşınır.
  Future<Result<void>> changeDrawerPosition({required int sourceSlotId, required int targetSlotId}) {
    return putRequest(
      path: '/CabinDesign/changePosition',
      body: {'sourceCabinDesignId': sourceSlotId, 'targetCabinDesignId': targetSlotId},
      parser: BaseRemoteDataSource.voidParser(),
    );
  }
}
