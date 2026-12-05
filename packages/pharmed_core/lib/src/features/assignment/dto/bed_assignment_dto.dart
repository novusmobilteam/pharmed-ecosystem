// pharmed_data/src/cabin/dto/patient_assignment_dto.dart
//
// Sınıf: Class B

import 'package:equatable/equatable.dart';
import 'package:pharmed_core/pharmed_core.dart';

class BedAssignmentDto extends Equatable {
  const BedAssignmentDto({
    this.id,
    this.cabinId,
    this.cabinDrawrDetailId,
    this.cabinDrawrDetail,
    this.bedId,
    this.bed,
    this.hospitalization,
    this.filledMaterials = const [],
  });

  final int? id;
  final int? cabinId;
  final int? cabinDrawrDetailId;
  final MobileDrawerCellDto? cabinDrawrDetail;
  final int? bedId;
  final BedDto? bed;
  final HospitalizationDto? hospitalization;

  /// Göze dolumu yapılmış ilaçlar — yalnızca `GET /CabinMobileDrawrQuantity/cabin/{id}`
  /// yanıtında gelir; diğer servislerde boş liste. [#418]
  final List<MedicineDto> filledMaterials;

  factory BedAssignmentDto.fromJson(Map<String, dynamic> json) {
    return BedAssignmentDto(
      id: json['id'] as int?,
      cabinId: json['cabinId'] as int?,
      cabinDrawrDetailId: json['cabinDrawrDetailId'] as int?,
      cabinDrawrDetail: json['cabinDrawrDetail'] != null
          ? MobileDrawerCellDto.fromJson(json['cabinDrawrDetail'] as Map<String, dynamic>)
          : null,
      bedId: json['bedId'] as int?,
      bed: json['bed'] != null ? BedDto.fromJson(json['bed'] as Map<String, dynamic>) : null,
      hospitalization: json['patientHospitalization'] != null
          ? HospitalizationDto.fromJson(json['patientHospitalization'] as Map<String, dynamic>)
          : null,
      filledMaterials: MedicineDto.listFromJson(json['filledMaterials'] as List<dynamic>?),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    //'cabinId': cabinId,
    'cabinDrawrDetailId': cabinDrawrDetailId,
    'bedId': bedId,
  };

  @override
  List<Object?> get props => [id, cabinId, cabinDrawrDetailId, bedId];
}
