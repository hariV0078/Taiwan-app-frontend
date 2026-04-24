import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';
import '../../data/models/trust_score_model.dart';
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
          child: BlocBuilder<DashboardBloc, DashboardState>(
            builder: (context, state) {
              if (state is DashboardLoading) return _buildLoading();
              if (state is DashboardError) return _buildError(state.message);
              if (state is DashboardLoaded) return _buildContent(state);
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContent(DashboardLoaded state) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildHeader(state.schedulerStatus)),
        SliverToBoxAdapter(child: _buildStats(state)),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text(
              'Autonomous Intelligence Monitor',
              style: TextStyle(
                fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildAgentStatus(state.schedulerStatus)),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text(
              'User Trust & Reputation',
              style: TextStyle(
                fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => _TrustScoreCard(score: state.trustScores[i]),
              childCount: state.trustScores.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildHeader(Map<String, dynamic> status) {
    final active = status['is_running'] == true;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        color: active ? AppColors.success : AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      active ? 'AGENT ONLINE' : 'AGENT OFFLINE',
                      style: TextStyle(
                        fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w600,
                        color: active ? AppColors.success : AppColors.error,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Officer Portal',
                  style: TextStyle(
                    fontFamily: 'Outfit', fontSize: 24, fontWeight: FontWeight.w700,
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
        ],
      ),
    );
  }

  Widget _buildStats(DashboardLoaded state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: StatCard(
              label: 'Active Deals',
              value: '${state.opportunities.length}',
              icon: Icons.handshake_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StatCard(
              label: 'Avg Trust',
              value: state.trustScores.isEmpty 
                ? 'N/A' 
                : '${(state.trustScores.map((e) => e.score).reduce((a, b) => a + b) / state.trustScores.length).toStringAsFixed(1)}',
              icon: Icons.verified_user_outlined,
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgentStatus(Map<String, dynamic> status) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GradientCard(
        child: Column(
          children: [
            Row(
              children: [
                const Icon(Icons.psychology_outlined, color: AppColors.primary),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'CircularX Autonomous Broker',
                    style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                ),
                StatusChip(status: status['is_running'] == true ? 'RUNNING' : 'STOPPED'),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'The background agent is monitoring transactions for stalls and triggering AI interventions when necessary.',
              style: TextStyle(fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CxButton(
                    label: 'Trigger Cycle',
                    onPressed: () {
                      context.read<DashboardBloc>().add(DashboardTriggerScheduler());
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Deal Intelligence Cycle Triggered', style: TextStyle(fontFamily: 'Outfit')),
                        backgroundColor: AppColors.primary,
                      ));
                    },
                    height: 36,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CxButton(
                    label: 'Configure',
                    onPressed: () {},
                    height: 36,
                    fontSize: 12,
                    color: AppColors.surface,
                    textColor: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoading() => const Center(child: CircularProgressIndicator(color: AppColors.primary));

  Widget _buildError(String msg) => Center(child: Text(msg, style: const TextStyle(color: AppColors.error)));
}

class _TrustScoreCard extends StatelessWidget {
  final TrustScoreModel score;
  const _TrustScoreCard({required this.score});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: Text(score.name[0], style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(score.name, style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    Text(score.role, style: const TextStyle(fontFamily: 'Outfit', fontSize: 11, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    score.score.toStringAsFixed(1),
                    style: const TextStyle(fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.primary),
                  ),
                  const Text('TRUST SCORE', style: TextStyle(fontFamily: 'Outfit', fontSize: 8, color: AppColors.textMuted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _metric('Deals', '${score.completedDeals}'),
              const Spacer(),
              _metric('Responsiveness', '${(score.responsiveness * 100).toStringAsFixed(0)}%'),
              const Spacer(),
              _metric('Reputation', score.score > 8.0 ? 'Elite' : 'Stable'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontFamily: 'Outfit', fontSize: 9, color: AppColors.textMuted)),
      Text(value, style: const TextStyle(fontFamily: 'Outfit', fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
    ],
  );
}
