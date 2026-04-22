import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../../data/models/opportunity_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/cx_widgets.dart';
import '../../../../core/widgets/gradient_card.dart';
import '../../../../core/widgets/cx_button.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _categories = ['All', 'Metals & Alloys', 'Polymers & Plastics',
      'Chemicals', 'Textiles', 'Organic Biomass'];
  String _selected = 'All';

  @override
  void initState() {
    super.initState();
    context.read<DashboardBloc>().add(const DashboardLoadOpportunities());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.card,
          onRefresh: () async =>
              context.read<DashboardBloc>().add(DashboardRefresh()),
          child: CustomScrollView(
            slivers: [
              // App bar
              SliverToBoxAdapter(child: _buildHeader()),
              // Stats strip
              BlocBuilder<DashboardBloc, DashboardState>(
                builder: (_, state) {
                  if (state is DashboardLoaded) return _buildStats(state);
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                },
              ),
              // Filter chips
              SliverToBoxAdapter(child: _buildFilters()),
              // Opportunity cards
              BlocBuilder<DashboardBloc, DashboardState>(
                builder: (context, state) {
                  if (state is DashboardLoading) return _buildShimmer();
                  if (state is DashboardError) return _buildError(state.message);
                  if (state is DashboardLoaded) return _buildList(state.filtered);
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'LIVE FEED',
                        style: TextStyle(
                          fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w600,
                          color: AppColors.success, letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Processing Opportunities',
                    style: TextStyle(
                      fontFamily: 'Outfit', fontSize: 22, fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => context.read<DashboardBloc>().add(DashboardRefresh()),
              icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
            ),
            Stack(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.notifications_outlined, color: AppColors.textSecondary),
                ),
                Positioned(
                  right: 8, top: 8,
                  child: Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.error, shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _buildStats(DashboardLoaded state) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Available Lots',
                  value: '${state.filtered.length}',
                  icon: Icons.inventory_2_outlined,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Est. Margin',
                  value: '\$${(state.totalMarginUsd / 1000).toStringAsFixed(1)}K',
                  icon: Icons.trending_up_rounded,
                  color: AppColors.secondary,
                  trend: '↑ 12%',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCard(
                  label: 'Total Tonnes',
                  value: '${state.totalTonnes}t',
                  icon: Icons.scale_outlined,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildFilters() => SizedBox(
        height: 48,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: _categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final cat = _categories[i];
            final active = cat == _selected;
            return GestureDetector(
              onTap: () {
                setState(() => _selected = cat);
                context.read<DashboardBloc>().add(DashboardFilterChanged(
                  category: cat == 'All' ? null : cat,
                ));
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: active ? AppColors.primary.withOpacity(0.2) : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: active ? AppColors.primary : AppColors.border,
                    width: active ? 1.5 : 1,
                  ),
                ),
                child: Text(
                  cat,
                  style: TextStyle(
                    fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.w500,
                    color: active ? AppColors.primary : AppColors.textSecondary,
                  ),
                ),
              ),
            );
          },
        ),
      );

  Widget _buildList(List<OpportunityModel> items) {
    if (items.isEmpty) {
      return SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              children: [
                Icon(Icons.inbox_outlined, size: 48, color: AppColors.textMuted),
                const SizedBox(height: 12),
                Text('No opportunities in this category',
                    style: TextStyle(color: AppColors.textSecondary, fontFamily: 'Outfit')),
              ],
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (_, i) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _OpportunityCard(opportunity: items[i]),
          ),
          childCount: items.length,
        ),
      ),
    );
  }

  Widget _buildShimmer() => SliverPadding(
        padding: const EdgeInsets.all(16),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, __) => _ShimmerCard(),
            childCount: 4,
          ),
        ),
      );

  Widget _buildError(String msg) => SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                const Icon(Icons.error_outline, color: AppColors.error, size: 48),
                const SizedBox(height: 12),
                Text(msg, style: const TextStyle(color: AppColors.textSecondary, fontFamily: 'Outfit'),
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                CxButton(
                  label: 'Retry',
                  width: 120,
                  onPressed: () => context.read<DashboardBloc>().add(const DashboardLoadOpportunities()),
                ),
              ],
            ),
          ),
        ),
      );
}

class _OpportunityCard extends StatelessWidget {
  final OpportunityModel opportunity;
  const _OpportunityCard({required this.opportunity});

  Color get _complexityColor {
    switch (opportunity.complexity) {
      case ProcessingComplexity.low: return AppColors.success;
      case ProcessingComplexity.medium: return AppColors.warning;
      case ProcessingComplexity.high: return AppColors.error;
    }
  }

  String get _complexityLabel {
    switch (opportunity.complexity) {
      case ProcessingComplexity.low: return 'Low';
      case ProcessingComplexity.medium: return 'Medium';
      case ProcessingComplexity.high: return 'High';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAuction = opportunity.routingPath == RoutingPath.reverseAuction;
    final borderColor = isAuction
        ? const Color(0xFFDB2777).withOpacity(0.5)
        : opportunity.isExpiringSoon
            ? AppColors.warning.withOpacity(0.4)
            : AppColors.border;

    return GradientCard(
      borderColor: borderColor,
      onTap: () {
        if (isAuction) {
          context.go('/auctions');
        } else {
          context.go('/negotiations');
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Material icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _categoryColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_categoryIcon, color: _categoryColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      opportunity.materialType,
                      style: const TextStyle(
                        fontFamily: 'Outfit', fontSize: 15, fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${opportunity.sellerName} · ${opportunity.sellerCity}',
                      style: const TextStyle(
                        fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              MqsBadge(mqs: opportunity.mqs),
            ],
          ),
          const SizedBox(height: 12),

          // Tags
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: opportunity.materialTags.map((tag) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(tag, style: const TextStyle(
                fontFamily: 'Outfit', fontSize: 10, color: AppColors.textSecondary,
              )),
            )).toList(),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // Metrics
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _metric(Icons.scale_outlined, '${opportunity.quantityTonnes}t'),
                    _metric(Icons.location_on_outlined, '${opportunity.distanceKm.toStringAsFixed(0)}km'),
                    _metric(
                      Icons.build_outlined,
                      _complexityLabel,
                      color: _complexityColor,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '+\$${NumberFormat('#,###').format(opportunity.estimatedMarginUsd)}',
                    style: const TextStyle(
                      fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  Text('est. margin', style: TextStyle(
                    fontFamily: 'Outfit', fontSize: 10, color: AppColors.textMuted,
                  )),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Bottom row: expiry + status + action
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 12,
            children: [
              if (opportunity.isExpiringSoon)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.warning.withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer_outlined, color: AppColors.warning, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        '${opportunity.daysUntilExpiry}d left',
                        style: const TextStyle(
                          fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w600,
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                ),
              if (!opportunity.isExpiringSoon)
                Text(
                  'Expires ${DateFormat('dd MMM').format(opportunity.availableUntil)}',
                  style: const TextStyle(
                    fontFamily: 'Outfit', fontSize: 11, color: AppColors.textMuted,
                  ),
                ),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusChip(status: opportunity.status),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: isAuction ? AppColors.auctionGradient : null,
                      color: isAuction ? null : AppColors.success,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isAuction ? 'Bid Now' : 'Accept',
                      style: const TextStyle(
                        fontFamily: 'Outfit', fontSize: 12, fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metric(IconData icon, String label, {Color? color}) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color ?? AppColors.textMuted),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(
            fontFamily: 'Outfit', fontSize: 12, fontWeight: FontWeight.w500,
            color: color ?? AppColors.textSecondary,
          )),
        ],
      );

  Color get _categoryColor {
    switch (opportunity.materialCategory) {
      case 'Metals & Alloys': return const Color(0xFF94A3B8);
      case 'Polymers & Plastics': return const Color(0xFF60A5FA);
      case 'Chemicals': return const Color(0xFFFBBF24);
      case 'Textiles': return const Color(0xFFA78BFA);
      case 'Organic Biomass': return AppColors.primary;
      default: return AppColors.textSecondary;
    }
  }

  IconData get _categoryIcon {
    switch (opportunity.materialCategory) {
      case 'Metals & Alloys': return Icons.hardware_outlined;
      case 'Polymers & Plastics': return Icons.science_outlined;
      case 'Chemicals': return Icons.water_drop_outlined;
      case 'Textiles': return Icons.grid_on_outlined;
      case 'Organic Biomass': return Icons.eco_outlined;
      default: return Icons.category_outlined;
    }
  }
}

class _ShimmerCard extends StatefulWidget {
  @override
  State<_ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<_ShimmerCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
    _anim = Tween<double>(begin: -2, end: 2).animate(_controller);
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _anim,
        builder: (_, __) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 180,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                Container(color: AppColors.card),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        transform: GradientRotation(_anim.value),
                        colors: [
                          Colors.transparent,
                          AppColors.border.withOpacity(0.5),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
