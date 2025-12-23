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
