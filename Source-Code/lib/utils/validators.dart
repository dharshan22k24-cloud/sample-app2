import '../services/auth_service.dart';

/// Centralized input validation and sanitization helpers for GroceryGenie (GG-001).
abstract final class Validators {
  /// Validates a required display name or item title.
  static String? requiredText(String? value, {String label = 'Field'}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return '$label is required';
    if (trimmed.length > 100) return '$label must be under 100 characters';
    return null;
  }

  /// Validates an email address.
  static String? email(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your email address';
    if (!AuthService.isValidEmail(trimmed)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  /// Validates password strength (min 6 chars, letter + digit).
  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please enter a password';
    return AuthService.validatePasswordStrength(text);
  }

  /// Validates a positive integer quantity (1..999).
  static String? positiveQuantity(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < 1) {
      return 'Quantity must be at least 1';
    }
    if (parsed > 999) {
      return 'Quantity must be 999 or less';
    }
    return null;
  }

  /// Validates a non-negative currency amount (0..100000).
  static String? amount(String? value, {String label = 'Amount'}) {
    final parsed = double.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < 0) {
      return '$label must be 0 or greater';
    }
    if (parsed > 100000) {
      return '$label exceeds maximum limit';
    }
    return null;
  }

  /// Strips control characters and trims leading/trailing whitespace.
  static String sanitize(String input) {
    return input.replaceAll(RegExp(r'[\x00-\x1F\x7F]'), '').trim();
  }
}
