import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:intl/intl.dart';
import '../bloc/logistics_bloc.dart';
import '../../data/models/logistics_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/cx_widgets.dart';
import '../../../../core/widgets/gradient_card.dart';

class LogisticsScreen extends StatefulWidget {
  const LogisticsScreen({super.key});

  @override
  State<LogisticsScreen> createState() => _LogisticsScreenState();
}

class _LogisticsScreenState extends State<LogisticsScreen> {
  final _mapController = MapController();

  @override
  void initState() {
    super.initState();
    context.read<LogisticsBloc>().add(LogisticsLoadShipments());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<LogisticsBloc, LogisticsState>(
        builder: (context, state) {
          if (state is LogisticsLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (state is LogisticsLoaded) {
            return _buildContent(context, state);
          }
          return const Center(child: Text('Load shipments', style: TextStyle(color: AppColors.textSecondary)));
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, LogisticsLoaded state) {
    final selected = state.selected;
    if (selected == null) {
      return const Center(child: Text('No active shipments'));
    }

    // Map center is at broker location

    return Column(
      children: [
        // Map
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.45,
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: selected.brokerLocation,
                  initialZoom: 10,
                  backgroundColor: const Color(0xFF0A1020),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.circularx.broker',
                  ),

                  // Leg 1: Seller → Broker (blue)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [selected.sellerLocation, selected.brokerLocation],
                        color: AppColors.secondary,
                        strokeWidth: 3.0,
                        pattern: StrokePattern.dashed(segments: [10, 5]),
                      ),
                    ],
                  ),

                  // Leg 2: Broker → Buyer (green)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [selected.brokerLocation, selected.buyerLocation],
                        color: AppColors.primary,
                        strokeWidth: 3.0,
                        pattern: StrokePattern.dashed(segments: [10, 5]),
                      ),
                    ],
                  ),

                  // Markers
                  MarkerLayer(
                    markers: [
                      _buildMarker(selected.sellerLocation, Icons.factory_outlined,
                          AppColors.error, 'Seller'),
                      _buildMarker(selected.brokerLocation, Icons.precision_manufacturing_outlined,
                          AppColors.warning, 'Broker'),
                      _buildMarker(selected.buyerLocation, Icons.store_mall_directory_outlined,
                          AppColors.success, 'Buyer'),
                      if (selected.currentLocation != null) ...[
                        _buildMarker(selected.currentLocation!, Icons.local_shipping_rounded,
                            AppColors.primary, 'Truck', size: 36),
                      ],
                    ],
                  ),
                ],
              ),

              // Map overlay header
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.background.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Text('LOGISTICS TRACKING', style: TextStyle(
                          fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w700,
                          color: AppColors.success, letterSpacing: 1,
                        )),
                      ),
                      const Spacer(),
                      // Legend
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.background.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _legendItem(AppColors.secondary, 'Leg 1: Seller→Broker'),
                            const SizedBox(height: 4),
                            _legendItem(AppColors.primary, 'Leg 2: Broker→Buyer'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Glassmorphic Floating Card
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface.withOpacity(0.7),
                          border: Border.all(color: AppColors.border.withOpacity(0.5)),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.local_shipping_rounded, color: AppColors.primaryLight),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selected.statusLabel.toUpperCase(),
                                    style: const TextStyle(
                                      fontFamily: 'Outfit', fontSize: 12, fontWeight: FontWeight.w700,
                                      color: AppColors.primary, letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${selected.materialType} • ${selected.quantityTonnes}t',
                                    style: const TextStyle(
                                      fontFamily: 'Outfit', fontSize: 11, color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text('ETA', style: TextStyle(
                                  fontFamily: 'Outfit', fontSize: 10, color: AppColors.textMuted,
                                )),
                                Text(
                                  selected.leg2DeliveryTime != null 
                                      ? DateFormat('dd MMM').format(selected.leg2DeliveryTime!)
                                      : 'Pending',
                                  style: const TextStyle(
                                    fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Shipment selector + detail
        Expanded(
          child: Column(
            children: [
              // Shipment selector tabs
              SizedBox(
                height: 52,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: state.shipments.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final s = state.shipments[i];
                    final isSelected = s.id == selected.id;
                    return GestureDetector(
                      onTap: () {
                        context.read<LogisticsBloc>().add(LogisticsSelectShipment(s.id));
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary.withOpacity(0.2) : AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.border,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Text(
                          s.materialType.split(' ').first,
                          style: TextStyle(
                            fontFamily: 'Outfit', fontSize: 12, fontWeight: FontWeight.w500,
                            color: isSelected ? AppColors.primary : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Detail panel
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 80),
                  child: _buildShipmentDetail(selected),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShipmentDetail(ShipmentModel s) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GradientCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(s.materialType, style: const TextStyle(
                      fontFamily: 'Outfit', fontSize: 15, fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    )),
                  ),
                  StatusChip(status: s.statusLabel.toUpperCase()),
                ],
              ),
              Text('${s.lotId} · ${s.quantityTonnes}t', style: const TextStyle(
                fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary,
              )),
              const SizedBox(height: 8),
              if (s.trackingId != null)
                Text('Tracking: ${s.trackingId}', style: const TextStyle(
                  fontFamily: 'Outfit', fontSize: 11, color: AppColors.primary,
                )),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Timeline
        _TimelineTile(
          icon: Icons.factory_outlined,
          color: AppColors.error,
          title: 'Pickup from Seller',
          subtitle: s.sellerName,
          time: s.leg1PickupTime,
          isDone: s.leg1PickupTime != null,
        ),
        _TimelineTile(
          icon: Icons.local_shipping_rounded,
          color: AppColors.secondary,
          title: 'In Transit — Leg 1',
          subtitle: 'Generator → Broker Facility',
          time: null,
          isDone: s.status.index >= ShipmentStatus.atBroker.index,
          isLine: true,
        ),
        _TimelineTile(
          icon: Icons.precision_manufacturing_outlined,
          color: AppColors.warning,
          title: 'Arrived at Broker',
          subtitle: s.brokerFacility,
          time: s.leg1DeliveryTime,
          isDone: s.leg1DeliveryTime != null,
        ),
        _TimelineTile(
          icon: Icons.settings_rounded,
          color: AppColors.warning,
          title: 'Processing / Preprocessing',
          subtitle: 'Material upgrade in progress',
          time: null,
          isDone: s.status.index > ShipmentStatus.processing.index,
          isLine: true,
        ),
        _TimelineTile(
          icon: Icons.local_shipping_rounded,
          color: AppColors.primary,
          title: 'In Transit — Leg 2',
          subtitle: 'Broker → Buyer',
          time: s.leg2PickupTime,
          isDone: s.leg2PickupTime != null,
          isLine: true,
        ),
        _TimelineTile(
          icon: Icons.store_mall_directory_outlined,
          color: AppColors.success,
          title: 'Delivered to Buyer',
          subtitle: s.buyerName,
          time: s.leg2DeliveryTime,
          isDone: s.leg2DeliveryTime != null,
          isLast: true,
        ),
      ],
    );
  }

  Marker _buildMarker(LatLng pos, IconData icon, Color color, String label, {double size = 28}) {
    return Marker(
      point: pos,
      width: size + 20,
      height: size + 20,
      child: Tooltip(
        message: label,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: color.withOpacity(0.5), blurRadius: 8)],
          ),
          child: Icon(icon, color: Colors.black, size: size * 0.6),
        ),
      ),
    );
  }

  Widget _legendItem(Color color, String label) => Row(
        children: [
          Container(
            width: 24, height: 2,
            color: color,
            margin: const EdgeInsets.only(right: 6),
          ),
          Text(label, style: TextStyle(
            fontFamily: 'Outfit', fontSize: 9, color: AppColors.textSecondary,
          )),
        ],
      );
}

class _TimelineTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final DateTime? time;
  final bool isDone;
  final bool isLine;
  final bool isLast;

  const _TimelineTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.isDone,
    this.isLine = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  width: isDone ? 28 : 22,
                  height: isDone ? 28 : 22,
                  decoration: BoxDecoration(
                    color: isDone ? color : AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDone ? color : AppColors.border,
                      width: isDone ? 0 : 1.5,
                    ),
                    boxShadow: isDone
                        ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 6)]
                        : null,
                  ),
                  child: Icon(
                    isDone ? Icons.check_rounded : icon,
                    color: isDone ? Colors.black : AppColors.textMuted,
                    size: 14,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 2),
                      color: isDone ? color.withOpacity(0.4) : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(title, style: TextStyle(
                    fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.w600,
                    color: isDone ? AppColors.textPrimary : AppColors.textMuted,
                  )),
                  Text(subtitle, style: const TextStyle(
                    fontFamily: 'Outfit', fontSize: 11, color: AppColors.textSecondary,
                  )),
                  if (time != null) ...[
                    const SizedBox(height: 2),
                    Text(DateFormat('dd MMM, HH:mm').format(time!), style: TextStyle(
                      fontFamily: 'Outfit', fontSize: 10, color: color,
                    )),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
