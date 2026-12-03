
import 'package:flutter/material.dart';

class CalculatorKey extends StatelessWidget {
  final String keyValue;
  final VoidCallback onPressed;

  const CalculatorKey({
    super.key,
    required this.keyValue,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    const Color purple = Color(0xFF3927D9);
    const Color lightPurple = Color(0xFFF0F2FF);

    bool isEqual = keyValue == '=';
    bool isClear = keyValue == 'AC';
    bool isOperator =
    ['+', '−', '×', '÷'].contains(keyValue);

    Color keyColor = lightPurple;
    Color textColor = const Color(0xFF151827);

    if (isEqual) {
      keyColor = purple;
      textColor = Colors.white;
    } else if (isClear) {
      keyColor = const Color(0xFFFFDEDE);
      textColor = const Color(0xFF981B29);
    } else if (isOperator) {
      keyColor = const Color(0xFFF3F0FF);
      textColor = purple;
    }

    return Material(
      color: keyColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onPressed,
        child: Center(
          child: keyValue == '⌫'
              ? Icon(
            Icons.backspace_outlined,
            color: textColor,
            size: 23,
          )
              : Text(
            keyValue,
            style: TextStyle(
              fontSize: 21,
              fontWeight:
              isEqual || isClear || isOperator
                  ? FontWeight.bold
                  : FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
