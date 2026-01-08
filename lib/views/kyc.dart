// ignore_for_file: use_build_context_synchronously, prefer_typing_uninitialized_variables, curly_braces_in_flow_control_structures
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:robus/views/home.dart';
import 'package:robus/widets/response.dart';
import 'package:robus/widets/toast.dart';
import '../constant.dart';
import '../db/databaseHelper.dart';
import '../providers/combine.dart';

class KYCPage extends StatefulWidget {
  static const routeName = '/kyc';

  const KYCPage({super.key});

  @override
  State<KYCPage> createState() => _KYCPageState();
}

class _KYCPageState extends State<KYCPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  
  XFile? _selfieImage;
  XFile? _rectoImage;
  XFile? _versoImage;
  
  bool _isSubmitting = false;
  final Color _primaryColor = Color.fromRGBO(203, 120, 13, 1);
  final Color _successColor = Color.fromRGBO(12, 105, 22, 1);

  List<String> _uploadedImages = [];

  Future<void> _pickSelfie() async {
    try {
      final XFile? pickedImage = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 90,
        maxWidth: 1080,
      );
      
      if (pickedImage != null) {
        setState(() => _selfieImage = pickedImage);
      }
    } catch (e) {
      context.showErrorToast('Erreur lors de la prise de photo');
    }
  }

 
   Future<void> _pickRecto(ImageSource source) async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 800,
      maxHeight: 800,
    );
    if (pickedImage != null) {
      setState(() => _rectoImage = pickedImage);
    }
  }

   Future<void> _pickVerso(ImageSource source) async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 800,
      maxHeight: 800,
    );
    if (pickedImage != null) {
      setState(() => _versoImage = pickedImage);
    }
  }


  Future<void> _showImageSourceDialog() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sélectionner une image'),
        content: const Text('Choisissez la source de l\'image'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _pickRecto(ImageSource.gallery);
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.photo_library_outlined),
                SizedBox(width: 8),
                Text('Galerie'),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _pickRecto(ImageSource.camera);
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.camera_alt_outlined),
                SizedBox(width: 8),
                Text('Caméra'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showImageSourceDialog1() async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sélectionner une image'),
        content: const Text('Choisissez la source de l\'image'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _pickVerso(ImageSource.gallery);
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.photo_library_outlined),
                SizedBox(width: 8),
                Text('Galerie'),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _pickVerso(ImageSource.camera);
            },
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.camera_alt_outlined),
                SizedBox(width: 8),
                Text('Caméra'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage({
    required ImageSource source,
    required Function(XFile) onPicked,
  }) async {
    try {
      final XFile? pickedImage = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 1080,
      );
      
      if (pickedImage != null) {
        onPicked(pickedImage);
      }
    } catch (e) {
      context.showErrorToast('Erreur lors de la sélection de l\'image');
    }
  }

  Widget _buildImageUploadCard({
    required String title,
    required String description,
    required Widget? image,
    required bool isUploaded,
    required VoidCallback onTap,
    Color? borderColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(
            color: borderColor ?? Colors.grey.shade200,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isUploaded
                          ? _successColor.withOpacity(0.1)
                          : _primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isUploaded ? Icons.check_circle_rounded : Icons.cloud_upload_rounded,
                      color: isUploaded ? _successColor : _primaryColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey.shade900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isUploaded)
                    Icon(
                      Icons.add_circle_outline_rounded,
                      color: _primaryColor,
                      size: 24,
                    ),
                ],
              ),
            ),

            // Image preview or upload prompt
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: isUploaded ? Colors.grey.shade50 : Colors.white,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: image ??
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.photo_camera_back_rounded,
                          size: 48,
                          color: Colors.grey.shade300,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Cliquez pour ${title.toLowerCase()}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview(File? file, String? networkUrl, bool isSelfie) {
    if (file != null) {
      return ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        child: Image.file(
          file,
          fit: BoxFit.cover,
          width: double.infinity,
          height: 200,
        ),
      );
    } else if (networkUrl != null && networkUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
        child: Image.network(
          networkUrl,
          fit: isSelfie ? BoxFit.cover : BoxFit.contain,
          width: double.infinity,
          height: 200,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
                color: _primaryColor,
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey.shade100,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline_rounded,
                      color: Colors.grey.shade400,
                      size: 40,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Image non disponible',
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    } else {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_camera_back_rounded,
              size: 48,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 12),
            Text(
              'Cliquez pour ajouter',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }
  }

  bool _canSubmit() {
    return (_selfieImage != null || 
            (_uploadedImages.contains('selfie') && _selfieImage == null)) &&
           (_rectoImage != null || 
            (_uploadedImages.contains('recto') && _rectoImage == null)) &&
           (_versoImage != null || 
            (_uploadedImages.contains('verso') && _versoImage == null));
  }

  Future<void> _submit() async {
    if (!_canSubmit()) {
      context.showErrorToast(
        'Veuillez télécharger toutes les photos requises',
      );
      return;
    }

    setState(() => _isSubmitting = true);
    context.showLoading(message: 'Vérification en cours...');

    try {
      final data = await _databaseHelper.kyc(
        recto: _rectoImage != null ? File(_rectoImage!.path) : null,
        verso: _versoImage != null ? File(_versoImage!.path) : null,
        picture: _selfieImage != null ? File(_selfieImage!.path) : null,
      );
      
      if (data['success'] == true) {
        Response().response(context, data, page: const HomePage());
      } else {
        Response().response(context, data, dialog: false);
      }
    } catch (e) {
      context.showErrorToast('Erreur lors de la vérification KYC');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final combineProvider = Provider.of<CombineProvider>(context);
    final kyc = combineProvider.kyc;

    // Mettre à jour les images déjà téléchargées
    if (kyc != null) {
      _uploadedImages = [];
      if (kyc['image'] != null) _uploadedImages.add('selfie');
      if (kyc['screen'] != null) _uploadedImages.add('recto');
      if (kyc['screen_back'] != null) _uploadedImages.add('verso');
    }

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromRGBO(255, 250, 245, 1),
              Color.fromRGBO(255, 240, 225, 1),
            ],
            stops: [0.0, 0.8],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Container(
                  margin: const EdgeInsets.only(bottom: 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: _primaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Vérification KYC',
                        style: TextStyle(
                          color: Colors.grey.shade900,
                          fontSize: 32,
                          fontFamily: 'Roboto-Bold',
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Terminez votre vérification d\'identité',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),

                // Guide d'information
                Container(
                  margin: const EdgeInsets.only(bottom: 32),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: _primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _primaryColor.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.verified_user_rounded,
                        color: _primaryColor,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Cette vérification est requise pour accéder à tous les services et garantir la sécurité de votre compte.',
                          style: TextStyle(
                            color: Colors.grey.shade800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Photo selfie
                _buildImageUploadCard(
                  title: 'Photo de profil',
                  description: 'Prenez un selfie clair et récent',
                  image: _buildImagePreview(
                    _selfieImage != null ? File(_selfieImage!.path) : null,
                    kyc?['image'],
                    true,
                  ),
                  isUploaded: _selfieImage != null || kyc?['image'] != null,
                  onTap: _pickSelfie,
                  borderColor: _selfieImage != null || kyc?['image'] != null
                      ? _successColor
                      : null,
                ),

                // Recto de la pièce
                _buildImageUploadCard(
                  title: 'Recto de la pièce',
                  description: 'Photo de la face avant de votre pièce d\'identité',
                  image: _buildImagePreview(
                    _rectoImage != null ? File(_rectoImage!.path) : null,
                    kyc?['screen'],
                    false,
                  ),
                  isUploaded: _rectoImage != null || kyc?['screen'] != null,
                  onTap: _showImageSourceDialog,
                  borderColor: _rectoImage != null || kyc?['screen'] != null
                      ? _successColor
                      : null,
                ),

                // Verso de la pièce
                _buildImageUploadCard(
                  title: 'Verso de la pièce',
                  description: 'Photo de la face arrière de votre pièce d\'identité',
                  image: _buildImagePreview(
                    _versoImage != null ? File(_versoImage!.path) : null,
                    kyc?['screen_back'],
                    false,
                  ),
                  isUploaded: _versoImage != null || kyc?['screen_back'] != null,
                  onTap: _showImageSourceDialog1,
                  borderColor: _versoImage != null || kyc?['screen_back'] != null
                      ? _successColor
                      : null,
                ),

                const SizedBox(height: 32),

                // Conseil de sécurité
                Container(
                  margin: const EdgeInsets.only(bottom: 32),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.grey.shade200,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.security_outlined,
                        size: 20,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Assurez-vous que toutes les informations sur vos photos soient lisibles et non obscurcies.',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Boutons d'action
                Row(
                  children: [
                    // Bouton retour
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey.shade700,
                          side: BorderSide(
                            color: Colors.grey.shade400,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 24,
                          ),
                          backgroundColor: Colors.white,
                        ),
                        child: const Text(
                          'Retour',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Bouton envoyer
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isSubmitting || !_canSubmit() ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _canSubmit() ? _primaryColor : Colors.grey.shade300,
                          foregroundColor: Colors.white,
                          elevation: _canSubmit() ? 6 : 0,
                          shadowColor: _primaryColor.withOpacity(0.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 24,
                          ),
                        ),
                        child: _isSubmitting
                            ? SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'Soumettre',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // Footer
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.grey.shade200,
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.lock_clock_outlined,
                            size: 16,
                            color: _primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Traitement sécurisé',
                            style: TextStyle(
                              color: Colors.grey.shade800,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Vos documents sont traités de manière sécurisée et cryptée',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}