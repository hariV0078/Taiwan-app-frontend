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
    return NegotiationModel(
      id: json['id'] as String,
      listingId: json['listing_id'] as String? ?? '',
      materialType: json['material_type'] as String? ?? '',
      quantityTonnes: (json['quantity_tonnes'] as num?)?.toDouble() ?? 0.0,
      mqs: (json['mqs'] as num?)?.toInt() ?? 0,
      sellerFloor: (json['seller_floor'] as num?)?.toDouble() ?? 0.0,
      buyerCeiling: (json['buyer_ceiling'] as num?)?.toDouble() ?? 0.0,
      marketRef: (json['market_ref'] as num?)?.toDouble() ?? 0.0,
      proposedPrice: (json['proposed_price'] as num?)?.toDouble(),
      agreedPrice: (json['agreed_price'] as num?)?.toDouble(),
      brokerFee: (json['broker_fee'] as num?)?.toDouble(),
      status: NegotiationStatus.values.firstWhere(
        (e) => e.name == (json['status'] as String? ?? 'open'),
        orElse: () => NegotiationStatus.open,
      ),
      sellerName: json['seller_name'] as String? ?? '',
      buyerName: json['buyer_name'] as String? ?? '',
      expiresAt: json['expires_at'] != null
          ? DateTime.tryParse(json['expires_at'] as String)
          : null,
      shelfLifeDaysRemaining:
          (json['shelf_life_days_remaining'] as num?)?.toInt() ?? 0,
      offerHistory: (json['offer_history'] as List<dynamic>? ?? [])
          .map((e) => OfferModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      zopaGapReason: json['zopa_gap_reason'] as String?,
      zopaExists: json['zopa_exists'] as bool? ?? false,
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
