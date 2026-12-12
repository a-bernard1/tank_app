import 'package:flutter/material.dart';

class AppVersionController extends ValueNotifier<bool> {
  AppVersionController() : super(true);

  void toggleVersion() => value = !value;
}

final appVersionController = AppVersionController();