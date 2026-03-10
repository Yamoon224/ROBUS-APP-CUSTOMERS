// services/pusher_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:robus/config.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class PusherService {
  // Singleton
  static final PusherService _instance = PusherService._internal();
  factory PusherService() => _instance;
  PusherService._internal();

  // VOS CLÉS - Configuration Laravel
  static const String _appKey = '6def2bf59050804f7478';
  static const String _cluster = 'eu';
  
  late PusherChannelsFlutter _pusher;
  bool _isConnected = false;
  bool _isInitialized = false;
  bool _isConnecting = false;
  String? _authToken;
  String? _socketId;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  final int _maxReconnectAttempts = 5;
  
  // Streams
  final StreamController<Map<String, dynamic>> _eventController = 
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<bool> _connectionController = 
      StreamController<bool>.broadcast();
  final StreamController<String> _logController = 
      StreamController<String>.broadcast();

  // Canaux de votre Laravel
  final List<String> _channels = [
    'wallet-phone-created',   
    'phone-credit-created',    
    'test-channel',           
  ];

  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    try {
      _pusher = PusherChannelsFlutter.getInstance();

      // Configuration SIMPLIFIÉE - Pas d'authentification pour canaux publics
      await _pusher.init(
        apiKey: _appKey,
        cluster: _cluster,
        // authEndpoint: '${baseUrl}/broadcasting/auth',
        // authParams: {
        //   'headers': {
        //     'Accept': 'application/json',
        //     'Content-Type': 'application/json',
        //     'Authorization': 'Bearer $_authToken',
        //   },
        // },
        onConnectionStateChange: _handleConnectionState,
        onError: _handleError,
        onEvent: _handleEvent,
        onSubscriptionSucceeded: _handleSubscriptionSucceeded,
        onSubscriptionError: _handleSubscriptionError,
        onDecryptionFailure: _handleDecryptionFailure,
      );

      _isInitialized = true;
      _log('✅ Pusher initialisé avec succès');

      // Connecter immédiatement
      await connect();

    } catch (e) {
      rethrow;
    }
  }

  Future<void> connect() async {
    if (!_isInitialized || _isConnecting || _isConnected) {
      return;
    }

    _isConnecting = true;

    try {
      // 1. Vérifier la connectivité réseau
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        _scheduleReconnect();
        return;
      }

      // 2. Se connecter à Pusher
      await _pusher.connect();
      await Future.delayed(const Duration(seconds: 2));

      // 3. S'abonner aux canaux UNIQUEMENT si connecté
      if (_isConnected) {
        for (final channel in _channels) {
          try {
            await _pusher.subscribe(channelName: channel);
            await Future.delayed(const Duration(milliseconds: 100));
          } catch (e) {
            _log('⚠️ Erreur abonnement $channel: $e');
          }
        }
      }

      _reconnectAttempts = 0;

    } catch (error) {
      _isConnected = false;
      _connectionController.add(false);
      _scheduleReconnect();
    } finally {
      _isConnecting = false;
    }
  }

  void _handleConnectionState(dynamic currentState, dynamic previousState) {
    final String current = currentState.toString();
    final String previous = previousState.toString();
    
    _log('🔄 État: $previous → $current');
    
    final isNowConnected = current == 'CONNECTED';
    
    if (_isConnected != isNowConnected) {
      _isConnected = isNowConnected;
      _connectionController.add(_isConnected);
      
      if (_isConnected) {
        _reconnectAttempts = 0;
        
        // Événement de connexion réussie
        _eventController.add({
          'type': 'pusher_connected',
          'timestamp': DateTime.now().toIso8601String(),
        });
        
      } else {
        
        // Si on était connecté et qu'on se déconnecte
        if (previous == 'CONNECTED') {
          _log('🔄 Reconnexion automatique...');
          _scheduleReconnect();
        }
      }
    }
  }

  void _handleEvent(PusherEvent event) {
    try {
      
      Map<String, dynamic> data;
      try {
        data = json.decode(event.data);
      } catch (e) {
        data = {'raw_data': event.data};
      }
      
      // Diffuser l'événement
      _eventController.add({
        'channel': event.channelName,
        'event': event.eventName,
        'data': data,
        'timestamp': DateTime.now().toIso8601String(),
      });
      
    } catch (e) {
      _log('❌ Erreur traitement événement: $e');
    }
  }

  void _handleError(String message, int? code, dynamic e) {
    
    // Ne pas déconnecter pour les erreurs mineures
    if (code != null && code < 1000) {
      _log('⚠️ Erreur mineure, on continue...');
    }
  }

  void _handleSubscriptionSucceeded(String channelName, dynamic data) {
    _log('✅ Abonnement réussi: $channelName');
  }

  void _handleSubscriptionError(String message, dynamic e) {
    _log('❌ Erreur abonnement: $message');
  }

  void _handleDecryptionFailure(String event, String reason) {
    _log('🔓 Échec décryptage: $event - $reason');
  }

  void _scheduleReconnect() {
    // Annuler tout timer existant
    _reconnectTimer?.cancel();
    
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      return;
    }
    
    _reconnectAttempts++;
    final delay = Duration(seconds: _reconnectAttempts * 2);
        
    _reconnectTimer = Timer(delay, () async {
      if (!_isConnected && !_isConnecting) {
        await connect();
      }
    });
  }

  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    
    try {
      await _pusher.disconnect();
      _isConnected = false;
      _connectionController.add(false);
    } catch (e) {
      _log('❌ Erreur déconnexion: $e');
    }
  }

  Future<void> reconnect() async {
    await disconnect();
    await Future.delayed(const Duration(seconds: 1));
    await connect();
  }

  void _log(String message) {
    final timestamp = DateTime.now().toIso8601String().substring(11, 19);
    final logMessage = '[$timestamp] $message';
    
    if (kDebugMode) {
      print(logMessage);
    }
    
    if (!_logController.isClosed) {
      _logController.add(logMessage);
    }
  }

  // Getters
  Stream<Map<String, dynamic>> get eventStream => _eventController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;
  Stream<String> get logStream => _logController.stream;
  bool get isConnected => _isConnected;
  bool get isInitialized => _isInitialized;
  String? get socketId => _socketId;
}