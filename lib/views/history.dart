// ignore_for_file: curly_braces_in_flow_control_structures, prefer_typing_uninitialized_variables, unnecessary_new, prefer_collection_literals, unnecessary_null_comparison, prefer_is_empty
import 'package:date_format/date_format.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';
import 'package:provider/provider.dart';
import 'package:robus/helpers/historiqueHelpers.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/models/bankSend.dart';
import 'package:robus/models/djamoModel.dart';
import 'package:robus/models/tresortModel.dart';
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
import '../widets/status.dart';

class HistoryPage extends StatefulWidget {
  static const routeName = '/historique';

  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final PagingController<int, dynamic> _pagingController = PagingController(
    firstPageKey: 1,
  );
  final TextEditingController _searchController = TextEditingController();
  final _numberOfPostsPerRequest = 20;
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

  final combineService = CombineService();
  int _currentPage = 1;
  String _selectedDate = 'Toutes les dates';
  DateTime? _selectedFilterDate;
  final List<String> _dateFilterOptions = [
    'Toutes les dates',
    "Aujourd'hui",
    'Cette semaine',
    'Ce mois',
  ];
  final List<dynamic> _historiqueItems = [];
  bool _isRefreshing = false;
  final List<String> _customDates = [];

  Future<void> _getHistories(int pageKey) async {
    try {
      final data = await _databaseHelper.getHistories(
        context,
        pageKey,
        search: _searchController.text,
      );

      final List<dynamic> newItems = [];

      void processData(
        String key,
        dynamic Function(Map<String, dynamic>) createModel,
      ) {
        if (data.containsKey(key)) {
          for (var element in data[key]) {
            newItems.add(createModel(element));
          }
        }
      }

      processData("Rechargement d'UV", (e) => UvModel.fromJson(e));
      processData('Transactions', (e) => EnvoiModel.fromJson(e));
      processData('Paiements', (e) => FactureModel.fromJson(e));
      processData('Transfers inter', (e) => TransfertModel.fromJson(e));
      processData('Versements', (e) => VirementModel.fromJson(e));
      processData('Rechargement de carte', (e) => RechargeModel.fromJson(e));
      processData('Credit telephoniques', (e) => CreditModel.fromJson(e));
      processData('Commande de carte', (e) => CommandModel.fromJson(e));
      processData('Commission remonté', (e) => CommissionModel.fromJson(e));
      processData('1xbet', (e) => SameModel.fromJson(e));
      processData('Achat UV wave', (e) => SameModel.fromJson(e));
      processData('Bank send', (e) => BankSend.fromJson(e));
      processData('Push', (e) => TresortModel.fromJson(e));
      processData('Djamo', (e) => DjamoModel.fromJson(e));
      processData('Tresort Money', (e) => TresortModel.fromJson(e));

      List<dynamic> filteredItems = _applyDateFilter(newItems);
      filteredItems.sort((a, b) => b.dateCreated.compareTo(a.dateCreated));

      if (pageKey == 1) {
        _historiqueItems.clear();
      }

      _historiqueItems.addAll(filteredItems);

      _historiqueItems.sort((a, b) {
        final dateCompare = _parseDate(
          b.dateCreated,
        ).compareTo(_parseDate(a.dateCreated));
        if (dateCompare != 0) return dateCompare;

        final aIsCommission = a is CommissionModel;
        final bIsCommission = b is CommissionModel;
        if (aIsCommission && !bIsCommission) return -1;
        if (!aIsCommission && bIsCommission) return 1;
        return 0;
      });

      final isLastPage = _isLastPage(data);

      if (isLastPage) {
        _pagingController.appendLastPage(_historiqueItems);
      } else {
        setState(() => _currentPage += 1);
        final nextPageKey = _currentPage;
        _pagingController.appendPage(_historiqueItems, nextPageKey);
      }
    } catch (e) {
      debugPrint('Erreur lors du chargement des historiques: $e');
      _pagingController.error = e;
    } finally {
      if (_isRefreshing) {
        setState(() => _isRefreshing = false);
      }
    }
  }

  bool _isLastPage(Map<String, dynamic> data) {
    return data.entries.every((entry) {
      if (entry.value is List) {
        return (entry.value as List).length < _numberOfPostsPerRequest;
      }
      return true;
    });
  }

  List<dynamic> _applyDateFilter(List<dynamic> items) {
    if (_selectedFilterDate == null || _selectedDate == 'Toutes les dates') {
      return items;
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(
      _selectedFilterDate!.year,
      _selectedFilterDate!.month,
      _selectedFilterDate!.day,
    );

    return items.where((item) {
      final itemDate = _parseDate(item.dateCreated);
      final itemDay = DateTime(itemDate.year, itemDate.month, itemDate.day);

      switch (_selectedDate) {
        case "Aujourd'hui":
          return itemDay == today;
        case 'Cette semaine':
          final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
          final endOfWeek = startOfWeek.add(const Duration(days: 6));
          return itemDay.isAfter(
                startOfWeek.subtract(const Duration(days: 1)),
              ) &&
              itemDay.isBefore(endOfWeek.add(const Duration(days: 1)));
        case 'Ce mois':
          return itemDate.month == now.month && itemDate.year == now.year;
        default:
          return itemDay == selected;
      }
    }).toList();
  }

  void _onDateFilterChanged(String value) {
    setState(() {
      _selectedDate = value;

      // Si c'est une date personnalisée (format DD/MM/YYYY)
      if (value.contains('/')) {
        // Essayer de parser la date
        try {
          final parts = value.split('/');
          if (parts.length == 3) {
            final day = int.parse(parts[0]);
            final month = int.parse(parts[1]);
            final year = int.parse(parts[2]);
            _selectedFilterDate = DateTime(year, month, day);

            // Ajouter à la liste des dates personnalisées si ce n'est pas déjà fait
            if (!_customDates.contains(value)) {
              _customDates.add(value);
            }
          }
        } catch (e) {
          _selectedFilterDate = null;
        }
      } else {
        // Pour les options prédéfinies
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

  Future<void> _refreshData() async {
    _currentPage = 1;
    _historiqueItems.clear();
    _pagingController.refresh();
    combineService.getOffers(context);
    combineService.getNotifications(context);
    combineService.getBlackCommission(context);
    combineService.getTransactionJournalier(context);
    combineService.getStateJournalier(context);
    combineService.getTransactionMonth(context);
    combineService.getKYCFile(context);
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
            // Header avec recherche
            _buildHeader(context, theme, isDarkMode),

            // Filtres
            _buildFilters(context, theme, isDarkMode),

            // Liste des transactions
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
    // Combiner les options prédéfinies avec les dates personnalisées
    final allOptions = [..._dateFilterOptions, ..._customDates];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.withOpacity(0.1), width: 1),
        ),
      ),
      child: Row(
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
                // Icon avec badge de statut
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

                // Détails de la transaction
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
                              item.status ?? '',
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
                                '${item.amount ?? '0'} ${item.devise ?? ''}',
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
  const _HistoryLoadingSkeleton({super.key});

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
  const _HistoryLoadingItem({super.key});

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

  const _EmptyHistoryWidget({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 80),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.history_toggle_off_rounded,
              size: 40,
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

  const _EndOfHistoryListWidget({super.key, required this.theme});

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
