// Fichier utilitaire séparé : notification_service.dart
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> playSound(String type, String soundTypeNotification) async {
    try {

      if (soundTypeNotification == 'Drawal') {
        HapticFeedback.lightImpact();

        await _audioPlayer.play(
          AssetSource('sounds/notification_info.mp3'),
          volume: 0.5,
        );
      }
    } catch (e) {
      print('Erreur son: $e');
    }
  }

  void dispose() {
    _audioPlayer.dispose();
  }
}


// switch (type) {
//   case 'success':
//     soundPath = 'sounds/notification_success.mp3';
//     HapticFeedback.mediumImpact();
//     break;
//   case 'error':
//     soundPath = 'sounds/notification_error.mp3';
//     HapticFeedback.heavyImpact();
//     break;
//   case 'info':
//   default:
//     soundPath = 'sounds/notification_info.mp3';
//     HapticFeedback.lightImpact();
//     break;
// }