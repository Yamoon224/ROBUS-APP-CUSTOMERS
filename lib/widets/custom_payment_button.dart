import 'package:flutter/material.dart';
import 'package:robus/constant.dart';
import '../config.dart'; // Pour CommonVariable

class CustomPaymentButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double borderRadius;
  final double verticalPadding;
  final IconData? icon;

  const CustomPaymentButton({
    super.key,
    required this.onPressed,
    this.label = 'Procéder au paiement',
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius = 12,
    this.verticalPadding = 18,
    this.icon = Icons.payment,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? CommonVariable.color,
          foregroundColor: foregroundColor ?? Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          shadowColor: (backgroundColor ?? CommonVariable.color).withOpacity(
            0.3,
          ),
        ),
        child: Row(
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
        ),
      ),
    );
  }
}
