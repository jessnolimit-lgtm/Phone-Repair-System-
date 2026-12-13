class AppFormatting {
  AppFormatting._();

  static String currencyCode = 'PHP';

  static String get currencySymbol => switch (currencyCode) {
    'USD' => r'$',
    _ => '\u20B1',
  };
}

String formatNumber(num value, {int decimalDigits = 0}) {
  final fixed = value.toStringAsFixed(decimalDigits);
  final parts = fixed.split('.');
  final integer = parts.first;
  final negative = integer.startsWith('-');
  final digits = negative ? integer.substring(1) : integer;
  final grouped = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '${negative ? '-' : ''}$grouped'
      '${parts.length > 1 ? '.${parts[1]}' : ''}';
}

String formatCurrency(num value, {String? currency}) {
  final code = currency ?? AppFormatting.currencyCode;
  final symbol = switch (code) {
    'USD' => r'$',
    _ => '\u20B1',
  };
  return '$symbol${formatNumber(value, decimalDigits: 2)}';
}
