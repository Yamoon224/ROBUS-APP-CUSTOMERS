import 'package:flutter/material.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/views/envoi/send.dart';
import 'package:robus/views/reloadUv/pixel_innov_payment_source_page.dart';
import 'package:robus/views/reloadUv/pixel_innov_send.dart';
import 'package:robus/widets/operator_card.dart';
import 'package:robus/widets/solde.dart';

class PixelInnovServicesPage extends StatefulWidget {
  final List<dynamic> services;
  final String title;
  final String subtitle;

  /// Achat d'UV : opérateurs sans carte ROBUS, puis formulaire « Numéro à débiter »
  /// (les UV sont crédités sur le compte Robus du client).
  final bool uvPurchase;

  const PixelInnovServicesPage({
    super.key,
    this.services = const [],
    this.title = 'DÉPÔT ZONE LOCALE',
    this.subtitle = 'Orange, MTN, Moov ou Wave',
    this.uvPurchase = false,
  });

  @override
  State<PixelInnovServicesPage> createState() => _PixelInnovServicesPageState();
}

class _PixelInnovServicesPageState extends State<PixelInnovServicesPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  List<dynamic> _services = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.services.isNotEmpty && !widget.uvPurchase) {
      _services = List<dynamic>.from(widget.services);
      _isLoading = false;
    } else {
      _loadServices();
    }
  }

  Future<void> _loadServices() async {
    try {
      // Achat d'UV : services Cash Out (Pixel Innov débite le numéro Mobile Money,
      // le wallet Robus est crédité). Les services Cash In (Dépôt zone) font l'inverse :
      // ils débitent le wallet.
      final services = widget.uvPurchase
          ? await _databaseHelper.getPixelInnovServices(
              operationType: 'Cash Out',
            )
          : await _databaseHelper.getPixelInnovDepositZoneServices();
      if (mounted) {
        setState(() {
          _services = services
              .where((s) =>
                  !widget.uvPurchase ||
                  s['operation_type']?.toString().toLowerCase() == 'cash out')
              .map((s) => {
                'name': 'Pixel Innov',
                'provider': s['provider']?.toString() ?? '',
                'image': s['image']?.toString() ?? '',
                'service_id': s['service_id'],
                'operation_type': s['operation_type'],
                'country_iso2': s['country_iso2']?.toString() ?? '',
                'amount_min': s['amount_min'],
                'amount_max': s['amount_max'],
                'currency': s['currency'],
                'total_fee_pct': s['total_fee_pct'],
                'display_name': s['provider']?.toString() ?? s['name']?.toString() ?? '',
              }).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Impossible de charger les services';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final colorScheme = Theme.of(context).colorScheme;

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
                      child: Row(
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
                                  color: colorScheme.primary.withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.phone_android,
                              color: Colors.white,
                              size: (size.width * 0.07).clamp(22, 32),
                            ),
                          ),
                          SizedBox(width: (size.width * 0.03).clamp(8, 20)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.title,
                                  style: TextStyle(
                                    fontSize: (size.width * 0.05).clamp(18, 26),
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onSurface,
                                    height: 1.1,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  widget.subtitle,
                                  style: TextStyle(
                                    fontSize: (size.width * 0.035).clamp(12, 16),
                                    color: Colors.grey.shade600,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (_isLoading)
              SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(
                    color: colorScheme.primary,
                  ),
                ),
              )
            else if (_error != null)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 60,
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _isLoading = true;
                            _error = null;
                          });
                          _loadServices();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_services.isEmpty)
              SliverFillRemaining(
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
                        'Aucun service disponible',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: size.width > 600 ? 4 : 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.85,
                    mainAxisExtent: size.width > 600 ? 180 : 150,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final service = _services[i];
                      final cardItem = {
                        'name': service['display_name'],
                        'image': service['image'],
                      };
                      return OperatorCard(
                        item: cardItem,
                        onTap: () {
                          final selected = Map<String, dynamic>.from(service);
                          final isRobus = selected['is_robus'] == true ||
                              (selected['provider'] ?? selected['name'])
                                      ?.toString()
                                      .toLowerCase() ==
                                  'robus';
                          Helper.nextPage(
                            context,
                            widget.uvPurchase
                                ? PixelInnovSendPage(service: selected)
                                : isRobus
                                ? SendOperatorPage(item: selected)
                                : PixelInnovPaymentSourcePage(
                                    service: selected,
                                  ),
                          );
                        },
                      );
                    },
                    childCount: _services.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
