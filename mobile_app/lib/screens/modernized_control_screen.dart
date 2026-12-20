import 'dart:math';

import 'package:flutter/material.dart';
import 'package:tank_app/bluetoothServices/bluetooth_services.dart';
import 'package:tank_app/theme/styles.dart';
import '../appSettings/version_controller.dart';
import 'package:flutter_joystick/flutter_joystick.dart';
import 'package:tank_app/widgets/circle_arrows_ring.dart';
import 'package:tank_app/widgets/crosshair_ring.dart';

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
    double DEADZONE = 0.10;

    void printPressed(){
      print("appuyé");
    }

    void printReleased(){
      print("relaché");
    }

    return Scaffold(
      body: Container(
        color: AppColors.buttonBackground,
        child: Row(
          children: [
            Column(
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonBackground,
                  ),
                  onPressed: BluetoothManager().stop,
                  child: SizedBox(
                    width: screenWidth*0.14,
                    height: screenHeight*0.20,
                    child: Center(
                      child: Text(
                          "STOP",
                          style: buttonTextStyle
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Joystick(
                    stick: CircleAvatar(
                      radius: 30,
                      child: Container(
                        decoration: const BoxDecoration(
                            color: AppColors.angleControl,
                            shape: BoxShape.circle),
                      ),
                    ),
                    base: Container(
                      width: screenHeight * 0.7,
                      height: screenHeight * 0.7,
                      decoration: const CircleArrowsDecoration(
                        color: AppColors.angleControl,
                        opacity: 0.2,
                        strokeWidth: 2
                      ),
                    ),
                    period: const Duration(milliseconds: 50),
                    listener: (details) {
                      double x = details.x;
                      double y = -details.y;

                      if(sqrt(x*x+y*y)>DEADZONE) {
                        int alpha = 0;
                        int l=0;
                        int r=0;
                        if (y < 0) {
                          alpha = -1;
                        } else {
                          alpha = 1;
                        }

                        if (x > 0) {
                          l = (alpha * sqrt(x * x + y * y) * 255).round();
                          r = (y * 255).round();
                        } else {
                          l = (y * 255).round();
                          r = (alpha * sqrt(x * x + y * y) * 255).round();
                        }

                        double transition = max(0, min(1, 1-alpha*y/0.2));
                        if(x!=0){
                          double rotaL=127.5*x.sign;
                          double rotaR=127.5*-x.sign;

                          l=(((1-transition)*l+transition*rotaL)/2).round().clamp(-127, 127);
                          r=(((1-transition)*r+transition*rotaR)/2).round().clamp(-127, 127);
                        }
                        BluetoothManager().sendCommand(l, r);
                      }








                      //print("x : $x");
                      //print("y : $y");
                    },
                    includeInitialAnimation: false,
                  ),

              ],
            ),
            const Spacer(),
            Column(
              children: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonBackground,
                  ),
                  onPressed: printPressed,
                  child: SizedBox(
                    width: screenWidth*0.14,
                    height: screenHeight*0.20,
                    child: Center(
                      child: Text(
                          "LASER",
                          style: buttonTextStyle
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Joystick(
                  stick: CircleAvatar(
                    radius: 30,
                    child: Container(
                      decoration: const BoxDecoration(
                          color: AppColors.angleControl, shape: BoxShape.circle),
                    ),
                  ),
                  base: Container(
                    width: screenHeight * 0.6,
                    height: screenHeight * 0.6,
                    decoration: const CrosshairDecoration(
                        color: AppColors.angleControl,
                        opacity: 0.2,
                        strokeWidth: 2,
                        tickInLength: 7,
                        tickOutLength: 17,
                        gapAngle: 0.07
                    ),
                  ),
                  period: const Duration(milliseconds: 500),
                  listener: (details) {
                    double x = details.x;
                    double y = details.y;

                    int rotationCmd = (x * 127).round();
                    int elevationCmd = (y * 127).round();

                    print("Rotation : $rotationCmd");
                    print("Rotation : $elevationCmd");
                  },
                  includeInitialAnimation: false,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
