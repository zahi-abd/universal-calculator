
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'widgets/category_selector.dart';
import 'widgets/conversion_card.dart';
import 'widgets/switch_button.dart';
import 'widgets/calculator_keypad.dart';

import 'data/currencies.dart';
import 'data/units.dart';
import 'logic/convertor.dart';
import 'logic/expression_evaluator.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // App colors
  static const Color purple = Color(0xFF3927D9);
  static const Color background = Color(0xFFF8F9FE);

  // Conversion state
  String selectedCategory = 'Currency';
  String topUnit = 'USD';
  String bottomUnit = 'LBP';

  String expression = '0';
  bool isTopActive = true;

  final List<String> categories = [
    'Currency',
    'Length',
    'Temperature',
    'Weight',
    'Volume',
    'Speed',
    'Area',
    'Time',
    'Data Storage',
    'Pressure',
  ];

  final List<String> keypadKeys = [
    'AC', '(', ')', '÷',
    '7', '8', '9', '×',
    '4', '5', '6', '−',
    '1', '2', '3', '+',
    '0', '.', '⌫', '=',
  ];

  // Get available units for the selected category
  List<String> get availableUnits {
    if (selectedCategory == 'Currency') {
      return currencyRates.keys.toList();
    }

    return measurementUnits[selectedCategory] ?? [];
  }

  // Calculate the converted result
  double? get convertedValue {
    double? amount = ExpressionEvaluator.evaluate(expression);

    if (amount == null) {
      return null;
    }

    try {
      String from = isTopActive ? topUnit : bottomUnit;
      String to = isTopActive ? bottomUnit : topUnit;

      return Converter.convert(
        selectedCategory,
        amount,
        from,
        to,
      );
    } catch (e) {
      return null;
    }
  }

  // Format a number with commas and decimals
  String formatNumber(double? value) {
    if (value == null || !value.isFinite) {
      return '—';
    }

    int decimals = selectedCategory == 'Currency' ? 2 : 6;

    String text = value.toStringAsFixed(decimals);

    if (selectedCategory != 'Currency') {
      text = text.replaceFirst(RegExp(r'0+$'), '');
      text = text.replaceFirst(RegExp(r'\.$'), '');
    }

    List<String> parts = text.split('.');
    String whole = parts[0];

    bool negative = whole.startsWith('-');

    if (negative) {
      whole = whole.substring(1);
    }

    String grouped = '';

    for (int i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) {
        grouped += ',';
      }

      grouped += whole[i];
    }

    if (negative) {
      grouped = '-$grouped';
    }

    if (parts.length > 1) {
      return '$grouped.${parts[1]}';
    }

    return grouped;
  }

  // Update the calculator expression
  void updateExpression(String value) {
    setState(() {
      expression = value;
    });
  }

  // Handle calculator button presses
  void onKeyPressed(String key) {
    if (key == 'AC') {
      updateExpression('0');
      return;
    }

    if (key == '⌫') {
      if (expression.length <= 1) {
        updateExpression('0');
      } else {
        updateExpression(
          expression.substring(0, expression.length - 1),
        );
      }
      return;
    }

    if (key == '=') {
      double? value = ExpressionEvaluator.evaluate(expression);

      if (value != null) {
        updateExpression(value.toString());
      }
      return;
    }

    // Replace the initial zero with the first number
    if (expression == '0' && '0123456789'.contains(key)) {
      updateExpression(key);
    } else if (expression == '0' && key == '−') {
      updateExpression('−');
    } else if (expression == '0' && key == '(') {
      updateExpression('(');
    } else {
      updateExpression(expression + key);
    }
  }

  // Change the selected conversion category
  void changeCategory(String category) {
    if (category == selectedCategory) {
      return;
    }

    setState(() {
      selectedCategory = category;

      List<String> units = availableUnits;

      topUnit = units.first;
      bottomUnit = units.length > 1 ? units[1] : units.first;

      expression = '0';
      isTopActive = true;
    });
  }

  // Reverse the conversion direction
  void swapDirection() {
    double? result = convertedValue;

    setState(() {
      isTopActive = !isTopActive;

      if (result != null && result.isFinite) {
        expression = result.toString();
      } else {
        expression = '0';
      }
    });
  }

  // Change the unit from a dropdown
  void changeUnit(bool isTop, String? unit) {
    if (unit == null) {
      return;
    }

    setState(() {
      if (isTop) {
        topUnit = unit;
      } else {
        bottomUnit = unit;
      }
    });
  }

  // Copy text to the clipboard
  Future<void> copyValue(String value) async {
    if (value.isEmpty || value == '—') {
      return;
    }

    await Clipboard.setData(ClipboardData(text: value));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  // Get the icon for each category
  IconData categoryIcon(String category) {
    switch (category) {
      case 'Currency':
        return Icons.payments_outlined;
      case 'Length':
        return Icons.straighten;
      case 'Temperature':
        return Icons.thermostat;
      case 'Weight':
        return Icons.scale_outlined;
      case 'Volume':
        return Icons.water_drop_outlined;
      case 'Speed':
        return Icons.speed;
      case 'Area':
        return Icons.crop_square;
      case 'Time':
        return Icons.access_time;
      case 'Data Storage':
        return Icons.storage;
      case 'Pressure':
        return Icons.compress;
      default:
        return Icons.calculate_outlined;
    }
  }

  // Create a conversion card using the new widget class
  Widget createConversionCard(bool isTop) {
    bool active = isTop == isTopActive;

    String unit = isTop ? topUnit : bottomUnit;

    String displayedValue =
    active ? expression : formatNumber(convertedValue);

    return ConversionCard(
      active: active,
      unit: unit,
      displayedValue: displayedValue,
      availableUnits: availableUnits,
      onUnitChanged: (value) => changeUnit(isTop, value),
      onCopy: copyValue,
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.sizeOf(context).height;

    // Smaller keys on shorter screens
    double keyHeight = screenHeight < 740 ? 43 : 55;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 15),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9EEFF),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.speed,
                          color: purple,
                          size: 28,
                        ),
                        SizedBox(width: 9),
                        Flexible(
                          child: Text(
                            'Universal Converter',
                            style: TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF101827),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Convert anything, calculate everything',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Scrollable categories and conversion cards
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    CategorySelector(
                      categories: categories,
                      selectedCategory: selectedCategory,
                      categoryIcon: categoryIcon,
                      onCategoryChanged: changeCategory,
                    ),

                    const SizedBox(height: 18),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                      child: Column(
                        children: [
                          createConversionCard(true),

                          SwitchButton(
                            onSwitch: swapDirection,
                          ),

                          createConversionCard(false),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Fixed calculator
            CalculatorKeypad(
              keypadKeys: keypadKeys,
              keyHeight: keyHeight,
              onKeyPressed: onKeyPressed,
            ),
          ],
        ),
      ),
    );
  }
}
