// ignore_for_file: prefer_collection_literals, use_build_context_synchronously, curly_braces_in_flow_control_structures, avoid_function_literals_in_foreach_calls, import_of_legacy_library_into_null_safe

import 'package:flutter/material.dart';
import 'package:robus/constant.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/widets/response.dart';
import 'package:robus/widets/solde.dart';
import 'package:robus/widets/toast.dart';
import 'home.dart';
import 'layouts/navbar.dart';

class SingleCommission extends StatefulWidget {
  const SingleCommission({super.key});

  @override
  State<SingleCommission> createState() => _SingleCommissionState();
}

class _SingleCommissionState extends State<SingleCommission> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  bool _isLoading = false;
  bool _isConverting = false;
  String? _convertingItem;

  final List<Map<String, dynamic>> _commissionTypes = [
    {
      'title': 'Dépôts',
      'icon': Icons.account_balance_wallet_rounded,
      'color': Color(0xFF6366F1),
      'gradient': [Color(0xFF6366F1), Color(0xFF8B5CF6)],
      'amount': 0,
      'description': 'Commissions sur les dépôts',
    },
    {
      'title': 'Retraits',
      'icon': Icons.money_off_rounded,
      'color': Color(0xFF0EA5E9),
      'gradient': [Color(0xFF0EA5E9), Color(0xFF3B82F6)],
      'amount': 0,
      'description': 'Commissions sur les retraits',
    },
    {
      'title': 'Moneys',
      'icon': Icons.currency_exchange_rounded,
      'color': Color(0xFF10B981),
      'gradient': [Color(0xFF10B981), Color(0xFF059669)],
      'amount': 0,
      'description': 'Commissions sur les moneys',
    },
    {
      'title': 'Paiements',
      'icon': Icons.receipt_long_rounded,
      'color': Color(0xFFF59E0B),
      'gradient': [Color(0xFFF59E0B), Color(0xFFD97706)],
      'amount': 0,
      'description': 'Commissions sur les paiements',
    },
    {
      'title': 'Virements',
      'icon': Icons.swap_horiz_rounded,
      'color': Color(0xFF8B5CF6),
      'gradient': [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
      'amount': 0,
      'description': 'Commissions sur les virements',
    },
    {
      'title': 'Crédits',
      'icon': Icons.phone_android_rounded,
      'color': Color(0xFFEC4899),
      'gradient': [Color(0xFFEC4899), Color(0xFFDB2777)],
      'amount': 0,
      'description': 'Commissions sur les crédits',
    },
    {
      'title': 'Rechargements',
      'icon': Icons.credit_card_rounded,
      'color': Color(0xFF14B8A6),
      'gradient': [Color(0xFF14B8A6), Color(0xFF0D9488)],
      'amount': 0,
      'description': 'Commissions sur les rechargements',
    },
    {
      'title': 'Commandes',
      'icon': Icons.shopping_cart_rounded,
      'color': Color(0xFFF97316),
      'gradient': [Color(0xFFF97316), Color(0xFFEA580C)],
      'amount': 0,
      'description': 'Commissions sur les commandes de carte',
    },
    {
      'title': 'International',
      'icon': Icons.language_rounded,
      'color': Color(0xFF06B6D4),
      'gradient': [Color(0xFF06B6D4), Color(0xFF0891B2)],
      'amount': 0,
      'description': 'Commissions sur les transactions internationales',
    },
    {
      'title': 'Push',
      'icon': Icons.notifications_rounded,
      'color': Color(0xFFF43F5E),
      'gradient': [Color(0xFFF43F5E), Color(0xFFEF4444)],
      'amount': 0,
      'description': 'Commissions sur les Push',
    },
    {
      'title': 'Djamo',
      'icon': Icons.account_balance_rounded,
      'color': Color(0xFF8B5CF6),
      'gradient': [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
      'amount': 0,
      'description': 'Commissions sur Djamo',
    },
    {
      'title': 'Tresort Money',
      'icon': Icons.attach_money_rounded,
      'color': Color(0xFF22C55E),
      'gradient': [Color(0xFF22C55E), Color(0xFF16A34A)],
      'amount': 0,
      'description': 'Commissions sur Tresort Money',
    },
    {
      'title': 'Bank send',
      'icon': Icons.send_rounded,
      'color': Color(0xFF0EA5E9),
      'gradient': [Color(0xFF0EA5E9), Color(0xFF3B82F6)],
      'amount': 0,
      'description': 'Commissions sur Bank send',
    },
  ];

  Future<void> _getCommission() async {
    setState(() => _isLoading = true);
    try {
      final data = await _databaseHelper.getProviderCommission();

      final commissionTypes = [
        'Commission sur Depots',
        'Commission sur Retraits',
        'Commission sur Moneys',
        'Commission sur Paiements',
        'Commission sur Virements',
        'Commission sur Crédits',
        'Commission sur Rechargements',
        'Commission sur Commande de carte',
        'Commission sur Push',
        'Commission sur Djamo',
        'Commission sur Tresort Money',
        'Commission sur Bank send',
        'Commission sur International',
      ];

      for (int i = 0; i < commissionTypes.length; i++) {
        final commissionData = data[commissionTypes[i]] ?? 0;
        if (i < _commissionTypes.length) {
          _commissionTypes[i]['amount'] = commissionData;
        }
      }

      setState(() {});
    } catch (e) {
      debugPrint('Erreur lors du chargement des commissions: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _convertir(Map<String, dynamic> item) async {
    setState(() {
      _isConverting = true;
      _convertingItem = item['title'];
    });

    try {
      Toast().loading();
      final data = await _databaseHelper.singleMoneyConversion(
        item['amount'],
        item['title'],
      );

      await Response().response(context, data, page: const HomePage());

      // Rafraîchir les données après conversion
      await _getCommission();
    } catch (e) {
      debugPrint('Erreur lors de la conversion: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isConverting = false;
          _convertingItem = null;
        });
      }
    }
  }

  Future<void> _showConfirmationDialog(Map<String, dynamic> item) async {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: item['color'].withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item['icon'], color: item['color'], size: 22),
            ),
            const SizedBox(width: 12),
            Text(
              'Transfert de commission',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: isDarkMode ? Colors.white : Colors.grey.shade900,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Voulez-vous transférer la commission suivante vers votre solde ?',
              style: TextStyle(
                fontSize: 14,
                color: isDarkMode ? Colors.grey.shade300 : Colors.grey.shade700,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: item['color'].withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: item['color'].withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item['title'],
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: item['color'],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: item['color'].withOpacity(0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${item['amount']}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: item['color'],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item['description'],
                    style: TextStyle(
                      fontSize: 13,
                      color: isDarkMode
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFD97706),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Cette action est irréversible',
                      style: TextStyle(
                        color: Color(0xFF92400E),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Annuler',
              style: TextStyle(
                color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _convertir(item);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: item['color'],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text(
              'Transférer',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshData() async {
    await _getCommission();
  }

  @override
  void initState() {
    super.initState();
    _getCommission();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode
          ? const Color(0xFF121212)
          : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // En-tête personnalisé
            _buildHeader(context, theme),

            // Contenu principal
            Expanded(
              child: RefreshIndicator(
                color: colorScheme.primary,
                backgroundColor: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
                onRefresh: _refreshData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),

                        // Widget Solde
                        const Solde(),

                        // Titre section
                        _buildSectionTitle(theme, isDarkMode),

                        // Indicateur de chargement
                        if (_isLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 40),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else
                          ..._buildCommissionCards(theme, isDarkMode),

                        const SizedBox(height: 20),

                        // Avertissement
                        _buildWarningText(),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              Text(
                'Transfert par choix',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Roboto-Bold',
                  letterSpacing: 0.5,
                ),
              ),
              IconButton(
                onPressed: _refreshData,
                icon: Icon(
                  _isLoading ? Icons.refresh_rounded : Icons.refresh_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.center,
            child: Text(
              'Sélectionnez les commissions à transférer individuellement',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.attach_money_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Commissions disponibles',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDarkMode ? Colors.white : Colors.grey.shade900,
                  fontFamily: 'Roboto-Bold',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Sélectionnez une commission à transférer',
                style: TextStyle(
                  fontSize: 13,
                  color: isDarkMode
                      ? Colors.grey.shade400
                      : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCommissionCards(ThemeData theme, bool isDarkMode) {
    return _commissionTypes.map((item) {
      final bool isConvertingThisItem =
          _isConverting && _convertingItem == item['title'];
      final bool hasAmount = (item['amount'] ?? 0) > 0;

      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: hasAmount ? () => _showConfirmationDialog(item) : null,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  if (!isDarkMode)
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                ],
                border: Border.all(
                  color: hasAmount
                      ? item['color'].withOpacity(0.2)
                      : Colors.grey.withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  // Icône
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: item['gradient'] as List<Color>,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(item['icon'], color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 16),

                  // Détails
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final width = MediaQuery.of(context).size.width;
                        final isDarkMode =
                            Theme.of(context).brightness == Brightness.dark;

                        // Tailles adaptatives
                        final titleFontSize = width * 0.045; // ~16
                        final amountFontSize = width * 0.04; // ~14
                        final descriptionFontSize = width * 0.035; // ~13
                        final containerPaddingH = width * 0.02; // ~8 horizontal
                        final containerPaddingV = width * 0.01; // ~4 vertical
                        final borderRadius = 8.0;
                        final spacing = width * 0.01; // ~4 vertical spacing

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    item['title'],
                                    style: TextStyle(
                                      fontSize: titleFontSize,
                                      fontWeight: FontWeight.w700,
                                      color: isDarkMode
                                          ? Colors.white
                                          : Colors.grey.shade900,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: containerPaddingH,
                                    vertical: containerPaddingV,
                                  ),
                                  decoration: BoxDecoration(
                                    color: hasAmount
                                        ? item['color'].withOpacity(0.1)
                                        : Colors.grey.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(
                                      borderRadius,
                                    ),
                                  ),
                                  child: Text(
                                    '${item['amount']}',
                                    style: TextStyle(
                                      fontSize: amountFontSize,
                                      fontWeight: FontWeight.w700,
                                      color: hasAmount
                                          ? item['color']
                                          : Colors.grey.shade500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: spacing),
                            Text(
                              item['description'],
                              style: TextStyle(
                                fontSize: descriptionFontSize,
                                color: isDarkMode
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Bouton d'action
                  SizedBox(
                    width: 100,
                    child: ElevatedButton(
                      onPressed: hasAmount && !isConvertingThisItem
                          ? () => _showConfirmationDialog(item)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hasAmount
                            ? item['color']
                            : Colors.grey.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.zero,
                        elevation: 0,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: isConvertingThisItem
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation(
                                    Colors.white,
                                  ),
                                ),
                              )
                            : Text(
                                hasAmount ? 'Transférer' : 'Indisponible',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }).toList();
  }

  Widget _buildWarningText() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFF59E0B).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, color: Color(0xFFD97706), size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Le transfert ajoute la commission à votre solde. Cette action est irréversible. '
              'Vous pouvez transférer chaque commission individuellement.',
              style: TextStyle(
                color: Color(0xFF92400E),
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
