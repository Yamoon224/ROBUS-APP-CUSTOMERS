import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:vibration/vibration.dart';
import 'package:robus/settings/color.dart';

class Toast {
  // Singleton instance
  static final Toast _instance = Toast._internal();
  factory Toast() => _instance;
  Toast._internal();

  // Configuration de base pour tous les types avec design amélioré
  static final Map<ToastType, ToastConfig> _configs = {
    ToastType.loading: ToastConfig(
      duration: const Duration(seconds: 30),
      backgroundColor: AppColors.green.withOpacity(0.98),
      gradient: LinearGradient(
        colors: [
          AppColors.green.withOpacity(0.9),
          AppColors.green.withOpacity(0.7),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      icon: Icons.refresh_rounded,
      iconColor: Colors.white,
      iconSize: 42,
      textSize: 16,
      radius: 20,
      dismissible: false,
      vibrationPattern: null,
      animationType: AnimationType.scale,
      shadowColor: AppColors.green.withOpacity(0.4),
    ),
    ToastType.success: ToastConfig(
      duration: const Duration(seconds: 3),
      backgroundColor: AppColors.green.withOpacity(0.98),
      gradient: LinearGradient(
        colors: [
          Color(0xFF00C853), 
          Color(0xFF64DD17),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      icon: Icons.check_circle_rounded,
      iconColor: Colors.white,
      iconSize: 46,
      textSize: 16,
      radius: 24,
      dismissible: true,
      vibrationPattern: [100, 50, 100],
      animationType: AnimationType.bounce,
      shadowColor: Colors.green.withOpacity(0.5),
    ),
    ToastType.error: ToastConfig(
      duration: const Duration(seconds: 4),
      backgroundColor: AppColors.red.withOpacity(0.98),
      gradient: LinearGradient(
        colors: [
          Color(0xFFD32F2F), 
          Color(0xFFF44336),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      icon: Icons.error_outline_rounded,
      iconColor: Colors.white,
      iconSize: 46,
      textSize: 16,
      radius: 24,
      dismissible: true,
      vibrationPattern: [200, 100, 200, 100, 200],
      animationType: AnimationType.shake,
      shadowColor: Colors.red.withOpacity(0.5),
    ),
    ToastType.info: ToastConfig(
      duration: const Duration(seconds: 3),
      backgroundColor: AppColors.blue.withOpacity(0.98),
      gradient: LinearGradient(
        colors: [
          Color(0xFF1976D2), // Bleu plus profond
          Color(0xFF2196F3),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      icon: Icons.info_outline_rounded,
      iconColor: Colors.white,
      iconSize: 46,
      textSize: 16,
      radius: 24,
      dismissible: true,
      vibrationPattern: [50, 50],
      animationType: AnimationType.slide,
      shadowColor: Colors.blue.withOpacity(0.5),
    ),
    ToastType.warning: ToastConfig(
      duration: const Duration(seconds: 3),
      backgroundColor: AppColors.marron.withOpacity(0.98),
      gradient: LinearGradient(
        colors: [
          Color(0xFFF57C00), 
          Color(0xFFFF9800),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      icon: Icons.warning_amber_rounded,
      iconColor: Colors.white,
      iconSize: 46,
      textSize: 16,
      radius: 24,
      dismissible: true,
      vibrationPattern: [150, 75, 150],
      animationType: AnimationType.pulse,
      shadowColor: Colors.orange.withOpacity(0.5),
    ),
  };

  // Timer pour gérer le timeout du loading
  Timer? _loadingTimer;
  bool _isLoadingVisible = false;

  // Méthode privée pour déclencher la vibration
  Future<void> _triggerVibration(List<int>? pattern) async {
    if (pattern == null) return;
    
    try {
      final hasVibrator = await Vibration.hasVibrator() ?? false;
      if (hasVibrator) {
        if (pattern.length == 1) {
          await Vibration.vibrate(duration: pattern[0]);
        } else {
          await Vibration.vibrate(pattern: pattern);
        }
      }
    } catch (e) {
      debugPrint('Erreur de vibration: $e');
    }
  }

  // Méthode pour afficher un chargement avec animations améliorées
  void loading({String message = 'Chargement...', Duration? timeout}) {
    _loadingTimer?.cancel();

    final config = _configs[ToastType.loading]!;
    final duration = timeout ?? config.duration;

    // Widget d'animation de chargement personnalisé
    Widget loadingWidget = Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: config.gradient,
        borderRadius: BorderRadius.circular(config.radius),
        boxShadow: [
          BoxShadow(
            color: config.shadowColor!,
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 60,
            width: 60,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Cercle de fond avec rotation
                Transform.rotate(
                  angle: _loadingTimer != null
                      ? (_loadingTimer?.tick ?? 0) * 0.1
                      : 0,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                  ),
                ),
                // Animation de rotation
                AnimatedRotation(
                  duration: const Duration(seconds: 2),
                  repeats: true,
                  child: Icon(
                    config.icon,
                    color: config.iconColor,
                    size: config.iconSize,
                  ),
                ),
                // Point de progression
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withOpacity(0.8),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              fontSize: config.textSize,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );

    EasyLoading.instance
      ..displayDuration = duration
      ..indicatorType = EasyLoadingIndicatorType.circle
      ..loadingStyle = EasyLoadingStyle.custom
      ..indicatorSize = 120
      ..radius = config.radius
      ..progressColor = Colors.white
      ..backgroundColor = Colors.transparent
      ..indicatorColor = Colors.transparent
      ..textColor = Colors.transparent
      ..maskColor = AppColors.black.withOpacity(0.4)
      ..userInteractions = false
      ..dismissOnTap = false
      ..boxShadow = []
      ..textStyle = const TextStyle(fontSize: 0);

    EasyLoading.show(
      maskType: EasyLoadingMaskType.custom,
      indicator: loadingWidget,
    );

    _isLoadingVisible = true;

    _loadingTimer = Timer(duration, () {
      if (_isLoadingVisible) {
        hideLoading();
      }
    });
  }

  void hideLoading() {
    _loadingTimer?.cancel();
    _isLoadingVisible = false;
    if (EasyLoading.isShow) {
      EasyLoading.dismiss();
    }
  }

  // Méthode générique pour afficher un toast avec animations
  static void _showToast({
    required BuildContext context,
    required String message,
    required ToastType type,
    Duration? customDuration,
    IconData? customIcon,
    Color? customColor,
    LinearGradient? customGradient,
    List<int>? vibrationPattern,
    AnimationType? customAnimation,
  }) async {
    final config = _configs[type]!;
    final duration = customDuration ?? config.duration;
    final icon = customIcon ?? config.icon;
    final backgroundColor = customColor ?? config.backgroundColor;
    final gradient = customGradient ?? config.gradient;
    final pattern = vibrationPattern ?? config.vibrationPattern;
    final animationType = customAnimation ?? config.animationType;

    // Déclencher la vibration
    if (pattern != null) {
      await Toast()._triggerVibration(pattern);
    }

    final isLongMessage = message.length > 60;
    final displayDuration = isLongMessage
        ? duration + const Duration(seconds: 1)
        : duration;

    final oldConfig = _saveCurrentConfig();

    // Widget du toast avec animations
    Widget toastWidget = _AnimatedToast(
      message: message,
      icon: icon,
      gradient: gradient,
      iconColor: config.iconColor,
      iconSize: config.iconSize,
      textSize: isLongMessage ? config.textSize - 1 : config.textSize,
      radius: config.radius,
      shadowColor: config.shadowColor!,
      animationType: animationType,
    );

    EasyLoading.instance
      ..displayDuration = displayDuration
      ..indicatorType = EasyLoadingIndicatorType.circle
      ..loadingStyle = EasyLoadingStyle.custom
      ..indicatorSize = 0
      ..radius = 0
      ..backgroundColor = Colors.transparent
      ..indicatorColor = Colors.transparent
      ..textColor = Colors.transparent
      ..progressColor = Colors.transparent
      ..maskType = EasyLoadingMaskType.custom
      ..maskColor = AppColors.black.withOpacity(0.25)
      ..userInteractions = config.dismissible
      ..dismissOnTap = config.dismissible
      ..boxShadow = []
      ..textStyle = const TextStyle(fontSize: 0);

    EasyLoading.show(
      indicator: toastWidget,
      maskType: EasyLoadingMaskType.custom,
    );

    Timer(displayDuration, () {
      if (EasyLoading.isShow) {
        EasyLoading.dismiss();
      }
      _restoreConfig(oldConfig);
    });
  }

  // Méthodes spécifiques pour chaque type de toast
  void successToast(
    BuildContext context,
    String message, {
    Duration? duration,
    List<int>? vibrationPattern,
  }) {
    _showToast(
      context: context,
      message: message,
      type: ToastType.success,
      customDuration: duration,
      vibrationPattern: vibrationPattern,
    );
  }

  void errorToast(
    BuildContext context, 
    String message, {
    Duration? duration,
    List<int>? vibrationPattern,
  }) {
    _showToast(
      context: context,
      message: message,
      type: ToastType.error,
      customDuration: duration,
      vibrationPattern: vibrationPattern,
    );
  }

  void infoToast(
    BuildContext context, 
    String message, {
    Duration? duration,
    List<int>? vibrationPattern,
  }) {
    _showToast(
      context: context,
      message: message,
      type: ToastType.info,
      customDuration: duration,
      vibrationPattern: vibrationPattern,
    );
  }

  void warningToast(
    BuildContext context,
    String message, {
    Duration? duration,
    List<int>? vibrationPattern,
  }) {
    _showToast(
      context: context,
      message: message,
      type: ToastType.warning,
      customDuration: duration,
      vibrationPattern: vibrationPattern,
    );
  }

  // Méthode pour un toast personnalisé avec animations
  void customToast({
    required BuildContext context,
    required String message,
    required IconData icon,
    required Color color,
    LinearGradient? gradient,
    Duration? duration,
    List<int>? vibrationPattern,
    AnimationType animationType = AnimationType.scale,
  }) {
    _showToast(
      context: context,
      message: message,
      type: ToastType.custom,
      customDuration: duration ?? const Duration(seconds: 3),
      customIcon: icon,
      customColor: color,
      customGradient: gradient,
      vibrationPattern: vibrationPattern,
      customAnimation: animationType,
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
      ..maskType = config['maskType']
      ..maskColor = config['maskColor']
      ..userInteractions = config['userInteractions']
      ..dismissOnTap = config['dismissOnTap']
      ..boxShadow = config['boxShadow']
      ..textStyle = config['textStyle'];
  }

  void dispose() {
    _loadingTimer?.cancel();
    _isLoadingVisible = false;
  }
}

// Widget animé pour les toasts
class _AnimatedToast extends StatefulWidget {
  final String message;
  final IconData icon;
  final LinearGradient gradient;
  final Color iconColor;
  final double iconSize;
  final double textSize;
  final double radius;
  final Color shadowColor;
  final AnimationType animationType;

  const _AnimatedToast({
    required this.message,
    required this.icon,
    required this.gradient,
    required this.iconColor,
    required this.iconSize,
    required this.textSize,
    required this.radius,
    required this.shadowColor,
    required this.animationType,
  });

  @override
  __AnimatedToastState createState() => __AnimatedToastState();
}

class __AnimatedToastState extends State<_AnimatedToast>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Sélection de l'animation selon le type
    switch (widget.animationType) {
      case AnimationType.bounce:
        _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.elasticOut,
          ),
        );
        break;
      case AnimationType.shake:
        _animation = Tween<double>(begin: -0.05, end: 0.05).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeInOut,
          ),
        );
        break;
      case AnimationType.pulse:
        _animation = Tween<double>(begin: 0.95, end: 1.05).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeInOut,
          ),
        );
        break;
      case AnimationType.slide:
        _animation = Tween<double>(begin: -0.3, end: 0.0).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeOutBack,
          ),
        );
        break;
      default: // scale
        _animation = Tween<double>(begin: 0.8, end: 1.0).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Curves.easeOutCubic,
          ),
        );
    }

    _controller.forward();

    // Animation continue pour certains types
    if (widget.animationType == AnimationType.pulse) {
      _controller.repeat(reverse: true);
    } else if (widget.animationType == AnimationType.shake) {
      Timer.periodic(const Duration(milliseconds: 2000), (timer) {
        if (mounted) {
          _controller.forward(from: 0.0);
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLongMessage = widget.message.length > 60;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        Matrix4 transform = Matrix4.identity();

        switch (widget.animationType) {
          case AnimationType.bounce:
          case AnimationType.scale:
            transform.scale(_animation.value, _animation.value);
            break;
          case AnimationType.shake:
            transform.translate(_animation.value * 20, 0.0);
            break;
          case AnimationType.pulse:
            transform.scale(_animation.value, _animation.value);
            break;
          case AnimationType.slide:
            transform.translate(0.0, _animation.value * 100);
            break;
        }

        return Transform(
          transform: transform,
          alignment: Alignment.center,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.8,
              minWidth: 180,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: isLongMessage ? 24 : 28,
              vertical: isLongMessage ? 20 : 24,
            ),
            decoration: BoxDecoration(
              gradient: widget.gradient,
              borderRadius: BorderRadius.circular(widget.radius),
              boxShadow: [
                BoxShadow(
                  color: widget.shadowColor,
                  blurRadius: 25,
                  spreadRadius: 3,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Icône avec effet de brillance
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    widget.icon,
                    color: widget.iconColor,
                    size: widget.iconSize,
                  ),
                ),
                const SizedBox(height: 16),
                // Texte avec effet de brillance
                ShaderMask(
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      colors: [Colors.white, Colors.white.withOpacity(0.9)],
                    ).createShader(bounds);
                  },
                  child: Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: widget.textSize,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Configuration des toasts avec animations
class ToastConfig {
  final Duration duration;
  final Color backgroundColor;
  final LinearGradient gradient;
  final IconData icon;
  final Color iconColor;
  final double iconSize;
  final double textSize;
  final double radius;
  final bool dismissible;
  final List<int>? vibrationPattern;
  final AnimationType animationType;
  final Color? shadowColor;

  ToastConfig({
    required this.duration,
    required this.backgroundColor,
    required this.gradient,
    required this.icon,
    required this.iconColor,
    required this.iconSize,
    required this.textSize,
    required this.radius,
    required this.dismissible,
    this.vibrationPattern,
    required this.animationType,
    this.shadowColor,
  });
}

// Types de toasts
enum ToastType { loading, success, error, info, warning, custom }

// Types d'animations
enum AnimationType { scale, bounce, shake, pulse, slide }

// Utilisation simplifiée avec des méthodes d'extension
extension ToastExtension on BuildContext {
  void showSuccessToast(
    String message, {
    Duration? duration,
    List<int>? vibrationPattern,
  }) {
    Toast().successToast(
      this, 
      message, 
      duration: duration,
      vibrationPattern: vibrationPattern,
    );
  }

  void showErrorToast(
    String message, {
    Duration? duration,
    List<int>? vibrationPattern,
  }) {
    Toast().errorToast(
      this, 
      message, 
      duration: duration,
      vibrationPattern: vibrationPattern,
    );
  }

  void showInfoToast(
    String message, {
    Duration? duration,
    List<int>? vibrationPattern,
  }) {
    Toast().infoToast(
      this, 
      message, 
      duration: duration,
      vibrationPattern: vibrationPattern,
    );
  }

  void showWarningToast(
    String message, {
    Duration? duration,
    List<int>? vibrationPattern,
  }) {
    Toast().warningToast(
      this, 
      message, 
      duration: duration,
      vibrationPattern: vibrationPattern,
    );
  }

  void showCustomToast({
    required String message,
    required IconData icon,
    required Color color,
    LinearGradient? gradient,
    Duration? duration,
    List<int>? vibrationPattern,
    AnimationType animationType = AnimationType.scale,
  }) {
    Toast().customToast(
      context: this,
      message: message,
      icon: icon,
      color: color,
      gradient: gradient,
      duration: duration,
      vibrationPattern: vibrationPattern,
      animationType: animationType,
    );
  }

  void showLoading({String message = 'Chargement...', Duration? timeout}) {
    Toast().loading(message: message, timeout: timeout);
  }

  void hideLoading() {
    Toast().hideLoading();
  }
}

// Classe pour l'animation de rotation
class AnimatedRotation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final bool repeats;

  const AnimatedRotation({
    Key? key,
    required this.child,
    this.duration = const Duration(seconds: 2),
    this.repeats = true,
  }) : super(key: key);

  @override
  _AnimatedRotationState createState() => _AnimatedRotationState();
}

class _AnimatedRotationState extends State<AnimatedRotation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    
    if (widget.repeats) {
      _controller.repeat();
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: Tween(begin: 0.0, end: 1.0).animate(_controller),
      child: widget.child,
    );
  }
}