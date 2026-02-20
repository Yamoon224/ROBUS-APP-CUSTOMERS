import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  AudioPlayer? _audioPlayer;
  bool _isPlaying = false;

  // Getter pour l'audio player (création lazy)
  AudioPlayer get _player {
    _audioPlayer ??= AudioPlayer();
    return _audioPlayer!;
  }

  Future<void> playSound(String type, String soundTypeNotification) async {
    try {
      // Éviter les lectures simultanées
      if (_isPlaying) {
        print('🔊 Son déjà en cours de lecture');
        return;
      }

      _isPlaying = true;
      print('🔊 Activation du son pour: $soundTypeNotification');

      // Activer le wakelock
      await WakelockPlus.enable();
      
      if (soundTypeNotification == 'Drawal') {
        // Vibration
        HapticFeedback.lightImpact();
        
        // Réinitialiser l'audio player si nécessaire
        await _player.stop();
        await _player.setReleaseMode(ReleaseMode.stop);
        await _player.setPlayerMode(PlayerMode.mediaPlayer);
        
        // Jouer le son
        await _player.play(
          AssetSource('sounds/notification_info.mp3'),
          volume: 0.5,
        );
        
        print('🔊 Son démarré');
        
        // Attendre la fin de la lecture
        _player.onPlayerComplete.first.then((_) async {
          print('🔊 Son terminé');
          _isPlaying = false;
          await WakelockPlus.disable();
          await _player.stop();
          await _player.seek(Duration.zero);
        });
      } else {
        _isPlaying = false;
        await WakelockPlus.disable();
      }
    } catch (e) {
      print('❌ Erreur son: $e');
      _isPlaying = false;
      await WakelockPlus.disable();
    }
  }

  // Version avec gestion du timeout
  Future<void> playSoundWithTimeout(String type, String soundTypeNotification) async {
    try {
      if (_isPlaying) return;

      _isPlaying = true;
      await WakelockPlus.enable();
      
      if (soundTypeNotification == 'Drawal') {
        HapticFeedback.lightImpact();
        
        // Timeout de sécurité (max 5 secondes)
        Future.delayed(const Duration(seconds: 5), () async {
          if (_isPlaying) {
            print('⚠️ Timeout - Arrêt forcé');
            await _player.stop();
            _isPlaying = false;
            await WakelockPlus.disable();
          }
        });

        await _player.play(
          AssetSource('sounds/notification_info.mp3'),
          volume: 0.5,
        );
        
        _player.onPlayerComplete.first.then((_) async {
          _isPlaying = false;
          await WakelockPlus.disable();
        });
      } else {
        _isPlaying = false;
        await WakelockPlus.disable();
      }
    } catch (e) {
      print('Erreur son: $e');
      _isPlaying = false;
      await WakelockPlus.disable();
    }
  }

  // Nettoyage
  void dispose() {
    _audioPlayer?.dispose();
    _audioPlayer = null;
    _isPlaying = false;
    WakelockPlus.disable();
  }
}