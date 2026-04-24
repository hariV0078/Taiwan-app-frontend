import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../bloc/dpp_bloc.dart';
import '../bloc/dpp_event.dart';
import '../bloc/dpp_state.dart';
import '../../data/models/dpp_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/cx_widgets.dart';
import '../../../../core/widgets/gradient_card.dart';

class DppListScreen extends StatefulWidget {
  const DppListScreen({super.key});

  @override
  State<DppListScreen> createState() => _DppListScreenState();
}

class _DppListScreenState extends State<DppListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<DppBloc>().add(DppLoadInspections());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('HYPERLEDGER FABRIC', style: TextStyle(
                    fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w600,
                    color: AppColors.success, letterSpacing: 1.5,
                  )),
                  const SizedBox(height: 4),
                  const Text('DPP & QAR Management', style: TextStyle(
                    fontFamily: 'Outfit', fontSize: 22, fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  )),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TabBar(
              controller: _tabController,
              dividerColor: AppColors.border,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              labelStyle: const TextStyle(
                fontFamily: 'Outfit', fontWeight: FontWeight.w600, fontSize: 14,
              ),
              tabs: const [
                Tab(text: 'Inspections (QAR)'),
                Tab(text: 'Digital Passports'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _InspectionsTab(),
                  _DppTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InspectionsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DppBloc, DppState>(
      builder: (context, state) {
        if (state is DppLoading) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }
        if (state is DppInspectionsLoaded) {
          return _buildList(context, state.inspections);
        }
        return const Center(child: Text('Load inspections'));
      },
    );
  }

  Widget _buildList(BuildContext context, List<InspectionModel> items) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _InspectionCard(
        inspection: items[i],
        onTap: () {
          if (items[i].status == InspectionStatus.pending) {
            context.read<DppBloc>().add(DppStartInspection(items[i].id));
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Starting inspection cycle...', style: TextStyle(fontFamily: 'Outfit')),
              backgroundColor: AppColors.primary,
            ));
          } else if (items[i].status == InspectionStatus.inProgress) {
            context.go('/dpp/${items[i].id}/qar');
          }
        },
      ),
    );
  }
}

class _InspectionCard extends StatelessWidget {
  final InspectionModel inspection;
  final VoidCallback onTap;

  const _InspectionCard({required this.inspection, required this.onTap});

  Color get _statusColor => switch (inspection.status) {
        InspectionStatus.pending => AppColors.warning,
        InspectionStatus.inProgress => AppColors.secondary,
        InspectionStatus.completed => AppColors.success,
        InspectionStatus.disputed => AppColors.error,
      };

  String get _statusLabel => switch (inspection.status) {
        InspectionStatus.pending => 'PENDING',
        InspectionStatus.inProgress => 'IN PROGRESS',
        InspectionStatus.completed => 'COMPLETED',
        InspectionStatus.disputed => 'DISPUTED',
      };

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      onTap: inspection.status == InspectionStatus.completed ? null : onTap,
      borderColor: _statusColor.withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  inspection.status == InspectionStatus.completed
                      ? Icons.check_circle_outline
                      : Icons.assignment_outlined,
                  color: _statusColor, size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(inspection.materialType, style: const TextStyle(
                      fontFamily: 'Outfit', fontSize: 15, fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    )),
                    Text(inspection.sellerSite, style: const TextStyle(
                      fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary,
                    )),
                  ],
                ),
              ),
              StatusChip(status: _statusLabel),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.person_outline, size: 13, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(inspection.assignedInspector ?? 'Unassigned', style: const TextStyle(
                fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary,
              )),
              const SizedBox(width: 16),
              Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(DateFormat('dd MMM, HH:mm').format(inspection.scheduledAt), style: const TextStyle(
                fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary,
              )),
            ],
          ),
          if (inspection.qar != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.success.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.verified_outlined, color: AppColors.success, size: 16),
                  const SizedBox(width: 8),
                  Text('QAR Submitted · Visual: ${inspection.qar!.visualInspectionScore.toStringAsFixed(0)}% · Sampling: ${inspection.qar!.samplingScore.toStringAsFixed(0)}%',
                      style: const TextStyle(fontFamily: 'Outfit', fontSize: 11, color: AppColors.success)),
                ],
              ),
            ),
          ],
          if (inspection.status != InspectionStatus.completed) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text('Submit QAR →', style: TextStyle(
                  fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                )),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DppTab extends StatelessWidget {
  final _dppIds = ['dpp_001', 'dpp_002'];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: _dppIds.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) => _DppCard(
        dppId: _dppIds[i],
        onTap: () => context.go('/dpp/${_dppIds[i]}'),
      ),
    );
  }
}

class _DppCard extends StatelessWidget {
  final String dppId;
  final VoidCallback onTap;

  const _DppCard({required this.dppId, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      onTap: onTap,
      borderColor: AppColors.success.withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.qr_code_2_rounded, color: AppColors.success, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dppId.toUpperCase(), style: const TextStyle(
                      fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w700,
                      color: AppColors.success, letterSpacing: 1,
                    )),
                    Text('Hyperledger Fabric · EU ESPR 2026', style: TextStyle(
                      fontFamily: 'Outfit', fontSize: 11, color: AppColors.success,
                    )),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 8, height: 8,
                decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              const Text('Ledger anchored · Immutable', style: TextStyle(
                fontFamily: 'Outfit', fontSize: 11, color: AppColors.textSecondary,
              )),
            ],
          ),
        ],
      ),
    );
  }
}
