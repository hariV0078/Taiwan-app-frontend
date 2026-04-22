import 'package:equatable/equatable.dart';

abstract class NegotiationEvent extends Equatable {
  const NegotiationEvent();
  @override List<Object?> get props => [];
}

class NegotiationLoadAll extends NegotiationEvent {}
class NegotiationLoadAuctions extends NegotiationEvent {}
class NegotiationRefresh extends NegotiationEvent {}

class NegotiationSelectItem extends NegotiationEvent {
  final String id;
  const NegotiationSelectItem(this.id);
  @override List<Object?> get props => [id];
}

class NegotiationCounterOffer extends NegotiationEvent {
  final String id;
  final double price;
  const NegotiationCounterOffer(this.id, this.price);
  @override List<Object?> get props => [id, price];
}

class NegotiationAccept extends NegotiationEvent {
  final String id;
  const NegotiationAccept(this.id);
  @override List<Object?> get props => [id];
}

class AuctionBidPlaced extends NegotiationEvent {
  final String auctionId;
  final double feePerTonne;
  const AuctionBidPlaced(this.auctionId, this.feePerTonne);
  @override List<Object?> get props => [auctionId, feePerTonne];
}
