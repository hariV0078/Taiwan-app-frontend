import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthCheckStoredUser extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;
  const AuthLoginRequested(this.email, this.password);
  @override
  List<Object?> get props => [email];
}

class AuthRegisterRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final String companyName;
  final String phone;
  const AuthRegisterRequested({
    required this.name,
    required this.email,
    required this.password,
    required this.companyName,
    required this.phone,
  });
  @override
  List<Object?> get props => [email];
}

class AuthLogoutRequested extends AuthEvent {}
