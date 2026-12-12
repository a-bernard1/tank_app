import 'package:flutter/material.dart';
import 'package:tank_app/bluetoothServices/bluetooth_services.dart';
import 'package:tank_app/screens/firing_screen.dart';
import 'package:tank_app/screens/modernized_firing_screen.dart';
import 'package:tank_app/widgets/vertical_speed_slider.dart';
import 'package:tank_app/theme/styles.dart';
import '../appSettings/version_controller.dart';
import 'package:flutter_joystick/flutter_joystick.dart';

class ModernizedControlScreen extends StatefulWidget {
  const ModernizedControlScreen({super.key});

  @override
  State<ModernizedControlScreen> createState() =>
      _ModernizedControlScreenState();
}

class _ModernizedControlScreenState extends State<ModernizedControlScreen> {
  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    final buttonTextStyle = Theme.of(context).textTheme.labelLarge;

    return Scaffold(
      body: Container(
        color: AppColors.buttonBackground,
        child: Row(
          children: [
            Column(children: [
              Joystick(
                includeInitialAnimation: false,
                base: JoystickBase(
                  decoration: JoystickBaseDecoration(
                    color: Colors.black,
                    drawOuterCircle: false
                  ),
                ),
                period: const Duration(milliseconds: 50),
                listener: (details) {
                  double x = details.x;
                  double y = details.y;

                  int rotationCmd = (x * 127).round();
                  int elevationCmd = (y * 127).round();

                  print("Rotation : $rotationCmd");
                  print("Rotation : $elevationCmd");
                },
              ),
              const Text("Movements")
            ]),
            Column(children: [
              Joystick(
                includeInitialAnimation: false,
                base: JoystickBase(
                  decoration: JoystickBaseDecoration(
                      color: Colors.black,
                      drawOuterCircle: false
                  ),
                ),
                period: const Duration(milliseconds: 50),
                listener: (details) {
                  double x = details.x;
                  double y = details.y;

                  int rotationCmd = (x * 127).round();
                  int elevationCmd = (y * 127).round();

                  print("Rotation : $rotationCmd");
                  print("Rotation : $elevationCmd");
                },
              ),
              const Text("Turret")
            ])
          ],
        ),
      ),
    );
  }
}
