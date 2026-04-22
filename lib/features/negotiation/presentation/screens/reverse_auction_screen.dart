import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/negotiation_bloc.dart';
import '../bloc/negotiation_event.dart';
import '../bloc/negotiation_state.dart';
import '../../data/models/negotiation_model.dart';
import '../../../../core/constants/app_colors.dart';

class ReverseAuctionScreen extends StatefulWidget {
  const ReverseAuctionScreen({super.key});

  @override
  State<ReverseAuctionScreen> createState() => _ReverseAuctionScreenState();
}

class _ReverseAuctionScreenState extends State<ReverseAuctionScreen> {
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
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: AppColors.auctionGradient,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('REVERSE AUCTION MODE', style: TextStyle(
                          fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.w700,
                          color: Colors.white, letterSpacing: 1,
                        )),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('Off-Grade Waste Lots', style: TextStyle(
                    fontFamily: 'Outfit', fontSize: 22, fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  )),
                  Text(
                    'MQS < 50 · Brokers compete on processing fees',
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),

            // How it works
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF7C3AED).withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outlined, color: Color(0xFFA78BFA), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Brokers bid DOWN on processing fee/tonne. Lowest viable bid wins the lot.',
                        style: const TextStyle(
                          fontFamily: 'Outfit', fontSize: 11, color: Color(0xFFA78BFA),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Auctions
            Expanded(
              child: BlocConsumer<NegotiationBloc, NegotiationState>(
                listener: (context, state) {
                  if (state is AuctionBidSuccess) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(
                        '✓ Bid placed: \$${state.bidAmount.toStringAsFixed(2)}/t',
                        style: const TextStyle(fontFamily: 'Outfit'),
                      ),
                      backgroundColor: AppColors.success,
                    ));
                  }
                },
                builder: (context, state) {
                  if (state is NegotiationLoaded) {
                    return _buildAuctionList(state.auctions, context);
                  }
                  if (state is NegotiationLoading) {
                    return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuctionList(List<AuctionModel> auctions, BuildContext context) {
    if (auctions.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.gavel_outlined, size: 48, color: AppColors.textMuted),
            const SizedBox(height: 12),
            const Text('No active auctions', style: TextStyle(color: AppColors.textSecondary, fontFamily: 'Outfit')),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: auctions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _AuctionCard(auction: auctions[i]),
    );
  }
}

class _AuctionCard extends StatefulWidget {
  final AuctionModel auction;
  const _AuctionCard({required this.auction});

  @override
  State<_AuctionCard> createState() => _AuctionCardState();
}

class _AuctionCardState extends State<_AuctionCard> {
  late Timer _timer;
  late Duration _remaining;
  final _bidCtrl = TextEditingController();
  bool _showBid = false;

  @override
  void initState() {
    super.initState();
    _remaining = widget.auction.timeRemaining;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _remaining = widget.auction.timeRemaining;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _bidCtrl.dispose();
    super.dispose();
  }

  String get _timerStr {
    if (_remaining.isNegative) return 'CLOSED';
    final h = _remaining.inHours.toString().padLeft(2, '0');
    final m = (_remaining.inMinutes % 60).toString().padLeft(2, '0');
    final s = (_remaining.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  bool get _isUrgent => _remaining.inHours < 3;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1228), Color(0xFF1A2236)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _isUrgent
              ? const Color(0xFFDB2777).withOpacity(0.6)
              : const Color(0xFF7C3AED).withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C3AED).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.gavel_rounded, color: Color(0xFFA78BFA), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.auction.materialType, style: const TextStyle(
                        fontFamily: 'Outfit', fontSize: 15, fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      )),
                      Text(widget.auction.sellerCity, style: const TextStyle(
                        fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary,
                      )),
                    ],
                  ),
                ),
                // Timer
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: _isUrgent
                        ? const Color(0xFFDB2777).withOpacity(0.2)
                        : const Color(0xFF7C3AED).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _isUrgent
                          ? const Color(0xFFDB2777).withOpacity(0.5)
                          : const Color(0xFF7C3AED).withOpacity(0.3),
                    ),
                  ),
                  child: Text(_timerStr, style: TextStyle(
                    fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w700,
                    color: _isUrgent ? const Color(0xFFDB2777) : const Color(0xFFA78BFA),
                  )),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              children: widget.auction.materialTags.map((t) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(t, style: const TextStyle(fontFamily: 'Outfit', fontSize: 10, color: AppColors.textSecondary)),
              )).toList(),
            ),
            const SizedBox(height: 12),

            // Bid info
            Row(
              children: [
                _bidInfo('Volume', '${widget.auction.quantityTonnes}t', AppColors.textSecondary),
                const SizedBox(width: 12),
                _bidInfo('MQS', '${widget.auction.mqs}', AppColors.error),
                const SizedBox(width: 12),
                _bidInfo('Bids', '${widget.auction.bidCount}', const Color(0xFFA78BFA)),
              ],
            ),
            const SizedBox(height: 12),

            // Current leader
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Current Leader', style: TextStyle(
                        fontFamily: 'Outfit', fontSize: 10, color: AppColors.textMuted,
                      )),
                      Text(widget.auction.currentLeader, style: const TextStyle(
                        fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      )),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Lowest Bid', style: TextStyle(
                        fontFamily: 'Outfit', fontSize: 10, color: AppColors.textMuted,
                      )),
                      Text('\$${widget.auction.currentLowestBid.toStringAsFixed(0)}/t',
                          style: const TextStyle(
                            fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.w800,
                            color: Color(0xFFA78BFA),
                          )),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text('Floor: \$${widget.auction.floorProcessingFeeUsdPerTonne.toStringAsFixed(0)}/t minimum',
                style: const TextStyle(fontFamily: 'Outfit', fontSize: 10, color: AppColors.textMuted)),
            const SizedBox(height: 12),

            // Bid input
            if (_showBid) ...[
              TextFormField(
                controller: _bidCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: AppColors.textPrimary, fontFamily: 'Outfit'),
                decoration: InputDecoration(
                  labelText: 'Your processing fee (USD/tonne)',
                  helperText: 'Must beat \$${widget.auction.currentLowestBid.toStringAsFixed(0)}/t',
                  helperStyle: const TextStyle(color: Color(0xFFA78BFA), fontFamily: 'Outfit'),
                  prefixIcon: const Icon(Icons.attach_money_rounded, color: AppColors.textMuted),
                ),
              ),
              const SizedBox(height: 12),
            ],

            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _showBid = !_showBid),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: _showBid ? null : AppColors.auctionGradient,
                        color: _showBid ? AppColors.surface : null,
                        borderRadius: BorderRadius.circular(10),
                        border: _showBid ? Border.all(color: AppColors.border) : null,
                      ),
                      child: Center(
                        child: Text(
                          _showBid ? 'Cancel' : '⚡ Place Bid',
                          style: TextStyle(
                            fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w700,
                            color: _showBid ? AppColors.textSecondary : Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (_showBid) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        final fee = double.tryParse(_bidCtrl.text);
                        if (fee != null && fee < widget.auction.currentLowestBid &&
                            fee >= widget.auction.floorProcessingFeeUsdPerTonne) {
                          context.read<NegotiationBloc>().add(
                              AuctionBidPlaced(widget.auction.id, fee));
                          setState(() => _showBid = false);
                          _bidCtrl.clear();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text('Bid must be below current leader and above floor'),
                            backgroundColor: AppColors.error,
                          ));
                        }
                      },
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: AppColors.auctionGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Center(
                          child: Text('Submit Bid', style: TextStyle(
                            fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w700,
                            color: Colors.white,
                          )),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bidInfo(String label, String value, Color color) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontFamily: 'Outfit', fontSize: 10, color: AppColors.textMuted)),
          Text(value, style: TextStyle(fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w700, color: color)),
        ],
      );
}
