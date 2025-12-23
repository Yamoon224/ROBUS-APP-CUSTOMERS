import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class Toast {
  // Singleton instance
  static final Toast _instance = Toast._internal();
  factory Toast() => _instance;
  Toast._internal();

  // Couleurs personnalisées (utilisant votre couleur marron/orange)
  static final Color _primaryColor = Color.fromRGBO(203, 120, 13, 1);
  static final Color _successColor = Color.fromRGBO(12, 105, 22, 1);
  static final Color _errorColor = Colors.red;
  static final Color _infoColor = Color.fromRGBO(16, 162, 228, 1);
  static final Color _warningColor = Color.fromRGBO(255, 149, 0, 1);
  static final Color _loadingColor = _primaryColor;

  // Configuration de base pour tous les types
  static final Map<ToastType, ToastConfig> _configs = {
    ToastType.loading: ToastConfig(
      duration: const Duration(seconds: 30), // Maximum absolu
      backgroundColor: _loadingColor.withOpacity(0.95),
      icon: Icons.refresh_rounded,
      iconSize: 40,
      textSize: 16,
      radius: 15,
      dismissible: false,
      shadowColor: _loadingColor.withOpacity(0.3),
      textColor: Colors.white,
    ),
    ToastType.success: ToastConfig(
      duration: const Duration(seconds: 3),
      backgroundColor: _successColor.withOpacity(0.95),
      icon: Icons.check_circle_rounded,
      iconSize: 42,
      textSize: 16,
      radius: 20,
      dismissible: true,
      shadowColor: _successColor.withOpacity(0.3),
      textColor: Colors.white,
    ),
    ToastType.error: ToastConfig(
      duration: const Duration(seconds: 4), // Plus long pour les erreurs
      backgroundColor: _errorColor.withOpacity(0.95),
      icon: Icons.error_outline_rounded,
      iconSize: 42,
      textSize: 16,
      radius: 20,
      dismissible: true,
      shadowColor: _errorColor.withOpacity(0.3),
      textColor: Colors.white,
    ),
    ToastType.info: ToastConfig(
      duration: const Duration(seconds: 3),
      backgroundColor: _infoColor.withOpacity(0.95),
      icon: Icons.info_outline_rounded,
      iconSize: 42,
      textSize: 16,
      radius: 20,
      dismissible: true,
      shadowColor: _infoColor.withOpacity(0.3),
      textColor: Colors.white,
    ),
    ToastType.warning: ToastConfig(
      duration: const Duration(seconds: 3),
      backgroundColor: _warningColor.withOpacity(0.95),
      icon: Icons.warning_amber_rounded,
      iconSize: 42,
      textSize: 16,
      radius: 20,
      dismissible: true,
      shadowColor: _warningColor.withOpacity(0.3),
      textColor: Colors.white,
    ),
    ToastType.custom: ToastConfig(
      duration: const Duration(seconds: 3),
      backgroundColor: _primaryColor.withOpacity(0.95),
      icon: Icons.notifications_rounded,
      iconSize: 42,
      textSize: 16,
      radius: 20,
      dismissible: true,
      shadowColor: _primaryColor.withOpacity(0.3),
      textColor: Colors.white,
    ),
  };

  // Timer pour gérer le timeout du loading
  Timer? _loadingTimer;
  bool _isLoadingVisible = false;
  Map<String, dynamic>? _savedConfig;

  // Méthode pour afficher un chargement avec timeout automatique
  void loading({String message = 'Chargement en cours...', Duration? timeout}) {
    // Annuler le timer précédent s'il existe
    _loadingTimer?.cancel();
    _saveCurrentConfig();

    final config = _configs[ToastType.loading]!;
    final duration = timeout ?? config.duration;

    EasyLoading.instance
      ..displayDuration = duration
      ..indicatorType = EasyLoadingIndicatorType.circle
      ..loadingStyle = EasyLoadingStyle.custom
      ..indicatorSize = config.iconSize
      ..radius = config.radius
      ..progressColor = Colors.white
      ..backgroundColor = config.backgroundColor
      ..indicatorColor = Colors.white
      ..textColor = Colors.white
      ..maskColor = Colors.black.withOpacity(0.3)
      ..userInteractions = false
      ..dismissOnTap = false
      ..boxShadow = [
        BoxShadow(
          color: config.shadowColor,
          blurRadius: 12,
          spreadRadius: 2,
          offset: const Offset(0, 4),
        ),
      ]
      ..textStyle = TextStyle(
        fontSize: config.textSize,
        fontWeight: FontWeight.w500,
        color: config.textColor,
        fontFamily: 'Roboto-Medium',
      );

    EasyLoading.show(maskType: EasyLoadingMaskType.custom, status: message);
    _isLoadingVisible = true;

    // Timer pour cacher automatiquement après le timeout
    _loadingTimer = Timer(duration, () {
      if (_isLoadingVisible) {
        hideLoading();
        debugPrint('Chargement timeout après $duration');
      }
    });
  }

  // Méthode pour cacher le loading manuellement
  void hideLoading() {
    _loadingTimer?.cancel();
    _isLoadingVisible = false;

    if (EasyLoading.isShow) {
      EasyLoading.dismiss();
    }
    
    _restoreConfig();
  }

  // Méthode générique pour afficher un toast
  void _showToast({
    required BuildContext context,
    required String message,
    required ToastType type,
    Duration? customDuration,
    IconData? customIcon,
    Color? customColor,
    Color? customShadowColor,
    Color? customTextColor,
  }) {
    // Cacher le loading s'il est visible
    if (_isLoadingVisible) {
      hideLoading();
    }

    final config = _configs[type]!;
    final duration = customDuration ?? config.duration;
    final icon = customIcon ?? config.icon;
    final backgroundColor = customColor ?? config.backgroundColor;
    final shadowColor = customShadowColor ?? config.shadowColor;
    final textColor = customTextColor ?? config.textColor;

    // Vérifier si le message est long
    final isLongMessage = message.length > 60;
    final displayDuration = isLongMessage
        ? duration + const Duration(seconds: 1) // +1 seconde pour les messages longs
        : duration;

    // Sauvegarder la configuration actuelle
    _saveCurrentConfig();

    EasyLoading.instance
      ..displayDuration = displayDuration
      ..indicatorType = EasyLoadingIndicatorType.circle
      ..loadingStyle = EasyLoadingStyle.custom
      ..indicatorSize = 0.0
      ..radius = config.radius
      ..backgroundColor = backgroundColor
      ..indicatorColor = Colors.white
      ..textColor = textColor
      ..progressColor = Colors.white
      ..indicatorWidget = null
      ..maskType = EasyLoadingMaskType.custom
      ..maskColor = Colors.black.withOpacity(0.2)
      ..userInteractions = config.dismissible
      ..dismissOnTap = config.dismissible
      ..boxShadow = [
        BoxShadow(
          color: shadowColor,
          blurRadius: 16,
          spreadRadius: 3,
          offset: const Offset(0, 6),
        ),
      ]
      ..textStyle = TextStyle(
        fontSize: isLongMessage ? config.textSize - 1 : config.textSize,
        fontWeight: isLongMessage ? FontWeight.w400 : FontWeight.w500,
        color: textColor,
        height: 1.4,
        fontFamily: 'Roboto-Medium',
      );

    // Widget du toast adaptatif
    Widget toastWidget = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.85,
        minWidth: 160,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isLongMessage ? 20 : 24,
        vertical: isLongMessage ? 16 : 14,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: textColor,
            size: isLongMessage ? config.iconSize - 2 : config.iconSize,
          ),
          const SizedBox(height: 12),
          Flexible(
            child: Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: isLongMessage ? config.textSize - 1 : config.textSize,
                fontWeight: isLongMessage ? FontWeight.w400 : FontWeight.w500,
                color: textColor,
                height: 1.4,
                fontFamily: 'Roboto-Medium',
              ),
            ),
          ),
        ],
      ),
    );

    // Afficher le toast
    EasyLoading.show(
      indicator: toastWidget,
      maskType: EasyLoadingMaskType.custom,
    );

    Timer(displayDuration, () {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      _restoreConfig();
    });
  }

  // Méthodes spécifiques pour chaque type de toast
  void successToast(
    BuildContext context,
    String message, {
    Duration? duration,
  }) {
    _showToast(
      context: context,
      message: message,
      type: ToastType.success,
      customDuration: duration,
    );
  }

  void errorToast(BuildContext context, String message, {Duration? duration}) {
    _showToast(
      context: context,
      message: message,
      type: ToastType.error,
      customDuration: duration,
    );
  }

  void infoToast(BuildContext context, String message, {Duration? duration}) {
    _showToast(
      context: context,
      message: message,
      type: ToastType.info,
      customDuration: duration,
    );
  }

  void warningToast(
    BuildContext context,
    String message, {
    Duration? duration,
  }) {
    _showToast(
      context: context,
      message: message,
      type: ToastType.warning,
      customDuration: duration,
    );
  }

  // Méthode pour un toast personnalisé
  void customToast({
    required BuildContext context,
    required String message,
    required IconData icon,
    required Color color,
    Duration? duration,
    Color? shadowColor,
    Color? textColor,
  }) {
    _showToast(
      context: context,
      message: message,
      type: ToastType.custom,
      customDuration: duration ?? const Duration(seconds: 3),
      customIcon: icon,
      customColor: color,
      customShadowColor: shadowColor,
      customTextColor: textColor,
    );
  }

  // Méthode pour sauvegarder la configuration actuelle
  void _saveCurrentConfig() {
    _savedConfig = {
      'displayDuration': EasyLoading.instance.displayDuration,
      'indicatorType': EasyLoading.instance.indicatorType,
      'loadingStyle': EasyLoading.instance.loadingStyle,
      'indicatorSize': EasyLoading.instance.indicatorSize,
      'radius': EasyLoading.instance.radius,
      'backgroundColor': EasyLoading.instance.backgroundColor,
      'indicatorColor': EasyLoading.instance.indicatorColor,
      'textColor': EasyLoading.instance.textColor,
      'progressColor': EasyLoading.instance.progressColor,
      'indicatorWidget': EasyLoading.instance.indicatorWidget,
      'maskType': EasyLoading.instance.maskType,
      'maskColor': EasyLoading.instance.maskColor,
      'userInteractions': EasyLoading.instance.userInteractions,
      'dismissOnTap': EasyLoading.instance.dismissOnTap,
      'boxShadow': EasyLoading.instance.boxShadow,
      'textStyle': EasyLoading.instance.textStyle,
    };
  }

  // Méthode pour restaurer la configuration
  void _restoreConfig() {
    if (_savedConfig != null) {
      EasyLoading.instance
        ..displayDuration = _savedConfig!['displayDuration']
        ..indicatorType = _savedConfig!['indicatorType']
        ..loadingStyle = _savedConfig!['loadingStyle']
        ..indicatorSize = _savedConfig!['indicatorSize']
        ..radius = _savedConfig!['radius']
        ..backgroundColor = _savedConfig!['backgroundColor']
        ..indicatorColor = _savedConfig!['indicatorColor']
        ..textColor = _savedConfig!['textColor']
        ..progressColor = _savedConfig!['progressColor']
        ..indicatorWidget = _savedConfig!['indicatorWidget']
        ..maskType = _savedConfig!['maskType']
        ..maskColor = _savedConfig!['maskColor']
        ..userInteractions = _savedConfig!['userInteractions']
        ..dismissOnTap = _savedConfig!['dismissOnTap']
        ..boxShadow = _savedConfig!['boxShadow']
        ..textStyle = _savedConfig!['textStyle'];
    }
    _savedConfig = null;
  }

  // Disposer les ressources
  void dispose() {
    _loadingTimer?.cancel();
    _isLoadingVisible = false;
    _savedConfig = null;
  }
}

// Configuration des toasts
class ToastConfig {
  final Duration duration;
  final Color backgroundColor;
  final IconData icon;
  final double iconSize;
  final double textSize;
  final double radius;
  final bool dismissible;
  final Color shadowColor;
  final Color textColor;

  ToastConfig({
    required this.duration,
    required this.backgroundColor,
    required this.icon,
    required this.iconSize,
    required this.textSize,
    required this.radius,
    required this.dismissible,
    required this.shadowColor,
    required this.textColor,
  });
}

// Types de toasts
enum ToastType { loading, success, error, info, warning, custom }

// Utilisation simplifiée avec des méthodes d'extension
extension ToastExtension on BuildContext {
  void showSuccessToast(String message, {Duration? duration}) {
    Toast().successToast(this, message, duration: duration);
  }

  void showErrorToast(String message, {Duration? duration}) {
    Toast().errorToast(this, message, duration: duration);
  }

  void showInfoToast(String message, {Duration? duration}) {
    Toast().infoToast(this, message, duration: duration);
  }

  void showWarningToast(String message, {Duration? duration}) {
    Toast().warningToast(this, message, duration: duration);
  }

  void showLoading({String message = 'Chargement en cours...', Duration? timeout}) {
    Toast().loading(message: message, timeout: timeout);
  }

  void hideLoading() {
    Toast().hideLoading();
  }

  void showCustomToast({
    required String message,
    required IconData icon,
    required Color color,
    Duration? duration,
    Color? shadowColor,
    Color? textColor,
  }) {
    Toast().customToast(
      context: this,
      message: message,
      icon: icon,
      color: color,
      duration: duration,
      shadowColor: shadowColor,
      textColor: textColor,
    );
  }
}

// Méthode d'initialisation globale
void setupToast() {
  // Configuration de base d'EasyLoading pour les cas non gérés par notre classe
  EasyLoading.instance
    ..displayDuration = const Duration(milliseconds: 2000)
    ..indicatorType = EasyLoadingIndicatorType.circle
    ..loadingStyle = EasyLoadingStyle.custom
    ..indicatorSize = 40.0
    ..radius = 15.0
    ..progressColor = Colors.white
    ..backgroundColor = Color.fromRGBO(203, 120, 13, 1).withOpacity(0.95)
    ..indicatorColor = Colors.white
    ..textColor = Colors.white
    ..maskColor = Colors.black.withOpacity(0.3)
    ..userInteractions = false
    ..dismissOnTap = false
    ..boxShadow = [
      BoxShadow(
        color: Color.fromRGBO(203, 120, 13, 1).withOpacity(0.3),
        blurRadius: 12,
        spreadRadius: 2,
        offset: const Offset(0, 4),
      ),
    ]
    ..textStyle = const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: Colors.white,
      fontFamily: 'Roboto-Medium',
    );
}
