import 'package:equatable/equatable.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();
  @override
  List<Object?> get props => [];
}

class DashboardLoadOpportunities extends DashboardEvent {
  final String? category;
  const DashboardLoadOpportunities({this.category});
  @override
  List<Object?> get props => [category];
}

class DashboardRefresh extends DashboardEvent {}

class DashboardFilterChanged extends DashboardEvent {
  final String? category;
  final int? minMqs;
  final int? maxMqs;
  const DashboardFilterChanged({this.category, this.minMqs, this.maxMqs});
  @override
  List<Object?> get props => [category, minMqs, maxMqs];
}

class DashboardAcceptOpportunity extends DashboardEvent {
  final String opportunityId;
  const DashboardAcceptOpportunity(this.opportunityId);
  @override
  List<Object?> get props => [opportunityId];
}

class DashboardTriggerScheduler extends DashboardEvent {}
