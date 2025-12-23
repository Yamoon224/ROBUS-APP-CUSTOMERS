import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:robus/constant.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/views/auth/confirm.dart';
import 'package:robus/views/auth/login.dart';
import 'package:robus/widets/toast.dart';
import 'package:search_page/search_page.dart';
import '../../helpers/navigate.dart';
import '../../widets/response.dart';

class RegisterPage extends StatefulWidget {
  static const routeName = '/register';
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();

  List itemsPays = [];
  List newItemsCities = [];
  String selectedCountry = 'Sélectionnez votre pays';
  String selectedCity = 'Sélectionnez votre ville';
  var indicatif = '';
  bool _isLoading = false;
  bool _isCountrySelected = false;
  bool _isSubmitting = false;

  final Color primaryColor = Color.fromRGBO(203, 120, 13, 1);

  Future<void> getCities(int id) async {
    if (id == 0) return;

    setState(() => _isLoading = true);
    try {
      final data = await _databaseHelper.getCities(id);
      setState(() {
        newItemsCities = data;
        selectedCity = data.isNotEmpty
            ? 'Sélectionnez votre ville'
            : 'Aucune ville disponible';
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      Toast().errorToast(context, 'Erreur de chargement des villes');
    }
  }

  Future<void> getPays() async {
    setState(() => _isLoading = true);
    try {
      final data = await _databaseHelper.getCountry();
      setState(() {
        itemsPays = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      Toast().errorToast(context, 'Erreur de chargement des pays');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedCountry == 'Sélectionnez votre pays') {
      Toast().errorToast(context, 'Veuillez sélectionner un pays');
      return;
    }

    if (selectedCity == 'Sélectionnez votre ville' ||
        selectedCity == 'Aucune ville disponible') {
      Toast().errorToast(context, 'Veuillez sélectionner une ville');
      return;
    }

    setState(() => _isSubmitting = true);
    Toast().loading();

    try {
      final data = await _databaseHelper.registerUser(
        _phoneController.text,
        _emailController.text,
        selectedCountry,
        selectedCity,
      );

      EasyLoading.dismiss();
      setState(() => _isSubmitting = false);

      if (data['success']) {
        Response().response(
          context,
          data,
          dialog: false,
          page: ConfirmPage(phone: _phoneController.text),
        );
      } else {
        Response().response(context, data, dialog: false);
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      EasyLoading.dismiss();
      Toast().errorToast(context, 'Erreur lors de l\'inscription');
    }
  }

  @override
  void initState() {
    super.initState();
    getPays();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: WillPopScope(
        onWillPop: () async => false,
        child: Container(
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
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: size.height * 0.08),

                // Logo/Title Section
                Container(
                  margin: const EdgeInsets.only(bottom: 30),
                  child: Column(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: primaryColor.withOpacity(0.2),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.withOpacity(0.15),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.person_add_alt_1_outlined,
                          size: 30,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "Rejoignez-nous !",
                        style: TextStyle(
                          color: Colors.grey.shade800,
                          fontSize: 28,
                          fontFamily: 'Roboto-Bold',
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Créez votre compte en quelques étapes",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),

                // Form Section
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 24,
                        spreadRadius: 1,
                        offset: const Offset(0, 8),
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 6,
                        spreadRadius: 0,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Sélection du pays
                        _buildSelectionField(
                          label: 'Pays',
                          value: selectedCountry,
                          icon: Icons.flag_outlined,
                          isLoading: _isLoading,
                          onTap: () => _showCountrySearch(context),
                          isError: selectedCountry == 'Sélectionnez votre pays',
                        ),

                        const SizedBox(height: 20),

                        // Sélection de la ville
                        if (_isCountrySelected && itemsPays.isNotEmpty) ...[
                          _buildSelectionField(
                            label: 'Ville',
                            value: selectedCity,
                            icon: Icons.location_city_outlined,
                            isLoading: _isLoading,
                            onTap: newItemsCities.isNotEmpty
                                ? () => _showCitySearch(context)
                                : null,
                            isDisabled: newItemsCities.isEmpty,
                            isError: selectedCity == 'Sélectionnez votre ville' ||
                                selectedCity == 'Aucune ville disponible',
                            errorMessage: newItemsCities.isEmpty
                                ? 'Aucune ville disponible'
                                : null,
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Champ téléphone
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Numéro de téléphone',
                              style: TextStyle(
                                color: Colors.grey.shade800,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _phoneController,
                              focusNode: _phoneFocus,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Ex: 0701234567',
                                hintStyle: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 15,
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: primaryColor,
                                    width: 2,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Colors.red,
                                  ),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Colors.red,
                                    width: 2,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                  horizontal: 20,
                                ),
                                prefixIcon: Icon(
                                  Icons.phone_outlined,
                                  color: Colors.grey.shade600,
                                  size: 22,
                                ),
                                prefixText: indicatif.isNotEmpty
                                    ? '$indicatif '
                                    : null,
                                prefixStyle: const TextStyle(
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w500,
                                ),
                                suffixIcon: _phoneController.text.isNotEmpty
                                    ? GestureDetector(
                                        onTap: () {
                                          _phoneController.clear();
                                          setState(() {});
                                        },
                                        child: Icon(
                                          Icons.clear,
                                          color: Colors.grey.shade400,
                                          size: 20,
                                        ),
                                      )
                                    : null,
                              ),
                              onChanged: (_) => setState(() {}),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Ce champ est requis';
                                } else if (value.length < 8) {
                                  return 'Numéro trop court';
                                } else if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                                  return 'Veuillez entrer uniquement des chiffres';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Champ email
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Adresse email',
                              style: TextStyle(
                                color: Colors.grey.shade800,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _emailController,
                              focusNode: _emailFocus,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                              decoration: InputDecoration(
                                hintText: 'exemple@email.com',
                                hintStyle: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 15,
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: primaryColor,
                                    width: 2,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Colors.red,
                                  ),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: const BorderSide(
                                    color: Colors.red,
                                    width: 2,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                  horizontal: 20,
                                ),
                                prefixIcon: Icon(
                                  Icons.email_outlined,
                                  color: Colors.grey.shade600,
                                  size: 22,
                                ),
                                suffixIcon: _emailController.text.isNotEmpty
                                    ? GestureDetector(
                                        onTap: () {
                                          _emailController.clear();
                                          setState(() {});
                                        },
                                        child: Icon(
                                          Icons.clear,
                                          color: Colors.grey.shade400,
                                          size: 20,
                                        ),
                                      )
                                    : null,
                              ),
                              onChanged: (_) => setState(() {}),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Ce champ est requis';
                                } else if (!RegExp(
                                  r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                ).hasMatch(value)) {
                                  return 'Veuillez entrer un email valide';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),

                        const SizedBox(height: 32),

                        // Conditions d'utilisation
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              color: Colors.green,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'En vous inscrivant, vous acceptez nos conditions d\'utilisation et notre politique de confidentialité.',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 32),

                        // Bouton d'inscription
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isSubmitting ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 6,
                              shadowColor: primaryColor.withOpacity(0.4),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 20,
                                horizontal: 24,
                              ),
                            ),
                            child: _isSubmitting
                                ? SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 3,
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.person_add, size: 22),
                                      const SizedBox(width: 12),
                                      Text(
                                        'Créer mon compte',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Divider
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: Colors.grey.shade300,
                                thickness: 1,
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'Déjà inscrit ?',
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: Colors.grey.shade300,
                                thickness: 1,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Bouton de connexion
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Helper.nextPage(context, const LoginPage());
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: primaryColor,
                              side: BorderSide(
                                color: primaryColor,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 18,
                                horizontal: 24,
                              ),
                            ),
                            icon: Icon(Icons.login, size: 22),
                            label: Text(
                              'Se connecter',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Sécurité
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
                            Icons.verified_user_outlined,
                            size: 16,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Inscription sécurisée',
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
                        'Vos données personnelles sont protégées et cryptées',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Footer
                Text(
                  '© ${DateTime.now().year} Robus. Tous droits réservés.',
                  style: TextStyle(
                    color: Colors.grey.shade500,
                    fontSize: 13,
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

  Widget _buildSelectionField({
    required String label,
    required String value,
    required IconData icon,
    required bool isLoading,
    required VoidCallback? onTap,
    bool isDisabled = false,
    bool isError = false,
    String? errorMessage,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey.shade800,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: isDisabled ? null : onTap,
          child: Container(
            decoration: BoxDecoration(
              color: isDisabled
                  ? Colors.grey.shade100
                  : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isError
                    ? Colors.red
                    : isDisabled
                        ? Colors.grey.shade300
                        : Colors.grey.shade300,
                width: isError ? 1.5 : 1,
              ),
              boxShadow: [
                if (onTap != null && !isDisabled)
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: ListTile(
              leading: Icon(
                icon,
                color: isDisabled
                    ? Colors.grey.shade400
                    : isError
                        ? Colors.red
                        : Colors.grey.shade600,
                size: 22,
              ),
              title: Text(
                value,
                style: TextStyle(
                  color: isDisabled
                      ? Colors.grey.shade500
                      : isError
                          ? Colors.red
                          : value.startsWith('Sélectionnez') ||
                                  value == 'Aucune ville disponible'
                              ? Colors.grey.shade500
                              : Colors.grey.shade800,
                  fontSize: 16,
                ),
              ),
              trailing: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.grey,
                      ),
                    )
                  : isDisabled
                      ? Icon(
                          Icons.block,
                          color: Colors.grey.shade400,
                          size: 20,
                        )
                      : Icon(
                          Icons.arrow_drop_down,
                          color: isError ? Colors.red : Colors.grey.shade600,
                        ),
            ),
          ),
        ),
        if (errorMessage != null && isError)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 8),
            child: Text(
              errorMessage,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 13,
              ),
            ),
          ),
      ],
    );
  }

  void _showCountrySearch(BuildContext context) {
    showSearch(
      context: context,
      delegate: SearchPage(
        items: itemsPays,
        searchLabel: 'Rechercher un pays',
        suggestion: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.search,
                size: 60,
                color: Colors.grey.withOpacity(0.5),
              ),
              const SizedBox(height: 10),
              Text(
                'Tapez pour rechercher un pays',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        failure: const Center(
          child: Text(
            'Aucun pays trouvé',
            style: TextStyle(fontSize: 16),
          ),
        ),
        filter: (value) => [value['name']],
        builder: (value) => ListTile(
          leading: const Icon(Icons.flag_outlined),
          title: Text(value['name']),
          subtitle: value['phone_code'] != null
              ? Text('+${value['phone_code']}')
              : null,
          onTap: () {
            Navigator.pop(context);
            setState(() {
              selectedCountry = value['name'];
              _isCountrySelected = true;
              indicatif = value['phone_code'] ?? '';
              getCities(value['id']);
            });
          },
        ),
        barTheme: ThemeData(
          appBarTheme: AppBarTheme(
            backgroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Colors.black),
            titleTextStyle: const TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
            elevation: 0,
            surfaceTintColor: Colors.white,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
          ),
        ),
      ),
    );
  }

  void _showCitySearch(BuildContext context) {
    if (newItemsCities.isEmpty) return;

    showSearch(
      context: context,
      delegate: SearchPage(
        items: newItemsCities,
        searchLabel: 'Rechercher une ville',
        suggestion: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.location_city_outlined,
                size: 60,
                color: Colors.grey.withOpacity(0.5),
              ),
              const SizedBox(height: 10),
              Text(
                'Tapez pour rechercher une ville',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        failure: const Center(
          child: Text(
            'Aucune ville trouvée',
            style: TextStyle(fontSize: 16),
          ),
        ),
        filter: (value) => [value['name']],
        builder: (value) => ListTile(
          leading: const Icon(Icons.location_city_outlined),
          title: Text(value['name']),
          onTap: () {
            Navigator.pop(context);
            setState(() {
              selectedCity = value['name'];
            });
          },
        ),
        barTheme: ThemeData(
          appBarTheme: AppBarTheme(
            backgroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Colors.black),
            titleTextStyle: const TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
            elevation: 0,
            surfaceTintColor: Colors.white,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor, width: 2),
            ),
          ),
        ),
      ),
    );
  }
}