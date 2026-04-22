import 'package:latlong2/latlong.dart';
import '../../../../core/network/dio_client.dart';
import '../models/logistics_model.dart';

class LogisticsRepository {
  final DioClient _client;

  LogisticsRepository(this._client);

  Future<List<ShipmentModel>> getActiveShipments() async {
    await Future.delayed(const Duration(milliseconds: 700));
    return _mockShipments;
  }

  static final _mockShipments = [
    ShipmentModel(
      id: 'shp_001',
      materialType: 'Copper-Rich Slag',
      lotId: 'LOT-CU-2026-042',
      status: ShipmentStatus.inTransitLeg1,
      sellerName: 'Bharat Copper Works',
      brokerFacility: 'GreenCycle Pune Facility',
      buyerName: 'RecuPure Metals Ltd',
      sellerLocation: const LatLng(18.5204, 73.8567), // Pune
      brokerLocation: const LatLng(18.5284, 73.8740), // Nearby Pune
      buyerLocation: const LatLng(19.0760, 72.8777),  // Mumbai
      currentLocation: const LatLng(18.5230, 73.8600), // Between seller and broker
      leg1PickupTime: DateTime.now().subtract(const Duration(hours: 2)),
      leg1DeliveryTime: DateTime.now().add(const Duration(hours: 1)),
      trackingId: 'CX-TRK-20260421-001',
      driverId: 'DRV-IND-442',
      quantityTonnes: 42.5,
    ),
    ShipmentModel(
      id: 'shp_002',
      materialType: 'HDPE Regrind',
      lotId: 'LOT-PE-2026-017',
      status: ShipmentStatus.processing,
      sellerName: 'TechForm Plastics',
      brokerFacility: 'GreenCycle Chennai Facility',
      buyerName: 'PlasticoVerde Industries',
      sellerLocation: const LatLng(13.0827, 80.2707), // Chennai
      brokerLocation: const LatLng(13.0900, 80.2800), // Chennai
      buyerLocation: const LatLng(12.9716, 77.5946),  // Bangalore
      currentLocation: const LatLng(13.0900, 80.2800),
      leg1PickupTime: DateTime.now().subtract(const Duration(hours: 14)),
      leg1DeliveryTime: DateTime.now().subtract(const Duration(hours: 6)),
      leg2PickupTime: DateTime.now().add(const Duration(hours: 8)),
      trackingId: 'CX-TRK-20260421-002',
      driverId: 'DRV-IND-891',
      quantityTonnes: 18.0,
    ),
    ShipmentModel(
      id: 'shp_003',
      materialType: 'Stainless Steel Turnings',
      lotId: 'LOT-SS-2026-031',
      status: ShipmentStatus.delivered,
      sellerName: 'Precision Auto Parts',
      brokerFacility: 'GreenCycle Nashik Facility',
      buyerName: 'Metalline Steels',
      sellerLocation: const LatLng(19.9975, 73.7898), // Nashik
      brokerLocation: const LatLng(20.0000, 73.8000),
      buyerLocation: const LatLng(20.0112, 73.7634),
      leg1PickupTime: DateTime.now().subtract(const Duration(days: 2)),
      leg1DeliveryTime: DateTime.now().subtract(const Duration(days: 2, hours: 4)),
      leg2PickupTime: DateTime.now().subtract(const Duration(days: 1)),
      leg2DeliveryTime: DateTime.now().subtract(const Duration(hours: 4)),
      trackingId: 'CX-TRK-20260419-003',
      quantityTonnes: 31.5,
    ),
  ];
}
