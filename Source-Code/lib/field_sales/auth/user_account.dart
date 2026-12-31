import 'auth_role.dart';

class UserAccount {
  const UserAccount({
    required this.email,
    required this.passwordHash,
    required this.passwordSalt,
    required this.role,
  });

  final String email;
  final String passwordHash;
  final String passwordSalt;
  final AuthRole role;

  Map<String, Object?> toJson() => {
        'email': email,
        'passwordHash': passwordHash,
        'passwordSalt': passwordSalt,
        'role': role.name,
      };

  factory UserAccount.fromJson(Map<String, Object?> json) => UserAccount(
        email: json['email'] as String,
        passwordHash: json['passwordHash'] as String,
        passwordSalt: json['passwordSalt'] as String,
        role: AuthRole.values.byName(json['role'] as String),
      );
}
