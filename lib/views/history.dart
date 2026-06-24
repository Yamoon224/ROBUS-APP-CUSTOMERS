// ignore_for_file: curly_braces_in_flow_control_structures, prefer_typing_uninitialized_variables, unnecessary_new, prefer_collection_literals, unnecessary_null_comparison, prefer_is_empty
import 'dart:async';

import 'package:date_format/date_format.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:provider/provider.dart';
import 'package:robus/constant.dart';
import 'package:robus/debug.dart';
import 'package:robus/helpers/historiqueHelpers.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/models/VersmentModel.dart';
import 'package:robus/models/bankSend.dart';
import 'package:robus/models/djamoModel.dart';
import 'package:robus/models/tresortModel.dart';
import 'package:robus/models/xbetModel.dart';
import 'package:robus/services/combine_service.dart';
import 'package:robus/views/detail_history.dart';
import '../db/databaseHelper.dart';
import '../models/command.dart';
import '../models/commission.dart';
import '../models/credit.dart';
import '../models/envoi.dart';
import '../models/facture.dart';
import '../models/game.dart';
import '../models/rechargement.dart';
import '../models/transfert.dart';
import '../models/uv.dart';
import '../models/virement.dart';
import '../providers/combine.dart';
import '../widets/status.dart';

typedef HistoryParser = dynamic Function(dynamic);

class HistoryPage extends StatefulWidget {
  static const routeName = '/historique';

  const HistoryPage({Key? key}) : super(key: key);

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final PagingController<int, dynamic> _pagingController = PagingController(
    firstPageKey: 1,
  );
  final TextEditingController _searchController = TextEditingController();

  // 🔧 getDashHistories(page, perPage) renvoie LES 16 CATÉGORIES À LA FOIS,
  // avec page/perPage appliqués globalement à chaque catégorie en parallèle
  // (pas de pagination indépendante par catégorie côté serveur). L'ancien
  // _pageSize = 2 était beaucoup trop bas : après filtrage (date/type), il
  // ne restait souvent presque rien à afficher pour une page donnée alors
  // qu'il y avait des centaines/milliers d'items correspondants plus loin.
  // On monte donc à 30 pour avoir une marge confortable.
  static const int _pageSize = 30;

  final combineService = CombineService();
  final Set<String> _historyKeys = {}; // Clés uniques pour éviter les doublons

  // 🔑 Catégorie d'origine de chaque item (clé du mapper), utilisée pour le
  // filtre par type — voir _applyTypeFilter. On ne peut pas se fier à
  // item.type qui varie selon le provider/backend pour une même catégorie
  // fonctionnelle (ex: "Depot", "Réequilibrage", "COMMISSION", "Commission
  // sur Transactions", "Commission sur International"...).
  final Map<String, String> _itemCategory = {};

  // Suit, pour la page globale courante, si chaque catégorie a encore des
  // données à charger. Dès que toutes les catégories actives (compte tenu
  // du filtre par type) sont épuisées, on arrête la pagination — c'est ce
  // qui corrige le bug de l'ancien _isLastPage (qui testait `is List` sur
  // une structure qui est en réalité toujours une Map, et retournait donc
  // `true` à tort dès la première page).
  final Map<String, bool> _categoryExhausted = {};

  String _historyKey(dynamic item) => '${item.type}_${item.id}';

  // ── Filtre par date ───────────────────────────────────────
  String _selectedDate = 'Toutes les dates';
  DateTime? _selectedFilterDate;
  List<String> _dateFilterOptions = [
    'Toutes les dates',
    "Aujourd'hui",
    'Cette semaine',
    'Ce mois',
  ];
  final List<String> _customDates = [];

  // ── Filtre par type de paiement ───────────────────────────
  String _selectedType = 'Tous les types';

  // Mapping clé-du-mapper → libellé affiché dans le filtre. Basé sur la clé
  // de _historyMappers (stable, sous notre contrôle), pas sur item.type.
  static const Map<String, String> _categoryToFilterLabel = {
    "Rechargement d'UV": 'Rechargement UV',
    "Transactions": 'Transactions (dépôts/retraits)',
    "Tresort Money": 'Tresort Money',
    "Push": 'Push',
    "Djamo": 'Djamo',
    "Paiements": 'Paiement facture',
    "Transfers inter": 'Transfert international',
    "Versements": 'Versement',
    "Virements": 'Virement',
    "Bank send": 'Bank Send',
    "Rechargement de carte": 'Rechargement de carte',
    "Credit telephoniques": 'Credit téléphonique',
    "Commande de carte": 'Commande de carte',
    "Commission remonté": 'Commission',
    "1xbet": '1xbet (dépôt/retrait)',
    "Achat UV wave": 'Achat UV Wave',
  };

  List<String> get _typeFilterOptions => [
        'Tous les types',
        ..._categoryToFilterLabel.values,
      ];

  // Catégories à considérer pour savoir si on a atteint la fin de la
  // pagination. Avec "Tous les types", toutes comptent. Avec un type
  // précis sélectionné, seule la catégorie correspondante compte — les
  // autres catégories peuvent être épuisées ou non, peu importe : on ne
  // s'arrête que quand celle qui nous intéresse n'a plus rien.
  List<String> get _relevantCategories {
    if (_selectedType == 'Tous les types') {
      return _historyMappers.keys.toList();
    }
    return _categoryToFilterLabel.entries
        .where((e) => e.value == _selectedType)
        .map((e) => e.key)
        .toList();
  }

  List<dynamic> _historiqueItems = [];
  bool _isRefreshing = false;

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
    "1xbet": (e) => xbetModel.fromJson(e),
    "Achat UV wave": (e) => SameModel.fromJson(e),
  };

  DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.fromMillisecondsSinceEpoch(0);
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        debugPrint('Erreur getHistories: $e');
      }
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  String translateStatus(String? status) {
    if (status == null) return 'Inconnu';

    switch (status.toLowerCase()) {
      case 'success':
        return 'Réussi';
      case 'failed':
        return 'Échoué';
      case 'error':
        return 'Échoué';
      case 'abandoned':
        return 'Annulé';
      case 'cancelled':
        return 'Annulé';
      case 'pending':
        return 'En attente';
      case 'PROCESSING':
        return 'En cours';
      case 'processing':
        return 'En cours';
      default:
        return 'Inconnu';
    }
  }

  // ── Détecte, pour CHAQUE catégorie de la réponse, si elle est épuisée
  // (page courante >= last_page, ou liste reçue plus courte que demandé). ─
  void _updateExhaustionState(Map<String, dynamic> data, int pageKey) {
    for (final category in _historyMappers.keys) {
      final raw = data[category];
      int? lastPage;
      int receivedLength = 0;

      if (raw is List) {
        receivedLength = raw.length;
      } else if (raw is Map) {
        final list = raw['data'];
        if (list is List) receivedLength = list.length;
        final pagination = raw['pagination'];
        if (pagination is Map && pagination['last_page'] != null) {
          lastPage = pagination['last_page'] as int;
        }
      }

      final reachedLastPage = lastPage != null && pageKey >= lastPage;
      final shortPage = receivedLength < _pageSize;

      if (reachedLastPage || (lastPage == null && shortPage)) {
        _categoryExhausted[category] = true;
      } else {
        _categoryExhausted[category] = false;
      }
    }
  }

  Future<void> _getHistories(int pageKey) async {
    try {
      final data = await _databaseHelper.getDashHistories(
        context,
        pageKey,
        search: _searchController.text,
        perPage: _pageSize,
      );

      final List<dynamic> newItems = [];

      for (final entry in _historyMappers.entries) {
        final category = entry.key;
        final raw = data[category];
        List rawList = [];

        if (raw == null) continue;

        if (raw is List) {
          rawList = raw;
        } else if (raw is Map &&
            raw.containsKey('data') &&
            raw['data'] is List) {
          rawList = raw['data'];
        } else {
          continue;
        }

        for (final e in rawList) {
          final item = entry.value(e);
          final key = _historyKey(item);

          if (_historyKeys.add(key)) {
            _itemCategory[key] = category;
            newItems.add(item);
          }
        }
      }

      // Met à jour, pour chaque catégorie, si elle est épuisée à cette
      // page — utilisé ensuite pour savoir si on doit proposer une page
      // suivante ou arrêter la pagination.
      _updateExhaustionState(data, pageKey);

      // Filtrer par date puis par type de paiement
      List<dynamic> filteredItems = _applyDateFilter(newItems);
      filteredItems = _applyTypeFilter(filteredItems);

      // Trier par date
      filteredItems.sort((a, b) {
        return _parseDate(b.dateCreated).compareTo(_parseDate(a.dateCreated));
      });

      if (pageKey == 1) {
        _historiqueItems.clear();
        _historiqueItems.addAll(filteredItems);
      } else {
        _historiqueItems.addAll(filteredItems);
      }

      // 🔑 On ne s'arrête que lorsque TOUTES les catégories pertinentes
      // (selon le filtre par type actif) sont épuisées. C'est la
      // correction du bug : l'ancien _isLastPage testait `is List` sur une
      // structure qui est toujours une Map ici, donc renvoyait `true` à
      // tort dès la première page et coupait la pagination prématurément,
      // même quand il restait des centaines d'items à charger.
      final relevant = _relevantCategories;
      final allExhausted =
          relevant.every((cat) => _categoryExhausted[cat] ?? false);

      if (allExhausted) {
        _pagingController.appendLastPage(filteredItems);
      } else {
        _pagingController.appendPage(filteredItems, pageKey + 1);
      }
    } catch (e) {
      debugPrint('Erreur lors du chargement des historiques: $e');
      _pagingController.error = e;
    } finally {
      if (_isRefreshing) setState(() => _isRefreshing = false);
    }
  }

  List<dynamic> _applyDateFilter(List<dynamic> items) {
    if (_selectedDate == 'Toutes les dates') return items;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    DateTime start;
    DateTime end;

    switch (_selectedDate) {
      case "Aujourd'hui":
        start = today;
        end = today.add(const Duration(days: 1));
        break;
      case 'Cette semaine':
        start = today.subtract(Duration(days: today.weekday - 1));
        end = start.add(const Duration(days: 7));
        break;
      case 'Ce mois':
        start = DateTime(now.year, now.month, 1);
        end = DateTime(now.year, now.month + 1, 1);
        break;
      default:
        if (_selectedFilterDate != null) {
          start = DateTime(
            _selectedFilterDate!.year,
            _selectedFilterDate!.month,
            _selectedFilterDate!.day,
          );
          end = start.add(const Duration(days: 1));
        } else {
          return items;
        }
    }

    return items.where((item) {
      final itemDate = _parseDate(item.dateCreated);
      return itemDate.isAfter(start.subtract(const Duration(seconds: 1))) &&
          itemDate.isBefore(end);
    }).toList();
  }

  // Compare le libellé sélectionné à la CATÉGORIE de l'item (via
  // _itemCategory), pas à item.type.
  List<dynamic> _applyTypeFilter(List<dynamic> items) {
    if (_selectedType == 'Tous les types') return items;

    return items.where((item) {
      final key = _historyKey(item);
      final category = _itemCategory[key];
      if (category == null) return false;

      final label = _categoryToFilterLabel[category];
      return label == _selectedType;
    }).toList();
  }

  void _resetPaginationState() {
    _historyKeys.clear();
    _itemCategory.clear();
    _categoryExhausted.clear();
  }

  void _onDateFilterChanged(String value) {
    setState(() {
      _selectedDate = value;

      if (value.contains('/')) {
        try {
          final parts = value.split('/');
          if (parts.length == 3) {
            final day = int.parse(parts[0]);
            final month = int.parse(parts[1]);
            final year = int.parse(parts[2]);
            _selectedFilterDate = DateTime(year, month, day);

            if (!_customDates.contains(value)) {
              _customDates.add(value);
            }
          }
        } catch (e) {
          _selectedFilterDate = null;
        }
      } else {
        switch (value) {
          case "Aujourd'hui":
            _selectedFilterDate = DateTime.now();
            break;
          case 'Cette semaine':
            final now = DateTime.now();
            _selectedFilterDate = now.subtract(Duration(days: now.weekday - 1));
            break;
          case 'Ce mois':
            final now = DateTime.now();
            _selectedFilterDate = DateTime(now.year, now.month, 1);
            break;
          default:
            _selectedFilterDate = null;
        }
      }

      _refreshData();
    });
  }

  void _onTypeFilterChanged(String value) {
    setState(() {
      _selectedType = value;
    });
    _refreshData();
  }

  Future<void> _refreshData() async {
    // Changer de filtre invalide tout ce qui a été chargé/déduit
    // précédemment : on réinitialise systématiquement.
    _resetPaginationState();
    _historiqueItems.clear();
    _pagingController.refresh();
    unawaited(_loadBackgroundData());
  }

  Future<void> _loadBackgroundData() async {
    final combineProvider = Provider.of<CombineProvider>(
      context,
      listen: false,
    );

    try {
      await Future.delayed(const Duration(milliseconds: 300));

      await Future.wait([
        // combineService.getOffers(context),
        // combineService.getNotifications(context),
        combineService.getBlackCommission(context),
        combineService.getTransactionJournalier(context),
        combineService.getStateJournalier(context),
        combineService.getTransactionMonth(context),
      ], eagerError: false);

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
    } catch (e) {
      debugPrint('Erreur lors du chargement en arrière-plan: $e');
    }
  }

  void _onSearchChanged(String value) {
    _refreshData();
  }

  String _formatDateTime(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final itemDay = DateTime(date.year, date.month, date.day);

      if (itemDay == today) {
        return "Aujourd'hui ${formatDate(date, [HH, ':', nn])}";
      } else if (itemDay == yesterday) {
        return "Hier ${formatDate(date, [HH, ':', nn])}";
      } else {
        return formatDate(date, [dd, '/', mm, '/', yyyy, ' ', HH, ':', nn]);
      }
    } catch (e) {
      return dateStr;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'SUCCESS':
      case 'COMPLETED':
      case 'TERMINÉ':
      case 'TERMINEE':
        return const Color(0xFF10B981);
      case 'PENDING':
      case 'EN ATTENTE':
        return const Color(0xFFF59E0B);
      case 'PROCESSING':
      case 'EN COURS':
      case 'EN COURS DE TRAITEMENT':
        return const Color(0xFF3B82F6);
      case 'FAILED':
      case 'CANCELLED':
      case 'ECHEC':
      case 'ANNULÉ':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6B7280);
    }
  }

  @override
  void initState() {
    super.initState();
    _pagingController.addPageRequestListener((pageKey) {
      _getHistories(pageKey);
    });
    unawaited(_loadBackgroundData());
  }

  @override
  void dispose() {
    _pagingController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode
          ? const Color(0xFF121212)
          : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, theme, isDarkMode),
            _buildFilters(context, theme, isDarkMode),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  setState(() => _isRefreshing = true);
                  _refreshData();
                },
                child: PagedListView<int, dynamic>(
                  pagingController: _pagingController,
                  padding: const EdgeInsets.only(bottom: 20),
                  builderDelegate: PagedChildBuilderDelegate<dynamic>(
                    itemBuilder: (context, item, index) {
                      return _buildHistoryItem(item, theme, isDarkMode, index);
                    },
                    firstPageProgressIndicatorBuilder: (_) =>
                        const _HistoryLoadingSkeleton(),
                    newPageProgressIndicatorBuilder: (_) =>
                        const _HistoryLoadingItem(),
                    noItemsFoundIndicatorBuilder: (_) =>
                        _EmptyHistoryWidget(theme: theme),
                    noMoreItemsIndicatorBuilder: (_) =>
                        _EndOfHistoryListWidget(theme: theme),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _isRefreshing
          ? FloatingActionButton.small(
              onPressed: null,
              backgroundColor: theme.colorScheme.primary,
              child: const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildHeader(BuildContext context, ThemeData theme, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: Colors.white.withOpacity(0.12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Rechercher une transaction...',
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                      ),
                      border: InputBorder.none,
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: Colors.white.withOpacity(0.7),
                        size: 22,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 20,
                      ),
                    ),
                    cursorColor: Colors.white,
                  ),
                ),
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    onPressed: () {
                      _searchController.clear();
                      _refreshData();
                    },
                    icon: Icon(
                      Icons.clear_rounded,
                      color: Colors.white.withOpacity(0.7),
                      size: 22,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(BuildContext context, ThemeData theme, bool isDarkMode) {
    final allOptions = [..._dateFilterOptions, ..._customDates];
    final hasActiveFilters =
        _selectedDate != 'Toutes les dates' || _selectedType != 'Tous les types';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.withOpacity(0.1), width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? const Color(0xFF2D2D2D)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedDate,
                      isExpanded: true,
                      icon: Icon(
                        Icons.expand_more_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      dropdownColor: isDarkMode
                          ? const Color(0xFF2D2D2D)
                          : Colors.white,
                      items: allOptions.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              value,
                              style: TextStyle(
                                color: isDarkMode
                                    ? Colors.white
                                    : Colors.grey.shade800,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          _onDateFilterChanged(value);
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              InkWell(
                onTap: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    locale: const Locale("fr", "FR"),
                    initialDate: _selectedFilterDate ?? DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    builder: (context, child) {
                      return Theme(
                        data: isDarkMode
                            ? ThemeData.dark().copyWith(
                                colorScheme: ColorScheme.dark(
                                  primary: theme.colorScheme.primary,
                                  onPrimary: Colors.white,
                                ),
                              )
                            : ThemeData.light().copyWith(
                                colorScheme: ColorScheme.light(
                                  primary: theme.colorScheme.primary,
                                ),
                              ),
                        child: child!,
                      );
                    },
                  );

                  if (pickedDate != null) {
                    final formattedDate =
                        '${pickedDate.day}/${pickedDate.month}/${pickedDate.year}';
                    _onDateFilterChanged(formattedDate);
                  }
                },
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    _selectedFilterDate != null
                        ? Icons.calendar_month_rounded
                        : Icons.calendar_today_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? const Color(0xFF2D2D2D)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedType,
                      isExpanded: true,
                      icon: Icon(
                        Icons.expand_more_rounded,
                        color: theme.colorScheme.primary,
                      ),
                      dropdownColor: isDarkMode
                          ? const Color(0xFF2D2D2D)
                          : Colors.white,
                      items: _typeFilterOptions.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              value,
                              style: TextStyle(
                                color: isDarkMode
                                    ? Colors.white
                                    : Colors.grey.shade800,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          _onTypeFilterChanged(value);
                        }
                      },
                    ),
                  ),
                ),
              ),
              if (hasActiveFilters) ...[
                const SizedBox(width: 12),
                InkWell(
                  onTap: () {
                    setState(() {
                      _selectedDate = 'Toutes les dates';
                      _selectedFilterDate = null;
                      _selectedType = 'Tous les types';
                    });
                    _refreshData();
                  },
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? const Color(0xFF2D2D2D)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.filter_alt_off_rounded,
                      color: theme.colorScheme.primary,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(
    dynamic item,
    ThemeData theme,
    bool isDarkMode,
    int index,
  ) {
    final isLast = index == _historiqueItems.length - 1;

    return Container(
      margin: EdgeInsets.fromLTRB(10, 8, 10, isLast ? 8 : 0),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => item.status == 'PENDING' || item.status == 'PROCESSING'
              ? Helper.nextPage(
                  context,
                  StatusDetail(
                    description: item.description,
                    montant: item.provider == "Paystack" ? '${item.amountReceiver}' : '${item.amount}',
                    status: item.status,
                  ),
                )
              : Helper.nextPage(context, DetailHistory(item: item)),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                if (!isDarkMode)
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
              ],
              border: Border.all(color: Colors.grey.withOpacity(0.1), width: 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Stack(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            theme.colorScheme.primary.withOpacity(0.15),
                            theme.colorScheme.primary.withOpacity(0.05),
                          ],
                        ),
                      ),
                      child: Center(
                        child: HistoryHelper.getOperationImage(
                          item.provider,
                          size: 22,
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: _getStatusColor(item.status ?? ''),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDarkMode
                                ? const Color(0xFF1E1E1E)
                                : Colors.white,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.type ?? 'Transaction',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: isDarkMode
                                        ? Colors.white
                                        : Colors.grey.shade900,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  maxLines: 1,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Réf: ${item.reference ?? 'N/A'}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                    fontFamily: 'Roboto-Mono',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(
                                item.status ?? '',
                              ).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              translateStatus(item.status),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: _getStatusColor(item.status ?? ''),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Montant',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                 item.provider == "Paystack" ? '${item.amountReceiver ?? '0'} ${item.devise ?? ''}' : '${item.amount ?? '0'} ${item.devise ?? ''}',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: theme.colorScheme.primary,
                                  fontFamily: 'Roboto-Bold',
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Date',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatDateTime(item.dateCreated ?? ''),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDarkMode
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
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
      ),
    );
  }
}

// Widgets de chargement et d'états vides
class _HistoryLoadingSkeleton extends StatelessWidget {
  const _HistoryLoadingSkeleton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Column(
      children: List.generate(3, (index) {
        return Container(
          margin: EdgeInsets.fromLTRB(20, 8, 20, index == 2 ? 8 : 0),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              if (!isDarkMode)
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade300.withOpacity(0.5),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: 100,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 80,
                          height: 20,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        Container(
                          width: 60,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _HistoryLoadingItem extends StatelessWidget {
  const _HistoryLoadingItem({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(
        child: Column(
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            SizedBox(height: 12),
            Text(
              'Chargement...',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHistoryWidget extends StatelessWidget {
  final ThemeData theme;

  const _EmptyHistoryWidget({Key? key, required this.theme}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDarkMode = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 80),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.history_toggle_off_rounded,
              size: 60,
              color: theme.colorScheme.primary.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Aucune transaction trouvée',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: isDarkMode ? Colors.white : Colors.grey.shade900,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Aucune transaction ne correspond à vos critères de recherche. '
              'Essayez de modifier les filtres ou effectuez une nouvelle transaction.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              // Action pour rafraîchir ou retourner
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              elevation: 0,
            ),
            child: const Text(
              'Réessayer',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EndOfHistoryListWidget extends StatelessWidget {
  final ThemeData theme;

  const _EndOfHistoryListWidget({Key? key, required this.theme})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Vous avez atteint la fin de l\'historique',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Aucune transaction plus ancienne',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }
}