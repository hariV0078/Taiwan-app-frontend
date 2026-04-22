import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/opportunity_repository.dart';
import '../../data/models/opportunity_model.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final OpportunityRepository _repository;
  List<OpportunityModel> _allOpportunities = [];

  DashboardBloc(this._repository) : super(DashboardInitial()) {
    on<DashboardLoadOpportunities>(_onLoad);
    on<DashboardRefresh>(_onRefresh);
    on<DashboardFilterChanged>(_onFilter);
    on<DashboardAcceptOpportunity>(_onAccept);
  }

  Future<void> _onLoad(
    DashboardLoadOpportunities event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());
    try {
      _allOpportunities = await _repository.getOpportunities(
        category: event.category,
      );
      emit(_buildLoaded());
    } catch (e) {
      emit(DashboardError('Failed to load opportunities: ${e.toString()}'));
    }
  }

  Future<void> _onRefresh(DashboardRefresh event, Emitter<DashboardState> emit) async {
    try {
      _allOpportunities = await _repository.getOpportunities();
      emit(_buildLoaded());
    } catch (_) {}
  }

  Future<void> _onFilter(
    DashboardFilterChanged event,
    Emitter<DashboardState> emit,
  ) async {
    if (state is! DashboardLoaded) return;
    final current = state as DashboardLoaded;

    List<OpportunityModel> filtered = _allOpportunities;
    if (event.category != null && event.category != 'All') {
      filtered = filtered
          .where((o) => o.materialCategory == event.category)
          .toList();
    }
    if (event.minMqs != null) {
      filtered = filtered.where((o) => o.mqs >= event.minMqs!).toList();
    }
    if (event.maxMqs != null) {
      filtered = filtered.where((o) => o.mqs <= event.maxMqs!).toList();
    }

    emit(DashboardLoaded(
      opportunities: _allOpportunities,
      filtered: filtered,
      activeCategory: event.category,
      totalTonnes: _totalTonnes(filtered),
      totalMarginUsd: _totalMargin(filtered),
    ));
  }

  Future<void> _onAccept(
    DashboardAcceptOpportunity event,
    Emitter<DashboardState> emit,
  ) async {
    await _repository.acceptOpportunity(event.opportunityId);
  }

  DashboardLoaded _buildLoaded() => DashboardLoaded(
        opportunities: _allOpportunities,
        filtered: _allOpportunities,
        totalTonnes: _totalTonnes(_allOpportunities),
        totalMarginUsd: _totalMargin(_allOpportunities),
      );

  int _totalTonnes(List<OpportunityModel> list) =>
      list.fold(0, (s, o) => s + o.quantityTonnes.round());

  double _totalMargin(List<OpportunityModel> list) =>
      list.fold(0.0, (s, o) => s + o.estimatedMarginUsd);
}
