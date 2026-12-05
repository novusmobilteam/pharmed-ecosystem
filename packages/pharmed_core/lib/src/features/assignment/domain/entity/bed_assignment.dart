// pharmed_core/src/cabin/entity/patient_assignment.dart
//
// [SWREQ-CABIN-UC-XXX]
// Mobil kabin göz → hasta yatış ataması.
// Sınıf: Class B

import 'package:pharmed_core/pharmed_core.dart';

class BedAssignment {
  const BedAssignment({
    this.id,
    this.cabinId,
    this.cellId,
    this.cell,
    this.bedId,
    this.bed,
    this.hospitalization,
    this.filledMedicines = const [],
  });

  final int? id;
  final int? cabinId;
  final int? cellId;
  final MobileDrawerCell? cell;
  final int? bedId;
  final Bed? bed;
  final Hospitalization? hospitalization;

  /// Gözde duran ilaçlar (mobil kabinde bir göz = bir hasta). Yalnızca kabin
  /// bazlı sorguda dolu gelir. [#418]
  final List<Medicine> filledMedicines;

  BedAssignment copyWith({
    int? id,
    int? cabinId,
    int? cellId,
    MobileDrawerCell? cabinDrawrDetail,
    int? bedId,
    Bed? bed,
    Hospitalization? hospitalization,
    List<Medicine>? filledMedicines,
  }) {
    return BedAssignment(
      id: id ?? this.id,
      cabinId: cabinId ?? this.cabinId,
      cellId: cellId ?? this.cellId,
      cell: cabinDrawrDetail ?? this.cell,
      bedId: bedId ?? this.bedId,
      bed: bed ?? this.bed,
      hospitalization: hospitalization ?? this.hospitalization,
      filledMedicines: filledMedicines ?? this.filledMedicines,
    );
  }

  @override
  bool operator ==(Object other) => identical(this, other) || other is BedAssignment && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'PatientAssignment(id: $id, cabinDrawrDetailId: $cellId, bedId: $bedId)';
}
