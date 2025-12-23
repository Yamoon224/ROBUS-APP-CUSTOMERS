import 'package:flutter/material.dart';
import 'package:robus/settings/color.dart';

class OperatorCard extends StatelessWidget {
  final dynamic item;
  final VoidCallback? onTap;

  const OperatorCard({super.key, required this.item, this.onTap});

  String _getCategory(String name) {
    final n = name.toLowerCase();
    if (n.contains("orange") || n.contains("mtn") || n.contains("moov")) {
      return "Principal";
    }
    if (n.contains("wave") || n.contains("flooz")) {
      return "Money";
    }
    if (n.contains("expresso") || n.contains("telecel")) {
      return "Secondaire";
    }
    return "Autre";
  }

  Color _getCategoryColor(String cat, ColorScheme scheme) {
    switch (cat) {
      case "Principal":
        return const Color(0xFF4CAF50);
      case "Money":
        return const Color(0xFF1976D2);
      case "Secondaire":
        return const Color(0xFFFF9800);
      default:
        return scheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scheme = Theme.of(context).colorScheme;

    final String name = item["name"]?.toString() ?? "Opérateur";
    final String imageUrl = item["image"]?.toString() ?? "";
    final category = _getCategory(name);
    final color = _getCategoryColor(category, scheme);

    final double logoSize = (size.width * 0.18).clamp(45, 80);

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                  color: Colors.black.withOpacity(0.08),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // LOGO
                Container(
                  width: logoSize,
                  height: logoSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.surface,
                  ),
                  child: ClipOval(
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.image_not_supported,
                        size: logoSize * 0.6,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // NOM DU PROVIDER
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ---- BADGE TOP-RIGHT ----
          Positioned(
            top: 10,
            right: 10,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.check_circle_rounded,
                color: AppColors.blueAccent,
                size: 16,
              ),
            ),
          ),
          // Barre top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                gradient: LinearGradient(
                  colors: [color, color.withOpacity(0.5)],
                ),
              ),
            ),
          ),

          // Flèche bottom-right
          Positioned(
            bottom: 10,
            right: 10,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: scheme.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: scheme.primary.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
