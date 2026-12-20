import 'package:flutter/material.dart';
import 'package:tank_app/appSettings/settings_service.dart';
import 'package:tank_app/appSettings/version_controller.dart';
import 'package:tank_app/theme/styles.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final SettingsService _service = SettingsService();
  double _currentDeadzone = 0.10;

  @override
  void initState() {
    super.initState();
    _service
        .getDeadZone()
        .then((val) => setState(() => _currentDeadzone = val));
  }

  @override
  Widget build(BuildContext context) {

    final screenSize = MediaQuery.sizeOf(context);
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    return Scaffold(
      appBar: AppBar(title: const Text("settings")),
      body: ListView(
        children: [
          ListTile(
            title: const Text("Joystick Deadzone"),
            subtitle: Slider(
                value: _currentDeadzone,
                onChanged: (value) {
                  setState(() => _currentDeadzone = value);
                  _service.setDeadzone(value);
                }),
            trailing: Text(_currentDeadzone.toStringAsFixed(2)),
          ),
          ListTile(
            title: const Text("UI version"),
            subtitle:
            ValueListenableBuilder(
                valueListenable: appVersionController,
                builder: (context, isModern, _) {
                  return IconButton(
                    icon: Icon(
                      isModern
                          ? Icons.vibration
                          : Icons.settings_backup_restore,
                      color: isModern ? AppColors.techGreen : Colors.grey,
                      size: screenWidth * 0.03,
                    ),
                    onPressed: () => appVersionController.toggleVersion(),
                  );
                }),
          )
        ],
      ),
    );
  }
}
