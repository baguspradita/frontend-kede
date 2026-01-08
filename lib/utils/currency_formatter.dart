import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String rupiah(num value) {
    return _rupiah.format(value);
  }

  /// Best-effort parse for price strings like "$6.7", "IDR 10,000", "Rp 10.000".
  static double parseToDouble(String input) {
    var cleaned = input.trim();
    cleaned = cleaned.replaceAll(RegExp(r'[^0-9,\.\-]'), '');

    if (cleaned.isEmpty) return 0;

    final hasComma = cleaned.contains(',');
    final hasDot = cleaned.contains('.');

    if (hasComma && hasDot) {
      // Decide which separator is decimal by last occurrence.
      if (cleaned.lastIndexOf(',') > cleaned.lastIndexOf('.')) {
        // Likely: 10.000,50 -> 10000.50
        cleaned = cleaned.replaceAll('.', '').replaceAll(',', '.');
      } else {
        // Likely: 10,000.50 -> 10000.50
        cleaned = cleaned.replaceAll(',', '');
      }
    } else if (hasComma && !hasDot) {
      final parts = cleaned.split(',');
      if (parts.length == 2 && parts[1].length <= 2) {
        cleaned = '${parts[0]}.${parts[1]}';
      } else {
        cleaned = cleaned.replaceAll(',', '');
      }
    } else {
      // Only dot or none: parse directly.
    }

    return double.tryParse(cleaned) ?? 0;
  }
}
