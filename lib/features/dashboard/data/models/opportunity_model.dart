import 'package:equatable/equatable.dart';

enum ProcessingComplexity { low, medium, high }
enum RoutingPath { direct, mediated, reverseAuction }

class OpportunityModel extends Equatable {
  final String id;
  final String listingId;
  final String materialType;
  final String materialCategory;
  final double quantityTonnes;
  final int mqs;
  final RoutingPath routingPath;
  final ProcessingComplexity complexity;
  final String sellerName;
  final String sellerCity;
  final double distanceKm;
  final double estimatedMarginUsd;
  final double sellerFloorUsd;
  final double marketRefPriceUsd;
  final DateTime availableUntil;
  final DateTime listedAt;
  final String status;
  final List<String> materialTags;
  final double sourceSensorWeight;
  final String? dppId;

  const OpportunityModel({
    required this.id,
    required this.listingId,
    required this.materialType,
    required this.materialCategory,
    required this.quantityTonnes,
    required this.mqs,
    required this.routingPath,
    required this.complexity,
    required this.sellerName,
    required this.sellerCity,
    required this.distanceKm,
    required this.estimatedMarginUsd,
    required this.sellerFloorUsd,
    required this.marketRefPriceUsd,
    required this.availableUntil,
    required this.listedAt,
    required this.status,
    required this.materialTags,
    required this.sourceSensorWeight,
    this.dppId,
  });

  bool get isExpiringSoon =>
      availableUntil.difference(DateTime.now()).inDays <= 7;

  int get daysUntilExpiry =>
      availableUntil.difference(DateTime.now()).inDays;

  factory OpportunityModel.fromJson(Map<String, dynamic> json) =>
      OpportunityModel(
        id: json['id'],
        listingId: json['listing_id'],
        materialType: json['material_type'],
        materialCategory: json['material_category'],
        quantityTonnes: (json['quantity_tonnes'] as num).toDouble(),
        mqs: json['mqs'],
        routingPath: _parseRouting(json['routing_path']),
        complexity: _parseComplexity(json['complexity']),
        sellerName: json['seller_name'],
        sellerCity: json['seller_city'],
        distanceKm: (json['distance_km'] as num).toDouble(),
        estimatedMarginUsd: (json['estimated_margin_usd'] as num).toDouble(),
        sellerFloorUsd: (json['seller_floor_usd'] as num).toDouble(),
        marketRefPriceUsd: (json['market_ref_price_usd'] as num).toDouble(),
        availableUntil: DateTime.parse(json['available_until']),
        listedAt: DateTime.parse(json['listed_at']),
        status: json['status'],
        materialTags: List<String>.from(json['material_tags'] ?? []),
        sourceSensorWeight: (json['source_sensor_weight'] as num).toDouble(),
        dppId: json['dpp_id'],
      );

  static RoutingPath _parseRouting(String s) {
    switch (s) {
      case 'direct': return RoutingPath.direct;
      case 'mediated': return RoutingPath.mediated;
      default: return RoutingPath.reverseAuction;
    }
  }

  static ProcessingComplexity _parseComplexity(String s) {
    switch (s) {
      case 'low': return ProcessingComplexity.low;
      case 'medium': return ProcessingComplexity.medium;
      default: return ProcessingComplexity.high;
    }
  }

  @override
  List<Object?> get props => [id, mqs, status];
}
