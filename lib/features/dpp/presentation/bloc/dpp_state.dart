import 'package:equatable/equatable.dart';
import '../../data/models/dpp_model.dart';

abstract class DppState extends Equatable {
  const DppState();
  @override List<Object?> get props => [];
}

class DppInitial extends DppState {}
class DppLoading extends DppState {}

class DppInspectionsLoaded extends DppState {
  final List<InspectionModel> inspections;
  const DppInspectionsLoaded(this.inspections);
  @override List<Object?> get props => [inspections];
}

class DppDetailLoaded extends DppState {
  final DppModel dpp;
  const DppDetailLoaded(this.dpp);
  @override List<Object?> get props => [dpp];
}

class DppQarSubmitted extends DppState {
  final String message;
  const DppQarSubmitted(this.message);
  @override List<Object?> get props => [message];
}

class DppAiSummaryGenerated extends DppState {
  final String summary;
  const DppAiSummaryGenerated(this.summary);
  @override List<Object?> get props => [summary];
}

class DppError extends DppState {
  final String message;
  const DppError(this.message);
  @override List<Object?> get props => [message];
}
