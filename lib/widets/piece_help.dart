import 'package:flutter/material.dart';

class PieceHelp extends StatelessWidget {
  final Map<String, dynamic> config;

  const PieceHelp({
    Key? key,
    required this.config,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final int photosRequired = config['photosRequired'] ?? 1;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: 16,
            color: Colors.blue.shade700,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              photosRequired == 1
                  ? 'Prenez une photo nette et bien éclairée. Les informations doivent être parfaitement visibles.'
                  : 'Prenez des photos nettes du recto et du verso. Assurez-vous que tous les détails sont visibles.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.blue.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
