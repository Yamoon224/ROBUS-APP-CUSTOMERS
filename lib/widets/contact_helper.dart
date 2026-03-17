import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

/// Ouvre le sélecteur de contacts et retourne le numéro sélectionné.
/// [onPhoneSelected] : callback qui reçoit le numéro nettoyé.
/// [onError] : callback pour les erreurs.
/// [onLoading] : callback pour gérer l'état loading (true/false)
Future<void> pickContact({
  required BuildContext context,
  required Function(String) onPhoneSelected,
  Function(String)? onError,
  Function(bool)? onLoading,
}) async {
  if (onLoading != null) onLoading(true);

  try {
    if (!await FlutterContacts.requestPermission()) {
      if (onError != null) onError("Permission refusée");
      return;
    }

    final Contact? contact = await FlutterContacts.openExternalPick();

    if (contact != null) {
      final fullContact = await FlutterContacts.getContact(
        contact.id,
        withProperties: true,
      );

      if (fullContact != null && fullContact.phones.isNotEmpty) {
        String phoneNumber = fullContact.phones.first.number;

        // Nettoyer le numéro
        phoneNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

        onPhoneSelected(phoneNumber);

        // SnackBar succès
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Contact sélectionné"),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        if (onError != null) onError("Ce contact n'a pas de numéro");
      }
    }
  } catch (e) {
    debugPrint("Erreur contact: $e");
    if (onError != null) onError("Erreur lors de la sélection du contact");
  } finally {
    if (onLoading != null) onLoading(false);
  }
}

