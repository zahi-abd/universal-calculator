import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  static const Color lightPurple = Color(0xFFF0F2FF);

  // Conversion state
  String selectedCategory = 'Currency';
  String topUnit = 'USD';
  String bottomUnit = 'LBP';


  String expression ='0';
  bool isTopActive = true;

  final TextEditingController inputController =
  TextEditingController(text: '0');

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

  @override
  void dispose() {
    inputController.dispose();
    super.dispose();
  }

  // Get the available units for the selected category.
  List<String> get availableUnits {
    if (selectedCategory == 'Currency') {
      return currencyRates.keys.toList();
    }

    return measurementUnits[selectedCategory] ?? [];
  }

  // Calculate the converted result.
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

  // Format a number with commas and decimals.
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

  // Update the active expression.
  void updateExpression(String value) {
    setState(() {
      expression = value;
      inputController.text = value;
    });
  }

  // Handle calculator button presses.
  void onKeyPressed(String key) {
    if (key == 'AC') {
      updateExpression('');
      return;
    }

    if (key == '⌫') {
      if (expression.isNotEmpty) {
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

    if (expression == '0' && '0123456789'.contains(key)) {
      updateExpression(key);
    } else {
      updateExpression(expression + key);
    }
  }

  // Change the selected conversion category.
  void changeCategory(String category) {
    if (category == selectedCategory) {
      return;
    }

    setState(() {
      selectedCategory = category;

      List<String> units = availableUnits;

      topUnit = units.first;
      bottomUnit = units.length > 1 ? units[1] : units.first;

      expression = '';
      inputController.clear();
      isTopActive = true;
    });
  }

  // Reverse the conversion direction.
  void swapDirection() {
    double? result = convertedValue;

    setState(() {
      isTopActive = !isTopActive;

      // The previous result becomes the new input.
      if (result != null && result.isFinite) {
        expression = result.toString();
      } else {
        expression = '';
      }

      inputController.text = expression;
    });
  }

  // Change a unit from one of the dropdowns.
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

  // Copy text to the clipboard.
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

  // Small icon for each category.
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

  // Category buttons
  Widget buildCategories() {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          String category = categories[index];
          bool selected = selectedCategory == category;

          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ElevatedButton.icon(
              onPressed: () => changeCategory(category),
              icon: Icon(
                categoryIcon(category),
                size: 18,
              ),
              label: Text(category),
              style: ElevatedButton.styleFrom(
                backgroundColor: selected ? purple : Colors.white,
                foregroundColor: selected ? Colors.white : Colors.black87,
                elevation: selected ? 2 : 0,
                padding: const EdgeInsets.symmetric(horizontal: 17),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Unit dropdown for either conversion card.
  Widget buildUnitDropdown(bool isTop) {
    String selectedUnit = isTop ? topUnit : bottomUnit;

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
          onChanged: (unit) => changeUnit(isTop, unit),
        ),
      ),
    );
  }

  // Conversion card
  Widget buildConversionCard(bool isTop) {
    bool active = isTop == isTopActive;
    String unit = isTop ? topUnit : bottomUnit;

    String displayedValue =
    active ? expression : formatNumber(convertedValue);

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
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: buildUnitDropdown(isTop),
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

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: active
                    ? TextField(
                  controller: inputController,
                  readOnly: true,
                  showCursor: true,
                  keyboardType: TextInputType.none,
                  maxLines: 1,
                  style: const TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                    color: purple,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: '0',
                  ),
                )
                    : FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    displayedValue,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10172B),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              TextButton.icon(
                onPressed: () => copyValue(displayedValue),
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
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(60, 35),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Switch button positioned between both cards.
  Widget buildSwitchButton() {
    return Center(
      child: Material(
        color: purple,
        shape: const CircleBorder(),
        elevation: 4,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: swapDirection,
          child: const Padding(
            padding: EdgeInsets.all(10),
            child: Icon(
              Icons.swap_vert,
              color: Colors.white,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }

  // Individual calculator key
  Widget buildKey(String key) {
    bool isEqual = key == '=';
    bool isClear = key == 'AC';
    bool isOperator = ['+', '−', '×', '÷'].contains(key);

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
        onTap: () => onKeyPressed(key),
        child: Center(
          child: key == '⌫'
              ? Icon(
            Icons.backspace_outlined,
            color: textColor,
            size: 23,
          )
              : Text(
            key,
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

  // Fixed calculator keypad
  Widget buildKeypad(double keyHeight) {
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
            return buildKey(keypadKeys[index]);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.sizeOf(context).height;

    // Smaller keys on shorter phone screens.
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

                    buildCategories(),

                    const SizedBox(height: 18),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          buildConversionCard(true),

                          Transform.translate(
                            offset: const Offset(0, 0),
                            child: buildSwitchButton(),
                          ),

                          buildConversionCard(false),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),

            // Calculator always stays at the bottom.
            buildKeypad(keyHeight),
          ],
        ),
      ),
    );
  }
}
