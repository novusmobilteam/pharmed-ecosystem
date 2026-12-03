import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/clinical_sources.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import 'admission_dialog.dart';
import 'clinical_notifier.dart';
import 'prescription_form_dialog.dart';

/// Seçili kaydın yatışları ve reçeteleri; yatış aç / reçete yaz ve PharMed'e
/// aktarım (hepsi ya da tek tek). [onTransferred] aktarım sonrası çağrılır
/// (hasta durumunu ve PharMed sekmesini yenilemek için).
class ClinicalSection extends ConsumerStatefulWidget {
  const ClinicalSection({super.key, required this.patient, required this.onTransferred});

  final Patient patient;
  final VoidCallback onTransferred;

  @override
  ConsumerState<ClinicalSection> createState() => _ClinicalSectionState();
}

class _ClinicalSectionState extends ConsumerState<ClinicalSection> {
  late ClinicalNotifier _n;

  @override
  void initState() {
    super.initState();
    _n = _create();
  }

  @override
  void didUpdateWidget(ClinicalSection old) {
    super.didUpdateWidget(old);
    if (old.patient.id != widget.patient.id || old.patient.tcNo != widget.patient.tcNo) {
      _n.dispose();
      _n = _create();
    }
  }

  ClinicalNotifier _create() {
    final n = ClinicalNotifier(
      patient: widget.patient,
      demo: ref.read(demoClinicalRepositoryProvider),
      transfer: ref.read(pharmedTransferProvider),
      names: ref.read(referenceNamesProvider),
    );
    // Build sırasında bildirim yapılmasın diye ilk kareden sonra yükle.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(n, _n)) n.load();
    });
    return n;
  }

  @override
  void dispose() {
    _n.dispose();
    super.dispose();
  }

  void _snack(String text, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: error ? Theme.of(context).colorScheme.error : null),
    );
  }

  Future<void> _afterTransfer(Future<String?> op, String success) async {
    final err = await op;
    if (!mounted) return;
    widget.onTransferred();
    if (err == null) {
      _snack(success);
    } else {
      _snack('Aktarılmadı: $err', error: true);
    }
  }

  Future<void> _admit() async {
    final h = await AdmissionDialog.show(context, widget.patient);
    if (h == null || !mounted) return;
    _snack('Yatış açıldı (kod ${h.code ?? '-'}).');
    await _n.load();
  }

  Future<void> _prescribe(Hospitalization h) async {
    final p = await PrescriptionFormDialog.show(context, _n, h);
    if (p == null || !mounted) return;
    _snack('Reçete kaydedildi (kod ${p.code ?? '-'}).');
    await _n.load();
  }

  Future<void> _showItems(Hospitalization h, Prescription p) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _PrescriptionItemsDialog(notifier: _n, hospitalization: h, prescription: p),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: _n,
      builder: (context, _) {
        final n = _n;
        final busy = n.busy != null;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Araç çubuğu: yatış aç + hepsini aktar + yenile
            Row(
              children: [
                FilledButton.icon(
                  onPressed: busy ? null : _admit,
                  icon: const Icon(Icons.local_hotel_outlined, size: 18),
                  label: const Text('Yatış aç'),
                ),
                const SizedBox(width: 8),
                if (n.tree.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: busy || n.loading || n.allTransferred
                        ? null
                        : () => _afterTransfer(n.transferAll(), 'Hasta, yatışlar ve reçeteler PharMed\'e aktarıldı.'),
                    icon: Icon(n.allTransferred ? Icons.cloud_done_outlined : Icons.cloud_upload_outlined, size: 18),
                    label: Text(n.allTransferred ? 'Hepsi PharMed\'de' : 'Hepsini aktar'),
                  ),
                const Spacer(),
                IconButton(
                  tooltip: 'Yenile',
                  onPressed: n.loading || busy ? null : n.load,
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (n.loading || busy) const LinearProgressIndicator(minHeight: 2) else const SizedBox(height: 2),
            if (n.busy != null)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(n.busy!, style: theme.textTheme.bodySmall)),
            if (n.error != null) _ErrorText(n.error!),
            if (n.linksError != null) _ErrorText('PharMed kontrolü yapılamadı: ${n.linksError}'),
            const SizedBox(height: 12),
            if (!n.loading && n.tree.isEmpty)
              _EmptyState(
                icon: Icons.local_hotel_outlined,
                text: 'Bu kayıt için yatış yok.\nReçete yazmak için önce yatış açın.',
              ),
            for (final entry in n.tree.entries) _hospitalizationCard(context, entry.key, entry.value),
          ],
        );
      },
    );
  }

  Widget _hospitalizationCard(BuildContext context, Hospitalization h, List<Prescription> prescriptions) {
    final theme = Theme.of(context);
    final n = _n;
    final busy = n.busy != null;
    final ph = n.pharmedHospitalization(h);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Yatış ${h.code ?? '-'}', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(n.placeOf(h), style: theme.textTheme.bodySmall),
                      Text(
                        '${formatDateTime(h.admissionDate)} · ${n.doctorOf(h)}',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                      ),
                    ],
                  ),
                ),
                _PharmedChip(inPharmed: ph != null, id: ph?.id),
              ],
            ),
            const SizedBox(height: 10),
            if (prescriptions.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('Reçete yok.', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
              ),
            for (final p in prescriptions) _prescriptionRow(context, h, p),
            Row(
              children: [
                TextButton.icon(
                  onPressed: busy ? null : () => _prescribe(h),
                  icon: const Icon(Icons.edit_note, size: 18),
                  label: const Text('Reçete yaz'),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: busy || ph != null
                      ? null
                      : () => _afterTransfer(n.transferHospitalization(h), 'Yatış ${h.code ?? ''} PharMed\'e aktarıldı.'),
                  icon: const Icon(Icons.send_outlined, size: 18),
                  label: const Text('Yatışı aktar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _prescriptionRow(BuildContext context, Hospitalization h, Prescription p) {
    final theme = Theme.of(context);
    final n = _n;
    final busy = n.busy != null;
    final pp = n.pharmedPrescription(p);
    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.receipt_long_outlined, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Reçete ${p.code ?? '-'} · ${formatDateTime(p.prescriptionDate)}',
              style: theme.textTheme.bodySmall,
            ),
          ),
          _PharmedChip(inPharmed: pp != null, id: pp?.id, compact: true),
          IconButton(
            tooltip: 'Kalemler',
            onPressed: () => _showItems(h, p),
            icon: const Icon(Icons.list_alt, size: 18),
          ),
          IconButton(
            tooltip: pp != null ? 'PharMed\'de' : 'Reçeteyi aktar',
            onPressed: busy || pp != null
                ? null
                : () => _afterTransfer(n.transferPrescription(h, p), 'Reçete ${p.code ?? ''} PharMed\'e aktarıldı.'),
            icon: const Icon(Icons.send_outlined, size: 18),
          ),
        ],
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text(text, style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12)),
  );
}

class _PharmedChip extends StatelessWidget {
  const _PharmedChip({required this.inPharmed, this.id, this.compact = false});

  final bool inPharmed;
  final int? id;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = inPharmed ? Colors.green.shade700 : Theme.of(context).colorScheme.outline;
    final text = inPharmed ? (compact ? 'PharMed' : 'PharMed · Id ${id ?? '-'}') : 'Aktarılmadı';
    return Tooltip(
      message: inPharmed ? 'PharMed\'de kayıtlı (Id ${id ?? '-'})' : 'PharMed\'de yok',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(text, style: TextStyle(color: color, fontSize: 11)),
      ),
    );
  }
}

/// Reçetenin kalemleri (demo). Sunucudaki satırlar (saat başına / kopya başına)
/// mantıksal kaleme gruplanır; doz reçete birimiyle gösterilir.
class _PrescriptionItemsDialog extends StatelessWidget {
  const _PrescriptionItemsDialog({required this.notifier, required this.hospitalization, required this.prescription});

  final ClinicalNotifier notifier;
  final Hospitalization hospitalization;
  final Prescription prescription;

  String _hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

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
    return AlertDialog(
      title: Text('Reçete ${prescription.code ?? '-'}'),
      content: SizedBox(
        width: 680,
        child: FutureBuilder<Result<List<PrescriptionItem>>>(
          future: notifier.itemsOf(prescription),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const SizedBox(height: 120, child: Center(child: CircularProgressIndicator()));
            }
            return snap.data!.when(
              error: (e) => Text('Kalemler alınamadı: ${e.message}', style: TextStyle(color: theme.colorScheme.error)),
              ok: (rows) {
                final lines = groupPrescriptionItems(rows);
                if (lines.isEmpty) return const Text('Kalem yok.');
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
                        if (it.requestType == RequestType.emergency) 'Acil',
                        if (it.firstDoseEmergency ?? false) 'İlk doz acil',
                        if (it.askDoctor ?? false) 'Doktora sor',
                        if (it.inCaseOfNecessity ?? false) 'Gerektiğinde',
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
                                  Text(it.medicine?.name ?? 'İlaç ${it.medicineId ?? '-'}', style: theme.textTheme.titleSmall),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: [
                                      for (final t in l.times)
                                        Chip(
                                          avatar: const Icon(Icons.schedule, size: 14),
                                          label: Text(_hhmm(t)),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      if (l.times.isEmpty)
                                        Text('Saat yok', style: TextStyle(color: theme.colorScheme.error, fontSize: 12)),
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
                                Text('doz', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline)),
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
      actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Kapat'))],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(icon, size: 36, color: theme.colorScheme.outline),
          const SizedBox(height: 8),
          Text(text, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline)),
        ],
      ),
    );
  }
}
