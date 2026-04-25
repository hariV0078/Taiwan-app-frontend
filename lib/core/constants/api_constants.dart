class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://sound-guiding-mammoth.ngrok-free.app';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refreshToken = '/auth/refresh';
  static const String profile = '/auth/me';

  // AI & Matching
  static const String aiClassify = '/ai/classify';
  static const String aiMatch = '/ai/match';
  static const String aiQarSummary = '/ai/qar-summary';
  static const String negotiate = '/transactions/'; // Used for negotiation flows

  // Listings
  static const String listings = '/listings/';
  static String listingById(String id) => '/listings/$id';

  // Transactions
  static const String transactions = '/transactions/';
  static String transactionById(String id) => '/transactions/$id';
  static String lockEscrow(String id) => '/transactions/$id/lock';
  static String downloadDpp(String id) => '/transactions/$id/dpp';

  // TPQC / Inspections
  static const String inspections = '/tpqc/pending';
  static String inspectionById(String id) => '/tpqc/$id/qar';
  static String inspectionReport(String id) => '/tpqc/$id/approve'; // QAR is submitted during approval in this backend
  static String inspectionApprove(String id) => '/tpqc/$id/approve';
  static String startInspection(String id) => '/tpqc/$id/start-inspection';

  // Logistics
  static const String logistics = '/logistics/';
  static String shipmentById(String id) => '/logistics/$id';
  static String shipmentTrack(String id) => '/logistics/$id/track';

  // Broker-specific
  static const String brokerOpportunities = '/broker/opportunities';
  static const String brokerAuctions = '/broker/auctions';
  static String placeBid(String auctionId) => '/broker/auctions/$auctionId/bid';

  // Deal Intelligence (Officer Dashboard)
  static const String trustScores = '/deal-intelligence/trust-scores';
  static const String schedulerStatus = '/scheduler/status';
  static const String schedulerTrigger = '/scheduler/trigger';
}
