import 'package:flutter/material.dart';
import 'package:robus/constant.dart';
import 'package:robus/helpers/navigate.dart';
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
  List menuItem = [
    {
      'name': 'Retrait 1XBET',
      'image': '${CommonVariable.imgRoute}xbet.png',
      'link': const Create1xbet(title: 'Retrait 1XBET'),
    },
    {
      'name': 'Dépôt 1XBET',
      'image': '${CommonVariable.imgRoute}xbet.png',
      'link': const Create1xbet(title: 'Dépôt 1XBET'),
    },
  ];

  String _searchQuery = '';

  List<dynamic> get filteredItems {
    if (_searchQuery.isEmpty) return menuItem;
    return menuItem.where((item) {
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
                          if (menuItem.length > 6)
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
                    Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.blue.shade700,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Information importante',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.blue.shade800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade800,
                                height: 1.5,
                              ),
                              children: [
                                const TextSpan(
                                  text:
                                      'Ce canal est spécifiquement conçu pour ',
                                ),
                                const TextSpan(
                                  text:
                                      'effectuer des retraits et des dépôts vers votre compte 1XBET ',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                const TextSpan(
                                  text:
                                      'avant de pouvoir effectuer un retrait.\n\n',
                                ),
                                const TextSpan(
                                  text:
                                      'Vous devez vous assurer d’avoir effectué un dépôt sur ce même compte.',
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
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.75, // ↓ cartes plus larges
                    mainAxisExtent: size.width > 600 ? 220 : 200, // ↑ hauteur
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => OperatorXbetCard(
                      item: filteredItems[i],
                      onTap: () =>
                          Helper.nextPage(context, menuItem[i]['link']),
                    ),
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

            // SliverToBoxAdapter(
            //   child: Padding(
            //     padding: const EdgeInsets.symmetric(
            //       horizontal: 20,
            //       vertical: 30,
            //     ),
            //     child: Container(
            //       padding: const EdgeInsets.all(20),
            //       decoration: BoxDecoration(
            //         color: Colors.white,
            //         borderRadius: BorderRadius.circular(20),
            //         border: Border.all(color: Colors.grey.shade200, width: 1.5),
            //         boxShadow: [
            //           BoxShadow(
            //             color: Colors.black.withOpacity(0.05),
            //             blurRadius: 10,
            //             spreadRadius: 1,
            //             offset: const Offset(0, 4),
            //           ),
            //         ],
            //       ),
            //       child: Column(
            //         crossAxisAlignment: CrossAxisAlignment.start,
            //         children: [
            //           Row(
            //             children: [
            //               Icon(
            //                 Icons.info_outline_rounded,
            //                 color: CommonVariable.color,
            //                 size: 20,
            //               ),
            //               const SizedBox(width: 10),
            //               Text(
            //                 'Informations',
            //                 style: TextStyle(
            //                   fontSize: 16,
            //                   fontWeight: FontWeight.w700,
            //                   color: Colors.black,
            //                 ),
            //               ),
            //             ],
            //           ),
            //           const SizedBox(height: 12),
            //           Text(
            //             'Effectuez vos transactions 1XBET en toute sécurité. '
            //             'Les retraits et dépôts sont traités instantanément.',
            //             style: TextStyle(
            //               fontSize: 14,
            //               color: Colors.grey.shade700,
            //               height: 1.5,
            //             ),
            //             textAlign: TextAlign.justify,
            //           ),
            //           const SizedBox(height: 16),
            //           Row(
            //             children: [
            //               Container(
            //                 padding: const EdgeInsets.symmetric(
            //                   horizontal: 10,
            //                   vertical: 6,
            //                 ),
            //                 decoration: BoxDecoration(
            //                   color: CommonVariable.color.withOpacity(0.1),
            //                   borderRadius: BorderRadius.circular(8),
            //                   border: Border.all(
            //                     color: CommonVariable.color.withOpacity(0.3),
            //                     width: 1,
            //                   ),
            //                 ),
            //                 child: Row(
            //                   children: [
            //                     Icon(
            //                       Icons.security,
            //                       size: 14,
            //                       color: CommonVariable.color,
            //                     ),
            //                     const SizedBox(width: 6),
            //                     Text(
            //                       'Sécurisé',
            //                       style: TextStyle(
            //                         fontSize: 12,
            //                         fontWeight: FontWeight.w600,
            //                         color: CommonVariable.color,
            //                       ),
            //                     ),
            //                   ],
            //                 ),
            //               ),
            //               const SizedBox(width: 10),
            //               Container(
            //                 padding: const EdgeInsets.symmetric(
            //                   horizontal: 10,
            //                   vertical: 6,
            //                 ),
            //                 decoration: BoxDecoration(
            //                   color: Colors.green.withOpacity(0.1),
            //                   borderRadius: BorderRadius.circular(8),
            //                   border: Border.all(
            //                     color: Colors.green.withOpacity(0.3),
            //                     width: 1,
            //                   ),
            //                 ),
            //                 child: Row(
            //                   children: [
            //                     Icon(
            //                       Icons.flash_on,
            //                       size: 14,
            //                       color: Colors.green,
            //                     ),
            //                     const SizedBox(width: 6),
            //                     Text(
            //                       'Rapide',
            //                       style: TextStyle(
            //                         fontSize: 12,
            //                         fontWeight: FontWeight.w600,
            //                         color: Colors.green,
            //                       ),
            //                     ),
            //                   ],
            //                 ),
            //               ),
            //             ],
            //           ),
            //         ],
            //       ),
            //     ),
            //   ),
            // ),
            // Espace en bas
            const SliverToBoxAdapter(child: SizedBox(height: 40)),
          ],
        ),
      ),
    );
  }
}
