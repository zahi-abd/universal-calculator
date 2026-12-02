
import '../data/currencies.dart';

class Converter {

  // Currency conversion
  static double convertCurrency(
      double amount,
      String from,
      String to,
      ) {
    double fromRate = currencyRates[from]!;
    double toRate = currencyRates[to]!;

    return amount / fromRate * toRate;
  }

  // Measurement conversion factors
  // Each value represents how many base units equal one unit.
  static const Map<String, Map<String, double>> factors = {
    'Length': {
      //base unit
      'Meter': 1.0,
      'Kilometer': 1000.0,
      'Centimeter': 0.01,
      'Millimeter': 0.001,
      'Mile': 1609.344,
      'Yard': 0.9144,
      'Foot': 0.3048,
      'Inch': 0.0254,
    },

    'Weight': {
      //base unit
      'Kilogram': 1.0,
      'Gram': 0.001,
      'Milligram': 0.000001,
      'Pound': 0.45359237,
      'Ounce': 0.028349523125,
      'Ton': 1000.0,
    },

    'Volume': {
      //base unit
      'Liter': 1.0,
      'Milliliter': 0.001,
      'Cubic Meter': 1000.0,
      'US Gallon': 3.785411784,
      'US Quart': 0.946352946,
      'US Pint': 0.473176473,
      'US Cup': 0.2365882365,
    },

    'Speed': {
      //base unit
      'Meter/Second': 1.0,
      'Kilometer/Hour': 1 / 3.6,
      'Mile/Hour': 0.44704,
      'Knot': 0.514444444444,
    },

    'Area': {
      //base unit
      'Square Meter': 1.0,
      'Square Kilometer': 1000000.0,
      'Square Centimeter': 0.0001,
      'Square Foot': 0.09290304,
      'Square Mile': 2589988.110336,
      'Acre': 4046.8564224,
      'Hectare': 10000.0,
    },

    'Time': {
      //base unit
      'Second': 1.0,
      'Minute': 60.0,
      'Hour': 3600.0,
      'Day': 86400.0,
      'Week': 604800.0,
      'Month': 2629800.0,
      'Year': 31557600.0,
    },

    'Data Storage': {
      //base unit
      'Bit': 0.125,
      'Byte': 1.0,
      'Kilobyte': 1000.0,
      'Megabyte': 1000000.0,
      'Gigabyte': 1000000000.0,
      'Terabyte': 1000000000000.0,
    },

    'Pressure': {
      //base unit
      'Pascal': 1.0,
      'Kilopascal': 1000.0,
      'Bar': 100000.0,
      'Atmosphere': 101325.0,
      'PSI': 6894.757293168,
      'Torr': 133.322368421,
    },
  };

  // Temperature conversion
  static double convertTemperature(
      double amount,
      String from,
      String to,
      ) {
    double celsius;

    if (from == 'Celsius') {
      celsius = amount;
    } else if (from == 'Fahrenheit') {
      celsius = (amount - 32) * 5 / 9;
    } else if (from == 'Kelvin') {
      celsius = amount - 273.15;
    } else {
      throw ArgumentError('Unknown temperature unit');
    }

    if (to == 'Celsius') {
      return celsius;
    } else if (to == 'Fahrenheit') {
      return celsius * 9 / 5 + 32;
    } else if (to == 'Kelvin') {
      return celsius + 273.15;
    } else {
      throw ArgumentError('Unknown temperature unit');
    }
  }

  // Main conversion function
  static double convert(
      String category,
      double amount,
      String from,
      String to,
      ) {
    if (category == 'Currency') {
      return convertCurrency(amount, from, to);
    }

    if (category == 'Temperature') {
      return convertTemperature(amount, from, to);
    }

    Map<String, double>? categoryFactors = factors[category];

    if (categoryFactors == null) {
      throw ArgumentError('Unknown category');
    }

    double? fromFactor = categoryFactors[from];
    double? toFactor = categoryFactors[to];

    if (fromFactor == null || toFactor == null) {
      throw ArgumentError('Unknown measurement unit');
    }

    return amount * fromFactor / toFactor;
  }
}
