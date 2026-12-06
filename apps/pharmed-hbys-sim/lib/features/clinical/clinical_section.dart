import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/format.dart';
import '../../core/providers.dart';
import '../../l10n/l10n.dart';
import 'admission_dialog.dart';
import 'clinical_notifier.dart';
import 'prescription_form_dialog.dart';
import 'prescription_items_dialog.dart';
import 'prescription_status.dart';

/// Seçili kaydın yatışları ve reçeteleri; yatış aç / düzenle (servis, oda, yatak
/// değişikliği) / reçete yaz ve PharMed'e aktarım (hepsi ya da tek tek).
/// Aktarılmış reçetelerin PharMed'deki durumları gösterilir. [onTransferred]
/// aktarım sonrası çağrılır (hasta durumunu ve PharMed sekmesini yenilemek için).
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
      pharmed: ref.read(pharmedClinicalRepositoryProvider),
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
      _snack(context.sim.common_transferFailedError(err), error: true);
    }
  }

  Future<void> _admit() async {
    final h = await AdmissionDialog.show(context, widget.patient);
    if (h == null || !mounted) return;
    _snack(context.sim.clinical_admittedMessage(h.code ?? '-'));
    await _n.load();
  }

  /// Servis / oda / yatak değişikliği. Yatış PharMed'deyse değişiklik oraya da
  /// yazılır (manager'daki yatış düzenleme ile aynı servis).
  Future<void> _editHospitalization(Hospitalization h) async {
    final inPharmed = _n.pharmedHospitalization(h) != null;
    final updated = await AdmissionDialog.show(context, widget.patient, hospitalization: h, inPharmed: inPharmed);
    if (updated == null || !mounted) return;
    final code = updated.code ?? '-';
    if (!inPharmed) {
      _snack(context.sim.admissionEdit_savedMessage(code));
      await _n.load();
      return;
    }
    final err = await _n.syncHospitalization(updated);
    if (!mounted) return;
    widget.onTransferred();
    if (err == null) {
      _snack(context.sim.admissionEdit_syncedMessage(code));
    } else {
      _snack(context.sim.admissionEdit_syncFailedError(code, err), error: true);
    }
    await _n.load();
  }

  Future<void> _prescribe(Hospitalization h) async {
    final p = await PrescriptionFormDialog.show(context, _n, h);
    if (p == null || !mounted) return;
    _snack(context.sim.clinical_prescriptionSavedMessage(p.code ?? '-'));
    await _n.load();
  }

  /// Aktarılmış reçetede PharMed'deki kalemler (saat başına durumla), değilse
  /// simülatörün kendi kalemleri.
  Future<void> _showItems(Hospitalization h, Prescription p) async {
    final pharmedRows = _n.pharmedItemsOf(p);
    final s = context.sim;
    await showDialog<void>(
      context: context,
      builder: (_) => pharmedRows.isNotEmpty
          ? PrescriptionItemsDialog(
              title: s.pharmedClinical_itemsDialogTitle(p.code ?? '-'),
              load: () async => Result.ok(pharmedRows),
            )
          : PrescriptionItemsDialog(title: s.common_prescriptionTitle(p.code ?? '-'), load: () => _n.itemsOf(p)),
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
        final s = context.sim;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Araç çubuğu: yatış aç + hepsini aktar + yenile
            Row(
              children: [
                FilledButton.icon(
                  onPressed: busy ? null : _admit,
                  icon: const Icon(Icons.local_hotel_outlined, size: 18),
                  label: Text(s.clinical_admitButton),
                ),
                const SizedBox(width: 8),
                if (n.tree.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: busy || n.loading || n.allTransferred
                        ? null
                        : () => _afterTransfer(n.transferAll(), s.clinical_transferAllSuccess),
                    icon: Icon(n.allTransferred ? Icons.cloud_done_outlined : Icons.cloud_upload_outlined, size: 18),
                    label: Text(n.allTransferred ? s.clinical_allTransferredLabel : s.clinical_transferAllButton),
                  ),
                const Spacer(),
                IconButton(
                  tooltip: s.common_refreshTooltip,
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
            if (n.linksError != null) _ErrorText(s.common_pharmedCheckFailedError(n.linksError!)),
            const SizedBox(height: 12),
            if (!n.loading && n.tree.isEmpty)
              EmptyState(
                icon: Icons.local_hotel_outlined,
                text: s.clinical_emptyText,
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
    final s = context.sim;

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
                      Text(s.common_hospitalizationTitle(h.code ?? '-'), style: theme.textTheme.titleSmall),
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
            if (n.hospitalizationOutOfSync(h))
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.fromLTRB(10, 2, 4, 2),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.sync_problem, size: 18, color: Colors.amber.shade800),
                    const SizedBox(width: 8),
                    Expanded(child: Text(s.admissionEdit_outOfSyncWarning, style: theme.textTheme.bodySmall)),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => _afterTransfer(n.syncHospitalization(h), s.admissionEdit_syncedMessage(h.code ?? '-')),
                      child: Text(s.admissionEdit_syncButton),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            if (prescriptions.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(s.common_noPrescriptions, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
              ),
            for (final p in prescriptions) _prescriptionRow(context, h, p),
            Row(
              children: [
                TextButton.icon(
                  onPressed: busy ? null : () => _prescribe(h),
                  icon: const Icon(Icons.edit_note, size: 18),
                  label: Text(s.clinical_writePrescriptionButton),
                ),
                // Taburcu yatış düzenlenmez.
                if (h.exitDate == null)
                  TextButton.icon(
                    onPressed: busy ? null : () => _editHospitalization(h),
                    icon: const Icon(Icons.swap_horiz, size: 18),
                    label: Text(s.admissionEdit_button),
                  ),
                const Spacer(),
                TextButton.icon(
                  onPressed: busy || ph != null
                      ? null
                      : () => _afterTransfer(n.transferHospitalization(h), s.clinical_hospitalizationTransferredMessage(h.code ?? '')),
                  icon: const Icon(Icons.send_outlined, size: 18),
                  label: Text(s.clinical_transferHospitalizationButton),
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
    final s = context.sim;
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${s.common_prescriptionTitle(p.code ?? '-')} · ${formatDateTime(p.prescriptionDate)}',
                  style: theme.textTheme.bodySmall,
                ),
                // PharMed'deki durumlar (yalnızca aktarılmış reçetelerde).
                if (pp != null && hasPrescriptionStatus(n.pharmedItemsOf(p)))
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 2),
                    child: PrescriptionStatusSummary(rows: n.pharmedItemsOf(p)),
                  ),
              ],
            ),
          ),
          _PharmedChip(inPharmed: pp != null, id: pp?.id, compact: true),
          IconButton(
            tooltip: s.common_itemsTooltip,
            onPressed: () => _showItems(h, p),
            icon: const Icon(Icons.list_alt, size: 18),
          ),
          IconButton(
            tooltip: pp != null ? s.clinical_inPharmedTooltip : s.clinical_transferPrescriptionTooltip,
            onPressed: busy || pp != null
                ? null
                : () => _afterTransfer(n.transferPrescription(h, p), s.clinical_prescriptionTransferredMessage(p.code ?? '')),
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
    final s = context.sim;
    final text = inPharmed ? (compact ? 'PharMed' : 'PharMed · Id ${id ?? '-'}') : s.clinical_notTransferredChip;
    return Tooltip(
      message: inPharmed ? s.clinical_pharmedRegisteredTooltip(id ?? '-') : s.clinical_notInPharmedTooltip,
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

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.text});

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
