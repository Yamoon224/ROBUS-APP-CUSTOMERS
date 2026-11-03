import 'dart:io';

import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

/// Vérifie via le Play Store si une nouvelle version est disponible
/// et propose la mise à jour directement dans l'app (Android uniquement).
class AppUpdateService {
  AppUpdateService._();

  static bool _checking = false;
  static bool _promptShown = false;

  static Future<void> checkForUpdate(BuildContext context) async {
    if (!Platform.isAndroid || _checking) return;
    _checking = true;
    try {
      final info = await InAppUpdate.checkForUpdate();

      // Mise à jour déjà téléchargée : proposer de redémarrer
      if (info.installStatus == InstallStatus.downloaded) {
        if (context.mounted) _showRestartSnack(context);
        return;
      }

      // Une mise à jour d'abord démarrée mais interrompue : la reprendre
      if (info.updateAvailability ==
          UpdateAvailability.developerTriggeredUpdateInProgress) {
        await InAppUpdate.performImmediateUpdate();
        return;
      }

      if (info.updateAvailability != UpdateAvailability.updateAvailable) return;
      if (_promptShown) return;
      _promptShown = true;

      if (info.immediateUpdateAllowed) {
        // Écran de mise à jour plein écran géré par Google Play
        await InAppUpdate.performImmediateUpdate();
      } else if (info.flexibleUpdateAllowed) {
        final result = await InAppUpdate.startFlexibleUpdate();
        if (result == AppUpdateResult.success && context.mounted) {
          _showRestartSnack(context);
        }
      }
    } catch (e) {
      // Échec silencieux : app non installée depuis le Play Store, hors-ligne, etc.
      debugPrint('Vérification mise à jour impossible: $e');
    } finally {
      _checking = false;
    }
  }

  static void _showRestartSnack(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Une mise à jour est prête à être installée.'),
        duration: const Duration(days: 1),
        action: SnackBarAction(
          label: 'REDÉMARRER',
          onPressed: () => InAppUpdate.completeFlexibleUpdate(),
        ),
      ),
    );
  }
}
