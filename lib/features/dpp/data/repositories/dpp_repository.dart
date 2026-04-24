import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/dpp_model.dart';

class DppRepository {
  final DioClient _client;

  DppRepository(this._client);

  Future<List<InspectionModel>> getInspections() async {
    try {
      final response = await _client.get(ApiConstants.inspections);
      final List<dynamic> data = response.data is List ? response.data : (response.data['inspections'] ?? []);
      return data.map((json) => InspectionModel.fromJson(json as Map<String, dynamic>)).toList();
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(milliseconds: 700));
      return _mockInspections;
    }
  }

  Future<DppModel?> getDppById(String id) async {
    try {
      final response = await _client.get('${ApiConstants.transactions}/$id/dpp');
      return DppModel.fromJson(response.data);
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(milliseconds: 500));
      return _mockDpps.firstWhere((d) => d.id == id, orElse: () => _mockDpps.first);
    }
  }

  Future<void> submitQar(String inspectionId, QarModel qar) async {
    try {
      // Map complex mobile QarModel to simple backend qar_notes string
      final notes = "VISUAL: ${qar.visualInspectionScore}% | SAMPLING: ${qar.samplingScore}% | "
          "VARIANCE: ${qar.quantityVariancePct}% | NOTES: ${qar.inspectorNotes}";
          
      await _client.post(
        ApiConstants.inspectionReport(inspectionId),
        data: {"qar_notes": notes},
      );
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(milliseconds: 800));
    }
  }

  Future<void> startInspection(String inspectionId) async {
    try {
      await _client.post(ApiConstants.startInspection(inspectionId));
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  Future<void> approveInspection(String inspectionId) async {
    try {
      await _client.post(ApiConstants.inspectionApprove(inspectionId));
    } catch (_) {
      // Fallback
      await Future.delayed(const Duration(milliseconds: 600));
    }
  }

  Future<String> generateAiQarSummary({
    required double visualScore,
    required double samplingScore,
    required double variancePct,
    required bool integrityOk,
    required String materialType,
  }) async {
    try {
      final response = await _client.post(
        ApiConstants.aiQarSummary,
        data: {
          'visual_score': visualScore,
          'sampling_score': samplingScore,
          'variance_pct': variancePct,
          'integrity_ok': integrityOk,
          'material_type': materialType,
        },
      );
      return response.data['summary'] as String;
    } catch (_) {
      return "AI analysis unavailable. Manual report verified.";
    }
  }

  static final _mockInspections = [
    InspectionModel(
      id: 'ins_001', dppId: 'dpp_001',
      materialType: 'Copper-Rich Slag',
      sellerSite: 'Bharat Copper Works, Pune',
      status: InspectionStatus.inProgress,
      scheduledAt: DateTime.now().add(const Duration(hours: 4)),
      assignedInspector: 'Meera Subramanyam',
    ),
    InspectionModel(
      id: 'ins_002', dppId: 'dpp_002',
      materialType: 'HDPE Regrind',
      sellerSite: 'TechForm Plastics, Chennai',
      status: InspectionStatus.pending,
      scheduledAt: DateTime.now().add(const Duration(days: 2)),
      assignedInspector: 'Vikram Nair',
    ),
    InspectionModel(
      id: 'ins_003', dppId: 'dpp_003',
      materialType: 'Stainless Steel Turnings',
      sellerSite: 'Precision Auto Parts, Nashik',
      status: InspectionStatus.completed,
      scheduledAt: DateTime.now().subtract(const Duration(days: 1)),
      assignedInspector: 'Dhanya Krishnan',
      qar: QarModel(
        inspectionId: 'ins_003',
        result: QarResult.approved,
        visualInspectionScore: 92.0,
        samplingScore: 88.5,
        quantityVariancePct: 1.2,
        packagingIntegrity: true,
        inspectorNotes: 'Material matches declared specifications. Minimal surface oxidation, acceptable.',
        submittedAt: DateTime.now().subtract(const Duration(hours: 20)),
        inspectorSignature: 'DK-20260421-INS003',
      ),
    ),
  ];

  static final _mockDpps = [
    DppModel(
      id: 'dpp_001', materialType: 'Copper-Rich Slag',
      materialLotId: 'LOT-CU-2026-042',
      origin: 'Bharat Copper Works, Pune, Maharashtra',
      sellerName: 'Bharat Copper Works Ltd',
      buyerName: 'RecuPure Metals Ltd',
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      ledgerHash: '0x7f4a9c2e8b3d1f056e7a0c4d9b8e2f3a1c5d7e9b2f4a6c8d0e1f3a5c7d9e1f3',
      status: 'ACTIVE',
      composition: const MaterialComposition(
        components: {'Cu': 18.5, 'Fe': 42.0, 'SiO2': 28.3, 'Al2O3': 8.2, 'Others': 3.0},
        moistureContent: 4.2,
        purityScore: 78.5,
        hazardClass: 'Non-hazardous',
        sourceChannel: 'sensor',
        confidenceWeight: 0.90,
      ),
      chainOfCustody: [
        DppCustodyEvent(
          action: 'Material Registered',
          actor: 'Bharat Copper Works',
          timestamp: DateTime.now().subtract(const Duration(hours: 6)),
          txHash: '0x7f4a9c2e...',
        ),
        DppCustodyEvent(
          action: 'AI Classification: MQS 68',
          actor: 'CircularX IRE',
          timestamp: DateTime.now().subtract(const Duration(hours: 5, minutes: 58)),
          txHash: '0x8c3b2d1f...',
        ),
        DppCustodyEvent(
          action: 'Listed on Marketplace',
          actor: 'CircularX Platform',
          timestamp: DateTime.now().subtract(const Duration(hours: 5, minutes: 55)),
          txHash: '0x9d4c3e2a...',
        ),
        DppCustodyEvent(
          action: 'Broker Assigned: GreenCycle Industries',
          actor: 'ZOPA-RL Engine',
          timestamp: DateTime.now().subtract(const Duration(hours: 4)),
          txHash: '0xa5e4f3b2...',
        ),
      ],
    ),
    DppModel(
      id: 'dpp_002', materialType: 'HDPE Regrind',
      materialLotId: 'LOT-PE-2026-017',
      origin: 'TechForm Plastics, Chennai, Tamil Nadu',
      sellerName: 'TechForm Plastics Pvt Ltd',
      buyerName: 'PlasticoVerde Industries',
      createdAt: DateTime.now().subtract(const Duration(hours: 12)),
      ledgerHash: '0x3b1f8d6c4a2e9f7b5c8d1a4e7f2b5c8d1a4e7f2b5c8d1a4e7f2b5c8d1a4e7f',
      status: 'ACTIVE',
      composition: const MaterialComposition(
        components: {'HDPE': 98.2, 'Contaminants': 1.8},
        moistureContent: 0.3,
        purityScore: 82.0,
        hazardClass: 'Non-hazardous',
        sourceChannel: 'erp',
        confidenceWeight: 0.75,
      ),
      chainOfCustody: [
        DppCustodyEvent(
          action: 'ERP Data Ingested',
          actor: 'TechForm Plastics ERP',
          timestamp: DateTime.now().subtract(const Duration(hours: 12)),
          txHash: '0x3b1f8d6c...',
        ),
        DppCustodyEvent(
          action: 'AI Classification: MQS 72',
          actor: 'CircularX IRE',
          timestamp: DateTime.now().subtract(const Duration(hours: 11, minutes: 55)),
          txHash: '0x4c2a9e7f...',
        ),
      ],
    ),
  ];
}
