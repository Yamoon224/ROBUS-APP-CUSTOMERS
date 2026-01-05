import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:robus/constant.dart';
import '../config.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String prefix;
  final String sufix;
  final String? hintText; // Ajouté
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onEditingComplete;
  final GestureTapCallback? onTap;
  final bool readOnly;
  final bool isRequired;
  final bool obscureText;
  final bool showCounter; // Ajouté
  final int? maxLength; // Ajouté
  final int? maxLines;
  final int? minLines;
  final bool enableInteractiveSelection; // Ajouté
  final TextCapitalization textCapitalization; // Ajouté

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.prefix = '',
    this.sufix = '',
    this.hintText,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    this.onEditingComplete,
    this.onTap,
    this.readOnly = false,
    this.isRequired = false,
    this.obscureText = false,
    this.showCounter = false,
    this.maxLength,
    this.maxLines = 1,
    this.minLines,
    this.enableInteractiveSelection = true,
    this.textCapitalization = TextCapitalization.none,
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
      maxLength: maxLength,
      enableInteractiveSelection: enableInteractiveSelection,
      textCapitalization: textCapitalization,
      onTap: onTap,
      onEditingComplete: onEditingComplete,
      buildCounter: showCounter
          ? (context,
                  {required currentLength,
                  required isFocused,
                  maxLength}) =>
              Text(
                '$currentLength/$maxLength',
                style: TextStyle(
                  color: currentLength == maxLength
                      ? Colors.green
                      : Colors.grey.shade600,
                  fontSize: 12,
                ),
              )
          : null,
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        hintText: hintText,
        labelStyle: TextStyle(
          color: isRequired ? Colors.red.shade700 : Colors.grey[700],
          fontFamily: 'Roboto',
        ),
        hintStyle: TextStyle(
          color: Colors.grey.shade500,
          fontSize: 14,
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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        filled: true,
        fillColor: readOnly ? Colors.grey.shade100 : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        errorMaxLines: 3, // Permet un message d'erreur plus long
      ),
      style: TextStyle(
        color: readOnly ? Colors.grey.shade700 : Colors.black87,
        fontSize: 16,
        fontFamily: 'Roboto',
      ),
      validator: validator,
      onChanged: onChanged,
    );
  }
}