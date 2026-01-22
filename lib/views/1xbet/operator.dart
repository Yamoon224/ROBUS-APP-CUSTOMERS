import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:robus/constant.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/operator_card.dart';
import 'package:robus/widets/operator_xbet_card.dart';
import 'package:robus/widets/solde.dart';

import 'create.dart';

class GameOperatorPage extends StatefulWidget {
  const GameOperatorPage({super.key});

  @override
  State<GameOperatorPage> createState() => _GameOperatorPageState();
}

class _GameOperatorPageState extends State<GameOperatorPage> {
  
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  List<Map<String, dynamic>> menuItem = [];
  String _searchQuery = '';
  String IdTransactionOneXBet = '';
  String AccoumpteOneXBet = '';
  bool _isLoading = true;

  List<Map<String, dynamic>> get filteredItems {
    if (_searchQuery.isEmpty) return menuItem;
    return menuItem.where((item) {
      final name = item['name']?.toString().toLowerCase() ?? '';
      return name.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadMenuItems();
  }

  Future<void> _loadMenuItems() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // 1️⃣ Récupération du dashboard
      final dashboardData = await _databaseHelper.getDashboard(context);
      final walletId = dashboardData['wallet_user']['wallet_id'];

      // 2️⃣ Recherche des transactions
      final searchResult = await _databaseHelper.search(
        'xbet_drawal_transaction',
        walletId,
      );

      IdTransactionOneXBet = searchResult['data']?.toString() ?? '';
      AccoumpteOneXBet = searchResult['num_acompte']?.toString() ?? '';

      _buildMenuItems();

    } catch (e, stack) {
      debugPrintStack(stackTrace: stack);
      _buildMenuItems();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _buildMenuItems() {
    // Menu de base avec dépôt
    final baseMenuItems = [
      {
        'name': 'Dépôt 1XBET',
        'image': '${CommonVariable.imgRoute}xbet.png',
        'link': const Create1xbet(title: 'Dépôt 1XBET'),
      },
    ];

    // Ajouter le retrait seulement si l'ID de transaction existe
    if (IdTransactionOneXBet.isNotEmpty && IdTransactionOneXBet != 'null') {
      baseMenuItems.insert(0, {
        'name': 'Retrait 1XBET',
        'image': '${CommonVariable.imgRoute}xbet.png',
        'link': const Create1xbet(title: 'Retrait 1XBET'),
      });
    }

    setState(() {
      menuItem = baseMenuItems;
    });
  }

  @override
  Widget build(BuildContext context) {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
            // HEADER + SOLDE
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  const Solde(),

                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 25, 20, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                padding: EdgeInsets.all(
                                  (size.width * 0.03).clamp(8, 14),
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      colorScheme.primary,
                                      colorScheme.primary.withOpacity(0.8),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: colorScheme.primary.withOpacity(
                                        0.3,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  Icons.phone_android,
                                  color: Colors.white,
                                  size: (size.width * 0.07).clamp(
                                    22,
                                    32,
                                  ), // responsive icon
                                ),
                              ),

                              SizedBox(width: (size.width * 0.03).clamp(8, 20)),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // ---- TITLE (responsive) ----
                                    Text(
                                      "Operateurs 1XBET",
                                      style: TextStyle(
                                        fontSize: (size.width * 0.05).clamp(
                                          16,
                                          20,
                                        ),
                                        fontWeight: FontWeight.w700,
                                        color: colorScheme.onSurface,
                                        height: 1.1,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          // Search bar
                          if (menuItem.length > 3) // Afficher la barre de recherche seulement si beaucoup d'items
                            Padding(
                              padding: const EdgeInsets.only(top: 20),
                              child: TextField(
                                onChanged: (value) =>
                                    setState(() => _searchQuery = value),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  hintText: 'Rechercher un opérateur...',
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: colorScheme.primary,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Indicateur de chargement
            if (_isLoading)
              SliverToBoxAdapter(
                child: Container(
                  height: 200,
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Chargement des options...',
                        style: TextStyle(
                          color: colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            if (!_isLoading)
              SliverToBoxAdapter(
                child: Container(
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
                      // Information sur les options disponibles
                      Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Colors.blue.shade700,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Options disponibles',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blue.shade800,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  if (IdTransactionOneXBet.isNotEmpty && IdTransactionOneXBet != 'null')
                                    Text(
                                      '✅ Vous pouvez effectuer des dépôts et retraits 1XBET',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade800,
                                        height: 1.4,
                                      ),
                                    )
                                  else
                                    Text(
                                      'ℹ️ Effectuez d\'abord un dépôt pour activer le retrait 1XBET',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade800,
                                        height: 1.4,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Résultats de recherche
            if (!_isLoading && _searchQuery.isNotEmpty && filteredItems.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${filteredItems.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${filteredItems.length} option(s) trouvée(s)',
                          style: TextStyle(
                            fontSize: 14,
                            color: colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // GRID OPERATORS
            if (!_isLoading && filteredItems.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: size.width > 600 ? 
                      (filteredItems.length >= 4 ? 4 : filteredItems.length) : 
                      (filteredItems.length >= 3 ? 3 : filteredItems.length),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.75,
                    mainAxisExtent: size.width > 600 ? 220 : 200,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => OperatorXbetCard(
                      item: filteredItems[i],
                      onTap: () =>
                          Helper.nextPage(context, filteredItems[i]['link']),
                    ),
                    childCount: filteredItems.length,
                  ),
                ),
              ),

            // AUCUN RÉSULTAT
            if (!_isLoading && filteredItems.isEmpty)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: size.height * 0.4,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 60,
                          color: colorScheme.primary.withOpacity(0.4),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "Aucune option disponible",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (IdTransactionOneXBet.isEmpty || IdTransactionOneXBet == 'null')
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              "Effectuez un dépôt pour activer le retrait",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }
}