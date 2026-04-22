import 'package:equatable/equatable.dart';
import '../../data/models/negotiation_model.dart';

abstract class NegotiationState extends Equatable {
  const NegotiationState();
  @override List<Object?> get props => [];
}

class NegotiationInitial extends NegotiationState {}
class NegotiationLoading extends NegotiationState {}

class NegotiationLoaded extends NegotiationState {
  final List<NegotiationModel> negotiations;
  final List<AuctionModel> auctions;
  final NegotiationModel? selected;
  const NegotiationLoaded({required this.negotiations, required this.auctions, this.selected});
  @override List<Object?> get props => [negotiations, selected];
}

class NegotiationActionSuccess extends NegotiationState {
  final String message;
  final NegotiationModel updatedNegotiation;
  const NegotiationActionSuccess(this.message, this.updatedNegotiation);
  @override List<Object?> get props => [message];
}

class NegotiationError extends NegotiationState {
  final String message;
  const NegotiationError(this.message);
  @override List<Object?> get props => [message];
}

class AuctionBidSuccess extends NegotiationState {
  final String auctionId;
  final double bidAmount;
  const AuctionBidSuccess(this.auctionId, this.bidAmount);
  @override List<Object?> get props => [auctionId, bidAmount];
}
