import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../bloc/negotiation_bloc.dart';
import '../bloc/negotiation_event.dart';
import '../bloc/negotiation_state.dart';
import '../../data/models/negotiation_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/cx_widgets.dart';
import '../../../../core/widgets/gradient_card.dart';
import '../../../../core/widgets/cx_button.dart';

class NegotiationScreen extends StatefulWidget {
  const NegotiationScreen({super.key});

  @override
  State<NegotiationScreen> createState() => _NegotiationScreenState();
}

class _NegotiationScreenState extends State<NegotiationScreen> {
  @override
  void initState() {
    super.initState();
    context.read<NegotiationBloc>().add(NegotiationLoadAll());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ZOPA-RL ENGINE', style: TextStyle(
                          fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w600,
                          color: AppColors.success, letterSpacing: 1.5,
                        )),
                        const SizedBox(height: 4),
                        const Text('Active Negotiations', style: TextStyle(
                          fontFamily: 'Outfit', fontSize: 22, fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        )),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.secondary.withOpacity(0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bolt_rounded, color: AppColors.secondary, size: 14),
                        const SizedBox(width: 4),
                        Text('500 concurrent max', style: TextStyle(
                          fontFamily: 'Outfit', fontSize: 11, color: AppColors.secondary,
                          fontWeight: FontWeight.w500,
                        )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: BlocConsumer<NegotiationBloc, NegotiationState>(
                listener: (context, state) {
                  if (state is NegotiationActionSuccess) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(state.message),
                      backgroundColor: AppColors.success,
                    ));
                  }
                },
                builder: (context, state) {
                  if (state is NegotiationLoading) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                  }
                  if (state is NegotiationLoaded) {
                    return _buildList(state.negotiations, context);
                  }
                  return const Center(child: Text('Load negotiations', style: TextStyle(color: AppColors.textSecondary)));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(List<NegotiationModel> items, BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.handshake_outlined, size: 48, color: AppColors.textMuted),
            const SizedBox(height: 12),
            const Text('No active negotiations', style: TextStyle(color: AppColors.textSecondary, fontFamily: 'Outfit')),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _NegotiationCard(
        negotiation: items[i],
        onTap: () => context.go('/negotiations/${items[i].id}'),
      ),
    );
  }
}

class _NegotiationCard extends StatelessWidget {
  final NegotiationModel negotiation;
  final VoidCallback onTap;

  const _NegotiationCard({required this.negotiation, required this.onTap});

  Color get _statusColor => switch (negotiation.status) {
        NegotiationStatus.priceProposed => AppColors.warning,
        NegotiationStatus.priceCountered => const Color(0xFFF97316),
        NegotiationStatus.agreed => AppColors.success,
        NegotiationStatus.locked => const Color(0xFF8B5CF6),
        _ => AppColors.textSecondary,
      };

  @override
  Widget build(BuildContext context) {
    final zopaWidth = negotiation.buyerCeiling - negotiation.sellerFloor;
    final zopaFraction = zopaWidth > 0
        ? ((negotiation.suggestedPrice - negotiation.sellerFloor) / zopaWidth).clamp(0.0, 1.0)
        : 0.5;

    return GradientCard(
      onTap: onTap,
      borderColor: negotiation.status == NegotiationStatus.agreed
          ? AppColors.primary.withOpacity(0.5)
          : AppColors.border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(negotiation.materialType, style: const TextStyle(
                  fontFamily: 'Outfit', fontSize: 15, fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                )),
              ),
              StatusChip(status: negotiation.status.name.toUpperCase()),
            ],
          ),
          const SizedBox(height: 4),
          Text('${negotiation.sellerName} → ${negotiation.buyerName}',
              style: const TextStyle(fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary)),
          const SizedBox(height: 12),

          // ZOPA visualizer
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _priceLabel('Floor', '\$${negotiation.sellerFloor.toStringAsFixed(0)}', AppColors.error),
                    _priceLabel('Market Ref', '\$${negotiation.marketRef.toStringAsFixed(0)}', AppColors.textSecondary),
                    _priceLabel('Ceiling', '\$${negotiation.buyerCeiling.toStringAsFixed(0)}', AppColors.success),
                  ],
                ),
                const SizedBox(height: 8),
                Stack(
                  children: [
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: negotiation.zopaExists
                            ? AppColors.success.withOpacity(0.2)
                            : AppColors.error.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    if (negotiation.zopaExists)
                      Positioned.fill(
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: zopaFraction,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: MediaQuery.of(context).size.width *
                              zopaFraction * 0.6 - 16,
                      top: -4,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(
                            color: AppColors.success.withOpacity(0.6), blurRadius: 6,
                          )],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Proposed: ', style: TextStyle(
                      fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary,
                    )),
                    Text(
                      '\$${(negotiation.proposedPrice ?? negotiation.suggestedPrice).toStringAsFixed(0)}/t',
                      style: const TextStyle(
                        fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w700,
                        color: AppColors.warning,
                      ),
                    ),
                    if (negotiation.agreedPrice != null) ...[
                      Text(' → Agreed: ', style: TextStyle(
                        fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary,
                      )),
                      Text('\$${negotiation.agreedPrice!.toStringAsFixed(0)}/t',
                          style: const TextStyle(
                            fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w700,
                            color: AppColors.success,
                          )),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.scale_outlined, size: 13, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text('${negotiation.quantityTonnes}t', style: const TextStyle(
                fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary,
              )),
              const SizedBox(width: 12),
              Icon(Icons.timer_outlined, size: 13, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text('${negotiation.shelfLifeDaysRemaining}d shelf life', style: const TextStyle(
                fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary,
              )),
              const Spacer(),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ],
          ),
        ],
      ),
    );
  }

  Widget _priceLabel(String label, String value, Color color) => Column(
        children: [
          Text(label, style: TextStyle(fontFamily: 'Outfit', fontSize: 10, color: AppColors.textMuted)),
          Text(value, style: TextStyle(fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.w700, color: color)),
        ],
      );
}

// Negotiation Detail Screen
class NegotiationDetailScreen extends StatefulWidget {
  final String transactionId;
  const NegotiationDetailScreen({super.key, required this.transactionId});

  @override
  State<NegotiationDetailScreen> createState() => _NegotiationDetailScreenState();
}

class _NegotiationDetailScreenState extends State<NegotiationDetailScreen> {
  final _counterCtrl = TextEditingController();
  bool _showCounter = false;

  @override
  void dispose() { _counterCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NegotiationBloc, NegotiationState>(
      listener: (context, state) {
        if (state is NegotiationActionSuccess) {
          setState(() => _showCounter = false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message, style: const TextStyle(fontFamily: 'Outfit')),
            backgroundColor: AppColors.success,
          ));
        }
      },
      builder: (context, state) {
        NegotiationModel? neg;
        if (state is NegotiationLoaded) {
          neg = state.negotiations
              .where((n) => n.id == widget.transactionId)
              .firstOrNull;
        }
        if (neg == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(title: const Text('Negotiation')),
            body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }
        return _buildDetail(context, neg);
      },
    );
  }

  Widget _buildDetail(BuildContext context, NegotiationModel neg) {
    final isActive = neg.status == NegotiationStatus.priceProposed ||
        neg.status == NegotiationStatus.priceCountered;
    final isAgreed = neg.status == NegotiationStatus.agreed;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(neg.materialType,
            style: const TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.w700)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [MqsBadge(mqs: neg.mqs), const SizedBox(width: 12)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ZOPA Visualizer - full
            _buildZopaVisualizer(neg),
            const SizedBox(height: 16),

            // Offer History
            const CxSectionHeader(title: 'Offer History', padding: EdgeInsets.only(bottom: 8)),
            ...neg.offerHistory.map((o) => _OfferTile(offer: o)),
            const SizedBox(height: 16),

            // Deal details
            GradientCard(
              child: Column(
                children: [
                  CxInfoRow(label: 'Seller', value: neg.sellerName),
                  const SizedBox(height: 8),
                  CxInfoRow(label: 'Buyer', value: neg.buyerName),
                  const SizedBox(height: 8),
                  CxInfoRow(label: 'Quantity', value: '${neg.quantityTonnes}t'),
                  const SizedBox(height: 8),
                  CxInfoRow(label: 'MQS', value: neg.mqs.toString()),
                  const SizedBox(height: 8),
                  CxInfoRow(label: 'Shelf Life', value: '${neg.shelfLifeDaysRemaining} days'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            if (isAgreed)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.success.withOpacity(0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Deal Agreed!', style: TextStyle(
                            fontFamily: 'Outfit', fontWeight: FontWeight.w700, color: AppColors.success, fontSize: 16,
                          )),
                          Text('Agreed price: \$${neg.agreedPrice?.toStringAsFixed(0)}/t  ·  Total: \$${(neg.agreedPrice! * neg.quantityTonnes).toStringAsFixed(0)}',
                              style: const TextStyle(fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            if (isActive) ...[
              CxButton(
                label: 'Accept Proposed Price',
                icon: Icons.check_rounded,
                color: AppColors.success,
                onPressed: () => context.read<NegotiationBloc>().add(NegotiationAccept(neg.id)),
              ),
              const SizedBox(height: 12),
              CxButton(
                label: _showCounter ? 'Cancel Counter' : 'Submit Counter-Offer',
                isOutlined: true,
                icon: _showCounter ? Icons.close_rounded : Icons.edit_rounded,
                onPressed: () => setState(() => _showCounter = !_showCounter),
              ),
              if (_showCounter) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _counterCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: AppColors.textPrimary, fontFamily: 'Outfit'),
                  decoration: InputDecoration(
                    labelText: 'Your price (USD/tonne)',
                    prefixIcon: const Icon(Icons.attach_money_rounded, color: AppColors.textMuted),
                    helperText: 'ZOPA: \$${neg.sellerFloor.toStringAsFixed(0)} – \$${neg.buyerCeiling.toStringAsFixed(0)}/t',
                    helperStyle: const TextStyle(color: AppColors.primary, fontFamily: 'Outfit'),
                  ),
                ),
                const SizedBox(height: 12),
                CxButton(
                  label: 'Submit Counter-Offer',
                  color: AppColors.warning,
                  onPressed: () {
                    final price = double.tryParse(_counterCtrl.text);
                    if (price != null) {
                      context.read<NegotiationBloc>().add(NegotiationCounterOffer(neg.id, price));
                    }
                  },
                ),
              ],
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildZopaVisualizer(NegotiationModel neg) {
    final totalRange = neg.buyerCeiling - neg.sellerFloor;
    final proposed = neg.proposedPrice ?? neg.suggestedPrice;
    final proposedFrac = totalRange > 0
        ? ((proposed - neg.sellerFloor) / totalRange).clamp(0.0, 1.0)
        : 0.5;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.primary, size: 16),
              const SizedBox(width: 6),
              const Text('ZOPA-RL Negotiation Zone', style: TextStyle(
                fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.success,
              )),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: neg.zopaExists ? AppColors.primary.withOpacity(0.15) : AppColors.error.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  neg.zopaExists ? 'ZOPA OPEN' : 'NO ZOPA',
                  style: TextStyle(
                    fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.w700,
                    color: neg.zopaExists ? AppColors.primary : AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _pricePill('Seller Floor', '\$${neg.sellerFloor.toStringAsFixed(0)}', AppColors.error),
              _pricePill('Market Ref', '\$${neg.marketRef.toStringAsFixed(0)}', AppColors.textSecondary),
              _pricePill('Buyer Ceiling', '\$${neg.buyerCeiling.toStringAsFixed(0)}', AppColors.success),
            ],
          ),
          const SizedBox(height: 12),
          // Range slider
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: neg.zopaExists
                          ? AppColors.success.withOpacity(0.2)
                          : AppColors.error.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  if (neg.zopaExists)
                    Container(
                      height: 12,
                      width: constraints.maxWidth * proposedFrac,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [BoxShadow(
                          color: AppColors.success.withOpacity(0.4), blurRadius: 8,
                        )],
                      ),
                    ),
                  Positioned(
                    left: constraints.maxWidth * proposedFrac - 10,
                    top: -6,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 2),
                        boxShadow: [BoxShadow(
                          color: AppColors.success.withOpacity(0.6), blurRadius: 10,
                        )],
                      ),
                      child: const Icon(Icons.drag_indicator, color: Colors.black, size: 12),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Center(
            child: Column(
              children: [
                Text('AI Proposed Price', style: TextStyle(
                  fontFamily: 'Outfit', fontSize: 11, color: AppColors.textMuted,
                )),
                const SizedBox(height: 4),
                Text('\$${proposed.toStringAsFixed(2)}/tonne', style: const TextStyle(
                  fontFamily: 'Outfit', fontSize: 24, fontWeight: FontWeight.w800,
                  color: AppColors.warning,
                )),
                Text('Total deal value: \$${(proposed * neg.quantityTonnes).toStringAsFixed(0)}',
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pricePill(String label, String value, Color color) => Column(
        children: [
          Text(label, style: const TextStyle(fontFamily: 'Outfit', fontSize: 10, color: AppColors.textMuted)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withOpacity(0.4)),
            ),
            child: Text(value, style: TextStyle(
              fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.w700, color: color,
            )),
          ),
        ],
      );
}

class _OfferTile extends StatelessWidget {
  final OfferModel offer;
  const _OfferTile({required this.offer});

  Color get _color => switch (offer.by) {
        'seller' => AppColors.error,
        'buyer' => AppColors.success,
        'system' => AppColors.primary,
        _ => AppColors.textSecondary,
      };

  IconData get _icon => switch (offer.by) {
        'seller' => Icons.person_outline,
        'buyer' => Icons.store_mall_directory_outlined,
        'system' => Icons.auto_awesome,
        _ => Icons.circle_outlined,
      };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: _color.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: _color.withOpacity(0.3)),
            ),
            child: Icon(_icon, color: _color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(offer.by.toUpperCase(), style: TextStyle(
                        fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.w700,
                        color: _color, letterSpacing: 0.5,
                      )),
                      const Spacer(),
                      Text(DateFormat('dd MMM, HH:mm').format(offer.at), style: const TextStyle(
                        fontFamily: 'Outfit', fontSize: 10, color: AppColors.textMuted,
                      )),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('\$${offer.price.toStringAsFixed(2)}/t', style: const TextStyle(
                    fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  )),
                  if (offer.note != null) ...[
                    const SizedBox(height: 4),
                    Text(offer.note!, style: const TextStyle(
                      fontFamily: 'Outfit', fontSize: 11, color: AppColors.textSecondary,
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
