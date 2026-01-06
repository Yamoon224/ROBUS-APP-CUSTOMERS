import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageSelector extends StatelessWidget {
  final String label;
  final String? description;
  final XFile? image;
  final VoidCallback onTap;
  final double height;
  final Color? borderColor;
  final bool isRequired;
  final VoidCallback? onDelete;

  const ImageSelector({
    super.key,
    required this.label,
    this.description,
    this.isRequired = false,
    required this.image,
    required this.onTap,
    this.height = 150,
    this.borderColor,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final Color effectiveBorderColor =
        borderColor ?? (image != null ? Colors.blue : Colors.grey.shade300);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // LABEL avec indicateur requis
        Row(
          children: [
            Text(
              isRequired ? '$label *' : label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                fontFamily: 'Roboto',
                color: isRequired ? Colors.red.shade700 : Colors.black87,
              ),
            ),
            if (isRequired && image == null) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.red.shade200, width: 0.5),
                ),
                child: Text(
                  'Requis',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),

        // DESCRIPTION optionnelle
        if (description != null) ...[
          Text(
            description!,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontFamily: 'Roboto',
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
        ],

        // IMAGE CONTAINER
        Stack(
          children: [
            GestureDetector(
              onTap: onTap,
              child: Container(
                width: double.infinity,
                height: height,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: effectiveBorderColor,
                    width: image != null ? 2 : 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: image != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _buildImagePreview(),
                      )
                    : _buildEmptyState(),
              ),
            ),

            // Bouton supprimer si image existante
            if (image != null && onDelete != null)
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.red.shade600,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),

            // Indicateur de validation si image présente
            if (image != null)
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.green.shade600,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
          ],
        ),

        // Indicateur de statut (optionnel)
        if (image != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.check_circle,
                size: 12,
                color: Colors.green.shade600,
              ),
              const SizedBox(width: 4),
              Text(
                'Image ajoutée',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.green.shade700,
                  fontFamily: 'Roboto',
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildImagePreview() {
    return FutureBuilder<File>(
      future: Future.value(File(image!.path)),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingState();
        }
        
        if (snapshot.hasError || !snapshot.hasData) {
          return _buildErrorState();
        }
        
        final file = snapshot.data!;
        
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildErrorState();
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate,
          size: 40,
          color: Colors.grey.shade400,
        ),
        const SizedBox(height: 8),
        Text(
          'Cliquez pour ajouter',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Appuyez pour prendre une photo\nou choisir depuis la galerie',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade500,
            fontFamily: 'Roboto',
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  Widget _buildErrorState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.error_outline,
          size: 40,
          color: Colors.red.shade400,
        ),
        const SizedBox(height: 8),
        Text(
          'Erreur de chargement',
          style: TextStyle(
            fontSize: 14,
            color: Colors.red.shade600,
            fontFamily: 'Roboto',
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Réessayez ou choisissez une autre image',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade500,
            fontFamily: 'Roboto',
          ),
        ),
      ],
    );
  }
}