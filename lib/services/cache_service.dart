// lib/services/cache_service.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static const String _providersCacheKey = 'cached_providers';
  static const String _providersTimestampKey = 'providers_timestamp';
  static const Duration cacheDuration = Duration(hours: 24); 

  // Sauvegarder les providers en cache
  static Future<void> cacheProviders(Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = jsonEncode(data);
      await prefs.setString(_providersCacheKey, jsonString);
      await prefs.setString(_providersTimestampKey, DateTime.now().toIso8601String());
      debugPrint('✅ Providers mis en cache');
    } catch (e) {
      debugPrint('❌ Erreur cache providers: $e');
    }
  }

  // Récupérer les providers du cache
  static Future<Map<String, dynamic>?> getCachedProviders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_providersCacheKey);
      
      if (jsonString == null) {
        debugPrint('ℹ️ Pas de cache trouvé');
        return null;
      }

      // Vérifier si le cache est encore valide
      final timestamp = prefs.getString(_providersTimestampKey);
      if (timestamp != null) {
        final cacheTime = DateTime.parse(timestamp);
        final age = DateTime.now().difference(cacheTime);
        
        if (age > cacheDuration) {
          debugPrint('⚠️ Cache expiré (${age.inHours}h)');
          return null; // Cache expiré
        }
        
        debugPrint('✅ Cache valide (${age.inHours}h)');
      }

      return jsonDecode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('❌ Erreur lecture cache: $e');
      return null;
    }
  }

  // Vider le cache (utile pour forcer un rechargement)
  static Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_providersCacheKey);
      await prefs.remove(_providersTimestampKey);
      debugPrint('🗑️ Cache vidé');
    } catch (e) {
      debugPrint('❌ Erreur vidage cache: $e');
    }
  }
}