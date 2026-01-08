// ignore_for_file: use_build_context_synchronously, curly_braces_in_flow_control_structures, prefer_typing_uninitialized_variables, avoid_function_literals_in_foreach_calls, prefer_interpolation_to_compose_strings, import_of_legacy_library_into_null_safe, unused_local_variable
import 'dart:async';
import 'dart:io';
import 'package:badges/badges.dart' as badges;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:connectivity_wrapper/connectivity_wrapper.dart';
import 'package:date_format/date_format.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:marquee/marquee.dart';
import 'package:provider/provider.dart';
import 'package:robus/config.dart';
import 'package:robus/config/provider_config.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/helpers/historiqueHelpers.dart';
import 'package:robus/helpers/history_widgets.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/models/VersmentModel.dart';
import 'package:robus/models/bankSend.dart';
import 'package:robus/models/command.dart';
import 'package:robus/models/djamoModel.dart';
import 'package:robus/models/envoi.dart';
import 'package:robus/models/facture.dart';
import 'package:robus/models/provider_menu_item.dart';
import 'package:robus/models/rechargement.dart';
import 'package:robus/models/transfert.dart';
import 'package:robus/models/uv.dart';
import 'package:robus/models/virement.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/services/combine_service.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/1xbet/operator.dart';
import 'package:robus/views/auth/login.dart';
import 'package:robus/views/commission.dart';
import 'package:robus/views/convertisseur.dart';
import 'package:robus/views/credit/operator.dart';
import 'package:robus/views/detail_history.dart';
import 'package:robus/views/envoi/operator.dart';
import 'package:robus/views/facture/operator.dart';
import 'package:robus/views/faqs.dart';
import 'package:robus/views/history.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/views/kyc.dart';
import 'package:robus/views/locationSds.dart';
import 'package:robus/views/rechargement/operator.dart';
import 'package:robus/views/international/operator.dart';
import 'package:robus/views/reloadUv/operator.dart';
import 'package:robus/views/retrait/operator.dart';
import 'package:robus/views/versement/operator.dart';
import 'package:robus/widets/dashboard_isolate.dart';
import 'package:robus/widets/solde.dart';
import 'package:robus/widets/status.dart';
import 'package:robus/widets/toast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constant.dart';
import '../models/commission.dart';
import '../models/credit.dart';
import '../models/tresortModel.dart';
import '../models/game.dart';
import '../models/notification.dart';
import 'user/profile.dart';

// 🔹 Déclaration du typedef en top-level, avant toute classe
typedef HistoryParser = dynamic Function(dynamic);

class HomePage extends StatefulWidget {
  static const routeName = '/home';
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  // 🔑 Clés anti-doublons
  final Set<String> _dashboardKeys = {};
  final Set<String> _historyKeys = {};
  final PageController _pageController = PageController(viewportFraction: 0.9);

  int _currentIndex = 0;
  // 🔄 Mappers
  final Map<String, HistoryParser> _historyMappers = {
    "Rechargement d'UV": (e) => UvModel.fromJson(e),
    "Transactions": (e) => EnvoiModel.fromJson(e),
    "Tresort Money": (e) => TresortModel.fromJson(e),
    "Push": (e) => TresortModel.fromJson(e),
    "Djamo": (e) => DjamoModel.fromJson(e),
    "Paiements": (e) => FactureModel.fromJson(e),
    "Transfers inter": (e) => TransfertModel.fromJson(e),
    "Versements": (e) => VirementModel.fromJson(e),
    "Virements": (e) => VersmentModel.fromJson(e),
    "Bank send": (e) => BankSend.fromJson(e),
    "Rechargement de carte": (e) => FactureModel.fromJson(e),
    "Credit telephoniques": (e) => CreditModel.fromJson(e),
    "Commande de carte": (e) => CommandModel.fromJson(e),
    "Commission remonté": (e) => CommissionModel.fromJson(e),
    "1xbet": (e) => SameModel.fromJson(e),
    "Achat UV wave": (e) => SameModel.fromJson(e),
    "Achat UV": (e) => SameModel.fromJson(e),
  };

  // New messages

  // Liste des cartes d'information
  final List<Map<String, dynamic>> _infoCards = [
    {
      'id': 1,
      'title': 'Objectifs financiers',

      'description':
          'Suivez toutes vos opérations financières instantanément avec des notifications en direct.',
 
    },
    {
      'id': 2,
      'title': 'Objectifs financiers',

      'description':
          'Visualisez vos habitudes de consommation avec des graphiques détaillés et des statistiques mensuelles.',
 
    },
    {
      'id': 3,
      'title': 'Objectifs financiers',
      'description':
          'Définissez et suivez vos objectifs d\'épargne avec des alertes de progression automatiques.',
   
    },
  ];

  // Widget pour chaque carte d'information
  Widget _buildInfoCard(
    BuildContext context,
    Map<String, dynamic> card,
    int index,
  ) {
    return GestureDetector(
      onTap: () {
        _showCardDetails(context, card);
      },
      child: Container(
        width: 220, // Largeur optimale pour l'affichage
        margin: EdgeInsets.only(left: index == 0 ? 0 : 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
             Colors.blue.shade400, Colors.blue.shade600
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color:Colors.blue.withOpacity(0.15),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 6),
              spreadRadius: 1,
            ),
          ],
        ),
        child: Stack(
          children: [
           
            // Contenu principal
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  // Titre
                  Text(
                    card['title'],
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 8),

                  // Description
                  Expanded(
                    child: Text(
                      card['description'],
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white,
                        height: 1.4,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  const SizedBox(height: 12),

                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fonction pour afficher les détails de la carte
  void _showCardDetails(BuildContext context, Map<String, dynamic> card) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 30,
                spreadRadius: -5,
                offset: const Offset(0, -10),
              ),
            ],
          ),
          child: Column(
            children: [
              // Handle
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),

              // En-tête avec gradient
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: card['gradient'],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(card['icon'], color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            card['title'],
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            card['badge'],
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Contenu détaillé
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card['description'],
                          style: TextStyle(
                            fontSize: 16,
                            height: 1.6,
                            color: Colors.grey.shade800,
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Section avantages
                        Text(
                          'Avantages :',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey.shade900,
                          ),
                        ),

                        const SizedBox(height: 16),

                        _buildFeatureItem(
                          'Suivi en temps réel',
                          'Mises à jour instantanées',
                          Icons.update,
                          card['color'],
                        ),
                        _buildFeatureItem(
                          'Notifications personnalisées',
                          'Alertes adaptées à vos besoins',
                          Icons.notifications,
                          card['color'],
                        ),
                        _buildFeatureItem(
                          'Analyses détaillées',
                          'Rapports hebdomadaires et mensuels',
                          Icons.analytics,
                          card['color'],
                        ),

                        const SizedBox(height: 32),

                        // Bouton d'action
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            // Ajoutez votre logique d'action ici
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: card['color'],
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 56),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                            shadowColor: card['color'].withOpacity(0.3),
                          ),
                          child: const Text(
                            'Explorer cette fonctionnalité',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text(
                            'Fermer',
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Widget pour les éléments de fonctionnalité
  Widget _buildFeatureItem(
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // End messages

  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();
  final combineService = CombineService();
  int _selectedIndex = 0;
  bool _isRefreshing = false;
  final bool _isExtended = false;
  static const int _pageSize = 10;
  String _historyKey(dynamic item) =>
      '${item.type}_${item.id}_${item.dateCreated}';
  final Set<String> _loadedKeys = {};
  final PagingController<int, dynamic> _pagingController = PagingController(
    firstPageKey: 0,
  );
  final TextEditingController search = TextEditingController();
  int page = 1;
  final Set<int> _loadedTransactionIds = {};
  final Set<int> _currentPageIds = {};
  final List<dynamic> _currentPageItems = [];

  /// Parsing DateTime robuste (String ou DateTime)
  DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    return DateTime.tryParse(value?.toString() ?? '') ?? DateTime(1970);
  }

  List widgetAt = [
    const HistoryPage(),
    const HistoryPage(),
    const ProfilePage(),
  ];
  List menuItem = [];
  List historiqueItems = [];
  List historiquePaginateItems = [];
  int _homeNotifications = 3;
  int _historyNotifications = 0;
  int _profileNotifications = 1;
  int quit = 0;

  final List<Widget> _pages = const [HomePage(), HistoryPage(), ProfilePage()];

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    int notificationCount = 0,
  }) {
    final bool isSelected = _selectedIndex == index;
    final Color activeColor = CommonVariable.color;
    final Color inactiveColor = AppColors.iconGray;

    Widget baseIcon = Icon(
      isSelected ? activeIcon : icon,
      size: isSelected ? 24 : 22,
      color: isSelected ? activeColor : inactiveColor,
    );

    Widget iconWidget = (notificationCount > 0 && !isSelected)
        ? badges.Badge(
            position: badges.BadgePosition.topEnd(top: -6, end: -6),
            badgeStyle: badges.BadgeStyle(
              badgeColor: Colors.red,
              padding: const EdgeInsets.all(4),
              borderRadius: BorderRadius.circular(8),
            ),
            badgeAnimation: const badges.BadgeAnimation.scale(),
            badgeContent: Text(
              notificationCount.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            child: baseIcon,
          )
        : baseIcon;

    return GestureDetector(
      onTap: () {
        if (notificationCount > 0) _resetNotificationCount(index);
        _onItemTapped(index);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? activeColor.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    activeColor.withOpacity(0.15),
                    activeColor.withOpacity(0.05),
                  ],
                )
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            iconWidget,
            const SizedBox(height: 2),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isSelected ? 12 : 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? activeColor : inactiveColor,
                ),
              ),
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: isSelected ? 6 : 0,
              height: isSelected ? 6 : 0,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: activeColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _resetNotificationCount(int index) {
    setState(() {
      switch (index) {
        case 0:
          _homeNotifications = 0;
          break;
        case 1:
          _historyNotifications = 0;
          break;
        case 2:
          _profileNotifications = 0;
          break;
      }
    });
  }

  Future<void> pusher() async {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );
    await _databaseHelper.pusher(context, combineProvider.wallet);
  }

  Widget _buildServiceItem({
    required BuildContext context,
    required int index,
    required Map<String, dynamic> item,
    required bool isActive,
    required double gridWidth,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = _getServiceColor(index);

    // 🔹 Tailles proportionnelles
    final iconContainerSize = gridWidth * 0.65; // container plus grand
    final iconSize = gridWidth * 0.45; // icône plus grande
    final titleFontSize = gridWidth * 0.12; // texte plus lisible
    final badgeFontSize = gridWidth * 0.09; // badge plus lisible
    final badgePaddingH = gridWidth * 0.15;
    final badgePaddingV = gridWidth * 0.04;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (isActive) {
            Helper.nextPage(context, item['link']);
          } else {
            Toast().infoToast(
              context,
              'Veuillez valider votre KYC avant toute opération',
            );
          }
        },
        splashColor: accentColor.withOpacity(0.15),
        highlightColor: accentColor.withOpacity(0.05),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icône
            Container(
              width: iconContainerSize,
              height: iconContainerSize,
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Center(
                child: item['image'] != null && item['image'] != ''
                    ? Image.asset(
                        item['image'],
                        width: iconSize,
                        height: iconSize,
                        color: accentColor,
                        fit: BoxFit.contain,
                      )
                    : Icon(Icons.apps, size: iconSize, color: accentColor),
              ),
            ),

            SizedBox(height: gridWidth * 0.06), // espacement
            // Titre
            Text(
              _getServiceTitle(item['title']),
              style: TextStyle(
                fontSize: titleFontSize,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.grey.shade300 : Colors.black87,
                height: 1.15,
              ),
              maxLines: 3,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),

            // Badge "Nouveau"
            if (_isNewService(item['title']))
              Container(
                margin: EdgeInsets.only(top: gridWidth * 0.025),
                padding: EdgeInsets.symmetric(
                  horizontal: badgePaddingH,
                  vertical: badgePaddingV,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Nouveau',
                  style: TextStyle(
                    color: Colors.green.shade800,
                    fontSize: badgeFontSize,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _getServiceTitle(String title) {
    switch (title) {
      case 'Factures':
        return 'Paiement de facture';
      case 'Transfert national':
        return 'Dépôt';
      case 'Transfert international':
        return 'Transfert international';
      case 'Achat de crédit':
        return 'Recharge';
      default:
        return title;
    }
  }

  bool _isNewService(String title) {
    final newServices = ['Factures', 'Transfert international', 'Achat UV'];
    return newServices.contains(title);
  }

  Color _getServiceColor(int index) {
    final colors = [
      Colors.blue.shade600,
      Colors.green.shade600,
      Colors.orange.shade600,
      Colors.purple.shade600,
      Colors.red.shade600,
      Colors.teal.shade600,
      Colors.pink.shade600,
      Colors.indigo.shade600,
    ];
    return colors[index % colors.length];
  }

  Future<void> getHistories(int pageKey) async {
    try {
      final List<dynamic> fetchedItems = [];

      if (pageKey == 0) {
        _historyKeys.clear();
      }

      final data = await _databaseHelper.getDashHistories(
        context,
        pageKey,
        search: search.text,
        perPage: _pageSize,
      );

      bool isLastPage = true;

      for (final entry in _historyMappers.entries) {
        final raw = data[entry.key];
        List rawList = [];

        if (raw == null) continue;

        if (raw is List) {
          rawList = raw;
        } else if (raw is Map &&
            raw.containsKey('data') &&
            raw['data'] is List) {
          rawList = raw['data'];

          final pagination = raw['pagination'];
          if (pagination is Map && pagination.containsKey('last_page')) {
            isLastPage = (pageKey + 1) >= pagination['last_page'];
          }
        } else {
          continue;
        }

        for (final e in rawList) {
          final item = entry.value(e);

          // 🔹 Filtrer uniquement les historiques PENDING
          if (item.status != 'PENDING') continue;

          final key = _historyKey(item);

          // Ajouter seulement si la clé n'existe pas encore
          if (_historyKeys.add(key)) {
            fetchedItems.add(item);
          }
        }
      }

      // Trier par date
      fetchedItems.sort(
        (a, b) =>
            _parseDate(b.dateCreated).compareTo(_parseDate(a.dateCreated)),
      );

      if (isLastPage) {
        _pagingController.appendLastPage(fetchedItems);
      } else {
        _pagingController.appendPage(fetchedItems, pageKey + 1);
      }
    } catch (e) {
      debugPrint('Erreur getHistories: $e');
      _pagingController.error = e;
    }
  }

  Future<void> getDashboard() async {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    try {
      final data = await _databaseHelper.getDashboard(context);

      // ⚡ Mettre à jour uniquement les infos essentielles du wallet et de l'utilisateur
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          combineProvider.changeWallet(data['wallet_user']['wallet_id']);
          combineProvider.changeQrCode(data['wallet_user']['wallet_qrcode']);
          combineProvider.changeSolde(data['wallet_user']['amount']);
          combineProvider.changeCurrencie(
            data['wallet_user']['user']['currencie'],
          );
          combineProvider.userData(data['wallet_user']['user']);
        });
      });
    } catch (e) {
      debugPrint('Erreur getDashboard: $e');
      Toast().errorToast(
        context,
        'Erreur lors du chargement du tableau de bord',
      );
    }
  }

  Future<void> getProvider() async {
    try {
      final data = await _databaseHelper.getProvider();

      setState(() {
        final combineProvider = Provider.of<CombineProvider>(
          context,
          listen: false,
        );
        combineProvider.providerItems.clear();
        menuItem.clear();

        data.forEach((k, v) {
          if (k != "Achat d'UV") {
            try {
              Widget? page;
              String imagePath = '';

              switch (k) {
                case "Transfert national":
                  page = _createEnvoiOperatorPage(v);
                  imagePath = '${CommonVariable.imgRoute}share.png';
                  break;
                case "Factures":
                  page = FactureOperatorPage(items: _toList(v));
                  imagePath = '${CommonVariable.imgRoute}paid.png';
                  break;
                case "Transfert international":
                  page = TransfertOperatorPage(items: _toList(v));
                  imagePath = '${CommonVariable.imgRoute}transfert.png';
                  break;
                case "Versement bancaire":
                  page = VersementOperatorPage(items: _toList(v));
                  imagePath = '${CommonVariable.imgRoute}virement-bancaire.png';
                  break;
                case "Rechargement de carte":
                case "Commande de carte":
                case "Rechargement & commande de carte":
                  page = RechargementOperatorPage(items: _toList(v));
                  imagePath = '${CommonVariable.imgRoute}credit-card.png';
                  break;
                case "Crédit téléphonique":
                  page = CreditOperatorPage(items: _toList(v));
                  imagePath = '${CommonVariable.imgRoute}phone-call.png';
                  break;
                case "Retrait":
                  page = DrawalOperatorPage(items: _toList(v));
                  imagePath = '${CommonVariable.imgRoute}retrait.png';
                  break;
                case "Xbets":
                  page = GameOperatorPage();
                  imagePath = '${CommonVariable.imgRoute}exchange.png';
                  break;
                case "Achat UV":
                  page = ReloadUvOperatorPage(items: _toList(v));
                  imagePath = '${CommonVariable.imgRoute}reload-uv.png';
                  break;
                default:
                  debugPrint('Catégorie inconnue: $k');
              }

              if (page != null) {
                menuItem.add({'title': k, 'image': imagePath, 'link': page});
              }
            } catch (e) {
              debugPrint('Erreur traitement catégorie $k: $e');
            }
          }
        });
      });
    } catch (e) {
      debugPrint('Erreur dans getProvider: $e');
    } finally {
      if (_isRefreshing) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  Widget _createEnvoiOperatorPage(dynamic data) {
    if (data is Map<String, List<dynamic>>) {
      return EnvoiOperatorPage(items: data);
    } else if (data is Map<String, dynamic>) {
      final Map<String, List<dynamic>> converted = {};
      data.forEach((key, value) {
        if (value is List) {
          converted[key] = value;
        } else {
          converted[key] = [value];
        }
      });
      return EnvoiOperatorPage(items: converted);
    } else if (data is List) {
      return EnvoiOperatorPage(items: {'Transfert national': data});
    } else {
      return EnvoiOperatorPage(
        items: {
          'Transfert national': [data],
        },
      );
    }
  }

  List<dynamic> _toList(dynamic data) {
    if (data is List) {
      return data;
    } else if (data is Map<String, dynamic>) {
      for (var value in data.values) {
        if (value is List) {
          return value;
        }
      }
      return [data];
    } else {
      return [data];
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.clear();
    Helper.nextPage(context, const LoginPage());
  }

  Future _refreshList() async {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    setState(() => _isRefreshing = true);

    try {
      _pagingController.itemList?.clear();
      historiquePaginateItems.clear();
      _currentPageIds.clear();
      _currentPageItems.clear();
      _loadedKeys.clear();
      await _loadInitialData();
      unawaited(_loadBackgroundData());
      _pagingController.refresh();
    } catch (e) {
      debugPrint('Erreur lors du rafraîchissement: $e');
      Toast().errorToast(context, 'Erreur lors du rafraîchissement');
    } finally {
      setState(() => _isRefreshing = false);
    }
  }

  Future<void> _loadInitialData() async {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    try {
      // ⚡ Charger UNIQUEMENT les données critiques pour l'affichage initial
      final dashboardData = await _databaseHelper.getDashboard(context);

      // Mettre à jour le state de manière optimisée
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          combineProvider.changeWallet(
            dashboardData['wallet_user']['wallet_id'],
          );
          combineProvider.changeQrCode(
            dashboardData['wallet_user']['wallet_qrcode'],
          );
          combineProvider.changeSolde(dashboardData['wallet_user']['amount']);
          combineProvider.changeCurrencie(
            dashboardData['wallet_user']['user']['currencie'],
          );
          combineProvider.userData(dashboardData['wallet_user']['user']);
        });
      });
    } catch (e) {
      debugPrint('Erreur lors du chargement initial: $e');
    } finally {
      if (context.loaderOverlay.visible) {
        context.loaderOverlay.hide();
      }
      if (_isRefreshing) {
        setState(() => _isRefreshing = false);
      }
      combineProvider.setHistoryLoading(false);
      combineProvider.setFirstLoadComplete(false);
    }
  }

  Future<void> _loadBackgroundData() async {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    try {
      await Future.delayed(const Duration(milliseconds: 300));

      // 🔹 Charger les données non essentielles en parallèle
      await Future.wait([
        combineService.getOffers(context),
        combineService.getNotifications(context),
        combineService.getKYCFile(context),
      ], eagerError: false);

      // 🔹 Charger uniquement le dashboard pour infos wallet / user
      final dashboardData = await _databaseHelper.getDashboard(context);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          combineProvider.changeWallet(
            dashboardData['wallet_user']['wallet_id'],
          );
          combineProvider.changeQrCode(
            dashboardData['wallet_user']['wallet_qrcode'],
          );
          combineProvider.changeSolde(dashboardData['wallet_user']['amount']);
          combineProvider.changeCurrencie(
            dashboardData['wallet_user']['user']['currencie'],
          );
          combineProvider.userData(dashboardData['wallet_user']['user']);
        });
      });

      // 🔹 Charger les fournisseurs
      await getProvider();
      await Future.wait<void>([pusher(), faqs()], eagerError: false);
    } catch (e) {
      debugPrint('Erreur lors du chargement en arrière-plan: $e');
    }
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget _buildNavItemWrapper(Widget child) {
    return Expanded(child: child);
  }

  Future<void> copyToClipboard(data) async {
    await Clipboard.setData(ClipboardData(text: data)).then(
      (value) => Toast().successToast(context, 'Copier dans le presse papier'),
    );
  }

  String convert(String date) {
    final convert = DateTime.parse(date);
    var mois;
    if (date.substring(5, 7) == '01')
      mois = 'janvier';
    else if (date.substring(5, 7) == '02')
      mois = 'février';
    else if (date.substring(5, 7) == '03')
      mois = 'mars';
    else if (date.substring(5, 7) == '04')
      mois = 'avril';
    else if (date.substring(5, 7) == '05')
      mois = 'mai';
    else if (date.substring(5, 7) == '06')
      mois = 'juin';
    else if (date.substring(5, 7) == '07')
      mois = 'juillet';
    else if (date.substring(5, 7) == '08')
      mois = 'août';
    else if (date.substring(5, 7) == '09')
      mois = 'septembre';
    else if (date.substring(5, 7) == '10')
      mois = 'octobre';
    else if (date.substring(5, 7) == '11')
      mois = 'novembre';
    else if (date.substring(5, 7) == '12')
      mois = 'décembre';
    return formatDate(convert, [dd, ' ', mois, ' ', yyyy, ' à ', HH, ':', nn]);
  }

  Future<void> faqs() async {
    List data = await _databaseHelper.faqs();
    final faqs = Provider.of<CombineProvider>(context, listen: false);
    faqs.addFaqs(data);
  }

  Future<void> _launchUrl() async {
    await launchUrl(Uri(scheme: 'tel', path: robusPhone));
  }

  void close() {
    setState(() => quit += 1);
    if (quit == 1) {
      Toast().infoToast(context, 'Appuyer encore pour quitter');
      Timer(const Duration(seconds: 2), () => setState(() => quit = 0));
    } else
      exit(0);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.loaderOverlay.show();
    });

    // PagingController déclenchera getHistories automatiquement
    _pagingController.addPageRequestListener(getHistories);

    _loadInitialData()
        .then((_) {
          // Cacher le loader quand les données critiques sont prêtes
          if (context.loaderOverlay.visible) {
            context.loaderOverlay.hide();
          }
          // Charger le reste en arrière-plan
          unawaited(_loadBackgroundData());
        })
        .catchError((error) {
          debugPrint('Erreur lors du chargement initial: $error');
          if (context.loaderOverlay.visible) {
            context.loaderOverlay.hide();
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final combineProvider = Provider.of<CombineProvider>(context);
    final history = combineProvider.historyItems;
    final theme = Theme.of(context);

    Widget buildMenuItem(
      BuildContext context, {
      required IconData icon,
      required String title,
      required Color color,
      required VoidCallback onTap,
      bool badge = false,
    }) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          splashColor: color.withOpacity(0.1),
          highlightColor: color.withOpacity(0.05),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withOpacity(0.2), width: 1),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.black.withOpacity(0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (badge)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.marron.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Nouveau',
                      style: TextStyle(
                        color: AppColors.marron,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.iconGray,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      );
    }

    Widget buildDrawer(
      BuildContext context,
      Size size,
      CombineProvider combineProvider,
    ) {
      String? userImage = combineProvider.user?['image'];

      String? imageUrl = userImage == null
          ? null
          : userImage.startsWith('http')
          ? userImage
          : '$path$userImage';

      return Drawer(
        child: Container(
          color: AppColors.primaryBg,
          child: ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 40,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.purpleColor, AppColors.purpleColor],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withOpacity(0.1),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white,
                            border: Border.all(
                              color: AppColors.white,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child:
                              combineProvider.user != null && imageUrl != null
                              ? ClipOval(
                                  child: Image.network(
                                    imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        const Icon(Icons.person),
                                  ),
                                )
                              : Center(
                                  child: Text(
                                    combineProvider.user != null &&
                                            combineProvider.user['firstname'] !=
                                                null
                                        ? combineProvider.user['firstname'][0]
                                              .toUpperCase()
                                        : 'U',
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.green,
                                    ),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          combineProvider.user != null
                              ? '${combineProvider.user['firstname'] ?? ''} ${combineProvider.user['lastname'] ?? ''}'
                              : 'Utilisateur',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Roboto-Bold',
                          ),
                        ),
                        const SizedBox(height: 4),
                        if (combineProvider.user != null &&
                            combineProvider.user['email'] != null)
                          LayoutBuilder(
                            builder: (context, constraints) {
                              return ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: constraints.maxWidth,
                                ),
                                child: Text(
                                  combineProvider.user['email'] ?? '',
                                  style: TextStyle(
                                    color: AppColors.white.withOpacity(0.9),
                                    fontSize: 16,
                                    fontFamily: 'Roboto-Regular',
                                  ),
                                  softWrap: true,
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.purple.withOpacity(0.05),
                      blurRadius: 10,
                      spreadRadius: 1,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: Border.all(
                    color: AppColors.blueFonce.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.fingerprint_rounded,
                      color: AppColors.green,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ID Utilisateur',
                            style: TextStyle(
                              color: AppColors.black.withOpacity(0.6),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            combineProvider.wallet ?? 'N/A',
                            style: TextStyle(
                              color: AppColors.green,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Roboto-Mono',
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => copyToClipboard(combineProvider.wallet),
                      icon: Icon(
                        Icons.copy_all_rounded,
                        color: AppColors.blue,
                        size: 20,
                      ),
                      tooltip: 'Copier l\'ID',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),

              if (combineProvider.user != null &&
                  combineProvider.user['country'] != null)
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppColors.blueFonce.withOpacity(0.1),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (combineProvider.user['country_image'] != null)
                        Container(
                          width: 32,
                          height: 32,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.grey, width: 1),
                            image: DecorationImage(
                              image: NetworkImage(
                                combineProvider.user['country_image'],
                              ),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      Expanded(
                        child: Text(
                          combineProvider.user['country'] ?? '',
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColors.black.withOpacity(0.8),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.location_on_outlined,
                        color: AppColors.marron,
                        size: 18,
                      ),
                    ],
                  ),
                ),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    buildMenuItem(
                      context,
                      icon: Icons.person_outline_rounded,
                      title: 'Profil',
                      color: AppColors.blue,
                      onTap: () =>
                          Helper.nextPage(context, const ProfilePage()),
                    ),
                    const Divider(height: 1, color: AppColors.iconGray),
                    buildMenuItem(
                      context,
                      icon: Icons.verified_user_outlined,
                      title: 'Documents KYC',
                      color: AppColors.marron,
                      onTap: () => Helper.nextPage(context, const KYCPage()),
                      badge: true,
                    ),
                    const Divider(height: 1, color: AppColors.iconGray),
                    buildMenuItem(
                      context,
                      icon: Icons.location_on_outlined, // Icône de localisation
                      title: 'Point de relais',
                      color: const Color(0xFF1E88E5),
                      onTap: () =>
                          Helper.nextPage(context, const SDLocationsPage()),
                      badge: true,
                    ),
                    const Divider(height: 1, color: AppColors.iconGray),

                    buildMenuItem(
                      context,
                      icon: Icons.currency_exchange_rounded,
                      title: 'Convertir devise',
                      color: AppColors.purpleAccent,
                      onTap: () =>
                          Helper.nextPage(context, const Convertisseur()),
                    ),
                    const Divider(height: 1, color: AppColors.iconGray),

                    buildMenuItem(
                      context,
                      icon: Icons.support_agent_rounded,
                      title: 'Assistance',
                      color: AppColors.pink,
                      onTap: _launchUrl,
                    ),
                    const Divider(height: 1, color: AppColors.iconGray),

                    buildMenuItem(
                      context,
                      icon: Icons.help_outline_rounded,
                      title: 'FAQ',
                      color: AppColors.blueAccent,
                      onTap: () => Helper.nextPage(context, const FAQS()),
                    ),
                  ],
                ),
              ),

              Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.red.withOpacity(0.15),
                      blurRadius: 10,
                      spreadRadius: 1,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _logout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.red,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: AppColors.red.withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                      horizontal: 24,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        color: AppColors.red,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Déconnexion',
                        style: TextStyle(
                          color: AppColors.red,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Center(
                  child: Text(
                    'Version 1.0.0',
                    style: TextStyle(
                      color: AppColors.iconGray,
                      fontSize: 12,
                      fontFamily: 'Roboto-Mono',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      drawer: combineProvider.isOpen
          ? buildDrawer(context, size, combineProvider)
          : null,
      appBar: combineProvider.isOpen ? NavBar(back: false) : null,
      // ignore: deprecated_member_use
      body: WillPopScope(
        onWillPop: () async {
          close();
          return false;
        },
        child: ConnectivityWidgetWrapper(
          disableInteraction: true,
          offlineWidget: Container(
            height: 80, // Augmenté pour plus de visibilité
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.red.shade600,
                  Colors.red.shade400,
                  Colors.orange.shade600,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withOpacity(0.3),
                  blurRadius: 10,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Animation de pulsation
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.8),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.wifi_off,
                          size: 14,
                          color: Colors.red.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 15),
                  // Message avec style amélioré
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Connexion perdue',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Vérifiez votre connexion internet',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Bouton réessayer
                  IconButton(
                    onPressed: () {
                      // Re-vérifier la connexion
                      Connectivity().checkConnectivity();
                    },
                    icon: Icon(Icons.refresh, color: Colors.white, size: 22),
                    tooltip: 'Vérifier la connexion',
                  ),
                ],
              ),
            ),
          ),
          child: _selectedIndex == 0
              ? RefreshIndicator(
                  key: _refreshIndicatorKey,
                  color: CommonVariable.color,
                  onRefresh: () async {
                    setState(() => _isRefreshing = true);
                    await _refreshList();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color.fromRGBO(
                            255,
                            250,
                            245,
                            1,
                          ), // Blanc crème très clair
                          Color.fromRGBO(255, 240, 225, 1), // Orange très pâle
                        ],
                        stops: [0.0, 0.8],
                      ),
                    ),
                    child: CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Column(
                            children: [
                              const Solde(),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),

                        SliverToBoxAdapter(
                          child: Container(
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
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final width = MediaQuery.of(context).size.width;
                              final horizontalPadding = 16.0;
                              final spacing = 8.0;
                              final crossAxisCount = 4;

                              final gridWidth =
                                  (width -
                                      horizontalPadding * 2 -
                                      spacing * (crossAxisCount - 1)) /
                                  crossAxisCount;

                              final childAspectRatio =
                                  gridWidth /
                                  (gridWidth *
                                      1.3); // plus haut pour icône + texte

                              return Container(
                                margin: EdgeInsets.symmetric(
                                  horizontal: horizontalPadding,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(28),
                                    topRight: Radius.circular(28),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.08),
                                      blurRadius: 20,
                                      offset: const Offset(0, -5),
                                    ),
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.02),
                                      blurRadius: 5,
                                    ),
                                  ],
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                  horizontal: 1,
                                ),
                                child: GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding: EdgeInsets.zero,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: crossAxisCount,
                                        crossAxisSpacing: spacing,
                                        mainAxisSpacing: spacing,
                                        childAspectRatio: childAspectRatio,
                                      ),
                                  itemCount: menuItem.length,
                                  itemBuilder: (context, index) {
                                    final item = menuItem[index];
                                    final bool isActive =
                                        combineProvider.user != null &&
                                        combineProvider.user['is_active'] == 1;

                                    return _buildServiceItem(
                                      context: context,
                                      index: index,
                                      item: item,
                                      isActive: isActive,
                                      gridWidth: gridWidth,
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                        ),

                        SliverToBoxAdapter(
                          child: Column(
                            children: [
                              // Séparateur
                              Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                height: 1,
                                color: Colors.grey.shade300,
                              ),

                              // Section informations importantes
                              Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // En-tête
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        left: 4,
                                        bottom: 16,
                                      ),
                                      child: Row(
                                        children: [
                                          Stack(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(
                                                  8,
                                                ),
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: [
                                                      CommonVariable.color,
                                                      CommonVariable.color
                                                          .withOpacity(0.8),
                                                    ],
                                                  ),
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons
                                                      .notifications_active_outlined,
                                                  color: Colors.white,
                                                  size: 20,
                                                ),
                                              ),
                                              Positioned(
                                                top: 0,
                                                right: 0,
                                                child: Container(
                                                  width: 10,
                                                  height: 10,
                                                  decoration: BoxDecoration(
                                                    color: Colors.red,
                                                    shape: BoxShape.circle,
                                                    border: Border.all(
                                                      color: Colors.white,
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Informations importantes',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.grey.shade900,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  'Messages de la part de Robus',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // PAGE VIEW (1 carte à la fois)
                                    SizedBox(
                                      height: 150,
                                      child: PageView.builder(
                                        controller: _pageController,
                                        itemCount: _infoCards.length,
                                        onPageChanged: (index) {
                                          setState(() {
                                            _currentIndex = index;
                                          });
                                        },
                                        itemBuilder: (context, index) {
                                          return _buildInfoCard(
                                            context,
                                            _infoCards[index],
                                            index,
                                          );
                                        },
                                      ),
                                    ),

                                    const SizedBox(height: 12),

                                    // INDICATEUR (points)
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: List.generate(
                                        _infoCards.length,
                                        (index) => AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                          ),
                                          height: 6,
                                          width: _currentIndex == index
                                              ? 20
                                              : 6,
                                          decoration: BoxDecoration(
                                            color: _currentIndex == index
                                                ? CommonVariable.color
                                                : Colors.grey.shade300,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        SliverToBoxAdapter(
                          child: Container(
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
                          ),
                        ),

                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: PagedSliverList<int, dynamic>(
                            pagingController: _pagingController,
                            builderDelegate: PagedChildBuilderDelegate<dynamic>(
                              itemBuilder: (context, item, index) {
                                if (item == null)
                                  return const SizedBox.shrink();
                                return _buildHistoryCard(item);
                              },
                              firstPageProgressIndicatorBuilder: (_) =>
                                  const HistoryLoadingSkeleton(),
                              newPageProgressIndicatorBuilder: (_) =>
                                  const HistoryLoadingItem(),
                              noItemsFoundIndicatorBuilder: (_) => Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(40.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          Container(
                                            width: 100,
                                            height: 100,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Colors.blue.shade50,
                                            ),
                                          ),
                                          Container(
                                            width: 80,
                                            height: 80,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Colors.blue.shade100,
                                            ),
                                          ),
                                          Icon(
                                            Icons.timeline_outlined,
                                            size: 40,
                                            color: Colors.blue.shade400,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 32),
                                      Text(
                                        'Aucun historique disponible',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey.shade800,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 40.0,
                                        ),
                                        child: Text(
                                          'Votre historique sera automatiquement rempli au fur et à mesure de vos activités',
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: Colors.grey.shade600,
                                            height: 1.5,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              noMoreItemsIndicatorBuilder: (_) => Container(
                                margin: const EdgeInsets.symmetric(
                                  vertical: 24,
                                  horizontal: 16,
                                ),
                                child: Column(
                                  children: [
                                    // Ligne de séparation
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Divider(
                                            color: Colors.grey.shade300,
                                            thickness: 1,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                          child: Text(
                                            'Fin de l\'historique',
                                            style: TextStyle(
                                              color: Colors.grey.shade600,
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

                                    // Bouton principal "Tout afficher"
                                    // Bouton principal "Tout afficher"
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            CommonVariable.color.withOpacity(
                                              0.2,
                                            ),
                                            CommonVariable.color.withOpacity(
                                              0.6,
                                            ),
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: CommonVariable.color
                                                .withOpacity(0.3),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                      child: TextButton.icon(
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  const HistoryPage(),
                                            ),
                                          );
                                        },
                                        icon: Icon(
                                          Icons.history_toggle_off_rounded,
                                          size: 15,
                                          color: Colors.white,
                                        ),
                                        label: Text(
                                          'HISTORIQUE COMPLET',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 24,
                                            vertical: 16,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          backgroundColor: Colors.transparent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : widgetAt[_selectedIndex],
        ),
      ),

      bottomNavigationBar: combineProvider.isOpen
          ? Container(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 20,
                    spreadRadius: 1,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                child: Builder(
                  builder: (context) {
                    final media = MediaQuery.of(context);
                    final bottomPadding = media.padding.bottom;
                    final width = media.size.width;

                    // Hauteur adaptative du BottomNavigationBar
                    final baseHeight = width * 0.18;
                    final barHeight = baseHeight.clamp(60, 85) + bottomPadding;

                    return Container(
                      height: barHeight,
                      padding: EdgeInsets.only(bottom: bottomPadding),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        border: Border(
                          top: BorderSide(
                            color: Colors.grey.withOpacity(0.1),
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          _buildNavItemWrapper(
                            _buildNavItem(
                              index: 0,
                              icon: Icons.dashboard_rounded,
                              activeIcon: Icons.dashboard_rounded,
                              label: 'Accueil',
                              // notificationCount: _homeNotifications,
                            ),
                          ),
                          _buildNavItemWrapper(
                            _buildNavItem(
                              index: 1,
                              icon: Icons.history_rounded,
                              activeIcon: Icons.history_toggle_off_rounded,
                              label: 'Historique',
                              notificationCount: _historyNotifications,
                            ),
                          ),
                          _buildNavItemWrapper(
                            _buildNavItem(
                              index: 2,
                              icon: Icons.person_outline_rounded,
                              activeIcon: Icons.person_rounded,
                              label: 'Profil',
                              notificationCount: _profileNotifications,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            )
          : null,
    );
  }

  Container _buildHistoryCard(item) {
    final combineProvider = Provider.of<CombineProvider>(context);
    final statusInfo = HistoryHelper.getStatusInfo(item.status);
    final formattedDate = HistoryHelper.getFormattedDate(item.dateTreatment);
    final isPending = item.status == 'PENDING';
    final isSuccess = item.status == 'SUCCESS';
    final isError = item.status == 'ERROR';
    final operationColor = HistoryHelper.getOperationColor(item.type);
    final providers = item.provider;

    String montantText;

    if (item.type == 'Commission sur Moneys' ||
        item.type == 'Commission sur Paiements' ||
        item.type == 'Commission sur Transactions' ||
        item.type == 'Commission sur Crédits' ||
        item.type == 'Commission sur International' ||
        item.type == 'Commission sur Rechargements' ||
        item.type == 'Commission sur Depots' ||
        item.type == 'Commission sur Retraits' ||
        item.type == 'Commission sur Commande de carte' ||
        item.type == 'COMMISSION' ||
        item.type == 'Commission sur Virements') {
      montantText = '+ ${item.amount} ${item.devise ?? 'FCFA'}';
    } else if (item.type == 'Compense') {
      montantText =
          (item.walletReceiverEnvoi == combineProvider.wallet ||
              item.walletReceiverTransfert == combineProvider.wallet)
          ? '- ${item.amountReceiver}'
          : '+ ${item.amount}';
    } else if (item.type == 'Depot') {
      montantText =
          (item.walletReceiverEnvoi == combineProvider.wallet ||
              item.walletReceiverTransfert == combineProvider.wallet)
          ? '+ ${item.amountReceiver}'
          : '- ${item.amount} ${item.devise}';
    } else if (providers == 'Paystack') {
      montantText =
          (item.walletReceiverEnvoi == combineProvider.wallet ||
              item.walletReceiverTransfert == combineProvider.wallet)
          ? '+ ${item.amountReceiver}'
          : '+ ${item.amount} ${item.devise}';
    } else {
      montantText =
          ((item.walletReceiverEnvoi == combineProvider.wallet ||
                  item.walletReceiverTransfert == combineProvider.wallet) &&
              (item.type == 'Transfert' ||
                  item.type == 'Transfert internationnal' ||
                  item.type == 'Depot' ||
                  item.type == 'Réequilibrage' ||
                  item.type.toString().toLowerCase().contains('commission')))
          ? '+ ${item.amountReceiver}'
          : ((item.walletReceiverEnvoi != combineProvider.wallet &&
                        item.type == 'Retrait' ||
                    item.type.toString().toLowerCase().contains(
                      'commission',
                    )) ||
                (item.walletReceiverTransfert != combineProvider.wallet &&
                        item.type == 'Retrait' ||
                    item.type.toString().toLowerCase().contains('commission')))
          ? '+ ${item.amount} ${item.devise}'
          : '- ${item.amount} ${item.devise}';
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: () => item.status == 'PENDING'
              ? Helper.nextPage(
                  context,
                  StatusDetail(
                    description: item.description,
                    montant: '${item.amount}',
                    status: item.status,
                  ),
                )
              : Helper.nextPage(context, DetailHistory(item: item)),
          borderRadius: BorderRadius.circular(10),
          splashColor: Colors.blue.shade100,
          highlightColor: Colors.blue.shade50,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Colors.grey.shade50],
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      alignment: Alignment.topRight,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                operationColor.withOpacity(0.15),
                                operationColor.withOpacity(0.08),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: operationColor.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Center(
                            child: HistoryHelper.getOperationImage(
                              providers,
                              size: 22,
                            ),
                          ),
                        ),
                        if (isPending || isSuccess)
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: isPending
                                  ? Colors.orange.shade600
                                  : Colors.green.shade600,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: Center(
                              child: Icon(
                                isPending ? Icons.access_time : Icons.check,
                                size: 9,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  HistoryHelper.getOperationTitle(item.type),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                montantText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  color: Color.fromARGB(255, 11, 39, 221),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 14,
                                color: Colors.grey.shade400,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: statusInfo.color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  statusInfo.text,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: statusInfo.color,
                                  ),
                                ),
                              ),
                              Spacer(),
                              Row(
                                children: [
                                  Text(
                                    formattedDate,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(width: 6),

                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      item.choiseType,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isSuccess)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(left: 8, top: 4),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),

                    if (isError)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(left: 8, top: 4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),

                if (isPending) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.orange,
                            ),
                            backgroundColor: Colors.orange.shade100,
                            minHeight: 3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Traitement...',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.orange.shade700,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
