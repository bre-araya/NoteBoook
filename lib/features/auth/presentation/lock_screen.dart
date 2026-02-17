import 'package:flutter/material.dart';
// SVG assets removed; using native Icon instead
import '../../../core/services/auth_service.dart';
import '../../notes/presentation/auth_dialog.dart';
import '../../notes/presentation/pin_dialog.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final hasPin = await _authService.hasPin();
    if (!hasPin) {
      // Show setup dialog
      final result = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const AuthDialog(),
      );
      if (result == true) {
        // Auth set, now authenticate
        _authenticate();
      }
    } else {
      _authenticate();
    }
  }

  Future<void> _authenticate() async {
    final useBiometric = await _authService.getUseBiometric();
    bool authenticated = false;

    if (useBiometric && await _authService.isBiometricAvailable()) {
      authenticated = await _authService.authenticateWithBiometric();
    }

    if (!authenticated) {
      // Show PIN dialog
      final pin = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const PinDialog(),
      );
      if (pin != null) {
        authenticated = await _authService.authenticateWithPin(pin);
      }
    }

    if (authenticated) {
      // Navigate to notes
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/notes');
      }
    } else {
      // Show error and retry
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Authentication failed')),
        );
      }
      // Retry after a short delay
      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) _authenticate();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade100, Colors.blue.shade300],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App icon
              Icon(
                Icons.lock_outline,
                size: 100,
                color: Colors.white,
              ),
              SizedBox(height: 20),
              Text(
                'Smart Notebook',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Enter your PIN or use biometric',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
