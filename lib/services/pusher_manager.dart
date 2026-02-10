// services/pusher_manager.dart
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:robus/config.dart';
import 'package:robus/models/command.dart';
import 'package:robus/models/credit.dart';
import 'package:robus/models/envoi.dart';
import 'package:robus/models/facture.dart';
import 'package:robus/models/notification.dart';
import 'package:robus/models/rechargement.dart';
import 'package:robus/models/transfert.dart';
import 'package:robus/models/uv.dart';
import 'package:robus/models/virement.dart';
import 'package:robus/providers/combine.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:robus/constant.dart';

class PusherManager {
  static final PusherManager _instance = PusherManager._internal();
  factory PusherManager() => _instance;
  PusherManager._internal();

  // Configuration avec VOS CLÉS - À METTRE À JOUR !
  static const String pusherAppKey = '1b59c82b6a43f178073f'; // ← À REMPLACER
  static const String pusherAppCluster = 'eu';

  late PusherChannelsFlutter _pusher;
  bool _isConnected = false;
  bool _isInitialized = false;
  BuildContext? _context;
  late StreamController<Map<String, dynamic>> _eventStreamController;
  late StreamController<bool> _connectionStateController;
  late StreamController<String> _connectionLogController;
  String? _authToken;
  String? _socketId;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  final int _maxReconnectAttempts = 5;

  // DÉFINITION DES CANAUX - Ajoutez cette section
  final List<String> _publicChannels = [
    'updated_transfers',
    'updated_inter',
    'updated_phone',
    'updated_card',
    'card-bank-created',
    'updated_order_card',
    'updated_bank',
    'updated_paiement',
    'user-single',
    'wallet-phone-choose-created',
    'wallet-bank-choose-created',
    'wallet-transfers-choose-created',
    'wallet-paiement-choose-created',
    'wallet-card-choose-created',
    'wallet-inter-choose-created',
    'wallet-xbet-choose-created',
    'wallet-versement-choose-created',
    'wallet-tresort-choose-created',
    'wallet-push-choose-created',
    'wallet-djamo-choose-created',
    'wallet-drawal-choose-created',
    'updated_bank_send'
    'update_wallet_bank_send'
    'updated_djamo'
    'update_wallet_djamo'
    'updated_push'
    'update_wallet_push'
    'updated_tresort'
    'update_wallet_tresort'
    'updated_versment'
    'update_wallet_versment',
    'wallet-phone-created',
    'wallet-bank-created',
    'wallet-xbet-created',
    'wallet-versement-created',
    'wallet-tresort-created',
    'wallet-push-created',
    'wallet-djamo-created',
    'wallet-paiement-created',
    'wallet-transfers-created',
    'wallet-inter-created',
    'wallet-drawal-created',
    'wallet-card-created',
    'phone-credit-created',
  ];

  final List<String> _privateChannels = [
    'user', // Sera transformé en private-user.{userId}
  ];



  // Streams publics
  Stream<Map<String, dynamic>> get eventStream => _eventStreamController.stream;
  Stream<bool> get connectionStateStream => _connectionStateController.stream;
  Stream<String> get connectionLogStream => _connectionLogController.stream;

  Future<void> initialize(BuildContext context) async {
    if (_isInitialized) {
      return;
    }

    _context = context;
    _eventStreamController = StreamController<Map<String, dynamic>>.broadcast();
    _connectionStateController = StreamController<bool>.broadcast();
    _connectionLogController = StreamController<String>.broadcast();

    try {
      // Récupérer le token
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('userData');
      if (userData != null) {
        final decodedData = json.decode(userData);
        _authToken = decodedData['token'];
      } else {}

      _pusher = PusherChannelsFlutter.getInstance();

      // Configuration pour Laravel
      await _pusher.init(
        apiKey: pusherAppKey,
        cluster: pusherAppCluster,
        authEndpoint: '${baseUrl}/api/broadcasting/auth',
        authParams: {
          'headers': {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $_authToken',
          },
        },
        onConnectionStateChange: _handleConnectionStateChange,
        onError: _handleError,
        onEvent: _handleEvent,
        onSubscriptionSucceeded: _handleSubscriptionSucceeded,
        onSubscriptionError: _handleSubscriptionError,
        onDecryptionFailure: _handleDecryptionFailure,
      );

      _isInitialized = true;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> connect() async {
    if (!_isInitialized) {
      throw Exception('Pusher non initialisé. Appelez initialize() d\'abord.');
    }

    if (_isConnected) {
      return;
    }

    try {
      // 1. Vérifier la connectivité
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        _scheduleReconnect();
        return;
      }

      // 2. Se connecter à Pusher
      await _pusher.connect();
      await Future.delayed(const Duration(seconds: 1));

      // 3. Récupérer le socketId
      try {
        _socketId = await _pusher.getSocketId();
      } catch (e) {}

      // 4. S'abonner aux canaux publics
      for (final channel in _publicChannels) {
        try {
          await _pusher.subscribe(channelName: channel);
          await Future.delayed(const Duration(milliseconds: 50));
        } catch (e) {
          _log('   ❌ $channel: $e');
        }
      }

      // 5. S'abonner aux canaux privés (si userId disponible)
      final userId = await _getUserId();
      if (userId != null && userId.isNotEmpty) {
        for (final channel in _privateChannels) {
          try {
            final privateChannelName = 'private-$channel.$userId';
            await _pusher.subscribe(channelName: privateChannelName);
            await Future.delayed(const Duration(milliseconds: 50));
          } catch (e) {}
        }
      } else {}

      // 6. Mettre à jour l'état
      _isConnected = true;
      _connectionStateController.add(true);
      _reconnectAttempts = 0;
    } catch (error) {
      _isConnected = false;
      _connectionStateController.add(false);
      _scheduleReconnect();
    }
  }

  Future<String?> _getUserId() async {
    try {
      // Essayer via le Provider d'abord
      if (_context != null && _context!.mounted) {
        final combineProvider = Provider.of<CombineProvider>(
          _context!,
          listen: false,
        );
        final userId = combineProvider.user?['id']?.toString();
        if (userId != null && userId.isNotEmpty) {
          return userId;
        }
      }

      // Sinon essayer via SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString('userData');
      if (userData != null) {
        final decodedData = json.decode(userData);
        return decodedData['id']?.toString();
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  void _handleConnectionStateChange(
    dynamic currentState,
    dynamic previousState,
  ) {
    final String current = currentState.toString();
    final String previous = previousState.toString();

    final isNowConnected = current == 'CONNECTED';

    if (_isConnected != isNowConnected) {
      _isConnected = isNowConnected;
      _connectionStateController.add(_isConnected);

      if (_isConnected) {
        _handleConnectedState();
      } else {
        if (previous == 'CONNECTED') {
          _scheduleReconnect();
        }
      }
    }
  }

  Future<void> _handleConnectedState() async {
    try {
      // Récupérer le socketId
      _socketId = await _pusher.getSocketId();

      // Émettre un événement de connexion réussie
      _eventStreamController.add({
        'type': 'connection_restored',
        'timestamp': DateTime.now().toIso8601String(),
        'socket_id': _socketId,
      });
    } catch (e) {}
  }

  void _handleEvent(PusherEvent event) {
    try {
      // Vérifier si c'est un événement de heartbeart (ignorer)
      if (event.eventName.startsWith('pusher:') ||
          event.eventName.startsWith('pusher_internal:')) {
        return;
      }

      Map<String, dynamic> data;
      try {
        data = json.decode(event.data);
      } catch (e) {
        data = {'raw_data': event.data};
      }

      // Diffuser l'événement via le StreamController
      _eventStreamController.add({
        'channel': event.channelName,
        'event': event.eventName,
        'data': data,
        'timestamp': DateTime.now().toIso8601String(),
        'socket_id': _socketId,
      });

      // Traiter les événements spécifiques
      _processEvent(event.channelName, event.eventName, data);
    } catch (e) {
      _log('❌ Erreur traitement événement Pusher: $e');
    }
  }

  void _processEvent(
    String channelName,
    String eventName,
    Map<String, dynamic> data,
  ) {
    try {
      CombineProvider? combineProvider;

      // Récupérer le provider de manière sécurisée
      try {
        if (_context != null && _context!.mounted) {
          combineProvider = Provider.of<CombineProvider>(
            _context!,
            listen: false,
          );
        }
      } catch (e) {
        _log('⚠️ Impossible d\'accéder au CombineProvider: $e');
      }

      // Vérifier si c'est votre événement spécifique
      if (channelName == 'wallet-phone-choose-created' &&
          eventName == 'Created_wallet_phone_choose') {
        // Afficher une notification
        _showNotification(
          title: 'Portefeuille téléphone',
          message: 'Choix enregistré avec succès (ID: ${data['id']})',
          data: data,
        );

        // Rafraîchir les données si le provider est disponible
        if (combineProvider != null) {
          _refreshProviderData(data, combineProvider);
        }

        return;
      }

      // Pour les autres événements, continuer avec le traitement historique
      if (combineProvider != null) {
        _handleHistoryEvent(channelName, eventName, data, combineProvider);
      }
    } catch (e) {
      _log('❌ Erreur traitement événement: $e');
    }
  }

  void _showNotification({
    required String title,
    required String message,
    required Map<String, dynamic> data,
  }) {
    // Émettre un événement pour les notifications UI
    _eventStreamController.add({
      'type': 'ui_notification',
      'notification': {
        'title': title,
        'message': message,
        'data': data,
        'timestamp': DateTime.now().toIso8601String(),
        'channel': 'wallet-phone-choose-created',
      },
    });
  }

  void _refreshProviderData(
    Map<String, dynamic> data,
    CombineProvider provider,
  ) {
    try {
      _log('🔄 Données rafraîchies après événement');
    } catch (e) {
      _log('⚠️ Erreur rafraîchissement données: $e');
    }
  }

  void _handleHistoryEvent(
    String channelName,
    String eventName,
    Map<String, dynamic> data,
    CombineProvider provider,
  ) {
    try {
      dynamic historyItem;

      switch (channelName) {
        case 'wallet-transfers-created':
        case 'updated_transfers':
          if (eventName == 'Created_wallet_transfer' ||
              eventName == 'transfer_updated') {
            historyItem = EnvoiModel.fromJson(data);
          }
          break;

        case 'wallet-inter-created':
        case 'updated_inter':
          if (eventName == 'Created_wallet_inter' ||
              eventName == 'inter_updated') {
            historyItem = TransfertModel.fromJson(data);
          }
          break;

        case 'updated_phone':
        case 'phone-credit-created':
          if (eventName == 'phone_updated' ||
              eventName == 'Created_phone_credit') {
            historyItem = CreditModel.fromJson(data);
            _handleUserEvent(data, provider);
          }
          break;

        case 'updated_card':
        case 'card-bank-created':
          if (eventName == 'card_updated' || eventName == 'card_bank_created') {
            historyItem = CommandModel.fromJson(data);
          }
          break;

        case 'updated_bank':
          if (eventName == 'bank_updated') {
            historyItem = VirementModel.fromJson(data);
          }
          break;

        case 'wallet-reload-created':
          if (eventName == 'Created_wallet_reload') {
            historyItem = UvModel.fromJson(data);
          }
          break;

        case 'updated_paiement':
          if (eventName == 'paiement_updated') {
            historyItem = FactureModel.fromJson(data);
          }
          break;

        case 'user-single':
          if (eventName == 'user_updated') {
            _handleUserEvent(data, provider);
          }
          return;
      }

      if (historyItem != null) {
        provider.addInverseHistoryItem(historyItem);
      }
    } catch (e) {
      _log('❌ Erreur traitement événement historique: $e');
    }
  }

  void _updateBalanceFromEvent(
    Map<String, dynamic> data,
    CombineProvider history,
  ) {
    try {
      debugPrint('🔔 Notifications mises wallet amount');

      debugPrint(data['amount_wallet']);

      if (data['amount_wallet'] != null) {
        final currentSolde = int.tryParse(history.solde.toString()) ?? 0;
        final amount = int.tryParse(data['amount_wallet'].toString()) ?? 0;
        final newSolde = currentSolde - amount;

        if (newSolde >= 0) {
          history.changeSolde(newSolde);
        } else {}
      }
    } catch (e) {
      debugPrint('❌ Erreur calcul solde: $e');
    }
  }

  void _handleUserEvent(Map<String, dynamic> data, CombineProvider provider) {
    try {
      if (data['notifications'] != null &&
          data['notifications']['data'] != null) {
        provider.notifications.clear();
        for (final element in data['notifications']['data']) {
          provider.addNotifiation(NotificationModel.fromJson(element));
        }
      }
    } catch (e) {
      _log('❌ Erreur traitement événement utilisateur: $e');
    }
  }

  void _handleError(String message, int? code, dynamic e) {
    _log('❌ Erreur Pusher: $message (code: $code)');
  }

  void _handleSubscriptionSucceeded(String channelName, dynamic data) {
    _log('✅ Abonnement réussi: $channelName');
  }

  void _handleSubscriptionError(String message, dynamic e) {
    _log('❌ Erreur abonnement: $message');
  }

  void _handleDecryptionFailure(String event, String reason) {
    _log('🔓 Échec décryptage: $event - raison: $reason');
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();

    if (_reconnectAttempts >= _maxReconnectAttempts) {
      return;
    }

    _reconnectAttempts++;
    final delay = Duration(seconds: min(_reconnectAttempts * 2, 30));

    _reconnectTimer = Timer(delay, () async {
      if (!_isConnected) {
        try {
          await connect();
        } catch (e) {
          _log('❌ Échec reconnexion: $e');
        }
      }
    });
  }

  void _log(String message) {
    final timestamp = DateTime.now().toIso8601String().substring(11, 19);
    final logMessage = '[$timestamp] $message';

    if (kDebugMode) {
      print('📡 PUSHER: $logMessage');
    }

    if (!_connectionLogController.isClosed) {
      _connectionLogController.add(logMessage);
    }
  }

  Future<void> disconnect() async {
    try {
      _log('🔌 Déconnexion Pusher...');

      _reconnectTimer?.cancel();
      await _pusher.disconnect();

      _isConnected = false;
      _connectionStateController.add(false);

      _log('✅ Pusher déconnecté');
    } catch (e) {
      _log('❌ Erreur déconnexion Pusher: $e');
    }
  }

  // Diagnostic
  Future<void> runDiagnostics() async {
    try {
      final userId = await _getUserId();
      _log('8. User ID: $userId');
    } catch (e) {
      _log('8. ❌ Erreur userId: $e');
    }

    _log('=' * 50);
  }

  // Getters
  bool get isConnected => _isConnected;
  bool get isInitialized => _isInitialized;
  String? get socketId => _socketId;
  BuildContext? get context => _context;
  List<String> get publicChannels => List.from(_publicChannels);
  List<String> get privateChannels => List.from(_privateChannels);
}
