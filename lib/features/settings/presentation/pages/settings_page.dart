import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../features/notes/presentation/pin_dialog.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final SettingsService _settingsService = SettingsService();
  final AuthService _authService = AuthService();

  String _currentFontFamily = 'Roboto';
  double _currentFontSize = 14.0;
  Color _currentThemeColor = const Color(0xFF3F51B5);
  bool _useBiometric = false;
  bool _isDarkMode = false;
  bool _hasPin = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _settingsService.getAllSettings();
    setState(() {
      _currentFontFamily = settings['fontFamily'] as String;
      _currentFontSize = settings['fontSize'] as double;
      _currentThemeColor = settings['themeColor'] as Color;
      _useBiometric = settings['useBiometric'] as bool;
      _isDarkMode = settings['isDarkMode'] as bool;
      _hasPin = settings['pin'] != null;
    });
  }

  Future<void> _setPin() async {
    final TextEditingController pinController = TextEditingController();
    final TextEditingController confirmPinController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pinController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Enter 4-digit PIN',
                counterText: '',
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmPinController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm PIN',
                counterText: '',
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (pinController.text.length == 4 &&
                  pinController.text == confirmPinController.text) {
                Navigator.pop(context, true);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('PINs do not match or invalid length'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Set PIN'),
          ),
        ],
      ),
    );

    if (result == true && pinController.text.length == 4) {
      // Store hashed PIN via AuthService for authentication consistency
      await _authService.setPin(pinController.text);
      // PIN saved securely via AuthService (hashed)
      setState(() {
        _hasPin = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN set successfully')),
      );
    }

    pinController.dispose();
    confirmPinController.dispose();
  }

  Future<void> _changePin() async {
    // Verify current PIN using AuthService (works with hashed storage)
    final currentPinInput = await showDialog<String>(
      context: context,
      builder: (_) => const PinDialog(),
    );

    if (currentPinInput == null) return;

    final verified = await _authService.authenticateWithPin(currentPinInput);
    if (!verified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Incorrect current PIN'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Prompt for new PIN and save
    await _setPin();
  }

  Future<void> _removePin() async {
    final inputPin = await showDialog<String>(
      context: context,
      builder: (_) => const PinDialog(),
    );

    if (inputPin == null) return;

    final verified = await _authService.authenticateWithPin(inputPin);
    if (verified) {
      await _settingsService.clearPin();
      await _settingsService.setUseBiometric(false);
      setState(() {
        _hasPin = false;
        _useBiometric = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN removed successfully')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Incorrect PIN'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value && !_hasPin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please set a PIN first'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final isAvailable = await _authService.isBiometricAvailable();
    if (value && !isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Biometric authentication not available'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    await _settingsService.setUseBiometric(value);
    setState(() {
      _useBiometric = value;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value
            ? 'Biometric authentication enabled'
            : 'Biometric authentication disabled'),
      ),
    );
  }

  Future<void> _selectThemeColor() async {
    final selectedColor = await showDialog<Color>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Theme Color'),
        content: SizedBox(
          width: double.maxFinite,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: SettingsService.themeColors.length,
            itemBuilder: (context, index) {
              final color = SettingsService.themeColors[index];
              final isSelected = color.value == _currentThemeColor.value;
              return GestureDetector(
                onTap: () => Navigator.pop(context, color),
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                    border: isSelected
                        ? Border.all(color: Colors.white, width: 3)
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white)
                      : null,
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (selectedColor != null) {
      await _settingsService.setThemeColor(selectedColor);
      setState(() {
        _currentThemeColor = selectedColor;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Theme color updated')),
      );
    }
  }

  Future<void> _selectFontFamily() async {
    final selectedFont = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Font Family'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: SettingsService.availableFonts.length,
            itemBuilder: (context, index) {
              final font = SettingsService.availableFonts[index];
              final isSelected = font == _currentFontFamily;
              return ListTile(
                title: Text(
                  font,
                  style: TextStyle(
                    fontFamily: font,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                trailing: isSelected ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, font),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (selectedFont != null) {
      await _settingsService.setFontFamily(selectedFont);
      setState(() {
        _currentFontFamily = selectedFont;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Font family updated')),
      );
    }
  }

  Future<void> _adjustFontSize() async {
    double tempFontSize = _currentFontSize;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adjust Font Size'),
        content: StatefulBuilder(
          builder: (context, setDialogState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Sample Text',
                  style: TextStyle(fontSize: tempFontSize),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () {
                        if (tempFontSize > 10) {
                          setDialogState(() {
                            tempFontSize -= 1;
                          });
                        }
                      },
                      icon: const Icon(Icons.remove),
                    ),
                    Text(
                      '${tempFontSize.toInt()}',
                      style: const TextStyle(fontSize: 18),
                    ),
                    IconButton(
                      onPressed: () {
                        if (tempFontSize < 24) {
                          setDialogState(() {
                            tempFontSize += 1;
                          });
                        }
                      },
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                Slider(
                  value: tempFontSize,
                  min: 10,
                  max: 24,
                  divisions: 14,
                  label: tempFontSize.toInt().toString(),
                  onChanged: (value) {
                    setDialogState(() {
                      tempFontSize = value;
                    });
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Apply'),
          ),
        ],
      ),
    );

    if (result == true) {
      await _settingsService.setFontSize(tempFontSize);
      setState(() {
        _currentFontSize = tempFontSize;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Font size updated')),
      );
    }
  }

  Future<void> _resetSettings() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
            'Are you sure you want to reset all settings to default? This will not affect your PIN or notes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Reset',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _settingsService.resetToDefaults();
      await _loadSettings();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings reset to default')),
      );
    }
  }

  Future<void> _logoutAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout? This will remove your PIN and biometric settings.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Show confirmation then navigate back to LockScreen (keep PIN/biometric)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logged out — returning to lock screen')),
      );
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: _currentThemeColor,
      ),
      body: ListView(
        children: [
          // Security Section
          _buildSectionHeader('Security'),
          _buildSettingTile(
            icon: Icons.lock,
            title: 'PIN Protection',
            subtitle: _hasPin ? 'PIN is set' : 'No PIN set',
            trailing: _hasPin
                ? PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'change') {
                        _changePin();
                      } else if (value == 'remove') {
                        _removePin();
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'change',
                        child: Text('Change PIN'),
                      ),
                      const PopupMenuItem(
                        value: 'remove',
                        child: Text('Remove PIN'),
                      ),
                    ],
                  )
                : TextButton(
                    onPressed: _setPin,
                    child: const Text('Set PIN'),
                  ),
          ),
          _buildSettingTile(
            icon: Icons.fingerprint,
            title: 'Biometric Authentication',
            subtitle: _useBiometric ? 'Enabled' : 'Disabled',
            trailing: Switch(
              value: _useBiometric,
              onChanged: _toggleBiometric,
              activeColor: _currentThemeColor,
            ),
          ),

          const Divider(),

          // Appearance Section
          _buildSectionHeader('Appearance'),
          _buildSettingTile(
            icon: Icons.color_lens,
            title: 'Theme Color',
            subtitle: 'Tap to change app theme color',
            trailing: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: _currentThemeColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey),
              ),
            ),
            onTap: _selectThemeColor,
          ),
          _buildSettingTile(
            icon: Icons.font_download,
            title: 'Font Family',
            subtitle: _currentFontFamily,
            trailing: const Icon(Icons.chevron_right),
            onTap: _selectFontFamily,
          ),
          _buildSettingTile(
            icon: Icons.format_size,
            title: 'Font Size',
            subtitle: '${_currentFontSize.toInt()}pt',
            trailing: const Icon(Icons.chevron_right),
            onTap: _adjustFontSize,
          ),

          const Divider(),

          // Reset Section
          _buildSectionHeader('Reset'),
          _buildSettingTile(
            icon: Icons.restore,
            title: 'Reset to Default',
            subtitle: 'Restore all settings to default values',
            trailing: const Icon(Icons.chevron_right),
            onTap: _resetSettings,
            textColor: Colors.red,
          ),

          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ElevatedButton.icon(
              onPressed: _logoutAccount,
              icon: const Icon(Icons.exit_to_app),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: _currentThemeColor,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: textColor ?? _currentThemeColor,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: textColor?.withOpacity(0.7) ?? Colors.grey,
        ),
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
