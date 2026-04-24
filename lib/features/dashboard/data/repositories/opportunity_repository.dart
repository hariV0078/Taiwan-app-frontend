import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/opportunity_model.dart';
import '../models/trust_score_model.dart';

class OpportunityRepository {
  final DioClient _client;

  OpportunityRepository(this._client);

  Future<List<OpportunityModel>> getOpportunities({String? category}) async {
    try {
      final response = await _client.get(
        ApiConstants.brokerOpportunities,
        queryParameters: category != null ? {'category': category} : null,
      );
      final List<dynamic> data = response.data['opportunities'] ?? [];
      return data.map((json) => OpportunityModel.fromJson(json)).toList();
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(milliseconds: 800));
      return category != null
          ? _mockOpportunities.where((o) => o.materialCategory == category).toList()
          : _mockOpportunities;
    }
  }

  Future<List<OpportunityModel>> getReverseAuctionLots() async {
    try {
      final response = await _client.get(
        ApiConstants.brokerOpportunities,
        queryParameters: {'routing_path': 'reverseAuction'},
      );
      final List<dynamic> data = response.data['opportunities'] ?? [];
      return data.map((json) => OpportunityModel.fromJson(json)).toList();
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(milliseconds: 600));
      return _mockOpportunities
          .where((o) => o.routingPath == RoutingPath.reverseAuction)
          .toList();
    }
  }

  Future<void> acceptOpportunity(String opportunityId) async {
    try {
      await _client.post(ApiConstants.transactionById(opportunityId));
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  Future<void> declineOpportunity(String opportunityId) async {
    try {
      await _client.delete(ApiConstants.transactionById(opportunityId));
    } catch (_) {
      await Future.delayed(const Duration(milliseconds: 300));
    }
  }

  Future<List<TrustScoreModel>> getTrustScores() async {
    try {
      final response = await _client.get(ApiConstants.trustScores);
      final List<dynamic> data = response.data['trust_scores'] ?? [];
      return data.map((json) => TrustScoreModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>> getSchedulerStatus() async {
    try {
      final response = await _client.get(ApiConstants.schedulerStatus);
      return response.data['data'] as Map<String, dynamic>;
    } catch (_) {
      return {'is_running': false, 'interval': 0};
    }
  }

  Future<void> triggerScheduler() async {
    try {
      await _client.post(ApiConstants.schedulerTrigger);
    } catch (_) {}
  }

  static final List<OpportunityModel> _mockOpportunities = [
    OpportunityModel(
      id: 'opp_001', listingId: 'lst_001',
      materialType: 'Copper-Rich Slag',
      materialCategory: 'Metals & Alloys',
      quantityTonnes: 42.5, mqs: 68,
      routingPath: RoutingPath.mediated,
      complexity: ProcessingComplexity.medium,
      sellerName: 'Bharat Copper Works',
      sellerCity: 'Pune, MH',
      distanceKm: 87.3,
      estimatedMarginUsd: 4280,
      sellerFloorUsd: 320,
      marketRefPriceUsd: 480,
      availableUntil: DateTime.now().add(const Duration(days: 14)),
      listedAt: DateTime.now().subtract(const Duration(hours: 2)),
      status: 'OPEN',
      materialTags: ['Cu >18%', 'Wet', 'Lot A-42'],
      sourceSensorWeight: 0.90,
      dppId: 'dpp_001',
    ),
    OpportunityModel(
      id: 'opp_002', listingId: 'lst_002',
      materialType: 'HDPE Regrind',
      materialCategory: 'Polymers & Plastics',
      quantityTonnes: 18.0, mqs: 72,
      routingPath: RoutingPath.mediated,
      complexity: ProcessingComplexity.low,
      sellerName: 'TechForm Plastics',
      sellerCity: 'Chennai, TN',
      distanceKm: 210.0,
      estimatedMarginUsd: 1620,
      sellerFloorUsd: 180,
      marketRefPriceUsd: 270,
      availableUntil: DateTime.now().add(const Duration(days: 5)),
      listedAt: DateTime.now().subtract(const Duration(hours: 6)),
      status: 'OPEN',
      materialTags: ['HDPE', 'MFI 2.1', 'Natural Color'],
      sourceSensorWeight: 0.75,
      dppId: 'dpp_002',
    ),
    OpportunityModel(
      id: 'opp_003', listingId: 'lst_003',
      materialType: 'Aluminium Dross',
      materialCategory: 'Metals & Alloys',
      quantityTonnes: 65.0, mqs: 41,
      routingPath: RoutingPath.reverseAuction,
      complexity: ProcessingComplexity.high,
      sellerName: 'Sunrise Foundry Ltd',
      sellerCity: 'Coimbatore, TN',
      distanceKm: 145.5,
      estimatedMarginUsd: 8900,
      sellerFloorUsd: 90,
      marketRefPriceUsd: 140,
      availableUntil: DateTime.now().add(const Duration(days: 3)),
      listedAt: DateTime.now().subtract(const Duration(minutes: 45)),
      status: 'REVERSE_AUCTION',
      materialTags: ['Al 60%', 'Salt Flux', 'Hazmat B2'],
      sourceSensorWeight: 0.55,
      dppId: null,
    ),
    OpportunityModel(
      id: 'opp_004', listingId: 'lst_004',
      materialType: 'Textile Off-cuts (Cotton)',
      materialCategory: 'Textiles',
      quantityTonnes: 8.2, mqs: 60,
      routingPath: RoutingPath.mediated,
      complexity: ProcessingComplexity.low,
      sellerName: 'KG Denim Mills',
      sellerCity: 'Erode, TN',
      distanceKm: 52.0,
      estimatedMarginUsd: 740,
      sellerFloorUsd: 60,
      marketRefPriceUsd: 95,
      availableUntil: DateTime.now().add(const Duration(days: 21)),
      listedAt: DateTime.now().subtract(const Duration(hours: 12)),
      status: 'OPEN',
      materialTags: ['100% Cotton', 'Dry', 'Grade B'],
      sourceSensorWeight: 0.55,
      dppId: 'dpp_004',
    ),
    OpportunityModel(
      id: 'opp_005', listingId: 'lst_005',
      materialType: 'Spent Caustic Soda Solution',
      materialCategory: 'Chemicals',
      quantityTonnes: 22.0, mqs: 55,
      routingPath: RoutingPath.mediated,
      complexity: ProcessingComplexity.high,
      sellerName: 'IndoVinyl Chemicals',
      sellerCity: 'Surat, GJ',
      distanceKm: 398.0,
      estimatedMarginUsd: 3100,
      sellerFloorUsd: 45,
      marketRefPriceUsd: 78,
      availableUntil: DateTime.now().add(const Duration(days: 7)),
      listedAt: DateTime.now().subtract(const Duration(days: 1)),
      status: 'OPEN',
      materialTags: ['NaOH ~8%', 'pH 12.4', 'UN1824'],
      sourceSensorWeight: 0.90,
      dppId: 'dpp_005',
    ),
    OpportunityModel(
      id: 'opp_006', listingId: 'lst_006',
      materialType: 'Stainless Steel Turnings',
      materialCategory: 'Metals & Alloys',
      quantityTonnes: 31.5, mqs: 82,
      routingPath: RoutingPath.direct,
      complexity: ProcessingComplexity.low,
      sellerName: 'Precision Auto Parts',
      sellerCity: 'Nashik, MH',
      distanceKm: 63.0,
      estimatedMarginUsd: 5600,
      sellerFloorUsd: 680,
      marketRefPriceUsd: 890,
      availableUntil: DateTime.now().add(const Duration(days: 30)),
      listedAt: DateTime.now().subtract(const Duration(hours: 1)),
      status: 'OPEN',
      materialTags: ['SS304', 'Dry Turnings', 'Oil-free'],
      sourceSensorWeight: 0.90,
      dppId: 'dpp_006',
    ),
  ];
}
