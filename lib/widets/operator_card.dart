import 'package:flutter/material.dart';
import 'package:robus/settings/color.dart';

class OperatorCard extends StatelessWidget {
  final dynamic item;
  final VoidCallback? onTap;
  final bool showBadge;

  const OperatorCard({super.key, required this.item, this.onTap, this.showBadge = false});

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
    final bool isPixelInnov = item["is_pixel_innov"] == true;
    final category = _getCategory(name);
    final color = _getCategoryColor(category, scheme);

    // Largeur de carte ≈ (écran - marges - espaces) / nbColonnes
    // Pour 3 colonnes sur ~390px : ~107px/carte → contenu ~83px après padding 12*2
    final double cardContentWidth = (size.width - 80) / 3;
    final double logoSize = (cardContentWidth * 0.75).clamp(48, 72);

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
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
              mainAxisSize: MainAxisSize.min,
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

                const SizedBox(height: 8),

                // NOM DU PROVIDER
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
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
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: color,
                      ),
                    ),
                  ),
                ),

                if (showBadge) ...[
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isPixelInnov
                          ? const Color(0xFF2E7D32).withOpacity(0.12)
                          : Colors.grey.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isPixelInnov
                            ? const Color(0xFF2E7D32).withOpacity(0.4)
                            : Colors.grey.withOpacity(0.3),
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      isPixelInnov ? 'Dépôt direct' : 'Via Robus',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: isPixelInnov
                            ? const Color(0xFF2E7D32)
                            : Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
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
