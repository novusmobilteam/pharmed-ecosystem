import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/format.dart';

/// Seçili hastanın HBYS kaydı ve "PharMed'e gönder" eylemi.
class PatientDetailPanel extends StatelessWidget {
  const PatientDetailPanel({super.key, required this.patient, required this.sent, required this.onSend});

  final Patient? patient;
  final bool sent;
  final VoidCallback? onSend;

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
      ('HBYS Hasta Id', orDash(p.id)),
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
        const SizedBox(height: 20),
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
        const SizedBox(height: 24),
        if (sent)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Bu oturumda PharMed\'e gönderildi. Tekrar gönderilirse yeni bir yatış açılır.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        FilledButton.icon(
          onPressed: onSend,
          icon: const Icon(Icons.send_outlined),
          label: const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Text('PharMed\'e gönder (yatış aç)')),
        ),
      ],
    );
  }
}
