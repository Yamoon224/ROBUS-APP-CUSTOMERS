import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';
import 'package:robus/constant.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/home.dart';
import 'package:robus/views/user/pin.dart';
import 'package:robus/widets/toast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../config.dart';
import '../../helpers/navigate.dart';
import '../../providers/combine.dart';
import '../../widets/response.dart';

class UpdateAccountPage extends StatefulWidget {
  static const routeName = '/update';
  const UpdateAccountPage({super.key});

  @override
  State<UpdateAccountPage> createState() => _UpdateAccountPageState();
}

class _UpdateAccountPageState extends State<UpdateAccountPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  final FocusNode _firstnameFocus = FocusNode();
  final FocusNode _lastnameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();

  TextEditingController firstname = TextEditingController();
  TextEditingController lastname = TextEditingController();
  TextEditingController email = TextEditingController();

  late List itemsPays;
  late String userCountry;
  XFile? _image;
  String oldPin = '';
  bool pinCode = false;
  bool _isLoading = false;

  void _selectImage() async {
    final XFile? pickImage = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (pickImage != null) {
      setState(() => _image = pickImage);
    }
  }

  void _takePhoto() async {
    final XFile? photo = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (photo != null) {
      setState(() => _image = photo);
    }
  }

  Widget _buildProfileImage() {
    final combineProvider = Provider.of<CombineProvider>(context);
  String? userImage = combineProvider.user?['image'];

      String? imageUrl = userImage == null
          ? null
          : userImage.startsWith('http')
          ? userImage
          : '$path$userImage';

    Widget imageWidget;
    if (_image != null) {
      imageWidget = ClipRRect(
        borderRadius: BorderRadius.circular(60),
        child: Image.file(
          File(_image!.path),
          width: 120,
          height: 120,
          fit: BoxFit.cover,
        ),
      );
    } else if (combineProvider.user['image'] != null) {
      imageWidget = ClipRRect(
        borderRadius: BorderRadius.circular(60),
        child: Image.network(
          imageUrl ?? '',
          width: 120,
          height: 120,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(60),
              ),
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                      : null,
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) => _buildDefaultAvatar(),
        ),
      );
    } else {
      imageWidget = _buildDefaultAvatar();
    }

    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        Container(
          width: 130,
          height: 130,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: imageWidget,
        ),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).primaryColor,
            border: Border.all(color: Colors.white, width: 3),
          ),
          child: PopupMenuButton<String>(
            icon: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
            onSelected: (value) {
              if (value == 'gallery') {
                _selectImage();
              } else if (value == 'camera') {
                _takePhoto();
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'gallery',
                child: Row(
                  children: [
                    Icon(Icons.photo_library, size: 20),
                    SizedBox(width: 10),
                    Text('Galerie'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'camera',
                child: Row(
                  children: [
                    Icon(Icons.camera_alt, size: 20),
                    SizedBox(width: 10),
                    Text('Appareil photo'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: Colors.blue.shade100,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: SvgPicture.asset(
          '${CommonVariable.svgPath}user.svg',
          color: Colors.blue.shade600,
          height: 50,
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final prefs = await SharedPreferences.getInstance();
      final userData = json.decode(prefs.getString('userData') ?? '{}');

      if (pinCode && oldPin != userData['code']) {
        Toast().errorToast(context, 'Le code PIN est incorrect');
        setState(() => _isLoading = false);
        return;
      }

      if (pinCode && oldPin.isEmpty) {
        Toast().errorToast(context, 'Veuillez saisir votre code PIN actuel');
        setState(() => _isLoading = false);
        return;
      }

      if (pinCode) {
        // Navigation vers la modification du PIN
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => UpdatePinPage(
              firstname: firstname.text,
              lastname: lastname.text,
              email: email.text,
              oldPin: oldPin,
              picture: _image != null ? File(_image!.path) : null,
            ),
          ),
        );
      } else {
        // Mise à jour directe des informations
        Toast().loading();
        try {
          final data = await _databaseHelper.updateUser(
            firstname.text,
            lastname.text,
            email.text,
            null,
            null,
            fileName: _image != null ? File(_image!.path) : null,
          );

          Response().response(context, data, page: const HomePage());
        } catch (e) {
          Toast().errorToast(context, 'Une erreur est survenue');
        }
      }
      setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );
    firstname.text = combineProvider.user['firstname'] ?? '';
    lastname.text = combineProvider.user['lastname'] ?? '';
    email.text = combineProvider.user['email'] ?? '';
  }

  @override
  void dispose() {
    _firstnameFocus.dispose();
    _lastnameFocus.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.purpleColor, AppColors.purpleColor],
            ),
            image: DecorationImage(
              image: AssetImage('${CommonVariable.imgRoute}design.png'),
              fit: BoxFit.cover,
              opacity: 0.4,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // En-tête
                  Padding(
                    padding: const EdgeInsets.only(top: 20, bottom: 30),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Retour',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Section photo de profil
                  Center(
                    child: Column(
                      children: [
                        _buildProfileImage(),
                        const SizedBox(height: 10),
                        Text(
                          'Cliquez sur l\'icône pour modifier la photo',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Formulaire
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 15,
                          spreadRadius: 1,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(25),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Champ Prénom
                          _buildTextField(
                            controller: firstname,
                            focusNode: _firstnameFocus,
                          
                            label: 'Prénom',
                            icon: Icons.person_outline,
                            keyboardType: TextInputType.name,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Ce champ est obligatoire';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 20),

                          // Champ Nom
                          _buildTextField(
                            controller: lastname,
                            focusNode: _lastnameFocus,
                            label: 'Nom',
                            icon: Icons.person_outline,
                            keyboardType: TextInputType.name,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Ce champ est obligatoire';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 20),

                          // Champ Email
                          _buildTextField(
                            controller: email,
                            focusNode: _emailFocus,
                            label: 'Email',
                            icon: Icons.email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'L\'email est obligatoire';
                              }
                              if (!RegExp(
                                r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                              ).hasMatch(value)) {
                                return 'Email invalide';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 30),

                          // Switch pour modifier le PIN
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.lock_outline,
                                  color: theme.primaryColor,
                                  size: 24,
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Modifier le code PIN',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        'Activez cette option pour changer votre code secret',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Transform.scale(
                                  scale: 1.2,
                                  child: Switch(
                                    value: pinCode,
                                    onChanged: (value) {
                                      setState(() {
                                        pinCode = value;
                                        if (!value) {
                                          oldPin = '';
                                          FocusScope.of(context).unfocus();
                                        }
                                      });
                                    },
                                    activeThumbColor: theme.primaryColor,
                                    activeTrackColor: theme.primaryColor
                                        .withOpacity(0.3),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Champ PIN (conditionnel)
                          if (pinCode)
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: Center(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Code PIN actuel',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey.shade700,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Pinput(
                                      onCompleted: (pin) =>
                                          setState(() => oldPin = pin),
                                      onChanged: (value) => oldPin = value,
                                      obscureText: true,
                                      length: 4,
                                      defaultPinTheme: PinTheme(
                                        width: 56,
                                        height: 56,
                                        textStyle: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade50,
                                          border: Border.all(
                                            color: Colors.grey.shade300,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                      focusedPinTheme: PinTheme(
                                        width: 56,
                                        height: 56,
                                        textStyle: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                          color: theme.primaryColor,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(
                                            color: theme.primaryColor,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: theme.primaryColor
                                                  .withOpacity(0.1),
                                              blurRadius: 5,
                                              spreadRadius: 1,
                                            ),
                                          ],
                                        ),
                                      ),
                                      errorPinTheme: PinTheme(
                                        width: 56,
                                        height: 56,
                                        textStyle: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.red,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade50,
                                          border: Border.all(color: Colors.red),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Saisissez votre code PIN actuel pour vérification',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Boutons d'action
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isLoading
                              ? null
                              : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 20,
                            ),
                            side: const BorderSide(color: Colors.white),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Retour',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: Colors.white,
                            foregroundColor: theme.primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(
                                  pinCode ? 'Suivant' : 'Enregistrer',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required String label,
    required IconData icon,
    required TextInputType keyboardType,
    required String? Function(String?) validator,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      readOnly: true,
      keyboardType: keyboardType,
      style: TextStyle(
        fontSize: 16,
        color: isDark ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 16),
        prefixIcon: Icon(icon, color: Colors.grey.shade500),
        filled: true,
        
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: Theme.of(context).primaryColor,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 20,
        ),
      ),
      validator: validator,
    );
  }
}
