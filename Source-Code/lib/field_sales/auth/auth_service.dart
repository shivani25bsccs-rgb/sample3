import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'auth_role.dart';
import 'user_account.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthService {
  AuthService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _accountsKey = 'field_sales.accounts.v1';
  static const _sessionKey = 'field_sales.session.v1';
  static const _iterations = 12000;

  final FlutterSecureStorage _storage;

  Future<UserAccount?> restoreSession() async {
    final email = await _storage.read(key: _sessionKey);
    if (email == null) {
      return null;
    }

    final accounts = await _readAccounts();
    for (final account in accounts) {
      if (account.email == email) {
        return account;
      }
    }
    await signOut();
    return null;
  }

  Future<UserAccount> register({
    required String email,
    required String password,
    AuthRole role = AuthRole.salesExecutive,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final accounts = await _readAccounts();
    if (accounts.any((account) => account.email == normalizedEmail)) {
      throw const AuthException('An account with this email already exists.');
    }

    final salt = _createSalt();
    final account = UserAccount(
      email: normalizedEmail,
      passwordHash: _hashPassword(password, salt),
      passwordSalt: salt,
      role: role,
    );
    accounts.add(account);
    await _writeAccounts(accounts);
    await _storage.write(key: _sessionKey, value: normalizedEmail);
    return account;
  }

  Future<UserAccount> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final accounts = await _readAccounts();
    final account = accounts.where((item) => item.email == normalizedEmail);
    final match = account.isEmpty ? null : account.first;
    if (match == null ||
        !_secureEquals(match.passwordHash, _hashPassword(password, match.passwordSalt))) {
      throw const AuthException('Invalid email or password.');
    }
    await _storage.write(key: _sessionKey, value: normalizedEmail);
    return match;
  }

  Future<void> requestPasswordReset(String email) async {
    final normalizedEmail = _normalizeEmail(email);
    final accounts = await _readAccounts();
    if (!accounts.any((account) => account.email == normalizedEmail)) {
      return;
    }

    // A production implementation must submit this request to its auth backend.
    // Returning success without revealing account existence protects privacy.
  }

  Future<void> signOut() => _storage.delete(key: _sessionKey);

  Future<List<UserAccount>> _readAccounts() async {
    final encoded = await _storage.read(key: _accountsKey);
    if (encoded == null || encoded.isEmpty) {
      return <UserAccount>[];
    }
    final decoded = jsonDecode(encoded) as List<dynamic>;
    return decoded
        .map((item) => UserAccount.fromJson(item as Map<String, Object?>))
        .toList();
  }

  Future<void> _writeAccounts(List<UserAccount> accounts) =>
      _storage.write(
        key: _accountsKey,
        value: jsonEncode(accounts.map((account) => account.toJson()).toList()),
      );

  String _hashPassword(String password, String salt) {
    var bytes = utf8.encode('$salt:$password');
    for (var i = 0; i < _iterations; i++) {
      bytes = sha256.convert(bytes).bytes;
    }
    return base64UrlEncode(bytes);
  }

  String _createSalt() {
    final random = Random.secure();
    return base64UrlEncode(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
  }

  bool _secureEquals(String left, String right) {
    if (left.length != right.length) {
      return false;
    }
    var result = 0;
    for (var i = 0; i < left.length; i++) {
      result |= left.codeUnitAt(i) ^ right.codeUnitAt(i);
    }
    return result == 0;
  }

  String _normalizeEmail(String email) => email.trim().toLowerCase();
}
