// ignore_for_file: prefer_collection_literals, use_build_context_synchronously, curly_braces_in_flow_control_structures, avoid_function_literals_in_foreach_calls, import_of_legacy_library_into_null_safe

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/views/single-commission.dart';
import '../constant.dart';
import '../db/databaseHelper.dart';
import '../providers/combine.dart';
import '../widets/response.dart';
import '../widets/solde.dart';
import '../widets/toast.dart';
import 'home.dart';
import 'layouts/navbar.dart';

class Commission extends StatefulWidget {
  const Commission({super.key});

  @override
  State<Commission> createState() => _CommissionState();
}

class _CommissionState extends State<Commission> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();
  bool _isLoading = false;
  bool _isConverting = false;

  List<Map<String, dynamic>> get options => [
    {
      'title': 'Journalier',
      'icon': Icons.today_rounded,
      'number': Provider.of<CombineProvider>(context).transactionDay,
      'color': const Color(0xFF6366F1),
      'gradient': const [Color(0xFF6366F1), Color(0xFF8B5CF6)],
      'subtitle': 'Transactions du jour',
    },
    {
      'title': 'Mensuel',
      'icon': Icons.calendar_month_rounded,
      'number': Provider.of<CombineProvider>(context).transactionMonth,
      'color': const Color(0xFF0EA5E9),
      'gradient': const [Color(0xFF0EA5E9), Color(0xFF3B82F6)],
      'subtitle': 'Ce mois',
    },
    {
      'title': 'Échecs',
      'icon': Icons.error_outline_rounded,
      'number': Provider.of<CombineProvider>(context).transactionError,
      'color': const Color(0xFFEF4444),
      'gradient': const [Color(0xFFEF4444), Color(0xFFDC2626)],
      'subtitle': 'Transactions échouées',
    },
    {
      'title': 'Succès',
      'icon': Icons.check_circle_outline_rounded,
      'number': Provider.of<CombineProvider>(context).transactionSuccess,
      'color': const Color(0xFF10B981),
      'gradient': const [Color(0xFF10B981), Color(0xFF059669)],
      'subtitle': 'Transactions réussies',
    },
  ];

  Future<void> convertir() async {
    if (_isConverting) return;

    setState(() => _isConverting = true);

    // Afficher une boîte de dialogue de confirmation
    final bool confirm =
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Confirmer le transfert'),
            content: const Text(
              'Voulez-vous vraiment transférer toutes vos commissions vers votre solde ? Cette action est irréversible.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                ),
                child: const Text(
                  'Confirmer',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirm) {
      setState(() => _isConverting = false);
      return;
    }

    // Afficher l'indicateur de chargement
    Toast().loading();

    try {
      final data = await _databaseHelper.moneyConversion();
      await Response().response(context, data, page: const HomePage());

      // Rafraîchir les données
      await _refreshList();
    } catch (e) {
      debugPrint('Erreur lors de la conversion: $e');
    } finally {
      if (mounted) {
        setState(() => _isConverting = false);
      }
    }
  }

  Future<void> _refreshList() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final combineProvider = Provider.of<CombineProvider>(
        context,
        listen: false,
      );

      final data = await _databaseHelper.getTransactionJournalier();
      combineProvider.changeTransactionDay(data['sum_transaction_days']);

      final data1 = await _databaseHelper.getStateJournalier();
      combineProvider.changeTransactionError(data1['error_transaction_days']);
      combineProvider.changeTransactionSuccess(
        data1['success_transaction_days'],
      );

      final data2 = await _databaseHelper.getTransactionMonth();
      combineProvider.changeTransactionMonth(data2['sum_transaction_month']);
      combineProvider.changeTransactionCommission(data2['som_commission']);

      // Mettre à jour l'interface
      setState(() {});
    } catch (e) {
      debugPrint('Erreur lors du rafraîchissement: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDarkMode = theme.brightness == Brightness.dark;
    final combineProvider = Provider.of<CombineProvider>(context);

    return Scaffold(
      backgroundColor: isDarkMode
          ? const Color(0xFF121212)
          : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // En-tête personnalisé
            _buildHeader(context, theme),

            // Contenu principal avec refresh
            Expanded(
              child: RefreshIndicator(
                key: _refreshIndicatorKey,
                color: colorScheme.primary,
                backgroundColor: isDarkMode
                    ? const Color(0xFF1E1E1E)
                    : Colors.white,
                onRefresh: _refreshList,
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

                        // Grille de statistiques
                        _buildStatsGrid(size, theme),

                        const SizedBox(height: 20),

                        // Carte de commission
                        _buildCommissionCard(
                          combineProvider,
                          theme,
                          isDarkMode,
                        ),

                        const SizedBox(height: 20),

                        // Avertissement
                        _buildWarningText(),

                        const SizedBox(height: 20),

                        // Boutons d'action
                        _buildActionButtons(theme, size),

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
                'Commissions',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Roboto-Bold',
                  letterSpacing: 0.5,
                ),
              ),
              IconButton(
                onPressed: _refreshList,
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
              'Suivez vos performances et gérez vos commissions',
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
              Icons.insights_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Statistiques & Commission',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: isDarkMode ? Colors.white : Colors.grey.shade900,
              fontFamily: 'Roboto-Bold',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(Size size, ThemeData theme) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: options.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
      ),
      itemBuilder: (context, i) {
        return _buildStatCard(options[i], theme, context);
      },
    );
  }

Widget _buildStatCard(Map<String, dynamic> stat, ThemeData theme, BuildContext context) {
  final width = MediaQuery.of(context).size.width;

  // Tailles adaptatives
  final padding = width * 0.04; // ~16 sur écran standard
  final iconSize = width * 0.06; // ~22
  final iconContainerSize = width * 0.11; // ~40
  final numberFontSize = width * 0.065; // ~24
  final titleFontSize = width * 0.043; // ~16
  final subtitleFontSize = width * 0.032; // ~12
  final borderRadius = 20.0;

  return Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: stat['gradient'] as List<Color>,
      ),
      borderRadius: BorderRadius.circular(borderRadius),
      boxShadow: [
        BoxShadow(
          color: stat['color'].withOpacity(0.3),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: () {},
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: iconContainerSize,
                    height: iconContainerSize,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(stat['icon'], color: Colors.white, size: iconSize),
                  ),
                  Text(
                    '${stat['number']}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: numberFontSize,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Roboto-Bold',
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stat['title'],
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: padding * 0.25),
                  Text(
                    stat['subtitle'],
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: subtitleFontSize,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}


  Widget _buildCommissionCard(
    CombineProvider provider,
    ThemeData theme,
    bool isDarkMode,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.primary.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.attach_money_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Commission totale',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      provider.commission,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Roboto-Bold',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.3),
                    Colors.white.withOpacity(0.1),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Disponible',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      provider.commission,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'À transférer',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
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
          Icon(
            Icons.warning_amber_rounded,
            color: const Color(0xFFD97706),
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Le transfert ajoute la commission à votre solde. Cette action est irréversible.',
              style: TextStyle(
                color: const Color(0xFF92400E),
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

  Widget _buildActionButtons(ThemeData theme, Size size) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: _buildActionButton(
            onPressed: convertir,
            label: 'Tout transférer',
            icon: Icons.swap_horiz_rounded,
            isLoading: _isConverting,
            isPrimary: true,
            theme: theme,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionButton(
            onPressed: () => Helper.nextPage(context, const SingleCommission()),
            label: 'Par choix',
            icon: Icons.list_alt_rounded,
            isLoading: false,
            isPrimary: false,
            theme: theme,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required VoidCallback onPressed,
    required String label,
    required IconData icon,
    required bool isLoading,
    required bool isPrimary,
    required ThemeData theme,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: isLoading ? null : onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            gradient: isPrimary
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.primary.withOpacity(0.8),
                    ],
                  )
                : null,
            color: isPrimary ? null : const Color(0xFFEF4444),
            borderRadius: BorderRadius.circular(14),
            boxShadow: isPrimary
                ? [
                    BoxShadow(
                      color: theme.colorScheme.primary.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: const Color(0xFFEF4444).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                )
              else
                Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
