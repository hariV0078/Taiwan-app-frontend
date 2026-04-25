import 'package:equatable/equatable.dart';

enum NegotiationStatus {
  open, buyerInterested, priceProposed, priceCountered, agreed, locked, completed, disputed
}

class NegotiationModel extends Equatable {
  final String id;
  final String listingId;
  final String materialType;
  final double quantityTonnes;
  final int mqs;
  final double sellerFloor;
  final double buyerCeiling;
  final double marketRef;
  final double? proposedPrice;
  final double? agreedPrice;
  final double? brokerFee;
  final NegotiationStatus status;
  final String sellerName;
  final String buyerName;
  final DateTime? expiresAt;
  final int shelfLifeDaysRemaining;
  final List<OfferModel> offerHistory;
  final String? zopaGapReason;
  final bool zopaExists;

  const NegotiationModel({
    required this.id,
    required this.listingId,
    required this.materialType,
    required this.quantityTonnes,
    required this.mqs,
    required this.sellerFloor,
    required this.buyerCeiling,
    required this.marketRef,
    this.proposedPrice,
    this.agreedPrice,
    this.brokerFee,
    required this.status,
    required this.sellerName,
    required this.buyerName,
    this.expiresAt,
    required this.shelfLifeDaysRemaining,
    required this.offerHistory,
    this.zopaGapReason,
    required this.zopaExists,
  });

  bool get isZopaOpen => buyerCeiling >= sellerFloor;

  double get zopaWidth => isZopaOpen ? buyerCeiling - sellerFloor : 0;

  double get suggestedPrice => isZopaOpen
      ? (sellerFloor + buyerCeiling) / 2
      : marketRef;

  factory NegotiationModel.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status'] as String? ?? 'MATCHED';
    NegotiationStatus status;
    switch (statusStr) {
      case 'MATCHED': status = NegotiationStatus.open; break;
      case 'BUYER_INTERESTED': status = NegotiationStatus.buyerInterested; break;
      case 'PRICE_PROPOSED': status = NegotiationStatus.priceProposed; break;
      case 'PRICE_COUNTERED': status = NegotiationStatus.priceCountered; break;
      case 'AGREED': status = NegotiationStatus.agreed; break;
      case 'LOCKED': status = NegotiationStatus.locked; break;
      case 'VERIFIED': status = NegotiationStatus.completed; break;
      case 'RELEASED': status = NegotiationStatus.completed; break;
      case 'DISPUTED': status = NegotiationStatus.disputed; break;
      default: status = NegotiationStatus.open;
    }

    return NegotiationModel(
      id: json['id'] as String,
      listingId: json['listing_id'] as String? ?? '',
      materialType: json['material_type'] as String? ?? '',
      quantityTonnes: ((json['quantity_kg'] as num?)?.toDouble() ?? 0.0) / 1000.0,
      mqs: (json['confidence_score'] as num?)?.toDouble() != null 
          ? ((json['confidence_score'] as num).toDouble() * 100).toInt() 
          : 85,
      sellerFloor: (json['initial_proposed_price'] as num?)?.toDouble() ?? 0.0,
      buyerCeiling: (json['agreed_price_per_kg'] as num?)?.toDouble() ?? 0.0,
      marketRef: (json['initial_proposed_price'] as num?)?.toDouble() ?? 0.0,
      proposedPrice: (json['initial_proposed_price'] as num?)?.toDouble(),
      agreedPrice: (json['agreed_price_per_kg'] as num?)?.toDouble(),
      brokerFee: (json['platform_fee'] as num?)?.toDouble(),
      status: status,
      sellerName: json['seller_name'] as String? ?? 'System Seller',
      buyerName: 'Circular Buyer',
      shelfLifeDaysRemaining: 15,
      offerHistory: [], // Backend transcript mapping would go here
      zopaExists: true,
    );
  }

  @override
  List<Object?> get props => [id, status, proposedPrice];
}

class OfferModel extends Equatable {
  final String by; // 'seller' | 'buyer' | 'system'
  final double price;
  final DateTime at;
  final String? note;

  const OfferModel({
    required this.by,
    required this.price,
    required this.at,
    this.note,
  });

  factory OfferModel.fromJson(Map<String, dynamic> json) {
    return OfferModel(
      by: json['by'] as String? ?? 'system',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      at: json['at'] != null
          ? DateTime.tryParse(json['at'] as String) ?? DateTime.now()
          : DateTime.now(),
      note: json['note'] as String?,
    );
  }

  @override
  List<Object?> get props => [by, price, at];
}

class AuctionModel extends Equatable {
  final String id;
  final String materialType;
  final double quantityTonnes;
  final int mqs;
  final double floorProcessingFeeUsdPerTonne;
  final double currentLowestBid;
  final String currentLeader;
  final DateTime endsAt;
  final int bidCount;
  final String sellerCity;
  final List<String> materialTags;

  const AuctionModel({
    required this.id,
    required this.materialType,
    required this.quantityTonnes,
    required this.mqs,
    required this.floorProcessingFeeUsdPerTonne,
    required this.currentLowestBid,
    required this.currentLeader,
    required this.endsAt,
    required this.bidCount,
    required this.sellerCity,
    required this.materialTags,
  });

  Duration get timeRemaining => endsAt.difference(DateTime.now());
  bool get isActive => endsAt.isAfter(DateTime.now());

  factory AuctionModel.fromJson(Map<String, dynamic> json) {
    return AuctionModel(
      id: json['id'] as String,
      materialType: json['material_type'] as String? ?? '',
      quantityTonnes: (json['quantity_tonnes'] as num?)?.toDouble() ?? 0.0,
      mqs: (json['mqs'] as num?)?.toInt() ?? 0,
      floorProcessingFeeUsdPerTonne:
          (json['floor_processing_fee_usd_per_tonne'] as num?)?.toDouble() ?? 0.0,
      currentLowestBid:
          (json['current_lowest_bid'] as num?)?.toDouble() ?? 0.0,
      currentLeader: json['current_leader'] as String? ?? '',
      endsAt: json['ends_at'] != null
          ? DateTime.tryParse(json['ends_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      bidCount: (json['bid_count'] as num?)?.toInt() ?? 0,
      sellerCity: json['seller_city'] as String? ?? '',
      materialTags: (json['material_tags'] as List<dynamic>? ?? [])
          .map((e) => e as String)
          .toList(),
    );
  }

  @override
  List<Object?> get props => [id, currentLowestBid, bidCount];
}
