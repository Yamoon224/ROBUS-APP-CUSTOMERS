import 'package:flutter/material.dart';
import 'package:robus/constant.dart';
import '../config.dart'; // si CommonVariable est défini ici

class CustomTypeSelector extends StatelessWidget {
  final Size size;
  final String selected;
  final List<Map<String, dynamic>> items;
  final Function(String) onSelected;
  final String label;

  const CustomTypeSelector({
    super.key,
    required this.size,
    required this.selected,
    required this.items,
    required this.onSelected,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            fontFamily: 'Roboto',
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: size.width,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: PopupMenuButton<String>(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            icon: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    selected,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                      fontFamily: 'Roboto',
                    ),
                  ),
                  Icon(
                    Icons.arrow_drop_down,
                    color: CommonVariable.color,
                    size: 20,
                  ),
                ],
              ),
            ),
            onSelected: onSelected,
            itemBuilder: (BuildContext context) {
              return items.map((choice) {
                return PopupMenuItem<String>(
                  value: choice['name'],
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      choice['name'],
                      style: const TextStyle(
                        fontSize: 14,
                        fontFamily: 'Roboto',
                      ),
                    ),
                  ),
                );
              }).toList();
            },
          ),
        ),
      ],
    );
  }
}
