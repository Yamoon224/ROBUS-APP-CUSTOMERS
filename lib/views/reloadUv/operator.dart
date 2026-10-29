import 'package:flutter/material.dart';
import 'package:robus/constant.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/views/reloadUv/pixel_innov_services.dart';
import 'package:robus/views/reloadUv/send.dart';
import 'package:robus/widets/operator_card.dart';
import 'package:robus/widets/solde.dart';

class ReloadUvOperatorPage extends StatefulWidget {
  final List items;
  final List<dynamic> pixelServices;
  const ReloadUvOperatorPage({
    super.key,
    required this.items,
    this.pixelServices = const [],
  });

  @override
  State<ReloadUvOperatorPage> createState() => _ReloadUvOperatorPageState();
}

class _ReloadUvOperatorPageState extends State<ReloadUvOperatorPage> {
  String _searchQuery = '';

  List<dynamic> get filteredItems {
    if (_searchQuery.isEmpty) return widget.items;
    return widget.items.where((item) {
      final name = item['name']?.toString().toLowerCase() ?? '';
      return name.contains(_searchQuery.toLowerCase());
    }).toList();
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
                                      "Achat UV",
                                      style: TextStyle(
                                        fontSize: (size.width * 0.05).clamp(
                                          18,
                                          26,
                                        ),
                                        fontWeight: FontWeight.w700,
                                        color: colorScheme.onSurface,
                                        height: 1.1,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),

                                    const SizedBox(height: 5),

                                    // ---- SUBTITLE (responsive) ----
                                    Text(
                                      "Acheter des UV  en quelques secondes",
                                      style: TextStyle(
                                        fontSize: (size.width * 0.035).clamp(
                                          12,
                                          16,
                                        ),
                                        color: Colors.grey.shade600,
                                        height: 1.2,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          // Search bar
                          if (widget.items.length > 6)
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

            // Résultats de recherche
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

            // GRID OPERATORS
            if (filteredItems.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: size.width > 600 ? 4 : 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.85,
                    mainAxisExtent: size.width > 600
                        ? 180
                        : 150, // ←  Hauteur réduite ici
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final item = filteredItems[i];
                      final isPixelInnov =
                          item['name']?.toString().toLowerCase() == 'pixel innov';
                      return OperatorCard(
                        item: item,
                        onTap: () => Helper.nextPage(
                          context,
                          isPixelInnov
                              ? PixelInnovServicesPage(
                                  services: widget.pixelServices,
                                  title: 'Achat UV',
                                  subtitle: 'Choisissez votre opérateur',
                                )
                              : SendOperatorPage(item: item),
                        ),
                      );
                    },
                    childCount: filteredItems.length,
                  ),
                ),
              ),

            // AUCUN RÉSULTAT
            if (filteredItems.isEmpty)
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
