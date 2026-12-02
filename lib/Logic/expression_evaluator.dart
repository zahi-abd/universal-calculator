class ExpressionEvaluator {
  // Main function
  static double? evaluate(String expression) {
    try {
      // Remove spaces and normalize operators
      expression = expression
          .replaceAll(' ', '')
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('−', '-');

      if (expression.isEmpty) {
        return null;
      }

      List<String> tokens = _tokenize(expression);

      List<String> postfix = _toPostfix(tokens);

      double result = _calculate(postfix);

      if (!result.isFinite) {
        return null;
      }

      return result;
    } catch (e) {
      return null;
    }
  }

  // Step 1: Split expression into tokens
  static List<String> _tokenize(String expression) {
    List<String> tokens = [];
    String number = '';

    for (int i = 0; i < expression.length; i++) {
      String char = expression[i];

      if ('0123456789.'.contains(char)) {
        number += char;
      } else {
        if (number.isNotEmpty) {
          if (double.tryParse(number) == null) {
            throw FormatException('Invalid number');
          }

          tokens.add(number);
          number = '';
        }

        if ('+-*/()'.contains(char)) {
          // Handle unary minus
          if (char == '-' &&
              (tokens.isEmpty ||
                  '+-*/('.contains(tokens.last))) {
            tokens.add('0');
          }

          tokens.add(char);
        } else {
          throw FormatException('Invalid character');
        }
      }
    }

    if (number.isNotEmpty) {
      if (double.tryParse(number) == null) {
        throw FormatException('Invalid number');
      }

      tokens.add(number);
    }

    return tokens;
  }

  // Step 2: Operator priority
  static int _precedence(String operator) {
    if (operator == '+' || operator == '-') {
      return 1;
    }

    if (operator == '*' || operator == '/') {
      return 2;
    }

    return 0;
  }

  // Step 3: Convert to postfix notation
  static List<String> _toPostfix(List<String> tokens) {
    List<String> output = [];
    List<String> operators = [];

    for (String token in tokens) {
      if (double.tryParse(token) != null) {
        output.add(token);
      } else if (token == '(') {
        operators.add(token);
      } else if (token == ')') {
        while (operators.isNotEmpty &&
            operators.last != '(') {
          output.add(operators.removeLast());
        }

        if (operators.isEmpty) {
          throw FormatException('Mismatched parentheses');
        }

        operators.removeLast();
      } else {
        while (operators.isNotEmpty &&
            operators.last != '(' &&
            _precedence(operators.last) >=
                _precedence(token)) {
          output.add(operators.removeLast());
        }

        operators.add(token);
      }
    }

    while (operators.isNotEmpty) {
      String operator = operators.removeLast();

      if (operator == '(') {
        throw FormatException('Mismatched parentheses');
      }

      output.add(operator);
    }

    return output;
  }

  // Step 4: Calculate postfix expression
  static double _calculate(List<String> postfix) {
    List<double> stack = [];

    for (String token in postfix) {
      double? number = double.tryParse(token);

      if (number != null) {
        stack.add(number);
      } else {
        if (stack.length < 2) {
          throw FormatException('Invalid expression');
        }

        double b = stack.removeLast();
        double a = stack.removeLast();
        double result;

        switch (token) {
          case '+':
            result = a + b;
            break;

          case '-':
            result = a - b;
            break;

          case '*':
            result = a * b;
            break;

          case '/':
            if (b == 0) {
              throw Exception('Division by zero');
            }

            result = a / b;
            break;

          default:
            throw FormatException('Unknown operator');
        }

        stack.add(result);
      }
    }

    if (stack.length != 1) {
      throw FormatException('Invalid expression');
    }

    return stack.single;
  }
}
