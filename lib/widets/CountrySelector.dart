import 'package:flutter/material.dart';

class CountrySelector extends StatelessWidget {
  final String? selectedCountry;
  final String? indicatif;
  final int? countryId;
  final bool isDisabled;
  final List<Map<String, dynamic>> itemsPays;
  final Function(String) onCountrySelected;

  const CountrySelector({
    super.key,
    required this.selectedCountry,
    required this.indicatif,
    required this.countryId,
    required this.itemsPays,
    required this.onCountrySelected,
  }) : isDisabled = selectedCountry != null && indicatif != null && countryId != null;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pays de destination',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
              fontFamily: 'Roboto',
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: isDisabled ? Colors.grey.shade100 : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.grey.shade300,
                width: 1,
              ),
              boxShadow: isDisabled
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isDisabled ? null : () {},
                borderRadius: BorderRadius.circular(12),
                child: PopupMenuButton<String>(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  enabled: !isDisabled,
                  onSelected: onCountrySelected,
                  itemBuilder: (BuildContext context) {
                    return itemsPays.map((choice) {
                      return PopupMenuItem<String>(
                        value: choice['name'],
                        height: 48,
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.flag_rounded,
                                color: Colors.blue,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    choice['name'],
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Colors.black87,
                                      fontFamily: 'Roboto',
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (choice['indecative'] != null)
                                    Text(
                                      'Indicatif: ${choice['indecative']}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                        fontFamily: 'Roboto',
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isDisabled
                                ? Colors.grey.shade200
                                : Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.flag_rounded,
                            color: isDisabled ? Colors.grey.shade500 : Colors.blue,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selectedCountry ?? 'Sélectionnez un pays',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isDisabled ? Colors.grey.shade600 : Colors.black87,
                                  fontFamily: 'Roboto',
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (indicatif != null && countryId != null && selectedCountry != null)
                                Text(
                                  'Indicatif: $indicatif',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey.shade600,
                                    fontFamily: 'Roboto',
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(
                          isDisabled ? Icons.lock_outline_rounded : Icons.arrow_drop_down_rounded,
                          color: isDisabled ? Colors.grey.shade500 : Colors.blue,
                          size: isDisabled ? 20 : 28,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (isDisabled)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Text(
                'Le pays a été prédéfini pour cette transaction',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontFamily: 'Roboto',
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }
  }
