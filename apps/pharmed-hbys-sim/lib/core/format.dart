import 'package:pharmed_core/pharmed_core.dart';

import '../l10n/l10n.dart';

String formatDate(DateTime? d) {
  if (d == null) return '-';
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(d.day)}.${two(d.month)}.${d.year}';
}

String formatDateTime(DateTime? d) {
  if (d == null) return '-';
  String two(int v) => v.toString().padLeft(2, '0');
  return '${formatDate(d)} ${two(d.hour)}:${two(d.minute)}';
}

String genderLabel(SimLocalizations s, Gender? g) => switch (g) {
  Gender.female => s.enumCore_genderFemale,
  Gender.male => s.enumCore_genderMale,
  Gender.unknown || null => s.enumCore_genderUnknown,
};

String orDash(Object? v) {
  final s = v?.toString().trim();
  return (s == null || s.isEmpty) ? '-' : s;
}

/// TC kimlik numarası biçim + kontrol hanesi doğrulaması.
bool isValidTcNo(String v) {
  if (!RegExp(r'^[1-9]\d{10}$').hasMatch(v)) return false;
  final d = v.split('').map(int.parse).toList();
  final odd = d[0] + d[2] + d[4] + d[6] + d[8];
  final even = d[1] + d[3] + d[5] + d[7];
  final d10 = ((odd * 7 - even) % 10 + 10) % 10;
  final d11 = (d.take(10).reduce((a, b) => a + b)) % 10;
  return d[9] == d10 && d[10] == d11;
}
