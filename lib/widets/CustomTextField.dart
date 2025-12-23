import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:robus/constant.dart';
import '../config.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String prefix;
  final String sufix;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete; // Nouveau paramètre
  final GestureTapCallback? onTap; // Nouveau paramètre
  final bool readOnly;
  final bool isRequired;
  final bool obscureText; // Optionnel : pour les champs de mot de passe
  final int? maxLines; // Optionnel : pour les champs multilignes
  final int? minLines; // Optionnel

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.prefix = '',
    this.sufix = '',
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    this.onEditingComplete,
    this.onTap,
    this.readOnly = false,
    this.isRequired = false,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      readOnly: readOnly,
      obscureText: obscureText,
      maxLines: maxLines,
      minLines: minLines,
      onTap: onTap,
      onEditingComplete: onEditingComplete,
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        labelStyle: TextStyle(
          color: isRequired ? Colors.red.shade700 : Colors.grey[700],
          fontFamily: 'Roboto',
        ),
        prefixText: prefix,
        suffixText: sufix,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: CommonVariable.color, width: 2),
        ),
        filled: true,
        fillColor: readOnly ? Colors.grey.shade100 : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
      ),
      style: const TextStyle(
        color: Colors.black87,
        fontSize: 16,
        fontFamily: 'Roboto',
      ),
      validator: validator,
      onChanged: onChanged,
    );
  }
}
