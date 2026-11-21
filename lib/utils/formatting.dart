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

String formatCurrency(num value) => '₱${formatNumber(value, decimalDigits: 2)}';
