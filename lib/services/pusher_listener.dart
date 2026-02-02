// pusher_listener.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:robus/constant.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/models/notification.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/services/pusher_service.dart';
import 'package:robus/views/credit/operator.dart';
import 'package:robus/views/envoi/operator.dart';
import 'package:robus/views/facture/operator.dart';
import 'package:robus/views/international/operator.dart';
import 'package:robus/views/rechargement/operator.dart';
import 'package:robus/views/retrait/operator.dart';
import 'package:robus/views/versement/operator.dart';

class PusherListener extends StatefulWidget {
  final Widget child;
  
  const PusherListener({Key? key, required this.child}) : super(key: key);

  @override
  State<PusherListener> createState() => _PusherListenerState();
}

class _PusherListenerState extends State<PusherListener> with WidgetsBindingObserver {
  final PusherService _pusher = PusherService();
  StreamSubscription? _eventSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startListening();
  }

  void _startListening() {
    _eventSubscription = _pusher.eventStream.listen((event) {
      // Diffuser aux Providers
      final combineProvider = Provider.of<CombineProvider>(
        context, 
        listen: false
      );
      
      combineProvider.handlePusherEvent(event);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        // Reconnexion douce
        if (!_pusher.isConnected) {
          _pusher.connect();
        }
        break;
      case AppLifecycleState.paused:
        // Ne pas déconnecter, laisser Pusher gérer
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  @override
  void dispose() {
    _eventSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}