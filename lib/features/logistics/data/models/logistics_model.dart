import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

enum ShipmentStatus { scheduled, inTransitLeg1, atBroker, processing, inTransitLeg2, delivered }

class ShipmentModel extends Equatable {
  final String id;
  final String materialType;
  final String lotId;
  final ShipmentStatus status;
  final String sellerName;
  final String brokerFacility;
  final String buyerName;
  final LatLng sellerLocation;
  final LatLng brokerLocation;
  final LatLng buyerLocation;
  final LatLng? currentLocation;
  final DateTime? leg1PickupTime;
  final DateTime? leg1DeliveryTime;
  final DateTime? leg2PickupTime;
  final DateTime? leg2DeliveryTime;
  final String? trackingId;
  final String? driverId;
  final double quantityTonnes;

  const ShipmentModel({
    required this.id,
    required this.materialType,
    required this.lotId,
    required this.status,
    required this.sellerName,
    required this.brokerFacility,
    required this.buyerName,
    required this.sellerLocation,
    required this.brokerLocation,
    required this.buyerLocation,
    this.currentLocation,
    this.leg1PickupTime,
    this.leg1DeliveryTime,
    this.leg2PickupTime,
    this.leg2DeliveryTime,
    this.trackingId,
    this.driverId,
    required this.quantityTonnes,
  });

  String get statusLabel => switch (status) {
        ShipmentStatus.scheduled => 'Scheduled',
        ShipmentStatus.inTransitLeg1 => 'In Transit (Leg 1)',
        ShipmentStatus.atBroker => 'At Broker Facility',
        ShipmentStatus.processing => 'Processing',
        ShipmentStatus.inTransitLeg2 => 'In Transit (Leg 2)',
        ShipmentStatus.delivered => 'Delivered',
      };

  @override
  List<Object?> get props => [id, status];
}
