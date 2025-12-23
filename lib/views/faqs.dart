import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:robus/helpers/text.dart';
import 'package:robus/providers/combine.dart';
import 'package:robus/views/layouts/navbar.dart';

class FAQS extends StatefulWidget {
  const FAQS({super.key});

  @override
  State<FAQS> createState() => _FAQSState();
}

class _FAQSState extends State<FAQS> {
  final TextEditingController _searchController = TextEditingController();
  final List<bool> _expandedStates = [];
  bool _searchMode = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleAllExpansions(bool expand) {
    setState(() {
      for (int i = 0; i < _expandedStates.length; i++) {
        _expandedStates[i] = expand;
      }
    });
  }

  void _toggleSearchMode() {
    setState(() {
      _searchMode = !_searchMode;
      if (!_searchMode) {
        _searchController.clear();
        _searchQuery = '';
      }
    });
  }

  List<dynamic> _filterFAQs(List<dynamic> faqs) {
    if (_searchQuery.isEmpty) return faqs;

    return faqs.where((faq) {
      final question = faq['question']?.toLowerCase() ?? '';
      final answer = faq['answer']?.toLowerCase() ?? '';
      return question.contains(_searchQuery) || answer.contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDarkMode = theme.brightness == Brightness.dark;
    final faqs = Provider.of<CombineProvider>(context).faqs ?? [];

    final filteredFAQs = _filterFAQs(faqs);

    // Initialiser les états d'expansion
    if (_expandedStates.length != filteredFAQs.length) {
      _expandedStates.clear();
      for (var _ in filteredFAQs) {
        _expandedStates.add(false);
      }
    }

    return Scaffold(
      backgroundColor: isDarkMode
          ? const Color(0xFF121212)
          : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // En-tête personnalisé
            _buildHeader(context, theme),

            // Champ de recherche (conditionnel)
            if (_searchMode) _buildSearchField(theme, isDarkMode),

            // En-tête de la section FAQ
            _buildSectionHeader(context, theme, isDarkMode, filteredFAQs),

            // Liste des FAQ
            Expanded(child: _buildFAQList(filteredFAQs, theme, isDarkMode)),
          ],
        ),
      ),
      floatingActionButton: _buildFloatingActionButton(theme),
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
                'FAQ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Roboto-Bold',
                  letterSpacing: 0.5,
                ),
              ),
              IconButton(
                onPressed: _toggleSearchMode,
                icon: Icon(
                  _searchMode ? Icons.close_rounded : Icons.search_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Questions fréquemment posées',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(ThemeData theme, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.withOpacity(0.1), width: 1),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: isDarkMode ? const Color(0xFF2D2D2D) : const Color(0xFFF1F5F9),
        ),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Rechercher une question...',
            hintStyle: TextStyle(
              color: isDarkMode ? Colors.grey.shade400 : Colors.grey.shade500,
            ),
            border: InputBorder.none,
            prefixIcon: Icon(
              Icons.search_rounded,
              color: theme.colorScheme.primary,
              size: 22,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    onPressed: () {
                      _searchController.clear();
                      _searchQuery = '';
                    },
                    icon: Icon(
                      Icons.clear_rounded,
                      color: isDarkMode
                          ? Colors.grey.shade400
                          : Colors.grey.shade500,
                      size: 20,
                    ),
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(
              vertical: 16,
              horizontal: 20,
            ),
          ),
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.grey.shade900,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    ThemeData theme,
    bool isDarkMode,
    List<dynamic> filteredFAQs,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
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
                  Icons.help_outline_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Foire aux questions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isDarkMode ? Colors.white : Colors.grey.shade900,
                      fontFamily: 'Roboto-Bold',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${filteredFAQs.length} question${filteredFAQs.length > 1 ? 's' : ''}',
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
          if (filteredFAQs.isNotEmpty)
            Row(
              children: [
                IconButton(
                  onPressed: () => _toggleAllExpansions(true),
                  icon: Icon(
                    Icons.expand_more_rounded,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                  tooltip: 'Développer tout',
                ),
                IconButton(
                  onPressed: () => _toggleAllExpansions(false),
                  icon: Icon(
                    Icons.expand_less_rounded,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                  tooltip: 'Réduire tout',
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildFAQList(
    List<dynamic> filteredFAQs,
    ThemeData theme,
    bool isDarkMode,
  ) {
    if (filteredFAQs.isEmpty) {
      return _buildEmptyState(theme, isDarkMode);
    }

    return NotificationListener<OverscrollIndicatorNotification>(
      onNotification: (overScroll) {
        overScroll.disallowIndicator();
        return false;
      },
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
        itemCount: filteredFAQs.length,
        itemBuilder: (context, index) {
          return _buildFAQItem(filteredFAQs[index], index, theme, isDarkMode);
        },
      ),
    );
  }

  Widget _buildFAQItem(
    Map<String, dynamic> faq,
    int index,
    ThemeData theme,
    bool isDarkMode,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
        ],
        border: Border.all(
          color: _expandedStates[index]
              ? theme.colorScheme.primary.withOpacity(0.3)
              : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: Key('faq_$index'),
          initiallyExpanded: _expandedStates[index],
          onExpansionChanged: (expanded) {
            setState(() {
              _expandedStates[index] = expanded;
            });
          },
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          leading: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.help_outline_rounded,
              color: theme.colorScheme.primary,
              size: 18,
            ),
          ),
          title: Text(
            faq['question'] ?? 'Question',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isDarkMode ? Colors.white : Colors.grey.shade800,
            ),
          ),
          trailing: AnimatedRotation(
            turns: _expandedStates[index] ? 0.5 : 0,
            duration: const Duration(milliseconds: 300),
            child: Icon(
              Icons.expand_more_rounded,
              color: theme.colorScheme.primary,
              size: 24,
            ),
          ),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          theme.colorScheme.primary.withOpacity(0.1),
                          theme.colorScheme.primary.withOpacity(0.05),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? const Color(0xFF252525)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          margin: const EdgeInsets.only(top: 2),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            color: theme.colorScheme.primary,
                            size: 14,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            faq['answer'] ?? 'Réponse non disponible',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDarkMode
                                  ? Colors.grey.shade300
                                  : Colors.grey.shade700,
                              height: 1.5,
                            ),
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
    );
  }

  Widget _buildEmptyState(ThemeData theme, bool isDarkMode) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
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
                _searchQuery.isNotEmpty
                    ? Icons.search_off_rounded
                    : Icons.help_outline_rounded,
                size: 60,
                color: theme.colorScheme.primary.withOpacity(0.5),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              _searchQuery.isNotEmpty
                  ? 'Aucune question trouvée'
                  : 'Aucune FAQ disponible',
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
                _searchQuery.isNotEmpty
                    ? 'Aucune question ne correspond à votre recherche. Essayez avec d\'autres termes.'
                    : 'Les questions fréquemment posées seront bientôt disponibles.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: isDarkMode
                      ? Colors.grey.shade400
                      : Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton(ThemeData theme) {
    return FloatingActionButton(
      onPressed: () {
        // Faire défiler vers le haut
        Scrollable.ensureVisible(
          context,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      },
      backgroundColor: theme.colorScheme.primary,
      child: const Icon(Icons.arrow_upward_rounded, color: Colors.white),
    );
  }
}
