
import 'package:flutter/material.dart';
import 'unit_dropdown.dart';

class ConversionCard extends StatelessWidget {
  final bool active;
  final String unit;
  final String displayedValue;
  final List<String> availableUnits;
  final ValueChanged<String?> onUnitChanged;
  final ValueChanged<String> onCopy;

  const ConversionCard({
    super.key,
    required this.active,
    required this.unit,
    required this.displayedValue,
    required this.availableUnits,
    required this.onUnitChanged,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    const Color purple = Color(0xFF3927D9);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Unit dropdown
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: UnitDropdown(
                    selectedUnit: unit,
                    availableUnits: availableUnits,
                    onUnitChanged: onUnitChanged,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                unit,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 19),

          // Expression or result
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    displayedValue,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                      color: active
                          ? purple
                          : const Color(0xFF10172B),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              TextButton.icon(
                onPressed: () => onCopy(displayedValue),
                icon: const Icon(
                  Icons.copy_outlined,
                  size: 15,
                ),
                label: const Text(
                  'Copy',
                  style: TextStyle(fontSize: 12),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: purple,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                  ),
                  minimumSize: const Size(60, 35),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
