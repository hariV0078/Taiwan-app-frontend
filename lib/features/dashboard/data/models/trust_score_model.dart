import 'package:equatable/equatable.dart';

class TrustScoreModel extends Equatable {
  final String userId;
  final String name;
  final String role;
  final double score;
  final int completedDeals;
  final double responsiveness;

  const TrustScoreModel({
    required this.userId,
    required this.name,
    required this.role,
    required this.score,
    required this.completedDeals,
    required this.responsiveness,
  });

  @override
  List<Object?> get props => [userId, score];

  factory TrustScoreModel.fromJson(Map<String, dynamic> json) {
    return TrustScoreModel(
      userId: json['user_id'] as String,
      name: json['name'] as String? ?? 'Unknown',
      role: json['role'] as String? ?? 'N/A',
      score: (json['trust_score'] as num?)?.toDouble() ?? 0.0,
      completedDeals: (json['completed_deals'] as num?)?.toInt() ?? 0,
      responsiveness: (json['responsiveness'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
