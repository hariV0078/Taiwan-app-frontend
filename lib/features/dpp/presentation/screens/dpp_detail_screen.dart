import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../bloc/dpp_bloc.dart';
import '../bloc/dpp_event.dart';
import '../bloc/dpp_state.dart';
import '../../data/models/dpp_model.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/gradient_card.dart';
import '../../../../core/widgets/cx_button.dart';

class DppDetailScreen extends StatefulWidget {
  final String dppId;
  const DppDetailScreen({super.key, required this.dppId});

  @override
  State<DppDetailScreen> createState() => _DppDetailScreenState();
}

class _DppDetailScreenState extends State<DppDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<DppBloc>().add(DppLoadDppById(widget.dppId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DppBloc, DppState>(
      builder: (context, state) {
        if (state is DppLoading) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(title: const Text('Digital Product Passport')),
            body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }
        if (state is DppDetailLoaded) {
          return _buildDetail(context, state.dpp);
        }
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(),
          body: const Center(child: Text('DPP not found', style: TextStyle(color: AppColors.textSecondary))),
        );
      },
    );
  }

  Widget _buildDetail(BuildContext context, DppModel dpp) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Digital Product Passport'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.success.withOpacity(0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.shield_outlined, color: AppColors.success, size: 14),
                const SizedBox(width: 4),
                const Text('ESPR 2026', style: TextStyle(
                  fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w600,
                  color: AppColors.success,
                )),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ledger hash card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A1A0A), Color(0xFF1A2A1A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.success.withOpacity(0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.link_rounded, color: AppColors.success, size: 18),
                      const SizedBox(width: 8),
                      const Text('Blockchain Anchor', style: TextStyle(
                        fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      )),
                      const Spacer(),
                      const Text('Hyperledger Fabric', style: TextStyle(
                        fontFamily: 'Outfit', fontSize: 11, color: AppColors.success,
                      )),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black38,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      dpp.ledgerHash,
                      style: const TextStyle(
                        fontFamily: 'Outfit', fontSize: 10, color: AppColors.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Material info
            GradientCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dpp.materialType, style: const TextStyle(
                    fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  )),
                  Text('Lot: ${dpp.materialLotId}', style: const TextStyle(
                    fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary,
                  )),
                  const SizedBox(height: 12),
                  _infoRow('Origin', dpp.origin),
                  const SizedBox(height: 6),
                  _infoRow('Seller', dpp.sellerName),
                  const SizedBox(height: 6),
                  _infoRow('Buyer', dpp.buyerName),
                  const SizedBox(height: 6),
                  _infoRow('Created', DateFormat('dd MMM yyyy, HH:mm').format(dpp.createdAt)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Composition
            _sectionLabel('AI-Verified Composition'),
            const SizedBox(height: 8),
            GradientCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      _sourceChip(dpp.composition.sourceChannel, dpp.composition.confidenceWeight),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...dpp.composition.components.entries.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(e.key, style: const TextStyle(
                              fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            )),
                            Text('${e.value.toStringAsFixed(1)}%', style: const TextStyle(
                              fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            )),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: e.value / 100,
                            backgroundColor: AppColors.border,
                            valueColor: AlwaysStoppedAnimation(
                              e.value > 30 ? AppColors.primary : AppColors.textMuted,
                            ),
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ),
                  )),
                  const Divider(height: 16),
                  Row(
                    children: [
                      _compChip('Hazard', dpp.composition.hazardClass,
                          dpp.composition.hazardClass == 'Non-hazardous' ? AppColors.success : AppColors.error),
                      const SizedBox(width: 8),
                      _compChip('Moisture', '${dpp.composition.moistureContent}%', AppColors.secondary),
                      const SizedBox(width: 8),
                      _compChip('Purity', '${dpp.composition.purityScore.toStringAsFixed(0)}%', AppColors.primary),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Chain of custody
            _sectionLabel('Chain of Custody'),
            const SizedBox(height: 8),
            ...dpp.chainOfCustody.asMap().entries.map((entry) =>
                _CustodyTile(
                  event: entry.value,
                  isFirst: entry.key == 0,
                  isLast: entry.key == dpp.chainOfCustody.length - 1,
                )),
            const SizedBox(height: 16),

            // Export
            CxButton(
              label: 'Download DPP (JSON-LD / GS1)',
              icon: Icons.download_rounded,
              color: AppColors.warning,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('DPP export ready for download'),
                  backgroundColor: AppColors.warning,
                ));
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60,
            child: Text(label, style: const TextStyle(
              fontFamily: 'Outfit', fontSize: 12, color: AppColors.textMuted,
            )),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(
              fontFamily: 'Outfit', fontSize: 12, color: AppColors.textSecondary,
            )),
          ),
        ],
      );

  Widget _sectionLabel(String label) => Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w600,
          color: AppColors.textMuted, letterSpacing: 1,
        ),
      );

  Widget _sourceChip(String source, double weight) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
        ),
        child: Text(
          '${source.toUpperCase()} · Wc: ${(weight * 100).toStringAsFixed(0)}%',
          style: const TextStyle(
            fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
      );

  Widget _compChip(String label, String value, Color color) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Text(label, style: TextStyle(fontFamily: 'Outfit', fontSize: 10, color: color.withOpacity(0.7))),
              Text(value, style: TextStyle(fontFamily: 'Outfit', fontSize: 12, fontWeight: FontWeight.w700, color: color)),
            ],
          ),
        ),
      );
}

class _CustodyTile extends StatelessWidget {
  final DppCustodyEvent event;
  final bool isFirst;
  final bool isLast;

  const _CustodyTile({required this.event, required this.isFirst, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(top: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 6)],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1,
                      color: AppColors.border,
                      margin: const EdgeInsets.only(top: 4),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.action, style: const TextStyle(
                    fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  )),
                  const SizedBox(height: 4),
                  Text(event.actor, style: const TextStyle(
                    fontFamily: 'Outfit', fontSize: 11, color: AppColors.textSecondary,
                  )),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(DateFormat('dd MMM, HH:mm').format(event.timestamp), style: const TextStyle(
                        fontFamily: 'Outfit', fontSize: 10, color: AppColors.textMuted,
                      )),
                      if (event.txHash != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          '${event.txHash!.substring(0, 12)}...',
                          style: const TextStyle(
                            fontFamily: 'Outfit', fontSize: 10, color: AppColors.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
