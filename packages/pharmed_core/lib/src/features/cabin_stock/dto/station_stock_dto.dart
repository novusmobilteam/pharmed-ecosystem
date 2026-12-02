import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_utils/pharmed_utils.dart';

class StationStockDTO {
  final int? id;
  final int? stationId;
  final CabinDTO? cabin;
  final String? code;
  final String? barcode;
  final int? medicineId;
  final MedicineDto? medicine;
  final num? maxQuantity;
  final num? currentQuantity;
  final num? reservedQuantity;
  final num? remainingQuantity;
  final num? fillingQuantity;

  const StationStockDTO({
    this.id,
    this.stationId,
    this.cabin,
    this.code,
    this.barcode,
    this.medicineId,
    this.medicine,
    this.maxQuantity,
    this.currentQuantity,
    this.reservedQuantity,
    this.remainingQuantity,
    this.fillingQuantity,
  });

  factory StationStockDTO.fromJson(Map<String, dynamic> json) {
    return StationStockDTO(
      id: json['id'] as int?,
      stationId: json['stationId'] as int?,
      cabin: json['cabin'] != null ? CabinDTO.fromJson(json['cabin']) : null,
      code: json['code'] as String?,
      barcode: json['barcode'] as String?,
      medicineId: json['materialId'] as int?,
      medicine: json['material'] != null ? MedicineDto.fromJson(json['material']) : null,
      maxQuantity: json['maxQuantity'],
      currentQuantity: json['currentQuantity'],
      reservedQuantity: json['reservedQuantity'],
      remainingQuantity: json['remainingQuantity'],
      // Servis alanı 'fiilingQuantity' (çift i) olarak gönderiyor — doğru
      // yazım da desteklenir, servis düzeltilirse kırılmasın.
      fillingQuantity: json['fiilingQuantity'] ?? json['fillingQuantity'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'stationId': stationId,
    'code': code,
    'barcode': barcode,
    'materialId': medicineId,
    //'materialName': medicine?.toEntity(),
    'maxQuantity': maxQuantity,
    'currentQuantity': currentQuantity,
    'reservedQuantity': reservedQuantity,
    'remainingQuantity': remainingQuantity,
    'fillingQuantity': fillingQuantity,
  };

  StationStockDTO copyWith({
    int? id,
    int? stationId,
    CabinDTO? cabin,
    String? code,
    String? barcode,
    int? medicineId,
    MedicineDto? medicine,
    num? maxQuantity,
    num? currentQuantity,
    num? reservedQuantity,
    num? remainingQuantity,
    num? fillingQuantity,
  }) {
    return StationStockDTO(
      id: id ?? this.id,
      stationId: stationId ?? this.stationId,
      cabin: cabin ?? this.cabin,
      code: code ?? this.code,
      barcode: barcode ?? this.barcode,
      medicineId: medicineId ?? this.medicineId,
      medicine: medicine ?? this.medicine,
      maxQuantity: maxQuantity ?? this.maxQuantity,
      currentQuantity: currentQuantity ?? this.currentQuantity,
      reservedQuantity: reservedQuantity ?? this.reservedQuantity,
      remainingQuantity: remainingQuantity ?? this.remainingQuantity,
      fillingQuantity: fillingQuantity ?? this.fillingQuantity,
    );
  }
}
