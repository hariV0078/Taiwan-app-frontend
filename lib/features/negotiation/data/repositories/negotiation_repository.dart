import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/negotiation_model.dart';

class NegotiationRepository {
  final DioClient _client;

  NegotiationRepository(this._client);

  Future<List<NegotiationModel>> getActiveNegotiations() async {
    try {
      final response = await _client.get(ApiConstants.transactions);
      // Backend returns a direct list of TransactionOut
      final List<dynamic> data = response.data is List ? response.data : [];
      return data.map((json) => NegotiationModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(milliseconds: 700));
      return _mockNegotiations;
    }
  }

  Future<NegotiationModel> getNegotiationById(String id) async {
    try {
      final response = await _client.get(ApiConstants.transactionById(id));
      // Backend get detail returns {transaction: ..., audit_trail: ...}
      final txData = response.data['transaction'] ?? response.data;
      return NegotiationModel.fromJson(txData as Map<String, dynamic>);
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(milliseconds: 400));
      return _mockNegotiations.firstWhere((n) => n.id == id,
          orElse: () => _mockNegotiations.first);
    }
  }

  Future<NegotiationModel> submitCounterOffer(String id, double price) async {
    try {
      final response = await _client.post(
        '${ApiConstants.transactionById(id)}/counter-offer',
        data: {'counter_price': price},
      );
      return NegotiationModel.fromJson(response.data);
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(milliseconds: 600));
      final neg = await getNegotiationById(id);
      return NegotiationModel(
        id: neg.id, listingId: neg.listingId,
        materialType: neg.materialType, quantityTonnes: neg.quantityTonnes,
        mqs: neg.mqs, sellerFloor: neg.sellerFloor, buyerCeiling: neg.buyerCeiling,
        marketRef: neg.marketRef, proposedPrice: price, status: NegotiationStatus.priceCountered,
        sellerName: neg.sellerName, buyerName: neg.buyerName,
        shelfLifeDaysRemaining: neg.shelfLifeDaysRemaining, offerHistory: [
          ...neg.offerHistory,
          OfferModel(by: 'broker', price: price, at: DateTime.now()),
        ], zopaExists: price >= neg.sellerFloor && price <= neg.buyerCeiling,
      );
    }
  }

  Future<NegotiationModel> acceptProposal(String id) async {
    try {
      final response = await _client.post(
        '${ApiConstants.transactionById(id)}/accept-price',
        data: {},
      );
      return NegotiationModel.fromJson(response.data);
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(milliseconds: 500));
      final neg = await getNegotiationById(id);
      return NegotiationModel(
        id: neg.id, listingId: neg.listingId,
        materialType: neg.materialType, quantityTonnes: neg.quantityTonnes,
        mqs: neg.mqs, sellerFloor: neg.sellerFloor, buyerCeiling: neg.buyerCeiling,
        marketRef: neg.marketRef, proposedPrice: neg.proposedPrice,
        agreedPrice: neg.suggestedPrice, status: NegotiationStatus.agreed,
        sellerName: neg.sellerName, buyerName: neg.buyerName,
        shelfLifeDaysRemaining: neg.shelfLifeDaysRemaining,
        offerHistory: neg.offerHistory, zopaExists: true,
      );
    }
  }

  Future<List<AuctionModel>> getActiveAuctions() async {
    try {
      final response = await _client.get(ApiConstants.brokerAuctions);
      final List<dynamic> data = response.data['auctions'] ?? [];
      return data.map((json) => AuctionModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(milliseconds: 600));
      return _mockAuctions;
    }
  }

  Future<void> placeBid(String auctionId, double feePerTonne) async {
    try {
      await _client.post(
        ApiConstants.placeBid(auctionId),
        data: {'fee_per_tonne': feePerTonne},
      );
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(milliseconds: 800));
    }
  }

  static final _mockNegotiations = [
    NegotiationModel(
      id: 'neg_001', listingId: 'lst_001',
      materialType: 'Copper-Rich Slag',
      quantityTonnes: 42.5, mqs: 68,
      sellerFloor: 320.0, buyerCeiling: 460.0, marketRef: 480.0,
      proposedPrice: 390.0, status: NegotiationStatus.priceProposed,
      sellerName: 'Bharat Copper Works', buyerName: 'RecuPure Metals Ltd',
      shelfLifeDaysRemaining: 14,
      offerHistory: [
        OfferModel(by: 'seller', price: 320.0, at: DateTime.now().subtract(const Duration(hours: 4))),
        OfferModel(by: 'buyer', price: 460.0, at: DateTime.now().subtract(const Duration(hours: 2))),
        OfferModel(by: 'system', price: 390.0, at: DateTime.now().subtract(const Duration(hours: 1)),
            note: 'ZOPA midpoint — optimal for both parties'),
      ],
      zopaExists: true,
      expiresAt: DateTime.now().add(const Duration(hours: 18)),
    ),
    NegotiationModel(
      id: 'neg_002', listingId: 'lst_002',
      materialType: 'HDPE Regrind',
      quantityTonnes: 18.0, mqs: 72,
      sellerFloor: 180.0, buyerCeiling: 260.0, marketRef: 270.0,
      proposedPrice: 220.0, status: NegotiationStatus.priceCountered,
      sellerName: 'TechForm Plastics', buyerName: 'PlasticoVerde',
      shelfLifeDaysRemaining: 5,
      offerHistory: [
        OfferModel(by: 'seller', price: 180.0, at: DateTime.now().subtract(const Duration(hours: 10))),
        OfferModel(by: 'system', price: 220.0, at: DateTime.now().subtract(const Duration(hours: 8))),
        OfferModel(by: 'buyer', price: 205.0, at: DateTime.now().subtract(const Duration(hours: 2)),
            note: 'Counter offer'),
      ],
      zopaExists: true,
      expiresAt: DateTime.now().add(const Duration(hours: 4)),
    ),
    NegotiationModel(
      id: 'neg_003', listingId: 'lst_005',
      materialType: 'Spent Caustic Soda',
      quantityTonnes: 22.0, mqs: 55,
      sellerFloor: 45.0, buyerCeiling: 72.0, marketRef: 78.0,
      proposedPrice: 58.5, agreedPrice: 58.5, status: NegotiationStatus.agreed,
      sellerName: 'IndoVinyl Chemicals', buyerName: 'ChemRegen Asia',
      shelfLifeDaysRemaining: 7,
      offerHistory: [
        OfferModel(by: 'seller', price: 45.0, at: DateTime.now().subtract(const Duration(days: 1))),
        OfferModel(by: 'system', price: 58.5, at: DateTime.now().subtract(const Duration(hours: 20))),
        OfferModel(by: 'buyer', price: 72.0, at: DateTime.now().subtract(const Duration(hours: 18))),
      ],
      zopaExists: true,
    ),
  ];

  static final _mockAuctions = [
    AuctionModel(
      id: 'auc_001', materialType: 'Aluminium Dross',
      quantityTonnes: 65.0, mqs: 41,
      floorProcessingFeeUsdPerTonne: 25.0,
      currentLowestBid: 38.0, currentLeader: 'MetaFlux Processing',
      endsAt: DateTime.now().add(const Duration(hours: 2, minutes: 34)),
      bidCount: 6, sellerCity: 'Coimbatore, TN',
      materialTags: ['Al 60%', 'Salt Flux', 'Hazmat B2'],
    ),
    AuctionModel(
      id: 'auc_002', materialType: 'Paint Sludge (Water-Based)',
      quantityTonnes: 12.0, mqs: 35,
      floorProcessingFeeUsdPerTonne: 40.0,
      currentLowestBid: 54.0, currentLeader: 'EcoWaste Solutions',
      endsAt: DateTime.now().add(const Duration(hours: 5, minutes: 15)),
      bidCount: 3, sellerCity: 'Hosur, TN',
      materialTags: ['pH 7.2', 'VOC <50ppm', 'Pumpable'],
    ),
    AuctionModel(
      id: 'auc_003', materialType: 'Mixed PCB Scrap',
      quantityTonnes: 3.5, mqs: 44,
      floorProcessingFeeUsdPerTonne: 80.0,
      currentLowestBid: 95.0, currentLeader: 'GreenCircuit Recyclers',
      endsAt: DateTime.now().add(const Duration(hours: 11)),
      bidCount: 9, sellerCity: 'Bangalore, KA',
      materialTags: ['E-Waste', 'Au >80ppm', 'WEEE Compliant'],
    ),
  ];
}
