
import 'package:flutter/material.dart';
import 'calculator_key.dart';

class CalculatorKeypad extends StatelessWidget {
  final List<String> keypadKeys;
  final double keyHeight;
  final ValueChanged<String> onKeyPressed;

  const CalculatorKeypad({
    super.key,
    required this.keypadKeys,
    required this.keyHeight,
    required this.onKeyPressed,
  });

  @override
  Widget build(BuildContext context) {
    const double gap = 9;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
          ),
        ],
      ),
      child: SizedBox(
        height: keyHeight * 5 + gap * 4,
        child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: keypadKeys.length,
          gridDelegate:
          SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: gap,
            crossAxisSpacing: gap,
            mainAxisExtent: keyHeight,
          ),
          itemBuilder: (context, index) {
            String key = keypadKeys[index];

            return CalculatorKey(
              keyValue: key,
              onPressed: () => onKeyPressed(key),
            );
          },
        ),
      ),
    );
  }
}
