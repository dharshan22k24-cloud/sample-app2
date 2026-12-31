import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../models/auth_user.dart';
import '../services/storage_service.dart';

/// Exception thrown when authentication or registration fails.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Secure local authentication service using salted iterated SHA-256 hashes.
class AuthService {
  AuthService({StorageService? storage})
      : _storage = storage ?? StorageService();

  final StorageService _storage;
  static const int _iterations = 1000;

  /// Registers a new user with a unique random salt and stretched password hash.
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (cleanName.isEmpty) {
      throw const AuthException('Full name is required');
    }
    if (!isValidEmail(cleanEmail)) {
      throw const AuthException('Please enter a valid email address');
    }
    final passwordError = validatePasswordStrength(password);
    if (passwordError != null) {
      throw AuthException(passwordError);
    }

    final users = await _storage.loadUsers();
    if (users.any((u) => (u['email'] as String?)?.toLowerCase() == cleanEmail)) {
      throw const AuthException('An account with this email already exists');
    }

    final salt = _generateSalt();
    final hash = _hashPassword(password, salt);
    users.add({
      'name': cleanName,
      'email': cleanEmail,
      'salt': salt,
      'passwordHash': hash,
    });
    await _storage.saveUsers(users);

    final user = AuthUser(name: cleanName, email: cleanEmail);
    await _storage.saveSession(user.toJson());
    return user;
  }

  /// Authenticates an existing user and persists their active session.
  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (!isValidEmail(cleanEmail) || password.isEmpty) {
      throw const AuthException('Please enter a valid email and password');
    }

    final users = await _storage.loadUsers();
    final match = users.cast<Map<String, dynamic>?>().firstWhere(
          (u) => (u?['email'] as String?)?.toLowerCase() == cleanEmail,
          orElse: () => null,
        );
    if (match == null) {
      throw const AuthException('Invalid email or password');
    }

    final salt = match['salt'] as String? ?? '';
    final expectedHash = match['passwordHash'] as String? ?? '';
    final actualHash = _hashPassword(password, salt);

    if (!_constantTimeEquals(actualHash, expectedHash)) {
      throw const AuthException('Invalid email or password');
    }

    final user = AuthUser(
      name: match['name'] as String? ?? 'User',
      email: cleanEmail,
    );
    await _storage.saveSession(user.toJson());
    return user;
  }

  /// Restores the currently signed-in user session, if any.
  Future<AuthUser?> restoreSession() async {
    final session = await _storage.loadSession();
    if (session == null) return null;
    final email = session['email'] as String? ?? '';
    if (email.isEmpty) return null;
    return AuthUser.fromJson(session);
  }

  /// Clears the active session.
  Future<void> logout() => _storage.clearSession();

  static bool isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());
  }

  static String? validatePasswordStrength(String password) {
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(password) ||
        !RegExp(r'[0-9]').hasMatch(password)) {
      return 'Password must include both letters and numbers';
    }
    return null;
  }

  String _generateSalt() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    var digest = utf8.encode('$salt:$password');
    for (var i = 0; i < _iterations; i++) {
      digest = _sha256(digest);
    }
    return base64UrlEncode(digest);
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  /// Pure-Dart FIPS 180-4 SHA-256 implementation.
  static Uint8List _sha256(List<int> input) {
    const k = <int>[
      0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1,
      0x923f82a4, 0xab1c5ed5, 0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
      0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174, 0xe49b69c1, 0xefbe4786,
      0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
      0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147,
      0x06ca6351, 0x14292967, 0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
      0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85, 0xa2bfe8a1, 0xa81a664b,
      0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
      0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a,
      0x5b9cca4f, 0x682e6ff3, 0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
      0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    ];
    final h = <int>[
      0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
      0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
    ];

    final bitLen = input.length * 8;
    final padded = <int>[...input, 0x80];
    while ((padded.length % 64) != 56) {
      padded.add(0);
    }
    for (var shift = 56; shift >= 0; shift -= 8) {
      padded.add((bitLen >> shift) & 0xff);
    }

    int rotr(int x, int n) => ((x & 0xffffffff) >> n) | ((x << (32 - n)) & 0xffffffff);

    final w = List<int>.filled(64, 0);
    for (var offset = 0; offset < padded.length; offset += 64) {
      for (var i = 0; i < 16; i++) {
        final j = offset + i * 4;
        w[i] = (padded[j] << 24) |
            (padded[j + 1] << 16) |
            (padded[j + 2] << 8) |
            padded[j + 3];
      }
      for (var i = 16; i < 64; i++) {
        final s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ ((w[i - 15] & 0xffffffff) >> 3);
        final s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ ((w[i - 2] & 0xffffffff) >> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
      }

      var a = h[0], b = h[1], c = h[2], d = h[3];
      var e = h[4], f = h[5], g = h[6], hh = h[7];

      for (var i = 0; i < 64; i++) {
        final s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
        final ch = (e & f) ^ ((~e) & g);
        final temp1 = (hh + s1 + ch + k[i] + w[i]) & 0xffffffff;
        final s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xffffffff;

        hh = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xffffffff;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xffffffff;
      }

      h[0] = (h[0] + a) & 0xffffffff;
      h[1] = (h[1] + b) & 0xffffffff;
      h[2] = (h[2] + c) & 0xffffffff;
      h[3] = (h[3] + d) & 0xffffffff;
      h[4] = (h[4] + e) & 0xffffffff;
      h[5] = (h[5] + f) & 0xffffffff;
      h[6] = (h[6] + g) & 0xffffffff;
      h[7] = (h[7] + hh) & 0xffffffff;
    }

    final out = Uint8List(32);
    for (var i = 0; i < 8; i++) {
      out[i * 4] = (h[i] >> 24) & 0xff;
      out[i * 4 + 1] = (h[i] >> 16) & 0xff;
      out[i * 4 + 2] = (h[i] >> 8) & 0xff;
      out[i * 4 + 3] = h[i] & 0xff;
    }
    return out;
  }
}
