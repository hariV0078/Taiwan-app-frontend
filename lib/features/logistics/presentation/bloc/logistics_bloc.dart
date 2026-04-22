import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/logistics_model.dart';
import '../../data/repositories/logistics_repository.dart';

// Events
abstract class LogisticsEvent extends Equatable {
  const LogisticsEvent();
  @override
  List<Object?> get props => [];
}

class LogisticsLoadShipments extends LogisticsEvent {}

class LogisticsSelectShipment extends LogisticsEvent {
  final String id;
  const LogisticsSelectShipment(this.id);
  @override
  List<Object?> get props => [id];
}

class LogisticsRefresh extends LogisticsEvent {}

// States
abstract class LogisticsState extends Equatable {
  const LogisticsState();
  @override
  List<Object?> get props => [];
}

class LogisticsInitial extends LogisticsState {}
class LogisticsLoading extends LogisticsState {}

class LogisticsLoaded extends LogisticsState {
  final List<ShipmentModel> shipments;
  final ShipmentModel? selected;
  const LogisticsLoaded({required this.shipments, this.selected});
  @override
  List<Object?> get props => [shipments, selected];
}

class LogisticsError extends LogisticsState {
  final String message;
  const LogisticsError(this.message);
  @override
  List<Object?> get props => [message];
}

// BLoC
class LogisticsBloc extends Bloc<LogisticsEvent, LogisticsState> {
  final LogisticsRepository _repository;
  List<ShipmentModel> _shipments = [];

  LogisticsBloc(this._repository) : super(LogisticsInitial()) {
    on<LogisticsLoadShipments>(_onLoad);
    on<LogisticsSelectShipment>(_onSelect);
    on<LogisticsRefresh>(_onRefresh);
  }

  Future<void> _onLoad(
    LogisticsLoadShipments event,
    Emitter<LogisticsState> emit,
  ) async {
    emit(LogisticsLoading());
    try {
      _shipments = await _repository.getActiveShipments();
      emit(LogisticsLoaded(
        shipments: _shipments,
        selected: _shipments.isNotEmpty ? _shipments.first : null,
      ));
    } catch (e) {
      emit(LogisticsError(e.toString()));
    }
  }

  Future<void> _onSelect(
    LogisticsSelectShipment event,
    Emitter<LogisticsState> emit,
  ) async {
    if (state is LogisticsLoaded) {
      final s = state as LogisticsLoaded;
      final selected = _shipments.firstWhere(
        (sh) => sh.id == event.id,
        orElse: () => _shipments.first,
      );
      emit(LogisticsLoaded(shipments: s.shipments, selected: selected));
    }
  }

  Future<void> _onRefresh(
    LogisticsRefresh event,
    Emitter<LogisticsState> emit,
  ) async {
    try {
      _shipments = await _repository.getActiveShipments();
      emit(LogisticsLoaded(
        shipments: _shipments,
        selected: _shipments.isNotEmpty ? _shipments.first : null,
      ));
    } catch (_) {}
  }
}
