import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:robus/constant.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/views/auth/confirm.dart';
import 'package:robus/views/auth/login.dart';
import 'package:robus/widets/toast.dart';
import 'package:robus/widets/response.dart';
import 'package:robus/helpers/navigate.dart';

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

  List<Map<String, dynamic>> itemsPays = [];
  List<Map<String, dynamic>> itemsCities = [];
  
  Map<String, dynamic>? _selectedCountry;
  Map<String, dynamic>? _selectedCity;
  
  var indicatif = '';
  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _isCitiesLoading = false;

  final Color primaryColor = Color.fromRGBO(203, 120, 13, 1);

  // Contrôleurs pour la recherche DANS LES MODALS
  final TextEditingController _countrySearchController = TextEditingController();
  final TextEditingController _citySearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCountries();
  }

  Future<void> _loadCountries() async {
    setState(() => _isLoading = true);
    try {
      final data = await _databaseHelper.getCountry();
      setState(() {
        itemsPays = List<Map<String, dynamic>>.from(data);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      Toast().errorToast(context, 'Erreur de chargement des pays');
    }
  }

   Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCountry == null) {
      Toast().errorToast(context, 'Veuillez sélectionner un pays');
      return;
    }

    if (_selectedCity == null) {
      Toast().errorToast(context, 'Veuillez sélectionner une ville');
      return;
    }

    setState(() => _isSubmitting = true);
    Toast().loading();

    try {
      final data = await _databaseHelper.registerUser(
        _phoneController.text,
        _emailController.text,
        _selectedCountry!['name'],
        _selectedCity!['name'],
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

  Future<void> _loadCities(int countryId) async {
    if (countryId == 0) return;

    setState(() => _isCitiesLoading = true);
    try {
      final data = await _databaseHelper.getCities(countryId);
      setState(() {
        itemsCities = List<Map<String, dynamic>>.from(data);
        _isCitiesLoading = false;
      });
    } catch (e) {
      setState(() => _isCitiesLoading = false);
      Toast().errorToast(context, 'Erreur de chargement des villes');
    }
  }

  // Fonction pour filtrer les pays basée sur la recherche
  List<Map<String, dynamic>> _getFilteredCountries(String query) {
    if (query.isEmpty) return itemsPays;
    
    return itemsPays.where((country) {
      final name = country['name']?.toString().toLowerCase() ?? '';
      final phoneCode = country['phone_code']?.toString().toLowerCase() ?? '';
      return name.contains(query.toLowerCase()) ||
             phoneCode.contains(query.toLowerCase());
    }).toList();
  }

  // Fonction pour filtrer les villes basée sur la recherche
  List<Map<String, dynamic>> _getFilteredCities(String query) {
    if (query.isEmpty) return itemsCities;
    
    return itemsCities.where((city) {
      final name = city['name']?.toString().toLowerCase() ?? '';
      return name.contains(query.toLowerCase());
    }).toList();
  }

  void _resetCitySelection() {
    setState(() {
      _selectedCity = null;
      itemsCities = [];
    });
  }

  void _showCountrySelectionModal(BuildContext context) {
    // Réinitialiser la recherche
    _countrySearchController.clear();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.8,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Sélectionnez un pays',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Search field
                  TextField(
                    controller: _countrySearchController,
                    decoration: InputDecoration(
                      hintText: 'Rechercher un pays...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    onChanged: (value) {
                      setModalState(() {}); // Rebuild the modal with filtered results
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Countries list
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _getFilteredCountries(_countrySearchController.text).isEmpty
                            ? _buildEmptyState('Aucun pays trouvé')
                            : ListView.builder(
                                itemCount: _getFilteredCountries(_countrySearchController.text).length,
                                itemBuilder: (context, index) {
                                  final country = _getFilteredCountries(_countrySearchController.text)[index];
                                  return _buildCountryItem(country, context, setModalState);
                                },
                              ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCitySelectionModal(BuildContext context) {
    if (itemsCities.isEmpty) return;
    
    // Réinitialiser la recherche
    _citySearchController.clear();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.6,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Sélectionnez une ville',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  TextField(
                    controller: _citySearchController,
                    decoration: InputDecoration(
                      hintText: 'Rechercher une ville...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    onChanged: (value) {
                      setModalState(() {}); // Rebuild the modal with filtered results
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  Expanded(
                    child: _isCitiesLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _getFilteredCities(_citySearchController.text).isEmpty
                            ? _buildEmptyState('Aucune ville trouvée')
                            : ListView.builder(
                                itemCount: _getFilteredCities(_citySearchController.text).length,
                                itemBuilder: (context, index) {
                                  final city = _getFilteredCities(_citySearchController.text)[index];
                                  return _buildCityItem(city, context, setModalState);
                                },
                              ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCountryItem(
    Map<String, dynamic> country,
    BuildContext context,
    StateSetter setModalState,
  ) {
    final isSelected = _selectedCountry?['id'] == country['id'];
    
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.flag,
          color: primaryColor,
        ),
      ),
      title: Text(
        country['name'] ?? 'Pays inconnu',
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: country['phone_code'] != null
          ? Text('+${country['phone_code']}')
          : null,
      trailing: isSelected
          ? Icon(Icons.check_circle, color: primaryColor)
          : null,
      onTap: () {
        setState(() {
          _selectedCountry = country;
          indicatif = country['phone_code']?.toString() ?? '';
          _resetCitySelection();
          _loadCities(country['id']);
        });
        Navigator.pop(context);
      },
    );
  }

  Widget _buildCityItem(
    Map<String, dynamic> city,
    BuildContext context,
    StateSetter setModalState,
  ) {
    final isSelected = _selectedCity?['id'] == city['id'];
    
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.location_city,
          color: Colors.blue,
        ),
      ),
      title: Text(
        city['name'] ?? 'Ville inconnue',
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? Icon(Icons.check_circle, color: primaryColor)
          : null,
      onTap: () {
        setState(() {
          _selectedCity = city;
        });
        Navigator.pop(context);
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 60,
            color: Colors.grey.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionField({
    required String label,
    required String value,
    required IconData icon,
    required bool isLoading,
    required VoidCallback onTap,
    bool isDisabled = false,
    bool showError = false,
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
              color: isDisabled ? Colors.grey.shade100 : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: showError ? Colors.red : Colors.grey.shade300,
                width: showError ? 1.5 : 1,
              ),
              boxShadow: [
                if (!isDisabled)
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: isDisabled ? Colors.grey.shade400 : primaryColor,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          value,
                          style: TextStyle(
                            color: isDisabled
                                ? Colors.grey.shade500
                                : showError
                                    ? Colors.red
                                    : Colors.grey.shade800,
                            fontSize: 16,
                          ),
                        ),
                        if (label == 'Pays' && 
                            _selectedCountry != null && 
                            _selectedCountry!['phone_code'] != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '+${_selectedCountry!['phone_code']}',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (isLoading)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else if (isDisabled)
                    Icon(Icons.block, color: Colors.grey.shade400)
                  else
                    Icon(Icons.arrow_drop_down, color: primaryColor),
                ],
              ),
            ),
          ),
        ),
        if (showError && errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 8),
            child: Text(
              errorMessage,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
      ],
    );
  }

  // ... Reste du code build() inchangé (identique à la version précédente)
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
              stops: const [0.0, 0.8],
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
                          value: _selectedCountry?['name'] ?? 'Sélectionnez votre pays',
                          icon: Icons.flag_outlined,
                          isLoading: _isLoading,
                          onTap: () => _showCountrySelectionModal(context),
                          showError: _selectedCountry == null,
                          errorMessage: 'Veuillez sélectionner un pays',
                        ),

                        const SizedBox(height: 20),

                        // Sélection de la ville
                        if (_selectedCountry != null) ...[
                          _buildSelectionField(
                            label: 'Ville',
                            value: _selectedCity?['name'] ?? 
                                 (itemsCities.isEmpty 
                                    ? 'Aucune ville disponible' 
                                    : 'Sélectionnez votre ville'),
                            icon: Icons.location_city_outlined,
                            isLoading: _isCitiesLoading,
                            onTap: itemsCities.isNotEmpty
                                ? () => _showCitySelectionModal(context)
                                : () {},
                            isDisabled: itemsCities.isEmpty,
                            showError: _selectedCity == null,
                            errorMessage: itemsCities.isEmpty
                                ? 'Aucune ville disponible pour ce pays'
                                : 'Veuillez sélectionner une ville',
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

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _phoneFocus.dispose();
    _emailFocus.dispose();
    _countrySearchController.dispose();
    _citySearchController.dispose();
    super.dispose();
  }
}