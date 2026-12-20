import 'package:flutter/material.dart';
import 'package:tank_app/appSettings/settings_service.dart';

class AppVersionController extends ValueNotifier<bool> {
  final SettingsService _settingsService = SettingsService();

  AppVersionController() : super(true);

  Future<void> loadSettings() async {
    value= await _settingsService.getModernMode();
  }

  void toggleVersion(){
    value = !value;
    _settingsService.setModernMode(value);
  }

  void setVersion(bool isModern){
    if(value!=isModern){
      value=isModern;
      _settingsService.setModernMode(isModern);
    }
  }
}

final appVersionController = AppVersionController();