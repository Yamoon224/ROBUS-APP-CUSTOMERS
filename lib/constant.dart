import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';

class CommonVariable {
  static String imgRoute = 'assets/images/';
  static String gifPath = 'assets/gifs/';
  static String svgPath = 'assets/svg/';
  static const iconSize = 25.0;
  static Color color = Color.fromRGBO(203, 120, 13, 1);
  static String prepaye = 'Prépayé';
  static String normal = 'Normal';
  static String telephone = 'Numéro de téléphone';
  static String decodeur = 'Décodeur';
  static const String cni = 'CNI';
  static const String permis = 'Permis';
  static const String carte = 'Carte';
  static const String passeport = 'Passeport';

  static List<Map<String, dynamic>> typePieceOptions = [
    {
      'label': 'CNI',
      'value': cni,
      'icon': Icons.badge_outlined,
      'description': 'Carte Nationale d\'Identité',
      'photosRequired': 2, // Recto + Verso
      'rectoLabel': 'Recto de la CNI',
      'versoLabel': 'Verso de la CNI',
    },
     {
      'label': 'Permis',
      'value': permis,
      'icon': Icons.badge_outlined,
      'description': 'Permis de conduire',
      'photosRequired': 2, 
      'rectoLabel': 'Recto du permis',
      'versoLabel': 'Verso du permis',
    },
     {
      'label': 'Carte',
      'value': carte,
      'icon': Icons.badge_outlined,
      'description': 'Carte consulaire',
      'photosRequired': 2, // Recto + Verso
      'rectoLabel': 'Recto de la carte',
      'versoLabel': 'Verso de la carte',
    },
    {
      'label': 'Passeport',
      'value': passeport,
      'icon': Icons.airplane_ticket_outlined,
      'description': 'Passeport international',
      'photosRequired': 1,
      'photoLabel': 'Page principale du passeport',
    },
    
  ];
  static final defaultPinTheme = PinTheme(
    width: 56,
    height: 56,
    decoration: BoxDecoration(
      border: Border.all(color: const Color.fromRGBO(234, 239, 243, 1)),
      borderRadius: BorderRadius.circular(20),
    ),
  );

  static final blackPinTheme = PinTheme(
    width: 56,
    height: 56,
    decoration: BoxDecoration(
      border: Border.all(color: Colors.black.withOpacity(.4)),
      borderRadius: BorderRadius.circular(20),
    ),
  );
}
