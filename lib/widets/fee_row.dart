import 'package:flutter/material.dart';

class FeeRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;
  final Color? valueColor;
  final bool isBold;
  final bool isTotal;
  final bool showDivider;
  final EdgeInsetsGeometry padding;
  final TextStyle? labelStyle;
  final TextStyle? valueStyle;

  const FeeRow({
    Key? key,
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
    this.valueColor,
    this.isBold = false,
    this.isTotal = false,
    this.showDivider = false,
    this.padding = const EdgeInsets.symmetric(vertical: 6),
    this.labelStyle,
    this.valueStyle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    // Couleurs par défaut selon le contexte
    Color defaultLabelColor = isDarkMode ? Colors.grey[400]! : Colors.grey[700]!;
    Color defaultValueColor;
    
    if (valueColor != null) {
      defaultValueColor = valueColor!;
    } else if (isTotal) {
      defaultValueColor = theme.primaryColor;
    } else {
      defaultValueColor = isDarkMode ? Colors.green[300]! : Colors.green[700]!;
    }
    
    // Styles par défaut
    TextStyle defaultLabelStyle = TextStyle(
      fontFamily: 'Roboto',
      color: defaultLabelColor,
      fontSize: isTotal ? 15 : 14,
      fontWeight: isBold || isTotal ? FontWeight.w600 : FontWeight.normal,
      height: 1.3,
    );
    
    TextStyle defaultValueStyle = TextStyle(
      fontFamily: 'Roboto',
      fontSize: isTotal ? 17 : 15,
      fontWeight: isBold || isTotal ? FontWeight.w700 : FontWeight.w600,
      color: defaultValueColor,
      height: 1.3,
    );

    Widget rowContent = Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Icône optionnelle
          if (icon != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Icon(
                icon,
                size: 18,
                color: iconColor ?? theme.primaryColor,
              ),
            ),
          
          // Label
          Expanded(
            child: Text(
              label,
              style: labelStyle ?? defaultLabelStyle,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Valeur
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: valueStyle ?? defaultValueStyle,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
        ],
      ),
    );

    // Retourner avec ou sans divider
    if (showDivider) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          rowContent,
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Divider(
              height: 1,
              color: Colors.grey.shade300,
              thickness: 0.5,
            ),
          ),
        ],
      );
    }
    
    return rowContent;
  }
}

