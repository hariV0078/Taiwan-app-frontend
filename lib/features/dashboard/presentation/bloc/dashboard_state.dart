import 'package:equatable/equatable.dart';
import '../../data/models/opportunity_model.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();
  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}
class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final List<OpportunityModel> opportunities;
  final List<OpportunityModel> filtered;
  final String? activeCategory;
  final int totalTonnes;
  final double totalMarginUsd;

  const DashboardLoaded({
    required this.opportunities,
    required this.filtered,
    this.activeCategory,
    required this.totalTonnes,
    required this.totalMarginUsd,
  });

  @override
  List<Object?> get props => [opportunities, activeCategory];
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);
  @override
  List<Object?> get props => [message];
}
