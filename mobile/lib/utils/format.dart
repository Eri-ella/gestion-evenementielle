// Petites fonctions d'affichage partagées par les écrans.
String _group(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('\u00A0');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

// 5000 -> "5 000 FCFA" (espace insécable pour ne pas couper le prix).
String formatPrice(double price) {
  if (price == 0) return 'Gratuit';
  return '${_group(price.round().toString())} FCFA';
}

// 12500 -> "12 500"
String formatCount(int value) => _group(value.toString());

// "2026-12-30T18:00:00Z" -> "30/12/2026 à 19:00" (heure locale du téléphone).
String formatDateTime(String? value) {
  if (value == null || value.isEmpty) return '';
  final date = DateTime.tryParse(value);
  if (date == null) return value;
  final local = date.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year} à '
      '${two(local.hour)}:${two(local.minute)}';
}
