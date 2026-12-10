class Money {
  static String formatPaise(int paise) {
    final rupees = paise.abs() ~/ 100;
    final cents = (paise.abs() % 100).toString().padLeft(2, '0');
    final sign = paise < 0 ? '-' : '';
    return '$sign₹${_group(rupees)}.$cents';
  }

  static String formatDouble(double value) {
    final negative = value < 0;
    final abs = value.abs();
    final whole = abs.floor();
    final decimals = ((abs - whole) * 100).round().toString().padLeft(2, '0');
    return '${negative ? '-' : ''}${_group(whole)}.$decimals';
  }

  static String _group(int value) {
    final text = value.toString();
    if (text.length <= 3) return text;
    final last3 = text.substring(text.length - 3);
    var prefix = text.substring(0, text.length - 3);
    final parts = <String>[];
    while (prefix.length > 2) {
      parts.insert(0, prefix.substring(prefix.length - 2));
      prefix = prefix.substring(0, prefix.length - 2);
    }
    if (prefix.isNotEmpty) parts.insert(0, prefix);
    return '${parts.join(',')},$last3';
  }
}
