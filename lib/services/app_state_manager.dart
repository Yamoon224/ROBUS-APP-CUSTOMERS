// managers/app_state_manager.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppStateManager extends ChangeNotifier {
  static final AppStateManager _instance = AppStateManager._internal();
  factory AppStateManager() => _instance;
  AppStateManager._internal();

  bool _isAuthenticated = false;
  bool _isPusherConnected = false;
  
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _isAuthenticated = prefs.getBool('isAuthenticated') ?? false;
    notifyListeners();
  }
  
  Future<void> setAuthenticated(bool value) async {
    _isAuthenticated = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAuthenticated', value);
    notifyListeners();
  }
  
  void setPusherConnected(bool value) {
    _isPusherConnected = value;
    notifyListeners();
  }
  
  bool get isAuthenticated => _isAuthenticated;
  bool get isPusherConnected => _isPusherConnected;
}