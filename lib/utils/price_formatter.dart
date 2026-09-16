import 'package:flutter/services.dart';

/// Utility methods for parsing and formatting Rupiah prices.
class PriceFormatter {
  PriceFormatter._();

  /// Formats an integer with dot thousand separators (e.g. `150000` -> `150.000`).
  static String formatThousands(int number) {
    final isNegative = number < 0;
    final digits = number.abs().toString();
    final buffer = StringBuffer();
    int count = 0;

    for (int i = digits.length - 1; i >= 0; i--) {
      buffer.write(digits[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write('.');
      }
    }

    final formatted = buffer.toString().split('').reversed.join();
    return isNegative ? '-$formatted' : formatted;
  }

  /// Formats an amount in Indonesian Rupiah (e.g. `150000` -> `Rp150.000`).
  static String formatRupiah(int amount) {
    if (amount < 0) {
      return '-Rp${formatThousands(amount.abs())}';
    }
    return 'Rp${formatThousands(amount)}';
  }

  /// Extracts a non-negative integer from a formatted price string.
  static int parsePrice(String price) {
    final digits = price.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }
}

/// Formats numeric input with dot thousand separators while typing.
class ThousandSeparatorInputFormatter extends TextInputFormatter {
  ThousandSeparatorInputFormatter({this.maxDigits = 12});

  final int maxDigits;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');

    if (digitsOnly.length > maxDigits) {
      digitsOnly = digitsOnly.substring(0, maxDigits);
    }

    if (digitsOnly.isEmpty) {
      return const TextEditingValue(
        text: '',
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    // Strip redundant leading zeros unless the value is a single "0".
    final normalized = digitsOnly.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final parsed = int.tryParse(normalized);
    final formatted = parsed != null
        ? PriceFormatter.formatThousands(parsed)
        : normalized;

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
