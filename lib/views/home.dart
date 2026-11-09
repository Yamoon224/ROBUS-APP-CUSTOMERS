// ignore_for_file: use_build_context_synchronously, curly_braces_in_flow_control_structures, prefer_typing_uninitialized_variables, avoid_function_literals_in_foreach_calls, prefer_interpolation_to_compose_strings, import_of_legacy_library_into_null_safe, unused_local_variable
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:robus/services/app_update_service.dart';
import 'package:badges/badges.dart' as badges;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:connectivity_wrapper/connectivity_wrapper.dart';
import 'package:date_format/date_format.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:robus/config.dart';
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
import 'package:robus/models/rechargement.dart';
import 'package:robus/models/transfert.dart';
import 'package:robus/models/uv.dart';
import 'package:robus/models/virement.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/services/NotificationService.dart'
    show NotificationService;
import 'package:robus/services/combine_service.dart';
import 'package:robus/services/pusher_manager.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/1xbet/operator.dart';
import 'package:robus/views/auth/login.dart';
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
import 'package:robus/views/notification.dart';
import 'package:robus/views/rechargement/operator.dart';
import 'package:robus/views/international/operator.dart';
import 'package:robus/views/reloadUv/operator.dart';
import 'package:robus/views/reloadUv/pixel_innov_services.dart';
import 'package:robus/views/envoi/pixel_innov_international_services.dart';
import 'package:robus/views/envoi/pixel_innov_mobile_zone_transfer.dart';
import 'package:robus/views/reloadUv/send.dart';
import 'package:robus/views/retrait/operator.dart';
import 'package:robus/views/versement/operator.dart';
import 'package:robus/widets/solde.dart';
import 'package:robus/widets/status.dart';
import 'package:robus/widets/toast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constant.dart';
import '../models/commission.dart';
import '../models/credit.dart';
import '../models/tresortModel.dart';
import '../models/game.dart';
import '../models/notification.dart';
import 'user/profile.dart';
import 'package:audioplayers/audioplayers.dart';

// 🔹 Déclaration du typedef en top-level, avant toute classe
typedef HistoryParser = dynamic Function(dynamic);
const Duration providerCacheDuration = Duration(minutes: 5);

class HomePage extends StatefulWidget {
  static const routeName = '/home';
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with
        TickerProviderStateMixin,
        WidgetsBindingObserver,
        AutomaticKeepAliveClientMixin {
  // 🔑 Clés anti-doublons
  @override
  bool get wantKeepAlive => true;

  final Set<String> _historyKeys = {};
  final PageController _pageController = PageController(viewportFraction: 0.9);
  int _currentIndex = 0;

  final PusherManager _pusherManager = PusherManager();
  late StreamSubscription _pusherEventSubscription;
  late StreamSubscription _connectionStateSubscription;
  late StreamSubscription _connectionLogSubscription;
  bool _isPusherConnected = false;
  bool _isPusherConnecting = false;
  Timer? _autoReconnectTimer;
  final AudioPlayer _audioPlayer = AudioPlayer();
  OverlayEntry? _notificationOverlay;
  bool _isShowingNotification = false;
  Timer? _notificationTimer;

  DateTime _lastProviderUpdate = DateTime.now().subtract(
    const Duration(minutes: 10),
  );
  bool _isLoadingProviders = false;
  Timer? _periodicProviderRefreshTimer;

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
    "Rechargement de carte": (e) => RechargeModel.fromJson(e),
    "Credit telephoniques": (e) => CreditModel.fromJson(e),
    "Commande de carte": (e) => CommandModel.fromJson(e),
    "Commission remonté": (e) => CommissionModel.fromJson(e),
    "1xbet": (e) => SameModel.fromJson(e),
    "Achat UV wave": (e) => SameModel.fromJson(e),
    "Achat UV": (e) => SameModel.fromJson(e),
  };

  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();
  final combineService = CombineService();
  int _selectedIndex = 0;
  bool _isRefreshing = false;
  static const int _pageSize = 5;
  String _historyKey(dynamic item) =>
      '${item.type}_${item.id}_${item.dateCreated}';
  final Set<String> _loadedKeys = {};
  final PagingController<int, dynamic> _pagingController = PagingController(
    firstPageKey: 0,
  );
  final TextEditingController search = TextEditingController();
  int page = 1;
  Set<int> _currentPageIds = {};
  List<dynamic> _currentPageItems = [];
  final Map<String, List<Map<String, dynamic>>> _categorizedProviders = {};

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

  pusher() async {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );
    await _databaseHelper.pusher(context, combineProvider.wallet);
  }

  List<Map<String, dynamic>> _infoCards = [];

  String truncateBySentences(String text, {int maxSentences = 2}) {
    final sentences = text.split(RegExp(r'(?<=[.!?])\s+'));
    if (sentences.length <= maxSentences) {
      return text;
    }
    return sentences.take(maxSentences).join(' ') + '...';
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inMinutes < 1) return 'À l\'instant';
      if (difference.inHours < 1) return 'Il y a ${difference.inMinutes} min';
      if (difference.inDays < 1) return 'Il y a ${difference.inHours} h';
      if (difference.inDays < 7) return 'Il y a ${difference.inDays} j';

      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  Widget _buildInfoCard(
    BuildContext context,
    Map<String, dynamic> card,
    int index,
  ) {
    final hasImage = card['image'] != null && card['image'].isNotEmpty;
    final imageUrl = hasImage
        ? 'https://manager.robus.africa/public/${card['image']}'
        : null;
    final isUnread = card['read_at'] == null;
    final title = card['title'] ?? card['title'] ?? 'Notification';
    final message = card['message'] ?? card['description'] ?? '';

    return GestureDetector(
      onTap: () => Helper.nextPage(context, const NotificationPage()),
      child: Container(
        width: 300,
        margin: EdgeInsets.only(
          left: index == 0 ? 16 : 12,
          right: index == 0 ? 0 : 16,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue.shade400, Colors.blue.shade600],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.blue.withOpacity(0.15), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 6),
              spreadRadius: 1,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image ou icône sur le côté (plus compact)
              if (hasImage)
                Container(
                  width: 80,
                  height: 80,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.white.withOpacity(0.2),
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              valueColor: AlwaysStoppedAnimation(
                                Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.white.withOpacity(0.1),
                          child: Center(
                            child: Icon(
                              Icons.image,
                              color: Colors.white.withOpacity(0.5),
                              size: 30,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                )
              else
                Container(
                  width: 80,
                  height: 80,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.notifications,
                      color: Colors.white.withOpacity(0.8),
                      size: 30,
                    ),
                  ),
                ),

              // Contenu texte à côté de l'image
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Ligne supérieure : Titre + indicateur non-lu
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(left: 4),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // Message avec gestion de la hauteur
                    Flexible(
                      child: Text(
                        message,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.9),
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Ligne inférieure : Date + badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDate(card['createdAt']),
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKycGuideCard() {
    const stepStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: Colors.black87,
      height: 1.5,
    );
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('1. Cliquez sur les 3 traits à gauche', style: stepStyle),
          const Text('2. Cliquez sur COORDONNEES KYC', style: stepStyle),
          const Text('3. Renseignez les différents cases', style: stepStyle),
          const Text('   - photo de profil', style: stepStyle),
          const Text("   - Pièce d'identité recto", style: stepStyle),
          const Text("   - Pièce d'identité en verso", style: stepStyle),
          const Text('4. Cliquez sur ENVOYER', style: stepStyle),
          const SizedBox(height: 10),
          Text(
            'NB: Votre compte sera activé dans un délai de 24H par la Banque, '
            'une fois que vos coordonnées KYC renseignées sont bien lisibles et correctes.',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.brown.shade400,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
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

            // Badge "Nouveau"+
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

  _logout() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.clear();
    Helper.nextPage(context, const LoginPage());
  }

  _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  Widget _buildNavItemWrapper(Widget child) {
    return Expanded(child: child);
  }

  copyToClipboard(data) async {
    await Clipboard.setData(ClipboardData(text: data)).then(
      (value) => Toast().successToast(context, 'Copier dans le presse papier'),
    );
  }

  convert(String date) {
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

  _launchUrl() async {
    await launchUrl(Uri(scheme: 'tel', path: robusPhone));
  }

  close() {
    setState(() => quit += 1);
    if (quit == 1) {
      Toast().infoToast(context, 'Appuyer encore pour quitter');
      Timer(const Duration(seconds: 2), () => setState(() => quit = 0));
    } else
      exit(0);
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
          if (item.status != 'PENDING' && item.status != 'PROCESSING') continue;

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

  /// Achat d'UV : le formulaire suit les moyens de paiement activés par l'administration.
  /// Paystack seul : formulaire Paystack. Pixel Innov seul : services Pixel Innov.
  /// Les deux : choix entre les deux. Aucun : le menu « Achat UV » n'apparaît pas.
  Widget? _buildUvPurchasePage(List<dynamic> items) {
    final names = items
        .whereType<Map>()
        .map((e) => (e['name'] ?? e['provider'] ?? '').toString().toLowerCase().trim())
        .toList();
    final hasPaystack = names.any((n) => n.startsWith('paystack'));
    final hasPixel = names.any((n) => n.startsWith('pixel innov'));

    if (hasPaystack && hasPixel) {
      return ReloadUvOperatorPage(items: items);
    }
    if (hasPixel) {
      return const PixelInnovServicesPage(
        uvPurchase: true,
        title: 'Achat UV',
        subtitle: 'Choisissez votre opérateur',
      );
    }
    if (hasPaystack) return SendOperatorPage(item: {'name': 'Paystack'});
    if (items.isNotEmpty) return ReloadUvOperatorPage(items: items);
    return null;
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
      // La liste des services est mémorisée 5 min : on force son rechargement à l'actualisation
      await getProvider(forceRefresh: true);
      await _loadInitialData();
      Future.delayed(const Duration(seconds: 1), () {
        _loadBackgroundData();
      });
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
      // await Future.delayed(const Duration(milliseconds: 300));

      // 🔹 Charger les données non essentielles en parallèle
      await Future.wait([
        combineService.getOffers(context),
        combineService.getNotifications(context),
        combineService.getNotificationMessages(context),
        combineService.getBlackCommission(context),
        combineService.getTransactionJournalier(context),
        combineService.getKYCFile(context),
        getProvider(),
      ], eagerError: false);

      _buildInfoCardsFromNotifications();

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

      await getProvider();
    } catch (e) {
      debugPrint('Erreur lors du chargement en arrière-plan: $e');
    }
  }

  void _buildInfoCardsFromNotifications() {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    setState(() {
      _infoCards = combineProvider.notificationMessages.map((notif) {
        return {
          'id': notif.id,
          'title': notif.data['title'] ?? '',
          'description': notif.data['message'] ?? '',
          'image': notif.image ?? '',
          'createdAt': notif.createdAt ?? '',
        };
      }).toList();
    });
  }

  Future<void> getProvider({bool forceRefresh = false}) async {
    // Vérifier le cache
    if (!forceRefresh) {
      final cacheAge = DateTime.now().difference(_lastProviderUpdate);
      if (cacheAge < providerCacheDuration && menuItem.isNotEmpty) {
        return;
      }
    }

    // Éviter les appels multiples
    if (_isLoadingProviders && !forceRefresh) {
      return;
    }

    setState(() => _isLoadingProviders = true);

    try {
      final data = await _databaseHelper.getProvider();

      if (!mounted) return;

      if (data == null) {
        if (mounted && forceRefresh) {
          Toast().errorToast(context, 'Impossible de charger les services');
        }
        return;
      }

      final providerData = Map<String, dynamic>.from(data);
      // Services fermés depuis l'admin (ex. mobile_zone) : retirés du menu
      final mobileZoneClosed = DatabaseHelper.closedServices.contains('mobile_zone');
      final depositZoneServices = <dynamic>[];
      Map<String, dynamic>? robusProvider;

      dynamic separatePixelDirect(dynamic value) {
        if (value is List) {
          final remaining = <dynamic>[];
          for (final item in value) {
            if (item is Map) {
              final mapped = Map<String, dynamic>.from(item);
              final isPixelDirect = mapped['is_pixel_innov'] == true ||
                  mapped['pixel_service_id'] != null;
              final providerName =
                  (mapped['provider'] ?? mapped['name'] ?? '').toString();
              if (isPixelDirect) {
                // Pas de « Robus Direct » : la carte « ROBUS » suffit.
                if (providerName.toLowerCase() == 'robus') {
                  robusProvider ??= {
                    ...mapped,
                    'provider': 'ROBUS',
                    'display_name': 'ROBUS',
                    'is_robus': true,
                  };
                } else {
                  depositZoneServices.add({
                    ...mapped,
                    'display_name': '$providerName Direct',
                  });
                }
                continue;
              }
              if (providerName.toLowerCase() == 'robus') {
                robusProvider = {
                  ...mapped,
                  'provider': 'ROBUS',
                  'display_name': 'ROBUS',
                  'is_robus': true,
                };
              }
            }
            remaining.add(item);
          }
          return remaining;
        }
        if (value is Map<String, dynamic>) {
          return value.map(
            (key, nested) => MapEntry(key, separatePixelDirect(nested)),
          );
        }
        return value;
      }

      if (providerData.containsKey('Transfert national')) {
        providerData['Transfert national'] =
            separatePixelDirect(providerData['Transfert national']);
      }

      final apiDepositZone = providerData['Dépôt zone'];
      if (apiDepositZone is List) {
        for (final item in apiDepositZone) {
          if (item is Map &&
              !depositZoneServices.any((existing) =>
                  existing is Map &&
                  existing['service_id'] == item['service_id'])) {
            final mapped = Map<String, dynamic>.from(item);
            final providerName =
                (mapped['provider'] ?? mapped['name'] ?? '').toString();
            // ROBUS n'a qu'une seule carte (« ROBUS ») : pas de « Robus Direct ».
            if (providerName.toLowerCase() == 'robus') {
              robusProvider ??= {
                ...mapped,
                'provider': 'ROBUS',
                'display_name': 'ROBUS',
                'is_robus': true,
              };
              continue;
            }
            depositZoneServices.add({
              ...mapped,
              'display_name': '$providerName Direct',
            });
          }
        }
      }
      if (mobileZoneClosed) {
        depositZoneServices.clear();
        robusProvider = null;
        providerData.remove('Dépôt zone');
      }
      if (robusProvider != null) {
        depositZoneServices.insert(0, robusProvider!);
      }
      if (depositZoneServices.isNotEmpty) {
        providerData['Dépôt zone'] = depositZoneServices;
      }

      final tempMenuItems = <Map<String, dynamic>>[];
      final tempCategorized = <String, List<Map<String, dynamic>>>{};

      final futures = <Future>[];

      await Future.forEach<MapEntry<String, dynamic>>(
          providerData.entries.toList(), (
        entry,
      ) async {
        final k = entry.key;
        final v = entry.value;

        try {
          Widget? page;
          String imagePath = '';

          // Mapping rapide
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
              page = _buildUvPurchasePage(_toList(v));
              imagePath = '${CommonVariable.imgRoute}reload-uv.png';
              break;
            case "Transfert mobile Zone":
              page = const PixelInnovMobileZoneTransferPage();
              imagePath = '${CommonVariable.imgRoute}transfert.png';
              break;
            case "Dépôt zone":
              page = PixelInnovServicesPage(services: _toList(v));
              imagePath = '${CommonVariable.imgRoute}reload-uv.png';
              break;
            case "International zone":
              page = const PixelInnovInternationalServicesPage();
              imagePath = '${CommonVariable.imgRoute}transfert.png';
              break;
          }

          if (page != null) {
            final displayTitle = k == "Transfert mobile Zone"
                ? "TRANSFERT INTERNATIONAL ZONE"
                : k == "Dépôt zone"
                    ? "Dépôt Zone Locale"
                    : k;
            final menuItem = {
              'title': displayTitle,
              'image': imagePath,
              'link': page,
              'category': _getCategory(k),
              'updatedAt': DateTime.now().toIso8601String(),
            };
            tempMenuItems.add(menuItem);

            final category = _getCategory(k);
            if (!tempCategorized.containsKey(category)) {
              tempCategorized[category] = [];
            }
            tempCategorized[category]!.add(menuItem);
          }
        } catch (e) {
          debugPrint('Erreur catégorie $k: $e');
        }
      });

      // Dépôt zone doit rester accessible même si une ancienne version de
      // l'API user/providers ne renvoie pas encore cette rubrique. La page
      // charge ensuite les opérateurs Pixel Innov réellement disponibles
      // depuis l'endpoint dédié, selon le pays du client.
      if (!mobileZoneClosed &&
          !tempMenuItems.any((item) => item['title'] == 'Dépôt Zone Locale')) {
        const title = 'Dépôt zone';
        final depositZoneItem = <String, dynamic>{
          'title': 'Dépôt Zone Locale',
          'image': '${CommonVariable.imgRoute}reload-uv.png',
          'link': PixelInnovServicesPage(services: depositZoneServices),
          'category': _getCategory(title),
          'updatedAt': DateTime.now().toIso8601String(),
        };
        tempMenuItems.add(depositZoneItem);
        tempCategorized
            .putIfAbsent(_getCategory(title), () => <Map<String, dynamic>>[])
            .add(depositZoneItem);
      }

      if (mounted) {
        setState(() {
          menuItem = tempMenuItems;
          _categorizedProviders.clear();
          _categorizedProviders.addAll(tempCategorized);
          _lastProviderUpdate = DateTime.now();
        });
      }
    } catch (e) {
      debugPrint('❌ Erreur getProvider: $e');
      Toast().errorToast(context, 'Impossible de rafraîchir les services');
    } finally {
      if (mounted) {
        setState(() => _isLoadingProviders = false);
      }
    }
  }

  String _getCategory(String title) {
    if (title == 'Dépôt zone') {
      return 'Dépôt Zone Locale';
    } else if (title == 'International zone') {
      return 'International zone';
    } else if (title.contains('Transfert') || title.contains('Retrait')) {
      return 'Transferts';
    } else if (title.contains('Facture') || title.contains('Paiement')) {
      return 'Paiements';
    } else if (title.contains('Carte') || title.contains('Rechargement')) {
      return 'Cartes';
    } else if (title.contains('Crédit') || title.contains('Téléphonique')) {
      return 'Télécom';
    } else {
      return 'Autres';
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.loaderOverlay.show();
    });

    _initializePusher();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) AppUpdateService.checkForUpdate(context);
    });

    _pagingController.addPageRequestListener(getHistories);

    _loadInitialData()
        .then((_) {
          if (context.loaderOverlay.visible) {
            context.loaderOverlay.hide();
          }
          // Charger le reste en arrière-plan
          Future.delayed(const Duration(seconds: 1), () {
            _loadBackgroundData();
          });
        })
        .catchError((error) {
          if (context.loaderOverlay.visible) {
            context.loaderOverlay.hide();
          }
        });
  }

  Future<void> _initializePusher() async {
    try {
      await _pusherManager.initialize(context);

      // Écouter les événements
      _pusherEventSubscription = _pusherManager.eventStream.listen(
        _handlePusherEvent,
      );

      // Écouter l'état de connexion
      _connectionStateSubscription = _pusherManager.connectionStateStream
          .listen((connected) {
            setState(() {
              _isPusherConnected = connected;
            });
          });

      // Connecter
      await _pusherManager.connect();

      _startAutoReconnectTimer();
    } catch (e) {
      _schedulePusherReconnect();
    }
  }

  void _startAutoReconnectTimer() {
    // Reconnexion automatique toutes les 5 minutes si déconnecté
    _autoReconnectTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      if (!_isPusherConnected && !_isPusherConnecting) {
        _pusherManager.connect().catchError((e) {
        });
      }
    });
  }

  void _schedulePusherReconnect() {
    Future.delayed(const Duration(seconds: 10), () {
      if (!_isPusherConnected) {
        _pusherManager.connect().catchError((e) {
          _schedulePusherReconnect();
        });
      }
    });
  }

  void _handlePusherEvent(Map<String, dynamic> event) {
    final String channel = event['channel'] ?? '';
    final String eventName = event['event'] ?? ''; // Ajout du nom de l'event
    dynamic rawData = event['data'];

    Map<String, dynamic> data = {};

    // 🔥 CORRECTION IMPORTANTE : Gérer les données String
    if (rawData is String) {
      try {
        if (rawData.isNotEmpty) {
          data = json.decode(rawData) as Map<String, dynamic>;
        } else {
          return;
        }
      } catch (e) {
        return;
      }
    } else if (rawData is Map) {
      data = Map<String, dynamic>.from(rawData as Map);
    } else if (rawData == null) {
      return;
    } else {
      return;
    }

    // Rafraîchir l'historique
    _refreshHistoryInRealTime();

    // Vérifier si c'est un événement système
    if (channel.startsWith('pusher:')) {
      return;
    }

    // Traiter la notification
    if (_shouldShowNotification(channel)) {
      _processPusherNotification(channel, data);
    } else {
    }
  }

  bool _shouldShowNotification(String channel) {
    // Liste des canaux qui doivent afficher une notification
    final importantChannels = [
      // Canaux "choose"
      'wallet-phone-choose-created',
      'wallet-bank-choose-created',
      'wallet-transfers-choose-created',
      'wallet-paiement-choose-created',
      'wallet-card-choose-created',
      'wallet-inter-choose-created',
      'wallet-xbet-choose-created',
      'wallet-versement-choose-created',
      'wallet-tresort-choose-created',
      'wallet-push-choose-created',
      'wallet-djamo-choose-created',
      'wallet-drawal-choose-created',

      // Canaux de création
      'wallet-phone-created',
      'wallet-bank-created',
      'wallet-xbet-created',
      'wallet-versement-created',
      'wallet-tresort-created',
      'wallet-push-created',
      'wallet-djamo-created',
      'wallet-paiement-created',
      'wallet-transfers-created',
      'wallet-inter-created',
      'wallet-card-created',
      'wallet-drawal-created',

      // Canaux de mise à jour
      'updated_phone',
      'updated_bank',
      'updated_paiement',
      'updated_transfers',
      'updated_inter',
      'updated_card',
      'updated_djamo',
      'update_wallet_djamo',
      'updated_push',
      'update_wallet_push',
      'updated_tresort',
      'update_wallet_tresort',
      'updated_versment',
      'update_wallet_versment',

      // Autres canaux
      'user-single',
      'card-bank-created',
      'phone-credit-created',
    ];
    for (final importantChannel in importantChannels) {
      if (channel.contains(importantChannel)) {
        return true;
      }
    }

    return false;
  }

  void _processPusherNotification(String channel, Map<String, dynamic> data) {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    // 1. On cherche l'ID de plusieurs façons
    final String? incomingUserId =
        data['userId']?.toString() ?? data['user_id']?.toString();
    final String? currentUserId = combineProvider.user?['id']?.toString();

    // Si incomingUserId est null, c'est peut-être un événement global (public), on laisse passer.
    if (incomingUserId != null && incomingUserId != currentUserId) {
      return;
    }

    final userId = data['userId']?.toString();

    // Vérifier que c'est pour l'utilisateur courant
    if (userId != combineProvider.user?['id']?.toString()) {
      return;
    }

    // Construire la notification
    final notification = {
      'id':
          data['id']?.toString() ?? '${DateTime.now().millisecondsSinceEpoch}',
      'title': _getNotificationTitle(channel),
      'message': _getNotificationMessage(channel, data),
      'image': '',
      'createdAt': DateTime.now().toIso8601String(),
      'type': 'pusher',
      'data': data,
    };

    // Afficher la notification
    _showTopNotification(
      notification['title'] as String,
      notification['message'] as String,
      notification,
    );

    // Ajouter aux cartes d'information
    setState(() {
      _infoCards.insert(0, notification);
      if (_infoCards.length > 5) {
        _infoCards = _infoCards.take(5).toList();
      }
      _homeNotifications++;
    });
  }

  String _getNotificationTitle(String channel) {
    // 🔥 Version améliorée avec emojis et titres plus précis
    const Map<String, String> titleMap = {
      // Canaux de mise à jour (updated_)
      'updated_phone': '📱 Recharge téléphonique',
      'updated_bank': '🏦 Transfert bancaire',
      'updated_paiement': '💳 Paiement de facture',
      'updated_transfers': '🔄 Transfert national',
      'updated_inter': '🌍 Transfert international',
      'updated_card': '💳 Rechargement de carte',
      'updated_order_card': '💳 Rechargement de carte',

      'updated_push': '💳 Rechargement de carte Push',
      'updated_tresort': '💳 Rechargement de Tresort Money',
      'updated_versment': '💳 Rechargement de Virement bancaire',
      'updated_djamo': '💳 Rechargement de carte Djamo',
      'updated_xbet': '💳 Transaction 1Xbet',

      'wallet-phone-choose-created': 'Opérateur en traitement',
      'wallet-bank-choose-created': 'Banque en traitement',
      'wallet-transfers-choose-created': 'Réseau en traitement',
      'wallet-paiement-choose-created': 'Fournisseur en traitement',
      'wallet-card-choose-created': 'Type de carte en traitement',
      'wallet-inter-choose-created': 'Destination en traitement',
      'wallet-xbet-choose-created': 'Option 1xBet',
      'wallet-versement-choose-created': 'Type versement',
      'wallet-tresort-choose-created': 'Option Tresort',
      'wallet-push-choose-created': 'Option Push',
      'wallet-djamo-choose-created': 'Option Djamo',
      'wallet-drawal-choose-created': '⚠️ Veuillez confirmer le retrait SVP',

      // Canaux de création (nouvelle transaction)
      'wallet-phone-created': '📱 Nouvelle recharge',
      'wallet-bank-created': '🏦 Nouveau virement',
      'wallet-paiement-created': '💳 Nouveau paiement',
      'wallet-transfers-created': '🔄 Nouveau transfert',
      'wallet-inter-created': '🌍 Nouveau transfert international',
      'wallet-card-created': '💳 Nouveau rechargement carte',
      'wallet-xbet-created': '🎰 Nouvelle transaction 1xBet',
      'wallet-versement-created': '💰 Nouveau versement',
      'wallet-tresort-created': '💸 Nouvelle transaction Tresort',
      'wallet-push-created': '📲 Nouvelle transaction Push',
      'wallet-djamo-created': '📱 Nouvelle transaction Djamo',
      'wallet-drawal-created': '📱 Nouvelle demande de retrait',

      // Autres canaux
      'user-single': '👤 Profil mis à jour',
      'card-bank-created': '💳 Nouvelle carte ajoutée',
      'phone-credit-created': '📱 Crédit téléphonique',
    };

    // Chercher une correspondance exacte d'abord
    for (final key in titleMap.keys) {
      if (channel.contains(key)) {
        return titleMap[key]!;
      }
    }

    // Fallback intelligent selon le type de canal
    if (channel.contains('updated_')) {
      return '📊 Transaction mise à jour';
    } else if (channel.contains('choose')) {
      return '🎯 En cours de traitement';
    } else if (channel.contains('created')) {
      return '🆕 Nouvelle transaction';
    } else if (channel.contains('wallet-')) {
      return '💰 Opération portefeuille';
    }

    return '🔔 Notification';
  }

  // Message personnalisé selon le canal
  String _getNotificationMessage(String channel, Map<String, dynamic> data) {
    // 🔥 Extraction améliorée avec valeurs par défaut pertinentes
    final amount = data['amount']?.toString() ?? '';
    final status = data['status']?.toString()?.toUpperCase() ?? '';
    final provider = data['provider']?.toString() ?? '';
    final phone = data['phone']?.toString() ?? '';
    final devise = data['devise']?.toString() ?? 'FCFA';
    final reference = data['Reference']?.toString() ?? '';
    final transactionId = data['id']?.toString() ?? '';
    final choiceType = data['choiseType']?.toString() ?? '';
    final walletAmount = data['amount_wallet']?.toString() ?? '';

    // 🔥 Formatter le montant avec séparateur de milliers
    String formatAmount(String amt) {
      if (amt.isEmpty) return '';
      try {
        final numValue = num.tryParse(amt);
        if (numValue == null) return amt;
        return '${numValue.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]} ')}';
      } catch (e) {
        return amt;
      }
    }

    final formattedAmount = formatAmount(amount);
    final formattedWalletAmount = formatAmount(walletAmount);

    // 🔥 Messages selon le statut avec emojis adaptés
    Map<String, String> statusEmojis = {
      'SUCCESS': '✅',
      'ERROR': '❌',
      'FAILED': '❌',
      'PENDING': '🔄',
      'PROCESSING': '⚙️',
      'COMPLETED': '✅',
      'CANCELLED': '🚫',
      'EXPIRED': '⏰',
    };

    final statusEmoji = statusEmojis[status] ?? '📋';

    // 🔥 Messages spécifiques par canal
    if (channel.contains('updated_phone')) {
      final phoneFormatted = phone.length > 8
          ? '${phone.substring(0, 4)}****${phone.substring(phone.length - 2)}'
          : phone;

      switch (status) {
        case 'SUCCESS':
          return '$statusEmoji Recharge de $formattedAmount $devise sur $phoneFormatted ($provider) a été effectuée avec succès.';
        case 'ERROR':
        case 'FAILED':
          return '$statusEmoji Échec de la recharge de $formattedAmount $devise sur $phoneFormatted. Votre solde n\'a pas été débité.';
        case 'PENDING':
          return '$statusEmoji Votre recharge de $formattedAmount $devise sur $phoneFormatted est en attente de traitement.';
        case 'PROCESSING':
          return '$statusEmoji Recharge de $formattedAmount $devise sur $phoneFormatted en cours de traitement.';
        default:
          return '$statusEmoji Recharge téléphonique: $formattedAmount $devise - $status';
      }
    }

    if (channel.contains('updated_bank')) {
      switch (status) {
        case 'SUCCESS':
          return '$statusEmoji Transfert bancaire de $formattedAmount $devise effectué avec succès.';
        case 'ERROR':
          return '$statusEmoji Transfert bancaire de $formattedAmount $devise échoué.';
        case 'PENDING':
          return '$statusEmoji Transfert bancaire de $formattedAmount $devise en attente de validation.';
        default:
          return '$statusEmoji Transfert bancaire: $formattedAmount $devise - $status';
      }
    }

    if (channel.contains('updated_paiement')) {
      switch (status) {
        case 'SUCCESS':
          return '$statusEmoji Paiement de facture de $formattedAmount $devise réglé avec succès.';
        case 'ERROR':
          return '$statusEmoji Échec du paiement de $formattedAmount $devise. Veuillez réessayer.';
        case 'PENDING':
          return '$statusEmoji Paiement de $formattedAmount $devise en attente de confirmation.';
        default:
          return '$statusEmoji Paiement facture: $formattedAmount $devise - $status';
      }
    }

    if (channel.contains('updated_transfers')) {
      switch (status) {
        case 'SUCCESS':
          return '$statusEmoji Transfert national de $formattedAmount $devise effectué.';
        case 'ERROR':
          return '$statusEmoji Transfert national de $formattedAmount $devise échoué.';
        case 'PENDING':
          return '$statusEmoji Transfert de $formattedAmount $devise en cours de traitement.';
        default:
          return '$statusEmoji Transfert national: $formattedAmount $devise - $status';
      }
    }

    if (channel.contains('updated_order_card')) {
      switch (status) {
        case 'SUCCESS':
          return '$statusEmoji Rechargement de carte de $formattedAmount $devise effectué.';
        case 'ERROR':
          return '$statusEmoji Rechargement de carte de $formattedAmount $devise échoué.';
        case 'PENDING':
          return '$statusEmoji Rechargement de carte de $formattedAmount $devise en cours de traitement.';
        default:
          return '$statusEmoji Rechargement de carte national: $formattedAmount $devise - $status';
      }
    }

    if (channel.contains('updated_inter')) {
      switch (status) {
        case 'SUCCESS':
          return '$statusEmoji Transfert international de $formattedAmount $devise envoyé avec succès.';
        case 'ERROR':
          return '$statusEmoji Transfert international de $formattedAmount $devise échoué.';
        case 'PENDING':
          return '$statusEmoji Transfert international de $formattedAmount $devise en cours de traitement.';
        default:
          return '$statusEmoji Transfert international: $formattedAmount $devise - $status';
      }
    }

    if (channel.contains('updated_card')) {
      switch (status) {
        case 'SUCCESS':
          return '$statusEmoji Rechargement de carte de $formattedAmount $devise effectué.';
        case 'ERROR':
          return '$statusEmoji Rechargement de carte de $formattedAmount $devise échoué.';
        case 'PENDING':
          return '$statusEmoji Rechargement de carte de $formattedAmount $devise en attente.';
        default:
          return '$statusEmoji Rechargement carte: $formattedAmount $devise - $status';
      }
    }

    if (channel.contains('updated_bank_send')) {
      switch (status) {
        case 'SUCCESS':
          return '$statusEmoji Rechargement de bank send de $formattedAmount $devise effectué.';
        case 'ERROR':
          return '$statusEmoji Rechargement de bank send de $formattedAmount $devise échoué.';
        case 'PENDING':
          return '$statusEmoji Rechargement de bank send de $formattedAmount $devise en attente.';
        default:
          return '$statusEmoji Rechargement bank send: $formattedAmount $devise - $status';
      }
    }

    if (channel.contains('updated_xbet')) {
      switch (status) {
        case 'SUCCESS':
          return '$statusEmoji Rechargement de Xbet de $formattedAmount $devise effectué.';
        case 'ERROR':
          return '$statusEmoji Rechargement de Xbet de $formattedAmount $devise échoué.';
        case 'PENDING':
          return '$statusEmoji Rechargement de Xbet de $formattedAmount $devise en attente.';
        default:
          return '$statusEmoji Rechargement Xbet: $formattedAmount $devise - $status';
      }
    }

    if (channel.contains('updated_djamo')) {
      switch (status) {
        case 'SUCCESS':
          return '$statusEmoji Rechargement de carte Djamo de $formattedAmount $devise effectué.';
        case 'ERROR':
          return '$statusEmoji Rechargement de carte Djamo de $formattedAmount $devise échoué.';
        case 'PENDING':
          return '$statusEmoji Rechargement de carte Djamo de $formattedAmount $devise en attente.';
        default:
          return '$statusEmoji Rechargement carte Djamo: $formattedAmount $devise - $status';
      }
    }

    if (channel.contains('updated_push')) {
      switch (status) {
        case 'SUCCESS':
          return '$statusEmoji Rechargement de carte Push de $formattedAmount $devise effectué.';
        case 'ERROR':
          return '$statusEmoji Rechargement de carte Push de $formattedAmount $devise échoué.';
        case 'PENDING':
          return '$statusEmoji Rechargement de carte Push de $formattedAmount $devise en attente.';
        default:
          return '$statusEmoji Rechargement carte Push : $formattedAmount $devise - $status';
      }
    }

    if (channel.contains('updated_tresort')) {
      switch (status) {
        case 'SUCCESS':
          return '$statusEmoji Rechargement de carte Tde $formattedAmount $devise effectué.';
        case 'ERROR':
          return '$statusEmoji Rechargement de carte tresort Money de $formattedAmount $devise échoué.';
        case 'PENDING':
          return '$statusEmoji Rechargement de carte tresort Money de $formattedAmount $devise en attente.';
        default:
          return '$statusEmoji Rechargement carte tresort Money : $formattedAmount $devise - $status';
      }
    }

    if (channel.contains('updated_versment')) {
      switch (status) {
        case 'SUCCESS':
          return '$statusEmoji Rechargement de versement de carteT $formattedAmount $devise effectué.';
        case 'ERROR':
          return '$statusEmoji Rechargement de versement de cartetresort $formattedAmount $devise échoué.';
        case 'PENDING':
          return '$statusEmoji Rechargement de versement de cartetresort $formattedAmount $devise en attente.';
        default:
          return '$statusEmoji Rechargement versement  : $formattedAmount $devise - $status';
      }
    }

    // 🔥 Messages pour les événements "choose" (sélection)
    if (channel.contains('choose')) {
      final String operationType = _getOperationTypeFromChannel(channel);

      if (choiceType.isNotEmpty) {
        return '🎯 $operationType sélectionné: $choiceType';
      }
      return '🎯 $operationType en cours de traitement';
    }

    // 🔥 Messages pour les événements de création
    if (channel.contains('created') && !channel.contains('choose')) {
      final String operationType = _getOperationTypeFromChannel(channel);

      if (amount.isNotEmpty) {
        return '🆕 Nouvelle demande de $operationType: $formattedAmount $devise';
      }
      return '🆕 Nouvelle demande de $operationType créée';
    }

    // 🔥 Messages généraux avec référence si disponible
    if (reference.isNotEmpty) {
      final refShort = reference.length > 12
          ? '${reference.substring(0, 8)}...'
          : reference;

      if (amount.isNotEmpty) {
        return '$statusEmoji Transaction #$refShort: $formattedAmount $devise - $status';
      }
      return '$statusEmoji Transaction #$refShort - $status';
    }

    if (amount.isNotEmpty) {
      return '$statusEmoji Opération de $formattedAmount $devise - $status';
    }

    if (transactionId.isNotEmpty) {
      return '$statusEmoji Transaction #$transactionId mise à jour';
    }

    return '📨 Une nouvelle activité sur votre compte';
  }

  String _getOperationTypeFromChannel(String channel) {
    const Map<String, String> operationTypes = {
      'phone': 'recharge téléphonique',
      'bank': 'transfert bancaire',
      'paiement': 'paiement de facture',
      'transfers': 'transfert national',
      'inter': 'transfert international',
      'card': 'rechargement de carte',
      'xbet': 'transaction 1xBet',
      'versement': 'versement',
      'tresort': 'transaction Tresort',
      'push': 'transaction Push',
      'djamo': 'transaction Djamo',
      'drawal': 'Confirmation du retrait',
    };

    for (final key in operationTypes.keys) {
      if (channel.contains(key)) {
        return operationTypes[key]!;
      }
    }

    return 'opération';
  }

  Future<void> _playNotificationSound(String status, String type) async {
    // Vibrations différentes selon l'importance
    HapticFeedback.heavyImpact();

    const Map<String, String> statusToSound = {
      'SUCCESS': 'success',
      'COMPLETED': 'success',
      'ERROR': 'error',
      'FAILED': 'error',
      'CANCELLED': 'error',
      'EXPIRED': 'error',
      'PENDING': 'info',
      'PROCESSING': 'info',
    };
    // Petite pause
    await Future.delayed(const Duration(milliseconds: 100));
    final soundType = statusToSound[status] ?? 'info';
    final soundTypeNotification = type ;
    await NotificationService().playSound(soundType, soundTypeNotification);
  }

  void _showTopNotification(
    String title,
    String message,
    Map<String, dynamic>? data,
  ) {
    _hideTopNotification();

    final nestedData = data?['data'];
    final status = nestedData?['status']?.toString() ?? '';
    final typeNotification = nestedData?['type']?.toString() ?? '';

    // Effets sonores et haptiques
    _playNotificationSound(status, typeNotification);

    // Créer l'overlay avec SafeArea
    _notificationOverlay = OverlayEntry(
      builder: (context) {
        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            margin: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 8,
              left: 16,
              right: 16,
            ),
            child: _buildTopNotificationCard(title, message, data),
          ),
        );
      },
    );

    Overlay.of(context).insert(_notificationOverlay!);

    setState(() {
      _isShowingNotification = true;
    });

    // Animation d'entrée
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {});
    });

    _notificationTimer = Timer(
      const Duration(seconds: 5),
      _hideTopNotification,
    );
  }

  Widget _buildTopNotificationCard(
    String title,
    String message,
    Map<String, dynamic>? data,
  ) {
    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.green.shade600, Colors.green.shade500],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.green.shade200.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: InkWell(
          onTap: () {
            _hideTopNotification();
            _onItemTapped(1);
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Icône
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.notifications_active,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // Contenu
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Titre avec badge si urgent
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (data != null && data['urgent'] == true)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                '!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 2),

                      // Message
                      Text(
                        message,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 13,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // Bouton fermer
                GestureDetector(
                  onTap: _hideTopNotification,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _hideTopNotification() {
    _notificationTimer?.cancel();
    _notificationTimer = null;

    if (_notificationOverlay != null) {
      _notificationOverlay!.remove();
      _notificationOverlay = null;
    }

    setState(() {
      _isShowingNotification = false;
    });
  }

  Future<void> _refreshHistoryInRealTime() async {
    // Incrémenter le badge sans toucher à la liste
    setState(() {
      _historyNotifications++;
    });

    try {
      final data = await _databaseHelper.getDashHistories(
        context,
        0,
        search: search.text,
        perPage: _pageSize,
      );

      final freshKeys = <String>{};
      final newItems = <dynamic>[];

      for (final entry in _historyMappers.entries) {
        final raw = data[entry.key];
        List rawList = [];

        if (raw == null) continue;
        if (raw is List) {
          rawList = raw;
        } else if (raw is Map && raw.containsKey('data') && raw['data'] is List) {
          rawList = raw['data'];
        } else {
          continue;
        }

        for (final e in rawList) {
          final item = entry.value(e);
          if (item.status != 'PENDING' && item.status != 'PROCESSING') continue;
          final key = _historyKey(item);
          freshKeys.add(key);
          if (_historyKeys.add(key)) {
            newItems.add(item);
          }
        }
      }

      if (!mounted) return;

      final currentList = List<dynamic>.from(_pagingController.itemList ?? []);

      // Retirer les items dont le statut a changé (plus PENDING/PROCESSING)
      currentList.removeWhere((item) => !freshKeys.contains(_historyKey(item)));

      // Insérer les nouveaux items en tête de liste
      if (newItems.isNotEmpty) {
        newItems.sort(
          (a, b) => _parseDate(b.dateCreated).compareTo(_parseDate(a.dateCreated)),
        );
        currentList.insertAll(0, newItems);
      }

      // Mise à jour silencieuse — itemList modifié directement, pas de reset
      if (mounted) {
        _pagingController.itemList = currentList;
      }
    } catch (e) {
      debugPrint('Erreur refresh temps réel: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // Gérer la connexion Pusher selon l'état de l'app
    switch (state) {
      case AppLifecycleState.resumed:
        AppUpdateService.checkForUpdate(context);
        if (!_isPusherConnected) {
          _pusherManager.connect();
        }
        break;
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
        _pusherManager.disconnect();
        break;
      case AppLifecycleState.detached:
        // Ne rien faire
        break;
      case AppLifecycleState.hidden:
        // Pour les versions récentes de Flutter
        _pusherManager.disconnect();
        break;
    }
  }

  @override
  void dispose() {
    // Nettoyer les notifications
    _hideTopNotification();
    _audioPlayer.dispose();

    _autoReconnectTimer?.cancel();
    _pusherEventSubscription.cancel();
    _connectionStateSubscription.cancel();
    _connectionLogSubscription.cancel();
    _pusherManager.disconnect();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final combineProvider = Provider.of<CombineProvider>(context);
    final history = combineProvider.historyItems;
    final theme = Theme.of(context);

    Widget _buildMenuItem(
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

    Widget _buildDrawer(
      BuildContext context,
      Size size,
      CombineProvider combineProvider,
    ) {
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
                          width: 60,
                          height: 60,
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
                              combineProvider.user != null &&
                                  combineProvider.user['image'] != null
                              ? ClipOval(
                                  child: Image.network(
                                    combineProvider.user['image'] ?? '',
                                    fit: BoxFit.cover,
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
                                    fontSize: 14,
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
                    _buildMenuItem(
                      context,
                      icon: Icons.person_outline_rounded,
                      title: 'Profil',
                      color: AppColors.blue,
                      onTap: () =>
                          Helper.nextPage(context, const ProfilePage()),
                    ),
                    const Divider(height: 1, color: AppColors.iconGray),

                    if (combineProvider.user != null &&
                        combineProvider.user['is_active'] == 0)
                      Column(
                        children: [
                          _buildMenuItem(
                            context,
                            icon: Icons.verified_user_outlined,
                            title: 'COORDONNEES KYC',
                            color: AppColors.marron,
                            onTap: () =>
                                Helper.nextPage(context, const KYCPage()),
                            badge: true,
                          ),
                          const Divider(height: 1, color: AppColors.iconGray),
                        ],
                      ),

                    _buildMenuItem(
                      context,
                      icon: Icons.currency_exchange_rounded,
                      title: 'Convertir devise',
                      color: AppColors.purpleAccent,
                      onTap: () =>
                          Helper.nextPage(context, const Convertisseur()),
                    ),
                    const Divider(height: 1, color: AppColors.iconGray),

                    _buildMenuItem(
                      context,
                      icon: Icons.location_on_outlined,
                      title: 'Point de relais',
                      color: const Color(0xFF1E88E5),
                      onTap: () =>
                          Helper.nextPage(context, const SDLocationsPage()),
                      badge: true,
                    ),
                    const Divider(height: 1, color: AppColors.iconGray),
                    _buildMenuItem(
                      context,
                      icon: Icons.support_agent_rounded,
                      title: 'Assistance',
                      color: AppColors.pink,
                      onTap: _launchUrl,
                    ),
                    const Divider(height: 1, color: AppColors.iconGray),

                    _buildMenuItem(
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
          ? _buildDrawer(context, size, combineProvider)
          : null,
      appBar: combineProvider.isOpen ? NavBar(back: false) : null,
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
                          AppColors.purpleColor.withOpacity(0.3),
                          AppColors.purpleColor.withOpacity(0.3),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: CustomScrollView(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Column(
                            children: [
                              const Solde(),
                              const SizedBox(height: 8),
                              if (combineProvider.user != null &&
                                  combineProvider.user['is_active'] == 0)
                                _buildKycGuideCard(),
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
                              final crossAxisCount = 4; // toujours 4 par ligne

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
                                child: _isLoadingProviders && menuItem.isEmpty
                                    ? _buildServiceSkeleton(
                                        8,
                                        gridWidth,
                                      ) // ← AJOUTEZ CETTE LIGNE
                                    : GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        padding: EdgeInsets.zero,
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: crossAxisCount,
                                              crossAxisSpacing: spacing,
                                              mainAxisSpacing: spacing,
                                              childAspectRatio:
                                                  childAspectRatio,
                                            ),
                                        itemCount: menuItem.length,
                                        itemBuilder: (context, index) {
                                          final item = menuItem[index];
                                          final bool isActive =
                                              combineProvider.user != null &&
                                              combineProvider
                                                      .user['is_active'] ==
                                                  1;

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

                        if (_infoCards.isNotEmpty)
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
                                  margin: EdgeInsets.zero,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                                  margin:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                        vertical: 0,
                                                      ),
                                                  padding: const EdgeInsets.all(
                                                    10,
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
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          Colors.grey.shade900,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    'Messages de la part de Robus',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          Colors.grey.shade600,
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
                                        height: 100,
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
                                              borderRadius:
                                                  BorderRadius.circular(10),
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
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            height: 1,
                            color: Colors.grey.shade300,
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
                              notificationCount: _homeNotifications,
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

  _buildHistoryCard(item) {
    final combineProvider = Provider.of<CombineProvider>(context);
    final statusInfo = HistoryHelper.getStatusInfo(item.status);
    final formattedDate = HistoryHelper.getFormattedDate(item.dateTreatment);
    final isPending = item.status == 'PENDING' || item.status == 'PROCESSING';
    final isSuccess = item.status == 'SUCCESS';
    final isError = item.status == 'ERROR';
    final operationColor = HistoryHelper.getOperationColor(item.type);
    final providers = item.provider;
    final bool isWithdrawAuther = item.choiseType == 'Retrait';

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
    } else if ((item.provider == "Push" && isWithdrawAuther) ||
        (item.provider == "Djamo" && isWithdrawAuther) ||
        (item.provider == "Tresort Money" && isWithdrawAuther) ||
        (item.provider == "Push" && item.choiseType == 2) ||
        (item.provider == "Djamo" && item.choiseType == 2) ||
        (item.provider == "Tresort Money" && item.choiseType == 2) ||
        (item.provider == "1Xbet" && item.type == 'Retrait 1Xbet')) {
      montantText = '+ ${item.amount}';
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
          onTap: () => item.status == 'PENDING' || item.status == 'PROCESSING'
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

Widget _buildServiceSkeleton(int count, double gridWidth) {
  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 4,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 0.85,
    ),
    itemCount: count,
    itemBuilder: (context, index) {
      return _AnimatedSkeletonItem(gridWidth: gridWidth);
    },
  );
}

// Widget animé pour le skeleton
class _AnimatedSkeletonItem extends StatefulWidget {
  final double gridWidth;

  const _AnimatedSkeletonItem({required this.gridWidth});

  @override
  State<_AnimatedSkeletonItem> createState() => _AnimatedSkeletonItemState();
}

class _AnimatedSkeletonItemState extends State<_AnimatedSkeletonItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 0.3,
      end: 0.8,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Container pour l'icône
            Container(
              width: widget.gridWidth * 0.65,
              height: widget.gridWidth * 0.65,
              decoration: BoxDecoration(
                color: Colors.grey.shade200.withOpacity(_animation.value),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            const SizedBox(height: 8),

            // Container pour le texte
            Container(
              width: widget.gridWidth * 0.8,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.grey.shade200.withOpacity(_animation.value),
                borderRadius: BorderRadius.circular(4),
              ),
            ),

            // Deuxième ligne de texte
            const SizedBox(height: 4),
            Container(
              width: widget.gridWidth * 0.5,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey.shade200.withOpacity(_animation.value),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        );
      },
    );
  }
}
