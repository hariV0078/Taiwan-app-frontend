import 'package:equatable/equatable.dart';

class AuthModel extends Equatable {
  final String id;
  final String name;
  final String email;
  final String role;
  final String companyName;
  final String? phone;
  final String? accessToken;
  final String? refreshToken;
  final double reputationScore;
  final bool isVerified;

  const AuthModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.companyName,
    this.phone,
    this.accessToken,
    this.refreshToken,
    this.reputationScore = 0.0,
    this.isVerified = false,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) => AuthModel(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        role: json['role'] ?? 'broker',
        companyName: json['company'] ?? json['company_name'] ?? '',
        phone: json['phone'] ?? json['country'], // Using country as phone if needed for demo
        accessToken: json['access_token'],
        refreshToken: json['refresh_token'],
        reputationScore: (json['reputation_score'] ?? 0.0).toDouble(),
        isVerified: json['is_verified'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'company_name': companyName,
        'phone': phone,
        'reputation_score': reputationScore,
        'is_verified': isVerified,
      };

  AuthModel copyWith({String? accessToken, String? refreshToken}) => AuthModel(
        id: id,
        name: name,
        email: email,
        role: role,
        companyName: companyName,
        phone: phone,
        accessToken: accessToken ?? this.accessToken,
        refreshToken: refreshToken ?? this.refreshToken,
        reputationScore: reputationScore,
        isVerified: isVerified,
      );

  @override
  List<Object?> get props => [id, email, role, accessToken];
}
