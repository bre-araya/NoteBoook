import 'package:flutter/material.dart';
import '../../../core/services/auth_service.dart';

class AuthDialog extends StatefulWidget {
  const AuthDialog({super.key});

  @override
  State<AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<AuthDialog> {
  final AuthService _authService = AuthService();
  final TextEditingController _pinController = TextEditingController();
  bool _useBiometric = false;
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _checkBiometric();
  }

  Future<void> _checkBiometric() async {
    final available = await _authService.isBiometricAvailable();
    setState(() {
      _biometricAvailable = available;
    });
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _saveAuth() async {
    if (_useBiometric) {
      await _authService.setUseBiometric(true);
      Navigator.pop(context, true);
    } else if (_pinController.text.isNotEmpty) {
      await _authService.setPin(_pinController.text);
      await _authService.setUseBiometric(false);
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a PIN or select biometric')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set Authentication'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _pinController,
            decoration: const InputDecoration(
              labelText: 'PIN',
              hintText: 'Enter a 4-digit PIN',
            ),
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 4,
          ),
          if (_biometricAvailable)
            CheckboxListTile(
              title: const Text('Use Biometric'),
              value: _useBiometric,
              onChanged: (value) {
                setState(() {
                  _useBiometric = value ?? false;
                  if (_useBiometric) {
                    _pinController.clear();
                  }
                });
              },
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _saveAuth,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
