// ignore_for_file: prefer_typing_uninitialized_variables, avoid_function_literals_in_foreach_calls, use_build_context_synchronously, curly_braces_in_flow_control_structures
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/views/auth/login.dart';
import 'package:robus/widets/toast.dart';
import '../../widets/response.dart';

class UpdatePassword extends StatefulWidget {
  static const routeName = '/password';
  const UpdatePassword({super.key});

  @override
  State<UpdatePassword> createState() => _UpdatePasswordState();
}

class _UpdatePasswordState extends State<UpdatePassword> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  
  List<Map<String, dynamic>> itemsPays = [];
  String userCountry = 'Sélectionnez votre pays';
  String countryFlag = '🌍';
  var indicatif;
  int? countryId;
  bool _isLoading = false;
  bool _isSubmitting = false;
  
  final Color primaryColor = Color.fromRGBO(203, 120, 13, 1);
  final Color backgroundColor = Color.fromRGBO(255, 250, 245, 1);
  final Color cardColor = Colors.white;
  final Color textColor = Color.fromRGBO(51, 51, 51, 1);
  final Color secondaryTextColor = Color.fromRGBO(102, 102, 102, 1);

  // Contrôleur pour la recherche dans le modal
  final TextEditingController _countrySearchController = TextEditingController();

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

  String _getFlagEmoji(String isoCode) {
    if (isoCode.length != 2) return '🌍';
    
    final codePoints = isoCode
        .toUpperCase()
        .split('')
        .map((char) => 127397 + char.codeUnitAt(0))
        .toList();
    
    return String.fromCharCodes(codePoints);
  }

  void _onCountrySelected(Map<String, dynamic> country) {
    setState(() {
      userCountry = country['name'];
      countryFlag = _getFlagEmoji(country['iso_code'] ?? '');
      indicatif = country['indecative'] ?? country['phone_code'] ?? '';
      countryId = country['id'];
      
      // Clear previous input when country changes
      _phoneController.clear();
      _emailController.clear();
    });
  }

  // Fonction pour filtrer les pays basée sur la recherche
  List<Map<String, dynamic>> _getFilteredCountries(String query) {
    if (query.isEmpty) return itemsPays;
    
    return itemsPays.where((country) {
      final name = country['name']?.toString().toLowerCase() ?? '';
      final phoneCode = country['indecative']?.toString().toLowerCase() ?? 
                       country['phone_code']?.toString().toLowerCase() ?? '';
      final isoCode = country['iso_code']?.toString().toLowerCase() ?? '';
      
      return name.contains(query.toLowerCase()) ||
             phoneCode.contains(query.toLowerCase()) ||
             isoCode.contains(query.toLowerCase());
    }).toList();
  }

  void _showCountrySelectionModal(BuildContext context) {
    if (itemsPays.isEmpty) {
      Toast().errorToast(context, 'Chargement des pays en cours...');
      return;
    }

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
                          color: textColor,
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
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: primaryColor,
                          width: 2,
                        ),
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

  Widget _buildCountryItem(
    Map<String, dynamic> country,
    BuildContext context,
    StateSetter setModalState,
  ) {
    final isSelected = countryId == country['id'];
    final flagEmoji = _getFlagEmoji(country['iso_code'] ?? '');
    final countryIndicatif = country['indecative'] ?? country['phone_code'] ?? '';
    
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: primaryColor.withOpacity(0.1),
        child: Text(
          flagEmoji,
          style: const TextStyle(fontSize: 16),
        ),
      ),
      title: Text(
        country['name'] ?? 'Pays inconnu',
        style: TextStyle(
          color: textColor,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: countryIndicatif.isNotEmpty
          ? Text(
              countryIndicatif,
              style: TextStyle(color: secondaryTextColor),
            )
          : null,
      trailing: isSelected
          ? Icon(Icons.check_circle, color: primaryColor)
          : Icon(Icons.chevron_right, color: primaryColor),
      onTap: () {
        _onCountrySelected(country);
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
            color: secondaryTextColor.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              color: secondaryTextColor,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (countryId == null) {
      Toast().errorToast(context, 'Veuillez sélectionner un pays');
      return;
    }

    setState(() => _isSubmitting = true);
    EasyLoading.show(status: 'Envoi en cours...');
    
    try {
      final String contact = indicatif == '+225' 
          ? '$indicatif${_phoneController.text}'
          : _emailController.text;
      
      final data = await _databaseHelper.updatePassword(countryId!, contact);
      EasyLoading.dismiss();
      
      if (data['success'] == true) {
        Response().response(context, data, page: const LoginPage());
      } else {
        Toast().errorToast(context, 'Erreur lors de l\'envoi');
      }
    } catch (e) {
      EasyLoading.dismiss();
      Toast().errorToast(context, 'Erreur de connexion: $e');
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSmallScreen = size.width < 380;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isSmallScreen ? 20 : 24,
              vertical: 32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Header avec logo et titre
                Container(
                  margin: const EdgeInsets.only(bottom: 32),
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
                          Icons.lock_reset,
                          size: 32,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "Réinitialiser votre mot de passe",
                        style: TextStyle(
                          color: textColor,
                          fontSize: isSmallScreen ? 24 : 28,
                          fontFamily: 'Roboto-Bold',
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Entrez vos informations pour recevoir un lien de réinitialisation",
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: isSmallScreen ? 14 : 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Carte du formulaire
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: cardColor,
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
                        // Sélecteur de pays
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pays',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: () => _showCountrySelectionModal(context),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 18,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: countryId == null
                                        ? Colors.grey.shade300
                                        : primaryColor.withOpacity(0.3),
                                    width: countryId == null ? 1.5 : 2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: primaryColor.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Center(
                                        child: Text(
                                          countryFlag,
                                          style: const TextStyle(fontSize: 20),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            userCountry,
                                            style: TextStyle(
                                              color: countryId == null
                                                  ? secondaryTextColor
                                                  : textColor,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                          if (indicatif != null && indicatif.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 2),
                                              child: Text(
                                                indicatif,
                                                style: TextStyle(
                                                  color: primaryColor,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_drop_down,
                                      color: primaryColor,
                                      size: 28,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (_isLoading)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          primaryColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Chargement des pays...',
                                      style: TextStyle(
                                        color: secondaryTextColor,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Champ conditionnel selon le pays
                        if (countryId != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                indicatif == '+225'
                                    ? 'Numéro de téléphone'
                                    : 'Adresse email',
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 10),
                              if (indicatif == '+225')
                                TextFormField(
                                  controller: _phoneController,
                                  focusNode: _phoneFocus,
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly
                                  ],
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: textColor,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Ex: 07 00 00 00 00',
                                    hintStyle: TextStyle(
                                      color: Colors.grey.shade500,
                                      fontSize: 15,
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey.shade50,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(
                                        color: primaryColor,
                                        width: 2,
                                      ),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: const BorderSide(
                                        color: Colors.red,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 18,
                                      horizontal: 20,
                                    ),
                                    prefixIcon: Container(
                                      width: 80,
                                      alignment: Alignment.centerLeft,
                                      child: Padding(
                                        padding: const EdgeInsets.only(left: 16),
                                        child: Text(
                                          '$indicatif ',
                                          style: TextStyle(
                                            color: textColor,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                    suffixIcon: _phoneController.text.isNotEmpty
                                        ? IconButton(
                                            onPressed: () {
                                              _phoneController.clear();
                                              setState(() {});
                                            },
                                            icon: Icon(
                                              Icons.clear,
                                              color: Colors.grey.shade400,
                                              size: 20,
                                            ),
                                          )
                                        : null,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Ce champ est obligatoire';
                                    }
                                    if (value.length < 8) {
                                      return 'Numéro de téléphone invalide';
                                    }
                                    return null;
                                  },
                                  onChanged: (_) => setState(() {}),
                                )
                              else
                                TextFormField(
                                  controller: _emailController,
                                  focusNode: _emailFocus,
                                  keyboardType: TextInputType.emailAddress,
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: textColor,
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
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(
                                        color: primaryColor,
                                        width: 2,
                                      ),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: const BorderSide(
                                        color: Colors.red,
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
                                        ? IconButton(
                                            onPressed: () {
                                              _emailController.clear();
                                              setState(() {});
                                            },
                                            icon: Icon(
                                              Icons.clear,
                                              color: Colors.grey.shade400,
                                              size: 20,
                                            ),
                                          )
                                        : null,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'L\'email est obligatoire';
                                    }
                                    if (!RegExp(
                                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                                    ).hasMatch(value)) {
                                      return 'Veuillez entrer un email valide';
                                    }
                                    return null;
                                  },
                                  onChanged: (_) => setState(() {}),
                                ),
                            ],
                          ),

                        const SizedBox(height: 32),

                        // Bouton d'envoi
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isSubmitting || countryId == null
                                ? null
                                : _submit,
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
                                      Icon(Icons.send, size: 22),
                                      const SizedBox(width: 12),
                                      Text(
                                        'Envoyer le lien',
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

                        const SizedBox(height: 20),

                        // Bouton retour
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(
                              Icons.arrow_back,
                              color: primaryColor,
                              size: 20,
                            ),
                            label: Text(
                              'Retour à la connexion',
                              style: TextStyle(
                                color: primaryColor,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: primaryColor,
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Informations de sécurité
                Container(
                  padding: const EdgeInsets.all(20),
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
                            Icons.security_outlined,
                            size: 18,
                            color: primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Sécurité garantie',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Un lien sécurisé sera envoyé pour réinitialiser votre mot de passe',
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 14,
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
    super.dispose();
  }
}