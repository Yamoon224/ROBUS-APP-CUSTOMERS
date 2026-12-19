import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:robus/views/auth/login.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Remplace `package:http/http.dart` dans databaseHelper : mêmes types, mais un
// code 401 (jeton expiré ou révoqué, par exemple après la rotation des clés
// du serveur) déconnecte proprement l'utilisateur au lieu d'afficher
// "Impossible de charger les services".
export 'package:http/http.dart' hide get, post;

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

bool _redirecting = false;

Future<http.Response> _guard(http.Response response) async {
  if (response.statusCode != 401 || _redirecting) return response;

  final prefs = await SharedPreferences.getInstance();
  // Sans session enregistrée, il n'y a rien à fermer (ex. tentative de connexion).
  if (prefs.getString('userData') == null) return response;

  _redirecting = true;
  try {
    await prefs.clear();
    appNavigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  } finally {
    Future.delayed(const Duration(seconds: 3), () => _redirecting = false);
  }
  return response;
}

Future<http.Response> get(Uri url, {Map<String, String>? headers}) async =>
    _guard(await http.get(url, headers: headers));

Future<http.Response> post(Uri url,
        {Map<String, String>? headers, Object? body, Encoding? encoding}) async =>
    _guard(await http.post(url, headers: headers, body: body, encoding: encoding));
