import 'package:equatable/equatable.dart';

enum UserRole { freeUser, premiumUser, admin }

class UserEntity extends Equatable {
  final String id;
  final String username;
  final String email;
  final String createdAt;
  final String updatedAt;
  final bool emailVerified;
  final bool isActive;
  final UserRole role;

  const UserEntity({
    required this.id,
    required this.username,
    required this.email,
    required this.createdAt,
    required this.updatedAt,
    this.emailVerified = false,
    this.isActive = true,
    this.role = UserRole.freeUser,
  });

  @override
  List<Object?> get props => [
        id,
        username,
        email,
        createdAt,
        updatedAt,
        emailVerified,
        isActive,
        role,
      ];
}
