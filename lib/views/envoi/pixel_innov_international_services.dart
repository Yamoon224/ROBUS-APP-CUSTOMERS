import 'package:flutter/material.dart';
import 'package:robus/db/databaseHelper.dart';
import 'package:robus/helpers/navigate.dart';
import 'package:robus/settings/color.dart';
import 'package:robus/views/layouts/navbar.dart';
import 'package:robus/views/reloadUv/pixel_innov_payment_source_page.dart';
import 'package:robus/widets/operator_card.dart';
import 'package:robus/widets/solde.dart';

const _flags = {
  'CI': '🇨🇮', 'SN': '🇸🇳', 'ML': '🇲🇱', 'BF': '🇧🇫',
  'BJ': '🇧🇯', 'TG': '🇹🇬', 'CM': '🇨🇲', 'GN': '🇬🇳',
  'CD': '🇨🇩', 'MG': '🇲🇬', 'GA': '🇬🇦', 'CG': '🇨🇬',
};

class PixelInnovInternationalServicesPage extends StatefulWidget {
  const PixelInnovInternationalServicesPage({super.key});

  @override
  State<PixelInnovInternationalServicesPage> createState() =>
      _PixelInnovInternationalServicesPageState();
}

class _PixelInnovInternationalServicesPageState
    extends State<PixelInnovInternationalServicesPage> {
  final DatabaseHelper _db = DatabaseHelper();

  String? _zone;
  List<dynamic> _countries = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _db.getPixelInnovZoneServices(operationType: 'Cash In');
      if (mounted) {
        setState(() {
          _zone = data['zone']?.toString();
          _countries = List<dynamic>.from(data['countries'] ?? []);
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Impossible de charger les destinations';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final scheme = Theme.of(context).colorScheme;
    final isXof = _zone == 'XOF';
    final zoneColor =
        isXof ? Colors.green.shade700 : Colors.blue.shade700;
    final zoneBg = isXof ? Colors.green.shade50 : Colors.blue.shade50;

    return Scaffold(
      appBar: const NavBar(back: true),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.purpleColor.withValues(alpha: 0.3),
              AppColors.purpleColor.withValues(alpha: 0.3),
              Colors.transparent,
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            // ── En-tête ───────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  const Solde(),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 25, 20, 16),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(
                                (size.width * 0.03).clamp(8.0, 14.0)),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [
                                Colors.indigo.shade600,
                                Colors.indigo.shade400,
                              ]),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.indigo.withValues(alpha: 0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(Icons.public, color: Colors.white,
                                size: (size.width * 0.07).clamp(22.0, 32.0)),
                          ),
                          SizedBox(
                              width: (size.width * 0.03).clamp(8.0, 20.0)),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'International zone',
                                  style: TextStyle(
                                    fontSize: (size.width * 0.05)
                                        .clamp(18.0, 26.0),
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onSurface,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Envoi entre pays de la même zone monétaire',
                                  style: TextStyle(
                                    fontSize: (size.width * 0.031)
                                        .clamp(11.0, 14.0),
                                    color: Colors.grey.shade600,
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

            // ── Bandeau de zone (visible uniquement si zone connue) ───
            if (!_isLoading && _zone != null)
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: zoneBg,
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: zoneColor.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.account_balance,
                          color: zoneColor, size: 20),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Zone $_zone',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: zoneColor,
                            ),
                          ),
                          Text(
                            isXof
                                ? 'CI · SN · ML · BF · BJ · TG'
                                : 'CM · CG · GA · CD · …',
                            style: TextStyle(
                                fontSize: 11,
                                color: zoneColor.withValues(alpha: 0.8)),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: zoneColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${_countries.length} pays',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: zoneColor),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // ── Contenu ───────────────────────────────────────────────
            if (_isLoading)
              SliverFillRemaining(
                child: Center(
                    child: CircularProgressIndicator(color: scheme.primary)),
              )
            else if (_error != null)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          size: 60, color: Colors.red.shade400),
                      const SizedBox(height: 16),
                      Text(_error!,
                          style: TextStyle(
                              fontSize: 16, color: Colors.grey.shade700)),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() => _isLoading = true);
                          _load();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_countries.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off,
                          size: 60,
                          color: scheme.primary.withValues(alpha: 0.4)),
                      const SizedBox(height: 20),
                      const Text('Aucune destination disponible',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    final countryData =
                        Map<String, dynamic>.from(_countries[i]);
                    return _CountrySection(
                      countryData: countryData,
                      accentColor: zoneColor,
                      zone: _zone ?? '',
                    );
                  },
                  childCount: _countries.length,
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

// ── Section par pays (dépliable) ──────────────────────────────────────────────

class _CountrySection extends StatefulWidget {
  final Map<String, dynamic> countryData;
  final Color accentColor;
  final String zone;

  const _CountrySection({
    required this.countryData,
    required this.accentColor,
    required this.zone,
  });

  @override
  State<_CountrySection> createState() => _CountrySectionState();
}

class _CountrySectionState extends State<_CountrySection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final size = MediaQuery.of(context).size;

    final iso2 = widget.countryData['country_iso2']?.toString().toUpperCase() ?? '';
    final countryName = widget.countryData['country']?.toString() ?? iso2;
    final flag = _flags[iso2] ?? '🌍';
    final providers = List<dynamic>.from(widget.countryData['providers'] ?? []);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Text(flag, style: const TextStyle(fontSize: 26)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          countryName,
                          style: TextStyle(
                            fontSize: (size.width * 0.04).clamp(14.0, 18.0),
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurface,
                          ),
                        ),
                        Text(
                          '${providers.length} opérateur${providers.length > 1 ? 's' : ''}',
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: widget.accentColor,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            Divider(
                height: 1,
                indent: 16,
                endIndent: 16,
                color: widget.accentColor.withValues(alpha: 0.2)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: size.width > 600 ? 4 : 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 150,
                ),
                itemCount: providers.length,
                itemBuilder: (ctx, j) {
                  final p = providers[j];
                  final service = {
                    'name': 'Pixel Innov',
                    'provider': p['provider']?.toString() ?? '',
                    'image': p['image']?.toString() ?? '',
                    'service_id': p['service_id'],
                    'operation_type': p['operation_type'],
                    'country': countryName,
                    'country_iso2': iso2,
                    'amount_min': widget.countryData['amount_min'],
                    'amount_max': widget.countryData['amount_max'],
                    'currency': widget.countryData['currency'],
                    'total_fee_pct': p['total_fee_pct'],
                    'display_name': p['provider']?.toString() ?? '',
                  };
                  return OperatorCard(
                    item: {
                      'name': p['provider']?.toString() ?? '',
                      'image': p['image']?.toString() ?? '',
                    },
                    onTap: () => Helper.nextPage(
                      context,
                      PixelInnovPaymentSourcePage(
                          service: Map<String, dynamic>.from(service)),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}
