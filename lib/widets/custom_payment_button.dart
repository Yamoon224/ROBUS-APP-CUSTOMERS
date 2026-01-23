import 'package:flutter/material.dart';
import 'package:robus/constant.dart';
import '../config.dart'; // Pour CommonVariable

class CustomPaymentButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double borderRadius;
  final double verticalPadding;
  final IconData? icon;
  final bool isLoading; // Nouvelle propriété
  final Color? loadingColor; // Couleur du loader
  final double loaderSize; // Taille du loader

  const CustomPaymentButton({
    super.key,
    required this.onPressed,
    this.label = 'Procéder au paiement',
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius = 12,
    this.verticalPadding = 18,
    this.icon = Icons.payment,
    this.isLoading = false, // Par défaut false
    this.loadingColor,
    this.loaderSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? CommonVariable.color,
          foregroundColor: foregroundColor ?? Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          shadowColor: (backgroundColor ?? CommonVariable.color).withOpacity(0.3),
          // Désactiver visuellement quand en chargement
          disabledBackgroundColor: (backgroundColor ?? CommonVariable.color)
              .withOpacity(isLoading ? 0.7 : 1.0),
          disabledForegroundColor: (foregroundColor ?? Colors.white)
              .withOpacity(isLoading ? 0.7 : 1.0),
        ),
        child: isLoading
            ? _buildLoadingIndicator()
            : _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) Icon(icon, size: 20),
        if (icon != null) const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: 'Roboto',
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: loaderSize,
          height: loaderSize,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: loadingColor ?? foregroundColor ?? Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'Chargement...',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFamily: 'Roboto',
            color: foregroundColor ?? Colors.white,
          ),
        ),
      ],
    );
  }
}