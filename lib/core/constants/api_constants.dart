class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://api.circularx.io/v1';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refreshToken = '/auth/refresh';
  static const String profile = '/auth/profile';

  // AI
  static const String classify = '/ai/classify';
  static const String match = '/ai/match';
  static const String negotiate = '/ai/negotiate';

  // Listings
  static const String listings = '/listings/';
  static String listingById(String id) => '/listings/$id';

  // Transactions
  static const String transactions = '/transactions/';
  static String transactionById(String id) => '/transactions/$id';
  static String lockEscrow(String id) => '/transactions/$id/lock-escrow';
  static String downloadDpp(String id) => '/transactions/$id/download-dpp';

  // TPQC / Inspections
  static const String inspections = '/tpqc/inspections/';
  static String inspectionById(String id) => '/tpqc/inspections/$id';
  static String inspectionReport(String id) => '/tpqc/inspections/$id/report';
  static String inspectionApprove(String id) => '/tpqc/inspections/$id/approve';

  // Logistics
  static const String logistics = '/logistics/';
  static String shipmentById(String id) => '/logistics/$id';
  static String shipmentTrack(String id) => '/logistics/$id/track';

  // Broker-specific
  static const String brokerOpportunities = '/broker/opportunities';
  static const String brokerAuctions = '/broker/auctions';
  static String placeBid(String auctionId) => '/broker/auctions/$auctionId/bid';
}
