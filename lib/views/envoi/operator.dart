// ignore_for_file: prefer_typing_uninitialized_variables, must_be_immutable

import 'package:flutter/material.dart';
import 'package:robus/constant.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/envoi/pixel_innov_cashin_send.dart';
import 'package:robus/views/envoi/send.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/widets/operator_card.dart';
import 'package:robus/widets/solde.dart';

class EnvoiOperatorPage extends StatefulWidget {
  final Map<String, List<dynamic>> items;

  const EnvoiOperatorPage({super.key, required this.items});

  @override
  State<EnvoiOperatorPage> createState() => _EnvoiOperatorPageState();
}

class _EnvoiOperatorPageState extends State<EnvoiOperatorPage> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<dynamic> get filteredItems {
    if (_searchQuery.isEmpty)
      return widget.items.values.expand((x) => x).toList();
    return widget.items.values.expand((list) => list).where((item) {
      final name = item['name']?.toString().toLowerCase() ?? '';
      return name.contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Map<String, List<dynamic>> get groupedFilteredItems {
    final Map<String, List<dynamic>> result = {};

    for (final entry in widget.items.entries) {
      final filteredList = entry.value.where((item) {
        if (_searchQuery.isEmpty) return true;
        final name = item['name']?.toString().toLowerCase() ?? '';
        return name.contains(_searchQuery.toLowerCase());
      }).toList();

      if (filteredList.isNotEmpty) {
        result[entry.key] = filteredList;
      }
    }

    return result;
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildCard(BuildContext context, dynamic item, Size size) {
    final isRobus =
        item['id'] == 9 || item['name']?.toString().toLowerCase() == 'robus';
    final isPixelInnov = item['is_pixel_innov'] == true;
    return OperatorCard(
      item: item,
      showBadge: true,
      onTap: () => Helper.nextPage(
        context,
        (isRobus || !isPixelInnov)
            ? SendOperatorPage(item: item)
            : PixelInnovCashInSendPage(operator: item),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Rechercher un opérateur...',
            hintStyle: TextStyle(
              color: Colors.grey.shade500,
              fontFamily: 'Roboto',
              fontSize: 16,
            ),
            prefixIcon: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Icon(
                Icons.search_rounded,
                color: CommonVariable.color,
                size: 22,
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
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
          ),
          style: const TextStyle(
            fontSize: 16,
            fontFamily: 'Roboto',
            color: Colors.black87,
          ),
          cursorColor: CommonVariable.color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            stops: const [0.0, 0.3, 1.0],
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
                  const SizedBox(height: 20),
                ],
              ),
            ),

            // Recherche et résultats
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
                child: Column(children: [_buildSearchBar()]),
              ),
            ),

            // ── Recherche active : liste plate filtrée ──────────────────
            if (_searchQuery.isNotEmpty && filteredItems.isNotEmpty)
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
                          '${filteredItems.length} opérateur(s) trouvé(s)',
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

            if (_searchQuery.isNotEmpty && filteredItems.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: size.width > 600 ? 4 : 3,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    mainAxisExtent: size.width > 600 ? 210 : 190,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _buildCard(context, filteredItems[i], size),
                    childCount: filteredItems.length,
                  ),
                ),
              ),

            // ── Sans recherche : sections avec titres ───────────────────
            if (_searchQuery.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: groupedFilteredItems.entries.map((entry) {
                      final sectionTitle = entry.key;
                      final sectionItems = entry.value;
                      final showTitle = widget.items.length > 1;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (showTitle) ...[
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Container(
                                  width: 4,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  sectionTitle,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ] else
                            const SizedBox(height: 4),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: size.width > 600 ? 4 : 3,
                              crossAxisSpacing: 14,
                              mainAxisSpacing: 14,
                              mainAxisExtent: size.width > 600 ? 210 : 190,
                            ),
                            itemCount: sectionItems.length,
                            itemBuilder: (ctx, i) =>
                                _buildCard(ctx, sectionItems[i], size),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),

            // ── Aucun résultat ───────────────────────────────────────────
            if (_searchQuery.isNotEmpty && filteredItems.isEmpty)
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
                          "Aucun opérateur trouvé",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
