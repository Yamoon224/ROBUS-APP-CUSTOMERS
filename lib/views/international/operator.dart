// ignore_for_file: prefer_typing_uninitialized_variables, must_be_immutable, avoid_function_literals_in_foreach_calls

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:robus/constant.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/helpers/text.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/1xbet/create.dart';
import 'package:robus/views/international/XbetTransaction.dart';
import 'package:robus/views/international/bankSendReload.dart';
import 'package:robus/views/international/credit.dart';
import 'package:robus/views/international/facture.dart';
import 'package:robus/views/international/rechargement.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/views/international/versement.dart';
import 'package:robus/widets/operator_card.dart';
import 'package:robus/widets/solde.dart';
import '../../helpers/navigate.dart';
import 'money.dart';

class TransfertOperatorPage extends StatefulWidget {
  var items;

  TransfertOperatorPage({super.key, required this.items});

  @override
  State<TransfertOperatorPage> createState() => _TransfertOperatorPageState();
}

class _TransfertOperatorPageState extends State<TransfertOperatorPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  late List<dynamic> itemsPays;
  late String userCountry = 'Sélectionnez un pays';
  late int countryId = 0;
  var indicatif;
  bool _isLoading = false;
  final _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  List<Map<String, dynamic>> xbetMenuItems = [];
  bool _showCountrySearch = false;
  final bool _isLoadingCountries = false;
  bool _isPageReady = false;
  bool _isLoadingData = false;
  Timer? _debounce;
  String IdTransactionOneXBet = '';
  String AccoumpteOneXBet = '';
  String currencie = '';

  // Getter pour les éléments filtrés de 1XBET
  List<Map<String, dynamic>> get filteredXbetItems {
    if (_searchQuery.isEmpty) return xbetMenuItems;
    return xbetMenuItems.where((item) {
      final name = item['name']?.toString().toLowerCase() ?? '';
      return name.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Future<void> _loadMenuItems() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final dashboardData = await _databaseHelper.getDashboard(context);
      final walletId = dashboardData['wallet_user']['wallet_id'];

      final searchResult = await _databaseHelper.search(
        'xbet_drawal_transaction',
        walletId,
      );

      IdTransactionOneXBet = searchResult['data']?.toString() ?? '';
      AccoumpteOneXBet = searchResult['num_acompte']?.toString() ?? '';

      _buildXbetMenuItems();
    } catch (e, stack) {
      debugPrintStack(stackTrace: stack);
      _buildXbetMenuItems();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _buildXbetMenuItems() {
    final baseMenuItems = [
      {
        'name': 'Dépôt 1XBET',
        'image': '${CommonVariable.imgRoute}xbet.png',
        'link': const Create1xbet(title: 'Dépôt 1XBET'),
      },
      {
        'name': 'Retrait 1XBET',
        'image': '${CommonVariable.imgRoute}xbet.png',
        'link': const Create1xbet(title: 'Retrait 1XBET'),
      },
    ];

    setState(() {
      xbetMenuItems = baseMenuItems;
    });
  }

  List<dynamic> get filteredCountries {
    if (_searchQuery.isEmpty) return itemsPays;
    return itemsPays.where((country) {
      final name = country['name']?.toString().toLowerCase() ?? '';
      final indicatif = country['indecative']?.toString().toLowerCase() ?? '';
      return name.contains(_searchQuery.toLowerCase()) ||
          indicatif.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Future<void> _initializePageData() async {
    if (!mounted) return;

    setState(() {
      _isLoadingData = true;
      _isPageReady = false;
    });

    try {
      await Future.delayed(const Duration(milliseconds: 100));
    } catch (e) {
      debugPrint('Erreur d\'initialisation: $e');
    } finally {
      if (mounted) {
        await Future.delayed(const Duration(milliseconds: 300));
        setState(() {
          _isLoadingData = false;
          _isPageReady = true;
        });
      }
    }
  }

  Future<void> choiceActionCountry(String choice) async {
    setState(() {
      _isLoading = true;
      userCountry = choice;
      _showCountrySearch = false;
      _searchController.clear();
      _searchQuery = '';
    });

    try {
      final data = await _databaseHelper.getProviderByCountry(choice);

      // Mettre à jour les données
      widget.items = data["Transfert international"] ?? {};

      // Trouver l'indicatif et l'ID du pays
      for (var element in itemsPays) {
        if (element['name'] == choice) {
          indicatif = element['indecative'];
          countryId = element['id'];
          currencie = element['currencie'];
          break;
        }
      }
    } catch (e) {
      print('Erreur lors de la récupération des données: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> getPays() async {
    try {
      final data = await _databaseHelper.getCountryWhenUserNotInCI();
      setState(() => itemsPays = data);
    } catch (e) {
      print('Erreur lors du chargement des pays: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    getPays();
    widget.items = {};
    _initializePageData();
    _loadMenuItems();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _toggleCountrySearch() {
    setState(() {
      _showCountrySearch = !_showCountrySearch;
      if (!_showCountrySearch) {
        _searchController.clear();
        _searchQuery = '';
      }
    });
  }

  Widget _buildCountrySearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rechercher un pays',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                  fontFamily: 'Roboto',
                ),
              ),
              IconButton(
                onPressed: _toggleCountrySearch,
                icon: Icon(
                  Icons.close_rounded,
                  color: Colors.grey.shade600,
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade300),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() => _searchQuery = value);
              },
              decoration: InputDecoration(
                hintText: 'Nom du pays ou indicatif...',
                hintStyle: TextStyle(
                  color: Colors.grey.shade500,
                  fontFamily: 'Roboto',
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Icon(
                    Icons.search_rounded,
                    color: CommonVariable.color,
                    size: 20,
                  ),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        icon: Icon(
                          Icons.clear_rounded,
                          color: Colors.grey.shade500,
                          size: 20,
                        ),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
              style: const TextStyle(
                fontSize: 16,
                fontFamily: 'Roboto',
                color: Colors.black87,
              ),
              cursorColor: CommonVariable.color,
              autofocus: true,
            ),
          ),
          const SizedBox(height: 8),
          if (_isLoadingCountries)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(CommonVariable.color),
                ),
              ),
            )
          else
            _buildCountrySearchResults(),
        ],
      ),
    );
  }

  Widget _buildCountrySearchResults() {
    if (filteredCountries.isEmpty && _searchQuery.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(Icons.flag_rounded, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              'Aucun pays trouvé',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
                fontFamily: 'Roboto',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Essayez avec un autre nom ou indicatif',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
                fontFamily: 'Roboto',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Container(
      constraints: const BoxConstraints(maxHeight: 300),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: filteredCountries.length,
        itemBuilder: (context, index) {
          final country = filteredCountries[index];
          return ListTile(
            onTap: () => choiceActionCountry(country['name']),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: CommonVariable.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.flag_rounded,
                color: CommonVariable.color,
                size: 20,
              ),
            ),
            title: Text(
              country['name'],
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                fontFamily: 'Roboto',
                color: Colors.black87,
              ),
            ),
            subtitle: Text(
              'Indicatif: ${country['indecative']}',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
                fontFamily: 'Roboto',
              ),
            ),
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey.shade400,
            ),
          );
        },
      ),
    );
  }

  Widget _buildCountrySelector(Size size) {
    if (_showCountrySearch) {
      return _buildCountrySearchBar();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sélection du pays de destination',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
              fontFamily: 'Roboto',
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: _toggleCountrySearch,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: size.width,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: CommonVariable.color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.flag_rounded,
                            color: CommonVariable.color,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                userCountry,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: userCountry == 'Sélectionnez un pays'
                                      ? Colors.grey.shade500
                                      : Colors.black87,
                                  fontFamily: 'Roboto',
                                ),
                              ),
                              if (indicatif != null &&
                                  userCountry != 'Sélectionnez un pays')
                                Text(
                                  'Indicatif: $indicatif',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                    fontFamily: 'Roboto',
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.search_rounded,
                    color: CommonVariable.color,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(
    String title,
    List<dynamic> items,
    BuildContext context,
  ) {
    // Cas spécial pour XBets
 if (title == 'Xbets') {
      // Si xbetMenuItems est vide, ne rien afficher
      if (xbetMenuItems.isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: CommonVariable.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.casino_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontFamily: 'Roboto-Bold',
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                // Badge pour indiquer le nombre d'items
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${filteredXbetItems.length}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: CommonVariable.color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            
            // Message si aucun item disponible
            if (filteredXbetItems.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 40,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Aucun service 1XBET disponible',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 30,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.7,
                ),
                itemCount: filteredXbetItems.length,
                itemBuilder: (context, index) {
                  final item = filteredXbetItems[index];
                  return _buildXbetCard(item, context);
                },
              ),
          ],
        ),
      );
    }

    // Cas normal pour les autres catégories
    if (items.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: CommonVariable.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getCategoryIcon(title),
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontFamily: 'Roboto-Bold',
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 30,
              crossAxisSpacing: 10,
              childAspectRatio: 0.7,
            ),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return _buildOperatorCard(item, title, context);
            },
          ),
        ],
      ),
    );
  }

   Widget _buildXbetCard(Map<String, dynamic> item, BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scheme = Theme.of(context).colorScheme;
    final String name = item["name"]?.toString() ?? "1XBET";
    final String imageUrl = item["image"]?.toString() ?? "${CommonVariable.imgRoute}xbet.png";

    final double logoSize = (size.width * 0.18).clamp(45, 80);

    return InkWell(
      onTap: () {
        Helper.nextPage(
          context,
          XbetTransaction(
            item: item,
            userCountry: userCountry,
            countryId: countryId,
            indicatif: indicatif,
            onTap: () => Helper.nextPage(context, item['link']),
          ),
        );
      },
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
                    child: Image.asset(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Icon(
                        Icons.casino_rounded,
                        size: logoSize * 0.6,
                        color: scheme.primary,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // NOM
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: CommonVariable.color.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: CommonVariable.color,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // BADGE TOP-RIGHT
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
                  colors: [CommonVariable.color, CommonVariable.color.withOpacity(0.5)],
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

  Widget _buildOperatorCard(
    dynamic item,
    String category,
    BuildContext context,
  ) {
    final size = MediaQuery.of(context).size;
    final scheme = Theme.of(context).colorScheme;
    final String name = item["name"]?.toString() ?? "Opérateur";
    final String imageUrl = item["image"]?.toString() ?? "";
    final color = _getCategoryColor(category, scheme);

    final double logoSize = (size.width * 0.18).clamp(45, 80);

    return InkWell(
      onTap: () => _navigateToServicePage(category, item, context),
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

          // BADGE TOP-RIGHT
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

  void _navigateToServicePage(
    String category,
    dynamic item,
    BuildContext context,
  ) {
    // Fermer le clavier si ouvert
    FocusScope.of(context).unfocus();
    
    switch (category) {
      case 'Paiements Factures':
        Helper.nextPage(
          context,
          SendFactureOperatorPage(
            item: item,
            userCountry: userCountry,
            countryId: countryId,
            indicatif: indicatif,
            currencie: currencie,
          ),
        );
        break;
      case 'Transfert':
        Helper.nextPage(
          context,
          SendMobileMoneyOperatorPage(
            item: item,
            userCountry: userCountry,
            countryId: countryId,
            indicatif: indicatif

          ),
        );
        break;
      case 'Crédit téléphonique':
        Helper.nextPage(
          context,
          SendCreditOperatorPage(
            item: item,
            userCountry: userCountry,
            countryId: countryId,
            indicatif: indicatif,
            currencie: currencie,
          ),
        );
        break;
      case 'Versement bancaire':
        Helper.nextPage(
          context,
          SendVersementOperatorPage(
            item: item,
            userCountry: userCountry,
            countryId: countryId,
            indicatif: indicatif,
          ),
        );
        break;
      case 'Rechargement de carte':
        Helper.nextPage(
          context,
          SendRechargementOperatorPage(
            item: item,
            userCountry: userCountry,
            countryId: countryId,
            indicatif: indicatif,
            currencie: currencie,
          ),
        );
        break;
      case 'Bank send':
        Helper.nextPage(
          context,
          SendBankSendOperatorPage(
            item: item,
            userCountry: userCountry,
            countryId: countryId,
            indicatif: indicatif,
          ),
        );
        break;
      // case 'Xbets':

      //   Helper.nextPage(
      //     context,
      //     XbetTransaction(
      //       item: item,
      //       userCountry: userCountry,
      //       countryId: countryId,
      //       indicatif: indicatif,
      //       onTap: () => Helper.nextPage(context, item['link']),
      //     ),
      //   );
      //   break;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 24),
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.public_rounded,
              size: 50,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            userCountry == 'Sélectionnez un pays'
                ? 'Sélectionnez un pays pour commencer'
                : 'Aucun service disponible pour ce pays',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
              fontFamily: 'Roboto',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            userCountry == 'Sélectionnez un pays'
                ? 'Choisissez un pays de destination pour voir les services disponibles'
                : 'Les services seront bientôt disponibles pour ce pays',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
              fontFamily: 'Roboto',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation(CommonVariable.color),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Chargement des services...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
              fontFamily: 'Roboto',
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Paiements Factures':
        return Icons.receipt_long_rounded;
      case 'Transfert':
        return Icons.send_to_mobile_rounded;
      case 'Crédit téléphonique':
        return Icons.phone_android_rounded;
      case 'Versement bancaire':
        return Icons.account_balance_rounded;
      case 'Rechargement de carte':
        return Icons.credit_card_rounded;
      // case 'Xbets':
      //   return Icons.casino_rounded;
      default:
        return Icons.public_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasSelectedCountry = userCountry != 'Sélectionnez un pays';
    final hasServices = widget.items.isNotEmpty;

    if (!_isPageReady) {
      return Scaffold(
        appBar: const NavBar(back: true),
        backgroundColor: Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(
                color: AppColors.purpleColor,
                strokeWidth: 3,
              ),
              const SizedBox(height: 20),
              Text(
                'Chargement...',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Préparation du rechargement',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: const NavBar(back: true),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.purpleColor.withOpacity(0.3),
              AppColors.purpleColor.withOpacity(0.3),
              Colors.transparent,
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const Solde(),

                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 20,
                          spreadRadius: 2,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 10, bottom: 10),
                          child: _buildCountrySelector(
                            MediaQuery.of(context).size,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            /// === CONTENU PRINCIPAL EN SLIVER ===
            if (_isLoading) SliverToBoxAdapter(child: _buildLoadingState()),

            if (!_isLoading && (!hasSelectedCountry || !hasServices))
              SliverToBoxAdapter(child: _buildEmptyState()),

            if (!_isLoading && hasSelectedCountry && hasServices)
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final categoryTitle = widget.items.keys.elementAt(index);
                  final categoryItems = widget.items.values.elementAt(index);
                  return _buildCategorySection(
                    categoryTitle,
                    categoryItems,
                    context,
                  );
                }, childCount: widget.items.length),
              ),
          ],
        ),
      ),
    );
  }
}