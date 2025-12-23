import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:robus/settings/color.dart';

class Toast {
  // Singleton instance
  static final Toast _instance = Toast._internal();
  factory Toast() => _instance;
  Toast._internal();

  // Configuration de base pour tous les types
  static final Map<ToastType, ToastConfig> _configs = {
    ToastType.loading: ToastConfig(
      duration: const Duration(seconds: 30), // Maximum absolu
      backgroundColor: AppColors.green.withOpacity(0.95),
      icon: Icons.refresh_rounded,
      iconSize: 40,
      textSize: 16,
      radius: 15,
      dismissible: false,
    ),
    ToastType.success: ToastConfig(
      duration: const Duration(seconds: 3), // 3 secondes maximum
      backgroundColor: AppColors.green.withOpacity(0.95),
      icon: Icons.check_circle_rounded,
      iconSize: 42,
      textSize: 16,
      radius: 20,
      dismissible: true,
    ),
    ToastType.error: ToastConfig(
      duration: const Duration(seconds: 4), // 4 secondes pour les erreurs
      backgroundColor: AppColors.red.withOpacity(0.95),
      icon: Icons.error_outline_rounded,
      iconSize: 42,
      textSize: 16,
      radius: 20,
      dismissible: true,
    ),
    ToastType.info: ToastConfig(
      duration: const Duration(seconds: 3),
      backgroundColor: AppColors.blue.withOpacity(0.95),
      icon: Icons.info_outline_rounded,
      iconSize: 42,
      textSize: 16,
      radius: 20,
      dismissible: true,
    ),
    ToastType.warning: ToastConfig(
      duration: const Duration(seconds: 3),
      backgroundColor: AppColors.marron.withOpacity(0.95),
      icon: Icons.warning_amber_rounded,
      iconSize: 42,
      textSize: 16,
      radius: 20,
      dismissible: true,
    ),
  };

  // Timer pour gérer le timeout du loading
  Timer? _loadingTimer;
  bool _isLoadingVisible = false;

  // Méthode pour afficher un chargement avec timeout automatique
  void loading({String message = 'Chargement...', Duration? timeout}) {
    // Annuler le timer précédent s'il existe
    _loadingTimer?.cancel();

    final config = _configs[ToastType.loading]!;
    final duration = timeout ?? config.duration;

    EasyLoading.instance
      ..displayDuration = duration
      ..indicatorType = EasyLoadingIndicatorType.circle
      ..loadingStyle = EasyLoadingStyle.custom
      ..indicatorSize = config.iconSize
      ..radius = config.radius
      ..progressColor = AppColors.white
      ..backgroundColor = config.backgroundColor
      ..indicatorColor = AppColors.white
      ..textColor = AppColors.white
      ..maskColor = AppColors.black.withOpacity(0.3)
      ..userInteractions = false
      ..dismissOnTap = false
      ..boxShadow = [
        BoxShadow(
          color: AppColors.green.withOpacity(0.3),
          blurRadius: 10,
          spreadRadius: 2,
        ),
      ]
      ..textStyle = TextStyle(
        fontSize: config.textSize,
        fontWeight: FontWeight.w500,
        color: AppColors.white,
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
  }

  // Méthode générique pour afficher un toast
  static void _showToast({
    required BuildContext context,
    required String message,
    required ToastType type,
    Duration? customDuration,
    IconData? customIcon,
    Color? customColor,
  }) {
    final config = _configs[type]!;
    final duration = customDuration ?? config.duration;
    final icon = customIcon ?? config.icon;
    final backgroundColor = customColor ?? config.backgroundColor;

    // Vérifier si le message est long
    final isLongMessage = message.length > 60;
    final displayDuration = isLongMessage
        ? duration +
              const Duration(seconds: 1) // +1 seconde pour les messages longs
        : duration;

    // Configuration temporaire pour le toast
    final oldConfig = _saveCurrentConfig();

    EasyLoading.instance
      ..displayDuration = displayDuration
      ..indicatorType = EasyLoadingIndicatorType.circle
      ..loadingStyle = EasyLoadingStyle.custom
      ..indicatorSize = 0.0
      ..radius = config.radius
      ..backgroundColor = backgroundColor
      ..indicatorColor = Colors.white
      ..textColor = Colors.white
      ..progressColor = Colors.white
      ..indicatorWidget = null
      ..maskType = EasyLoadingMaskType.custom
      ..maskColor = AppColors.black.withOpacity(0.2)
      ..userInteractions = config.dismissible
      ..dismissOnTap = config.dismissible
      ..boxShadow = [
        BoxShadow(
          color: backgroundColor.withOpacity(0.3),
          blurRadius: 12,
          spreadRadius: 3,
        ),
      ]
      ..textStyle = TextStyle(
        fontSize: isLongMessage ? config.textSize - 1 : config.textSize,
        fontWeight: isLongMessage ? FontWeight.w400 : FontWeight.w500,
        color: Colors.white,
        height: 1.4,
      );

    // Widget du toast adaptatif
    Widget toastWidget = Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.8,
        minWidth: 150,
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
            color: Colors.white,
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
                color: Colors.white,
                height: 1.4,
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
        EasyLoading.dismiss(); // 🔥 C’EST ÇA QUI MANQUAIT
      }
      _restoreConfig(oldConfig);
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
  }) {
    _showToast(
      context: context,
      message: message,
      type: ToastType.custom,
      customDuration: duration ?? const Duration(seconds: 3),
      customIcon: icon,
      customColor: color,
    );
  }

  // Méthode pour sauvegarder la configuration actuelle
  static Map<String, dynamic> _saveCurrentConfig() {
    return {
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
  static void _restoreConfig(Map<String, dynamic> config) {
    EasyLoading.instance
      ..displayDuration = config['displayDuration']
      ..indicatorType = config['indicatorType']
      ..loadingStyle = config['loadingStyle']
      ..indicatorSize = config['indicatorSize']
      ..radius = config['radius']
      ..backgroundColor = config['backgroundColor']
      ..indicatorColor = config['indicatorColor']
      ..textColor = config['textColor']
      ..progressColor = config['progressColor']
      ..indicatorWidget = config['indicatorWidget']
      ..maskType = config['maskType']
      ..maskColor = config['maskColor']
      ..userInteractions = config['userInteractions']
      ..dismissOnTap = config['dismissOnTap']
      ..boxShadow = config['boxShadow']
      ..textStyle = config['textStyle'];
  }

  // Disposer les ressources
  void dispose() {
    _loadingTimer?.cancel();
    _isLoadingVisible = false;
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

  ToastConfig({
    required this.duration,
    required this.backgroundColor,
    required this.icon,
    required this.iconSize,
    required this.textSize,
    required this.radius,
    required this.dismissible,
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

  void showLoading({String message = 'Chargement...', Duration? timeout}) {
    Toast().loading(message: message, timeout: timeout);
  }

  void hideLoading() {
    Toast().hideLoading();
  }
}

// Exemple d'utilisation :
/*
// Dans un widget :
context.showSuccessToast('Opération réussie!');
context.showErrorToast('Une erreur est survenue');
context.showLoading();
// ... après traitement
context.hideLoading();
*/
