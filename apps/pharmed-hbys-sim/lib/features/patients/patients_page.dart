import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/env.dart';
import '../../core/language.dart';
import '../../core/providers.dart';
import '../../l10n/l10n.dart';
import '../clinical/clinical_section.dart';
import '../clinical/pharmed_clinical_view.dart';
import 'create_patient_dialog.dart';
import 'patient_browser.dart';
import 'patient_detail_panel.dart';
import 'patients_notifier.dart';

/// Ana ekran: "Kayıtlar" (DemoPatient) ve "PharMed hastaları" sekmeleri.
class PatientsPage extends ConsumerWidget {
  const PatientsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionProvider);
    final theme = Theme.of(context);
    final s = context.sim;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.app_displayName),
          actions: [
            Center(child: Text('${user?.fullName ?? ''} · ${AppEnv.instance.flavor}', style: theme.textTheme.bodyMedium)),
            const SizedBox(width: 8),
            const LanguageMenuButton(),
            IconButton(tooltip: s.patients_logoutTooltip, icon: const Icon(Icons.logout), onPressed: () => signOut(ref)),
            const SizedBox(width: 8),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(icon: const Icon(Icons.folder_shared_outlined), text: s.patients_recordsTab),
              Tab(icon: const Icon(Icons.medication_outlined), text: s.patients_pharmedTab),
            ],
          ),
        ),
        body: const TabBarView(physics: NeverScrollableScrollPhysics(), children: [_RecordsTab(), _PharmedTab()]),
      ),
    );
  }
}

/// Kayıtlar: `/DemoPatient` listesi, detayı, yeni kayıt / düzenleme / silme,
/// TC'ye göre PharMed kontrolü ve PharMed'e aktarım.
class _RecordsTab extends ConsumerWidget {
  const _RecordsTab();

  void _snack(BuildContext context, String text, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), backgroundColor: error ? Theme.of(context).colorScheme.error : null),
    );
  }

  Future<bool> _confirm(BuildContext context, String title, String body, String action, {bool danger = false}) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ctx.sim.common_cancelButton)),
          FilledButton(
            style: danger ? FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error) : null,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final created = await CreatePatientDialog.show(context, save: ref.read(demoPatientRepositoryProvider).create);
    if (created == null || !context.mounted) return;
    await ref.read(recordsNotifierProvider).onSaved(created);
    if (context.mounted) _snack(context, context.sim.patients_savedMessage(created.fullName));
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, Patient p) async {
    final saved = await CreatePatientDialog.show(
      context,
      initial: p,
      save: ref.read(demoPatientRepositoryProvider).update,
    );
    if (saved == null || !context.mounted) return;
    await ref.read(recordsNotifierProvider).onSaved(saved);
    if (context.mounted) _snack(context, context.sim.patients_updatedMessage(saved.fullName));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Patient p) async {
    final s = context.sim;
    final ok = await _confirm(
      context,
      s.patients_deleteDialogTitle,
      s.patients_deleteDialogBody(p.fullName, p.tcNo ?? '-'),
      s.patients_deleteButton,
      danger: true,
    );
    if (!ok || !context.mounted) return;
    final res = await ref.read(demoPatientRepositoryProvider).delete(p);
    if (!context.mounted) return;
    await res.when(
      ok: (_) async {
        await ref.read(recordsNotifierProvider).onDeleted();
        if (context.mounted) _snack(context, context.sim.patients_deletedMessage(p.fullName));
      },
      error: (e) async => _snack(context, context.sim.patients_deleteFailedError(e.message), error: true),
    );
  }

  Future<void> _transfer(BuildContext context, WidgetRef ref, Patient p) async {
    final s = context.sim;
    final ok = await _confirm(
      context,
      s.patients_transferButton,
      s.patients_transferDialogBody(p.fullName, p.tcNo ?? '-'),
      s.patients_transferConfirmButton,
    );
    if (!ok || !context.mounted) return;

    // transfer() aktarmadan hemen önce TC'yi PharMed'de tekrar arar.
    final res = await ref.read(pharmedPatientSourceProvider).transfer(p);
    if (!context.mounted) return;
    final n = ref.read(recordsNotifierProvider);
    res.when(
      ok: (_) {
        // PharMed sekmesi açıldığında yeni hastayı göstersin.
        ref.read(pharmedPatientsNotifierProvider).load();
        _snack(context, context.sim.patients_transferredMessage(p.fullName));
      },
      error: (e) => _snack(context, context.sim.common_transferFailedError(e.message), error: true),
    );
    await n.checkPharmed();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(recordsNotifierProvider);
    final p = n.selected;
    final busy = n.loadingDetail || n.checkingPharmed;
    final hasTc = (p?.tcNo?.trim() ?? '').isNotEmpty;
    final canTransfer = p != null && !busy && hasTc && n.inPharmed == false;
    final s = context.sim;

    return PatientBrowser(
      notifier: n,
      detailWidth: 520,
      actions: [
        FilledButton.icon(
          onPressed: () => _create(context, ref),
          icon: const Icon(Icons.person_add_alt_1),
          label: Text(s.patients_newRecordButton),
        ),
      ],
      detail: PatientDetailPanel(
        patient: p,
        idLabel: s.patients_recordIdLabel,
        loading: n.loadingDetail,
        error: n.detailError,
        status: p == null ? null : _PharmedStatus(notifier: n, hasTc: hasTc),
        actions: p == null
            ? const []
            : [
                FilledButton.icon(
                  onPressed: canTransfer ? () => _transfer(context, ref, p) : null,
                  icon: const Icon(Icons.send_outlined, size: 18),
                  label: Text(s.patients_transferButton),
                ),
                OutlinedButton.icon(
                  onPressed: n.loadingDetail ? null : () => _edit(context, ref, p),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(s.patients_editButton),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Theme.of(context).colorScheme.onError,
                  ),
                  onPressed: n.loadingDetail ? null : () => _delete(context, ref, p),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(s.patients_deleteButton),
                ),
              ],
        clinical: p == null
            ? null
            : ClinicalSection(
                key: ValueKey('clinical_${p.id}'),
                patient: p,
                onTransferred: () {
                  n.checkPharmed();
                  ref.read(pharmedPatientsNotifierProvider).load();
                },
              ),
      ),
    );
  }
}

/// Seçili kaydın TC'siyle PharMed'deki durumu.
class _PharmedStatus extends StatelessWidget {
  const _PharmedStatus({required this.notifier, required this.hasTc});

  final PatientsNotifier notifier;
  final bool hasTc;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final n = notifier;
    final s = context.sim;

    final (IconData icon, Color color, String text) = switch (n) {
      _ when !hasTc => (Icons.info_outline, theme.colorScheme.outline, s.patients_status_noTcNo),
      _ when n.checkingPharmed => (Icons.hourglass_top, theme.colorScheme.outline, s.patients_status_checking),
      _ when n.pharmedCheckError != null => (
        Icons.error_outline,
        theme.colorScheme.error,
        s.common_pharmedCheckFailedError(n.pharmedCheckError!),
      ),
      _ when n.inPharmed == true => (
        Icons.check_circle_outline,
        Colors.green.shade700,
        s.patients_status_inPharmed(n.pharmedMatches!.map((m) => '${m.fullName} (Id ${m.id ?? '-'})').join(', ')),
      ),
      _ when n.inPharmed == false => (Icons.radio_button_unchecked, theme.colorScheme.outline, s.patients_status_notInPharmed),
      _ => (Icons.help_outline, theme.colorScheme.outline, ''),
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: theme.textTheme.bodySmall?.copyWith(color: color))),
        if (n.pharmedCheckError != null)
          TextButton(onPressed: n.checkPharmed, child: Text(s.common_retryButton)),
      ],
    );
  }
}

/// PharMed hastaları: `/Patient`, salt okunur (aktarımı doğrulamak için).
class _PharmedTab extends ConsumerWidget {
  const _PharmedTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(pharmedPatientsNotifierProvider);
    return PatientBrowser(
      notifier: n,
      detailWidth: 520,
      detail: PatientDetailPanel(
        patient: n.selected,
        idLabel: context.sim.patients_pharmedIdLabel,
        clinical: n.selected == null
            ? null
            : PharmedClinicalView(key: ValueKey('pharmed_clinical_${n.selected!.id}'), patient: n.selected!),
      ),
    );
  }
}
