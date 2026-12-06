import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/clinical_sources.dart';
import '../../l10n/l10n.dart';
import 'prescription_status.dart';

/// Reçetenin kalemleri (demo ya da PharMed). Sunucudaki satırlar (saat başına /
/// kopya başına) mantıksal kaleme gruplanır; doz reçete birimiyle gösterilir.
/// PharMed satırlarında her uygulama saatinin durumu (Alım Bekliyor, Uygulandı …)
/// da gösterilir.
class PrescriptionItemsDialog extends StatefulWidget {
  const PrescriptionItemsDialog({super.key, required this.title, required this.load});

  final String title;
  final Future<Result<List<PrescriptionItem>>> Function() load;

  @override
  State<PrescriptionItemsDialog> createState() => _PrescriptionItemsDialogState();
}

class _PrescriptionItemsDialogState extends State<PrescriptionItemsDialog> {
  late final Future<Result<List<PrescriptionItem>>> _future = widget.load();

  String _hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  /// Satırlar uygulama saatine göre (saati olmayanlar sona).
  List<PrescriptionItem> _byTime(List<PrescriptionItem> rows) {
    int minutes(PrescriptionItem r) {
      final t = itemTimes(r);
      return t.isEmpty ? 1 << 20 : t.first.hour * 60 + t.first.minute;
    }

    return [...rows]..sort((a, b) => minutes(a).compareTo(minutes(b)));
  }

  String _dose(BuildContext context, PrescriptionLine l) {
    final m = l.sample.medicine;
    final dose = l.totalDose;
    if (m == null) return formatAmount(dose);
    // Reçete birimi (adet / ml / mg ...); sayı tam ise ondalıksız.
    return '${formatAmount(dose)} ${m.prescriptionUnitLocalized(context)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = context.sim;
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 680,
        child: FutureBuilder<Result<List<PrescriptionItem>>>(
          future: _future,
          builder: (context, snap) {
            if (!snap.hasData) {
              return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
            }
            return snap.data!.when(
              error: (e) => Text(s.common_itemsLoadError(e.message), style: TextStyle(color: theme.colorScheme.error)),
              ok: (rows) {
                final lines = groupPrescriptionItems(rows);
                if (lines.isEmpty) return Text(s.prescriptionItems_empty);
                return ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 460),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: lines.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final l = lines[i];
                      final it = l.sample;
                      final flags = [
                        if (it.requestType == RequestType.emergency) s.enumCore_requestTypeEmergency,
                        if (it.firstDoseEmergency ?? false) s.prescription_firstDoseEmergencyFlag,
                        if (it.askDoctor ?? false) s.prescription_askDoctorFlag,
                        if (it.inCaseOfNecessity ?? false) s.prescription_whenNeededFlag,
                      ];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(it.medicine?.name ?? s.prescriptionItems_medicineFallback(it.medicineId ?? '-'), style: theme.textTheme.titleSmall),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      if (hasPrescriptionStatus(l.rows))
                                        ...[
                                          for (final r in _byTime(l.rows))
                                            if (r.status != null && !(r.removed ?? false))
                                              PrescriptionStatusChip(
                                                type: r.status!,
                                                time: itemTimes(r).isEmpty ? null : _hhmm(itemTimes(r).first),
                                              ),
                                        ]
                                      else
                                        for (final t in l.times)
                                          Chip(
                                            avatar: const Icon(Icons.schedule, size: 14),
                                            label: Text(_hhmm(t)),
                                            visualDensity: VisualDensity.compact,
                                          ),
                                      if (l.times.isEmpty)
                                        Text(s.prescriptionItems_noTimes, style: TextStyle(color: theme.colorScheme.error, fontSize: 12)),
                                      for (final f in flags)
                                        Chip(label: Text(f), visualDensity: VisualDensity.compact),
                                    ],
                                  ),
                                  if ((it.description ?? '').isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(it.description!, style: theme.textTheme.bodySmall),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(_dose(context, l), style: theme.textTheme.titleSmall),
                                Text(s.prescriptionItems_doseCaption, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline)),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(s.common_closeButton))],
    );
  }
}

