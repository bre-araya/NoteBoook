import 'package:shared_preferences/shared_preferences.dart';
import 'package:local_auth/local_auth.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class AuthService {
  static const String _pinKey = 'user_pin';
  static const String _useBiometricKey = 'use_biometric';

  final LocalAuthentication _localAuth = LocalAuthentication();

  Future<bool> isBiometricAvailable() async {
    try {
      // Check device support and available biometric types
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      if (!canCheck || !isSupported) return false;
      final available = await _localAuth.getAvailableBiometrics();
      return available.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<bool> authenticateWithBiometric() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Authenticate to access locked notes',
      );
    } catch (e) {
      return false;
    }
  }

  Future<void> setPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final hashedPin = _hashPin(pin);
    await prefs.setString(_pinKey, hashedPin);
  }

  Future<bool> authenticateWithPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final storedHash = prefs.getString(_pinKey);
    if (storedHash == null) return false;
    return _hashPin(pin) == storedHash;
  }

  Future<void> setUseBiometric(bool useBiometric) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_useBiometricKey, useBiometric);
  }

  Future<bool> getUseBiometric() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_useBiometricKey) ?? false;
  }

  Future<bool> hasPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_pinKey);
  }

  Future<bool> authenticate() async {
    final useBiometric = await getUseBiometric();
    if (useBiometric && await isBiometricAvailable()) {
      return await authenticateWithBiometric();
    } else {
      // PIN authentication will be handled in UI
      return false;
    }
  }

  /// Removes stored authentication data (PIN and biometric preference).
  /// Use this to perform a local "logout" and force re-setup/auth on next run.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pinKey);
    await prefs.remove(_useBiometricKey);
  }

  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}
