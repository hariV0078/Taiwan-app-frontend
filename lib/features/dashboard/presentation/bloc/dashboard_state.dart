import '../../data/models/trust_score_model.dart';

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
  final List<TrustScoreModel> trustScores;
  final Map<String, dynamic> schedulerStatus;
  final String? activeCategory;
  final int totalTonnes;
  final double totalMarginUsd;

  const DashboardLoaded({
    required this.opportunities,
    required this.filtered,
    required this.trustScores,
    required this.schedulerStatus,
    this.activeCategory,
    required this.totalTonnes,
    required this.totalMarginUsd,
  });

  @override
  List<Object?> get props => [opportunities, activeCategory, trustScores, schedulerStatus];
}

class DashboardError extends DashboardState {
  final String message;
  const DashboardError(this.message);
  @override
  List<Object?> get props => [message];
}
