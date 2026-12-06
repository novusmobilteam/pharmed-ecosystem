// Reçete kalemlerinin PharMed'deki durumu (son hareket: Onay Bekliyor, Alım
// Bekliyor, Dolum Bekliyor, Uygulandı …). Etiket, renk ve sıra PharMed'in
// PrescriptionMovementType tanımından gelir; client'taki MedInfoChip görünümüyle aynı.

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// Silinmiş kalemler durum özetine girmez.
bool _counts(PrescriptionItem r) => r.status != null && !(r.removed ?? false);

/// Kalem satırlarının duruma göre adet özeti: "Alım Bekliyor ×2 · Uygulandı".
/// Durumu olmayan satırlar (ör. simülatörün kendi kalemleri) gösterilmez.
class PrescriptionStatusSummary extends StatelessWidget {
  const PrescriptionStatusSummary({super.key, required this.rows});

  final List<PrescriptionItem> rows;

  @override
  Widget build(BuildContext context) {
    final counts = <PrescriptionMovementType, int>{};
    for (final r in rows.where(_counts)) {
      counts[r.status!] = (counts[r.status!] ?? 0) + 1;
    }
    if (counts.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        // İş akışı sırasıyla (enum sırası).
        for (final t in PrescriptionMovementType.values.where(counts.containsKey))
          PrescriptionStatusChip(type: t, count: counts[t]!),
      ],
    );
  }
}

/// Tek durum etiketi; [time] verilirse "08:00 · Alım Bekliyor", [count] > 1 ise "×N".
class PrescriptionStatusChip extends StatelessWidget {
  const PrescriptionStatusChip({super.key, required this.type, this.count, this.time});

  final PrescriptionMovementType type;
  final int? count;
  final String? time;

  @override
  Widget build(BuildContext context) {
    final label = [
      if (time != null) '$time ·',
      type.label(context),
      if ((count ?? 0) > 1) '×$count',
    ].join(' ');
    return MedInfoChip(info: label, backgroundColor: type.backgroundColor, foregroundColor: type.foregroundColor);
  }
}

/// Satırlarda en az bir PharMed durumu var mı (kalemler penceresinde saat başına
/// durum mu, yalnızca saat mi gösterileceği).
bool hasPrescriptionStatus(Iterable<PrescriptionItem> rows) => rows.any(_counts);
