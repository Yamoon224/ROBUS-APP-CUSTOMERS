import 'package:flutter/widgets.dart';
import 'package:robus/constant.dart';
import 'package:robus/views/credit/operator.dart';
import 'package:robus/views/envoi/operator.dart';
import 'package:robus/views/envoi/pixel_innov_international_services.dart';
import 'package:robus/views/facture/operator.dart';
import 'package:robus/views/international/operator.dart';
import 'package:robus/views/rechargement/operator.dart';
import 'package:robus/views/retrait/operator.dart';
import 'package:robus/views/reloadUv/pixel_innov_services.dart';
import 'package:robus/views/versement/operator.dart';

/// ------------------------------------------------------------
/// CONFIG STRUCTURE
/// ------------------------------------------------------------
class ProviderConfig {
  final String image;
  final Widget Function(dynamic data) pageBuilder;

  const ProviderConfig({required this.image, required this.pageBuilder});
}

/// ------------------------------------------------------------
/// PROVIDER CONFIG MAP
/// clé = libellé venant de l’API
/// ------------------------------------------------------------
final Map<String, ProviderConfig> providerConfig = {
  "Transfert national": ProviderConfig(
    image: '${CommonVariable.imgRoute}share.png',
    pageBuilder: (data) => EnvoiOperatorPage(items: _toMapStringList(data)),
  ),

  "Factures": ProviderConfig(
    image: '${CommonVariable.imgRoute}paid.png',
    pageBuilder: (data) => FactureOperatorPage(items: _toList(data)),
  ),

  "Transfert international": ProviderConfig(
    image: '${CommonVariable.imgRoute}transfert.png',
    pageBuilder: (data) => TransfertOperatorPage(items: _toList(data)),
  ),

  "Versement bancaire": ProviderConfig(
    image: '${CommonVariable.imgRoute}virement-bancaire.png',
    pageBuilder: (data) => VersementOperatorPage(items: _toList(data)),
  ),

  "Rechargement de carte": ProviderConfig(
    image: '${CommonVariable.imgRoute}credit-card.png',
    pageBuilder: (data) => RechargementOperatorPage(items: _toList(data)),
  ),

  "Rechargement & commande de carte": ProviderConfig(
    image: '${CommonVariable.imgRoute}credit-card.png',
    pageBuilder: (data) => RechargementOperatorPage(items: _toList(data)),
  ),

   "Xbets": ProviderConfig(
    image: '${CommonVariable.imgRoute}credit-card.png',
    pageBuilder: (data) => RechargementOperatorPage(items: _toList(data)),
  ),

  "Commande de carte": ProviderConfig(
    image: '${CommonVariable.imgRoute}credit-card.png',
    pageBuilder: (data) => RechargementOperatorPage(items: _toList(data)),
  ),

  "Crédit téléphonique": ProviderConfig(
    image: '${CommonVariable.imgRoute}phone-call.png',
    pageBuilder: (data) => CreditOperatorPage(items: _toList(data)),
  ),

  "Retrait": ProviderConfig(
    image: '${CommonVariable.imgRoute}retrait.png',
    pageBuilder: (data) => DrawalOperatorPage(items: _toList(data)),
  ),

  "Dépôt zone": ProviderConfig(
    image: '${CommonVariable.imgRoute}reload-uv.png',
    pageBuilder: (data) => const PixelInnovServicesPage(),
  ),

  "International zone": ProviderConfig(
    image: '${CommonVariable.imgRoute}transfert.png',
    pageBuilder: (data) => const PixelInnovInternationalServicesPage(),
  ),
};

/// ------------------------------------------------------------
/// HELPERS DE CONVERSION
/// ------------------------------------------------------------

/// Convertit en Map<String, List<dynamic>>
Map<String, List<dynamic>> _toMapStringList(dynamic data) {
  if (data is Map<String, List<dynamic>>) {
    return data;
  }

  if (data is Map<String, dynamic>) {
    return data.map(
      (key, value) => MapEntry(key, value is List ? value : [value]),
    );
  }

  if (data is List) {
    return {'Transfert national': data};
  }

  return {
    'Transfert national': [data],
  };
}

/// Convertit en List<dynamic>
List<dynamic> _toList(dynamic data) {
  if (data is List) return data;
  if (data == null) return [];
  return [data];
}
