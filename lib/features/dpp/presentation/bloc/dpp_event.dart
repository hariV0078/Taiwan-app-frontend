import 'package:equatable/equatable.dart';

abstract class DppEvent extends Equatable {
  const DppEvent();
  @override List<Object?> get props => [];
}

class DppLoadInspections extends DppEvent {}
class DppLoadDppById extends DppEvent {
  final String id;
  const DppLoadDppById(this.id);
  @override List<Object?> get props => [id];
}

class DppSubmitQar extends DppEvent {
  final String inspectionId;
  final double visualScore;
  final double samplingScore;
  final double quantityVariance;
  final bool packagingOk;
  final String notes;
  const DppSubmitQar({
    required this.inspectionId, required this.visualScore,
    required this.samplingScore, required this.quantityVariance,
    required this.packagingOk, required this.notes,
  });
  @override List<Object?> get props => [inspectionId];
}

class DppApproveInspection extends DppEvent {
  final String inspectionId;
  const DppApproveInspection(this.inspectionId);
  @override List<Object?> get props => [inspectionId];
}
