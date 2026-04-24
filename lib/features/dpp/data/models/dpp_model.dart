import 'package:equatable/equatable.dart';

enum InspectionStatus { pending, inProgress, completed, disputed }
enum QarResult { approved, rejected, partialApproval }

class DppModel extends Equatable {
  final String id;
  final String materialType;
  final String materialLotId;
  final String origin;
  final String sellerName;
  final String buyerName;
  final DateTime createdAt;
  final String ledgerHash;
  final List<DppCustodyEvent> chainOfCustody;
  final MaterialComposition composition;
  final String? downloadUrl;
  final String status;

  const DppModel({
    required this.id,
    required this.materialType,
    required this.materialLotId,
    required this.origin,
    required this.sellerName,
    required this.buyerName,
    required this.createdAt,
    required this.ledgerHash,
    required this.chainOfCustody,
    required this.composition,
    this.downloadUrl,
    required this.status,
  });

  @override
  List<Object?> get props => [id, status];

  factory DppModel.fromJson(Map<String, dynamic> json) {
    return DppModel(
      id: json['id'] as String,
      materialType: json['material_type'] as String? ?? '',
      materialLotId: json['material_lot_id'] as String? ?? '',
      origin: json['origin'] as String? ?? '',
      sellerName: json['seller_name'] as String? ?? '',
      buyerName: json['buyer_name'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      ledgerHash: json['ledger_hash'] as String? ?? '',
      chainOfCustody: (json['chain_of_custody'] as List<dynamic>? ?? [])
          .map((e) => DppCustodyEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
      composition: MaterialComposition.fromJson(
          json['composition'] as Map<String, dynamic>? ?? {}),
      downloadUrl: json['download_url'] as String?,
      status: json['status'] as String? ?? 'ACTIVE',
    );
  }
}

class DppCustodyEvent {
  final String action;
  final String actor;
  final DateTime timestamp;
  final String? txHash;

  const DppCustodyEvent({
    required this.action,
    required this.actor,
    required this.timestamp,
    this.txHash,
  });

  factory DppCustodyEvent.fromJson(Map<String, dynamic> json) {
    return DppCustodyEvent(
      action: json['action'] as String? ?? '',
      actor: json['actor'] as String? ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
      txHash: json['tx_hash'] as String?,
    );
  }
}

class MaterialComposition {
  final Map<String, double> components; // e.g. {'Cu': 18.5, 'Fe': 42.0}
  final double moistureContent;
  final double purityScore;
  final String hazardClass;
  final String sourceChannel; // sensor | erp | manual
  final double confidenceWeight;

  const MaterialComposition({
    required this.components,
    required this.moistureContent,
    required this.purityScore,
    required this.hazardClass,
    required this.sourceChannel,
    required this.confidenceWeight,
  });

  factory MaterialComposition.fromJson(Map<String, dynamic> json) {
    final rawComponents = json['components'] as Map<String, dynamic>? ?? {};
    return MaterialComposition(
      components: rawComponents.map(
          (k, v) => MapEntry(k, (v as num).toDouble())),
      moistureContent:
          (json['moisture_content'] as num?)?.toDouble() ?? 0.0,
      purityScore: (json['purity_score'] as num?)?.toDouble() ?? 0.0,
      hazardClass: json['hazard_class'] as String? ?? '',
      sourceChannel: json['source_channel'] as String? ?? 'manual',
      confidenceWeight:
          (json['confidence_weight'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class InspectionModel extends Equatable {
  final String id;
  final String dppId;
  final String materialType;
  final String sellerSite;
  final InspectionStatus status;
  final DateTime scheduledAt;
  final String? assignedInspector;
  final QarModel? qar;

  const InspectionModel({
    required this.id,
    required this.dppId,
    required this.materialType,
    required this.sellerSite,
    required this.status,
    required this.scheduledAt,
    this.assignedInspector,
    this.qar,
  });

  @override
  List<Object?> get props => [id, status];

  factory InspectionModel.fromJson(Map<String, dynamic> json) {
    final backendStatus = json['status'] as String? ?? 'LOCKED';
    InspectionStatus mobileStatus;
    switch (backendStatus) {
      case 'INSPECTING':
        mobileStatus = InspectionStatus.inProgress;
        break;
      case 'VERIFIED':
        mobileStatus = InspectionStatus.completed;
        break;
      case 'DISPUTED':
        mobileStatus = InspectionStatus.disputed;
        break;
      case 'LOCKED':
      default:
        mobileStatus = InspectionStatus.pending;
    }

    return InspectionModel(
      id: json['id'] as String,
      dppId: json['listing_id'] as String? ?? '',
      materialType: 'CircularX Managed Lot', // Backend doesn't return materialType in this model
      sellerSite: 'Authorized Collection Center', // Backend doesn't return site in this model
      status: mobileStatus,
      scheduledAt: json['verified_at'] != null
          ? DateTime.tryParse(json['verified_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      assignedInspector: 'Officer Charlie',
      qar: json['qar_notes'] != null
          ? QarModel(
              inspectionId: json['id'] as String,
              result: QarResult.approved,
              visualInspectionScore: 100,
              samplingScore: 100,
              quantityVariancePct: 0,
              packagingIntegrity: true,
              inspectorNotes: json['qar_notes'] as String,
              submittedAt: DateTime.now(),
              inspectorSignature: json['qar_hash'] as String? ?? '',
            )
          : null,
    );
  }
}

class QarModel {
  final String inspectionId;
  final QarResult result;
  final double visualInspectionScore;
  final double samplingScore;
  final double quantityVariancePct;
  final bool packagingIntegrity;
  final String inspectorNotes;
  final DateTime submittedAt;
  final String inspectorSignature;

  const QarModel({
    required this.inspectionId,
    required this.result,
    required this.visualInspectionScore,
    required this.samplingScore,
    required this.quantityVariancePct,
    required this.packagingIntegrity,
    required this.inspectorNotes,
    required this.submittedAt,
    required this.inspectorSignature,
  });

  factory QarModel.fromJson(Map<String, dynamic> json) {
    return QarModel(
      inspectionId: json['inspection_id'] as String? ?? '',
      result: QarResult.values.firstWhere(
        (e) => e.name == (json['result'] as String? ?? 'approved'),
        orElse: () => QarResult.approved,
      ),
      visualInspectionScore:
          (json['visual_inspection_score'] as num?)?.toDouble() ?? 0.0,
      samplingScore: (json['sampling_score'] as num?)?.toDouble() ?? 0.0,
      quantityVariancePct:
          (json['quantity_variance_pct'] as num?)?.toDouble() ?? 0.0,
      packagingIntegrity: json['packaging_integrity'] as bool? ?? false,
      inspectorNotes: json['inspector_notes'] as String? ?? '',
      submittedAt: json['submitted_at'] != null
          ? DateTime.tryParse(json['submitted_at'] as String) ?? DateTime.now()
          : DateTime.now(),
      inspectorSignature: json['inspector_signature'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'inspection_id': inspectionId,
      'result': result.name,
      'visual_inspection_score': visualInspectionScore,
      'sampling_score': samplingScore,
      'quantity_variance_pct': quantityVariancePct,
      'packaging_integrity': packagingIntegrity,
      'inspector_notes': inspectorNotes,
      'submitted_at': submittedAt.toIso8601String(),
      'inspector_signature': inspectorSignature,
    };
  }
}
