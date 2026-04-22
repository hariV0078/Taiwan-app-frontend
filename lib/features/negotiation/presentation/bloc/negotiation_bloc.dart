import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/negotiation_repository.dart';
import '../../data/models/negotiation_model.dart';
import 'negotiation_event.dart';
import 'negotiation_state.dart';

class NegotiationBloc extends Bloc<NegotiationEvent, NegotiationState> {
  final NegotiationRepository _repository;
  List<NegotiationModel> _negotiations = [];
  List<AuctionModel> _auctions = [];

  NegotiationBloc(this._repository) : super(NegotiationInitial()) {
    on<NegotiationLoadAll>(_onLoadAll);
    on<NegotiationLoadAuctions>(_onLoadAuctions);
    on<NegotiationRefresh>(_onRefresh);
    on<NegotiationSelectItem>(_onSelect);
    on<NegotiationCounterOffer>(_onCounter);
    on<NegotiationAccept>(_onAccept);
    on<AuctionBidPlaced>(_onBid);
  }

  Future<void> _onLoadAll(NegotiationLoadAll event, Emitter<NegotiationState> emit) async {
    emit(NegotiationLoading());
    try {
      _negotiations = await _repository.getActiveNegotiations();
      _auctions = await _repository.getActiveAuctions();
      emit(NegotiationLoaded(negotiations: _negotiations, auctions: _auctions));
    } catch (e) {
      emit(NegotiationError(e.toString()));
    }
  }

  Future<void> _onLoadAuctions(NegotiationLoadAuctions event, Emitter<NegotiationState> emit) async {
    try {
      _auctions = await _repository.getActiveAuctions();
      emit(NegotiationLoaded(negotiations: _negotiations, auctions: _auctions));
    } catch (_) {}
  }

  Future<void> _onRefresh(NegotiationRefresh event, Emitter<NegotiationState> emit) async {
    try {
      _negotiations = await _repository.getActiveNegotiations();
      _auctions = await _repository.getActiveAuctions();
      emit(NegotiationLoaded(negotiations: _negotiations, auctions: _auctions));
    } catch (_) {}
  }

  Future<void> _onSelect(NegotiationSelectItem event, Emitter<NegotiationState> emit) async {
    final neg = _negotiations.firstWhere((n) => n.id == event.id,
        orElse: () => _negotiations.first);
    if (state is NegotiationLoaded) {
      final s = state as NegotiationLoaded;
      emit(NegotiationLoaded(negotiations: s.negotiations, auctions: s.auctions, selected: neg));
    }
  }

  Future<void> _onCounter(NegotiationCounterOffer event, Emitter<NegotiationState> emit) async {
    try {
      final updated = await _repository.submitCounterOffer(event.id, event.price);
      _negotiations = _negotiations.map((n) => n.id == event.id ? updated : n).toList();
      emit(NegotiationActionSuccess('Counter offer submitted at \$${event.price.toStringAsFixed(0)}/t', updated));
      emit(NegotiationLoaded(negotiations: _negotiations, auctions: _auctions, selected: updated));
    } catch (e) {
      emit(NegotiationError('Failed to submit counter offer'));
    }
  }

  Future<void> _onAccept(NegotiationAccept event, Emitter<NegotiationState> emit) async {
    try {
      final updated = await _repository.acceptProposal(event.id);
      _negotiations = _negotiations.map((n) => n.id == event.id ? updated : n).toList();
      emit(NegotiationActionSuccess('Deal accepted! Price locked at \$${updated.agreedPrice?.toStringAsFixed(0)}/t', updated));
      emit(NegotiationLoaded(negotiations: _negotiations, auctions: _auctions, selected: updated));
    } catch (_) {
      emit(const NegotiationError('Failed to accept deal'));
    }
  }

  Future<void> _onBid(AuctionBidPlaced event, Emitter<NegotiationState> emit) async {
    try {
      await _repository.placeBid(event.auctionId, event.feePerTonne);
      emit(AuctionBidSuccess(event.auctionId, event.feePerTonne));
      add(NegotiationLoadAuctions());
    } catch (_) {
      emit(const NegotiationError('Failed to place bid'));
    }
  }
}
