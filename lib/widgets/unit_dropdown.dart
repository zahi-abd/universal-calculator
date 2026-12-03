import 'package:flutter/material.dart';

class UnitDropdown extends StatelessWidget {
  final String selectedUnit;
  final List<String> availableUnits;
  final ValueChanged<String?> onUnitChanged;

  const UnitDropdown({
    super.key,
    required this.selectedUnit,
    required this.availableUnits,
    required this.onUnitChanged,
  });

  @override
  Widget build(BuildContext context) {
    const Color lightPurple = Color(0xFFF0F2FF);

    return Container(
      constraints: const BoxConstraints(maxWidth: 270),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: lightPurple,
        borderRadius: BorderRadius.circular(25),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedUnit,
          isDense: true,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 20,
          ),
          selectedItemBuilder: (context) {
            return availableUnits.map((unit) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    unit,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF242638),
                    ),
                  ),
                ],
              );
            }).toList();
          },
          items: availableUnits.map((unit) {
            return DropdownMenuItem<String>(
              value: unit,
              child: Text(
                unit,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14),
              ),
            );
          }).toList(),
          onChanged: onUnitChanged,
        ),
      ),
    );
  }
}
