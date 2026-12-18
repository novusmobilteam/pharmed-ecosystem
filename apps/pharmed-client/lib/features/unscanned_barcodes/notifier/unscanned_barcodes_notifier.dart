import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/core/mixins/mixins.dart';
import 'package:pharmed_client/core/providers/providers.dart';
import 'package:pharmed_client/features/dashboard/presentation/notifier/dashboard_notifier.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart' show ApiResponse;

final unscannedBarcodesNotifierProvider = ChangeNotifierProvider.autoDispose<UnscannedBarcodesNotifier>((ref) {
  return UnscannedBarcodesNotifier(
    getUnreadQrCodesUseCase: ref.read(getUnreadQrCodesUseCaseProvider),
    scanQrCodeUseCase: ref.read(scanQrCodeUseCaseProvider),
    // App bar / ana sayfa sayacı okutmadan sonra hemen güncellensin.
    onScanned: () => ref.read(dashboardNotifierProvider).refreshUnreadQrCodes(),
  );
});

/// Okutulmayan karekodlar (Claude Design C08): oturumdaki kullanıcının
/// alımları; arama, sonsuz kaydırma, tekli ve toplu okutma.
///
/// Liste, app bar / ana sayfa sayacıyla aynı kaynaktan gelir
/// (`Dashboard/unReadQrCode`): sayaç 15 derken ekranın boş kalmaması için.
/// Kaynak sayfalı olmadığından arama ve sayfalama istemcide yapılır.
class UnscannedBarcodesNotifier extends ChangeNotifier with ApiRequestMixin, PaginationMixin<PrescriptionItem> {
  final GetUnreadQrcodesUsecase _getUnreadQrCodesUseCase;
  final ScanQrCodeUseCase _scanQrCodeUseCase;
  final VoidCallback? _onScanned;

  UnscannedBarcodesNotifier({
    required GetUnreadQrcodesUsecase getUnreadQrCodesUseCase,
    required ScanQrCodeUseCase scanQrCodeUseCase,
    VoidCallback? onScanned,
  }) : _getUnreadQrCodesUseCase = getUnreadQrCodesUseCase,
       _scanQrCodeUseCase = scanQrCodeUseCase,
       _onScanned = onScanned {
    fetch();
  }

  /// Arama: ilaç adı, barkod, hasta adı, protokol (büyük/küçük harf duyarsız).
  static bool matches(PrescriptionItem item, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    final patient = (item.prescription?.hospitalization ?? item.hospitalization)?.patient;
    final drug = item.medicine;
    final fields = [
      item.medicine?.name,
      if (drug is Drug) drug.barcode,
      patient?.fullName ?? item.patientName,
      patient?.tcNo,
    ];
    return fields.any((f) => f != null && f.toLowerCase().contains(q));
  }

  final OperationKey fetchOp = OperationKey.fetch();
  final OperationKey scanOp = OperationKey.custom('scan-qr');

  @override
  bool get accumulatePages => true;

  /// Kalemin okutulması gereken kutu adedi — dialog'daki okutma alanı sayısı.
  int requiredQrCountOf(PrescriptionItem item) => item.requiredQrCount;

  /// Kalemde toplam okutulması gereken karekod (okunmuş + eksik).
  int totalQrCountOf(PrescriptionItem item) => (item.qrCodeCount ?? 0) + item.requiredQrCount;

  /// İlacın barkodu — farklı ilacın karekodunu reddetmek için. İlaç değilse
  /// (sarf malzeme vb.) GTIN kontrolü yapılmaz.
  String? expectedGtinOf(PrescriptionItem item) => switch (item.medicine) {
    Drug(:final barcode) => barcode,
    _ => null,
  };

  @override
  Future<void> fetch() async {
    await fetchPagedData(
      op: fetchOp,
      fetchMethod: (skip, take) async {
        final result = await _getUnreadQrCodesUseCase.call();
        return result.when(
          ok: (items) {
            final filtered = items.where((i) => matches(i, searchQuery)).toList();
            final start = skip.clamp(0, filtered.length);
            final end = (start + take).clamp(0, filtered.length);
            return Result.ok(
              ApiResponse<List<PrescriptionItem>>(
                data: filtered.sublist(start, end),
                isSuccess: true,
                totalCount: filtered.length,
              ),
            );
          },
          error: (e) => Result.error(e),
        );
      },
    );
  }

  /// QrScanDialog'un onSubmit'i. Hata dönerse dialog açık kalır; kullanıcı
  /// tekrar gönderebilir ya da iptal edebilir.
  Future<Result<void>> submit(PrescriptionItem item, List<Gs1Code> codes) async {
    if (codes.isEmpty) return const Result.ok(null);

    final result = await _scanQrCodeUseCase.call(
      ScanQrCodeParams(
        details: [
          QrCodeDetail(prescriptionDetailId: item.id ?? 0, qrCode: [for (final c in codes) c.raw]),
        ],
      ),
    );
    return result.when(
      ok: (_) {
        _onScanned?.call();
        return const Result.ok(null);
      },
      error: (e) => Result.error(e),
    );
  }

  /// Okutma sonrası liste ilk sayfadan (arama korunur).
  Future<void> reload() async {
    if (currentPage != 1) {
      setPage(1);
    } else {
      await fetch();
    }
  }
}
