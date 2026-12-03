import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/format.dart';

/// Seçili hastanın kaydı; altına sekmeye özel eylemler ([footer]) eklenir.
class PatientDetailPanel extends StatelessWidget {
  const PatientDetailPanel({
    super.key,
    required this.patient,
    required this.idLabel,
    this.loading = false,
    this.error,
    this.footer = const [],
  });

  final Patient? patient;
  final String idLabel;
  final bool loading;
  final String? error;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = patient;

    if (p == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Detayını görmek için listeden bir hasta seçin.',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final rows = <(String, String)>[
      ('TC Kimlik No', orDash(p.tcNo)),
      ('Protokol No', orDash(p.protocolNo)),
      ('Doğum Tarihi', formatDate(p.birthDate)),
      ('Cinsiyet', genderLabel(p.gender)),
      ('Kilo', p.weight == null ? '-' : '${p.weight} kg'),
      ('Anne Adı', orDash(p.motherName)),
      ('Baba Adı', orDash(p.fatherName)),
      ('Telefon', orDash(p.phone)),
      ('Adres', orDash(p.address)),
      ('Açıklama', orDash(p.description)),
      (idLabel, orDash(p.id)),
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            CircleAvatar(child: Text(p.initials)),
            const SizedBox(width: 12),
            Expanded(child: Text(p.fullName, style: theme.textTheme.titleLarge)),
          ],
        ),
        const SizedBox(height: 8),
        if (loading) const LinearProgressIndicator(minHeight: 2) else const SizedBox(height: 2),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('Detay alınamadı: $error', style: TextStyle(color: theme.colorScheme.error)),
          ),
        const SizedBox(height: 12),
        for (final (label, value) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 120, child: Text(label, style: theme.textTheme.bodySmall)),
                Expanded(child: SelectableText(value, style: theme.textTheme.bodyMedium)),
              ],
            ),
          ),
        if (footer.isNotEmpty) ...[const SizedBox(height: 24), ...footer],
      ],
    );
  }
}
