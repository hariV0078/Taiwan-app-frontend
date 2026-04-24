import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/dpp_bloc.dart';
import '../bloc/dpp_event.dart';
import '../bloc/dpp_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/gradient_card.dart';
import '../../../../core/widgets/cx_button.dart';

class QarScreen extends StatefulWidget {
  final String inspectionId;
  const QarScreen({super.key, required this.inspectionId});

  @override
  State<QarScreen> createState() => _QarScreenState();
}

class _QarScreenState extends State<QarScreen> {
  final _notesCtrl = TextEditingController();
  double _visualScore = 80.0;
  double _samplingScore = 75.0;
  double _quantityVariance = 2.0;
  bool _packagingIntegrity = true;
  bool _visualDone = false;
  bool _samplingDone = false;
  bool _quantityDone = false;
  bool _submitted = false;

  @override
  void dispose() { _notesCtrl.dispose(); super.dispose(); }

  void _submit() {
    if (!_visualDone || !_samplingDone || !_quantityDone) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Complete all inspection sections before submitting'),
        backgroundColor: AppColors.warning,
      ));
      return;
    }
    context.read<DppBloc>().add(DppSubmitQar(
      inspectionId: widget.inspectionId,
      visualScore: _visualScore,
      samplingScore: _samplingScore,
      quantityVariance: _quantityVariance,
      packagingOk: _packagingIntegrity,
      notes: _notesCtrl.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DppBloc, DppState>(
      listener: (context, state) {
        if (state is DppQarSubmitted) {
          setState(() => _submitted = true);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(state.message, style: const TextStyle(fontFamily: 'Outfit')),
            backgroundColor: AppColors.success,
          ));
        }
        if (state is DppAiSummaryGenerated) {
          _notesCtrl.text = state.summary;
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('AI Summary Generated', style: TextStyle(fontFamily: 'Outfit')),
            backgroundColor: AppColors.secondary,
          ));
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Quality Attestation Report'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: _submitted ? _buildSuccess() : _buildForm(),
      ),
    );
  }

  Widget _buildSuccess() => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.verified_rounded, color: AppColors.success, size: 44),
              ),
              const SizedBox(height: 20),
              const Text('QAR Submitted', style: TextStyle(
                fontFamily: 'Outfit', fontSize: 24, fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              )),
              const SizedBox(height: 8),
              const Text(
                'The Quality Attestation Report has been digitally signed and appended to the DPP. Escrow release initiated.',
                style: TextStyle(fontFamily: 'Outfit', fontSize: 14, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              CxButton(
                label: 'Back to Inspections',
                onPressed: () => context.go('/dpp'),
              ),
            ],
          ),
        ),
      );

  Widget _buildForm() => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header info
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppColors.primary, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Inspection ID: ${widget.inspectionId} · POST /tpqc/inspections/${widget.inspectionId}/report',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 11, color: AppColors.primary.withOpacity(0.9)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Visual Inspection
            _sectionCard(
              '1. Visual Inspection',
              Icons.visibility_outlined,
              _visualDone,
              Column(
                children: [
                  _scoreSlider('Visual Score', _visualScore, (v) => setState(() => _visualScore = v)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text('Contamination visible?', style: TextStyle(
                        fontFamily: 'Outfit', fontSize: 13, color: AppColors.textSecondary,
                      )),
                      const Spacer(),
                      Switch(
                        value: !_packagingIntegrity,
                        onChanged: (v) => setState(() => _packagingIntegrity = !v),
                        activeColor: AppColors.error,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CxButton(
                    label: _visualDone ? '✓ Section Complete' : 'Mark as Done',
                    height: 40,
                    color: _visualDone ? AppColors.success : AppColors.primary,
                    onPressed: () => setState(() => _visualDone = true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Spot Sampling
            _sectionCard(
              '2. Spot Sampling Results',
              Icons.science_outlined,
              _samplingDone,
              Column(
                children: [
                  _scoreSlider('Sampling Score', _samplingScore, (v) => setState(() => _samplingScore = v)),
                  const SizedBox(height: 8),
                  CxButton(
                    label: _samplingDone ? '✓ Section Complete' : 'Record Sampling',
                    height: 40,
                    color: _samplingDone ? AppColors.success : AppColors.primary,
                    onPressed: () => setState(() => _samplingDone = true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Quantity Verification
            _sectionCard(
              '3. Quantity Verification',
              Icons.scale_outlined,
              _quantityDone,
              Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Weight variance:', style: TextStyle(
                        fontFamily: 'Outfit', fontSize: 13, color: AppColors.textSecondary,
                      )),
                      Text('${_quantityVariance.toStringAsFixed(1)}%', style: TextStyle(
                        fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w700,
                        color: _quantityVariance < 3 ? AppColors.success : AppColors.warning,
                      )),
                    ],
                  ),
                  Slider(
                    value: _quantityVariance,
                    min: 0,
                    max: 20,
                    divisions: 40,
                    activeColor: AppColors.primary,
                    inactiveColor: AppColors.border,
                    onChanged: (v) => setState(() => _quantityVariance = v),
                  ),
                  Row(
                    children: [
                      _chipOption('Within spec (<3%)', _quantityVariance < 3, AppColors.success),
                      const SizedBox(width: 8),
                      _chipOption('Variance (3-10%)', _quantityVariance >= 3 && _quantityVariance < 10, AppColors.warning),
                      const SizedBox(width: 8),
                      _chipOption('Major (>10%)', _quantityVariance >= 10, AppColors.error),
                    ],
                  ),
                  const SizedBox(height: 8),
                  CxButton(
                    label: _quantityDone ? '✓ Section Complete' : 'Confirm Quantity',
                    height: 40,
                    color: _quantityDone ? AppColors.success : AppColors.primary,
                    onPressed: () => setState(() => _quantityDone = true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Inspector Notes
            GradientCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Inspector Notes', style: TextStyle(
                        fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      )),
                      TextButton.icon(
                        onPressed: () {
                          context.read<DppBloc>().add(DppGenerateAiSummary(
                            visualScore: _visualScore,
                            samplingScore: _samplingScore,
                            variancePct: _quantityVariance,
                            integrityOk: _packagingIntegrity,
                            materialType: "Lot Assessment",
                          ));
                        },
                        icon: const Icon(Icons.auto_awesome, size: 14, color: AppColors.secondary),
                        label: const Text('AI Draft', style: TextStyle(fontFamily: 'Outfit', fontSize: 12, color: AppColors.secondary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _notesCtrl,
                    maxLines: 4,
                    style: const TextStyle(color: AppColors.textPrimary, fontFamily: 'Outfit', fontSize: 13),
                    decoration: const InputDecoration(
                      hintText: 'Describe observations, discrepancies, or confirmations...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Completion progress
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'QAR Completion: ${[_visualDone, _samplingDone, _quantityDone].where((b) => b).length}/3 sections',
                    style: const TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: [_visualDone, _samplingDone, _quantityDone].where((b) => b).length / 3,
                      backgroundColor: AppColors.border,
                      valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            BlocBuilder<DppBloc, DppState>(
              builder: (context, state) => CxButton(
                label: 'Sign & Submit QAR',
                icon: Icons.draw_outlined,
                isLoading: state is DppLoading,
                onPressed: _submit,
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      );

  Widget _sectionCard(String title, IconData icon, bool done, Widget content) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: done ? AppColors.success.withOpacity(0.4) : AppColors.border,
            width: done ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: done ? AppColors.success : AppColors.textSecondary, size: 18),
                const SizedBox(width: 8),
                Text(title, style: TextStyle(
                  fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w700,
                  color: done ? AppColors.success : AppColors.textPrimary,
                )),
                if (done) ...[
                  const Spacer(),
                  const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 18),
                ],
              ],
            ),
            const SizedBox(height: 12),
            content,
          ],
        ),
      );

  Widget _scoreSlider(String label, double value, ValueChanged<double> onChanged) =>
      Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(
                fontFamily: 'Outfit', fontSize: 13, color: AppColors.textSecondary,
              )),
              Text('${value.toStringAsFixed(0)}%', style: const TextStyle(
                fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w700,
                color: AppColors.primary,
              )),
            ],
          ),
          Slider(
            value: value,
            min: 0,
            max: 100,
            divisions: 100,
            activeColor: AppColors.primary,
            inactiveColor: AppColors.border,
            onChanged: onChanged,
          ),
        ],
      );

  Widget _chipOption(String label, bool active, Color color) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: active ? color.withOpacity(0.2) : AppColors.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: active ? color : AppColors.border),
          ),
          child: Text(
            label, textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Outfit', fontSize: 9,
              color: active ? color : AppColors.textMuted,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
      );
}
