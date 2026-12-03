import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/env.dart';
import '../../core/providers.dart';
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

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(appDisplayName),
          actions: [
            Center(child: Text('${user?.fullName ?? ''} · ${AppEnv.instance.flavor}', style: theme.textTheme.bodyMedium)),
            const SizedBox(width: 8),
            IconButton(tooltip: 'Çıkış', icon: const Icon(Icons.logout), onPressed: () => signOut(ref)),
            const SizedBox(width: 8),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(icon: Icon(Icons.folder_shared_outlined), text: 'Kayıtlar'),
              Tab(icon: Icon(Icons.medication_outlined), text: 'PharMed hastaları'),
            ],
          ),
        ),
        body: const TabBarView(physics: NeverScrollableScrollPhysics(), children: [_RecordsTab(), _PharmedTab()]),
      ),
    );
  }
}

/// Kayıtlar: `/DemoPatient` listesi, detayı, yeni kayıt ve PharMed'e aktarım.
class _RecordsTab extends ConsumerWidget {
  const _RecordsTab();

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final created = await CreatePatientDialog.show(context, save: ref.read(demoPatientRepositoryProvider).create);
    if (created == null || !context.mounted) return;
    await ref.read(recordsNotifierProvider).onCreated(created);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${created.fullName} kaydedildi.')));
  }

  Future<void> _transfer(BuildContext context, WidgetRef ref, Patient p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('PharMed\'e aktar'),
        content: Text('${p.fullName} (TC ${p.tcNo ?? '-'}) PharMed\'de yeni hasta olarak oluşturulacak.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Aktar')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final res = await ref.read(pharmedPatientSourceProvider).transfer(p);
    if (!context.mounted) return;
    res.when(
      ok: (_) {
        ref.read(recordsNotifierProvider).markTransferred(p);
        // PharMed sekmesi açıldığında yeni hastayı göstersin.
        ref.read(pharmedPatientsNotifierProvider).load();
        messenger.showSnackBar(SnackBar(content: Text('${p.fullName} PharMed\'e aktarıldı.')));
      },
      error: (e) => messenger.showSnackBar(
        SnackBar(content: Text('Aktarılamadı: ${e.message}'), backgroundColor: Theme.of(context).colorScheme.error),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(recordsNotifierProvider);
    final p = n.selected;
    final transferred = p != null && n.isTransferred(p);

    return PatientBrowser(
      notifier: n,
      statusLabel: (n, i) => n.isTransferred(n.patients[i]) ? 'Aktarıldı' : null,
      actions: [
        FilledButton.icon(
          onPressed: () => _create(context, ref),
          icon: const Icon(Icons.person_add_alt_1),
          label: const Text('Yeni kayıt'),
        ),
      ],
      detail: PatientDetailPanel(
        patient: p,
        idLabel: 'Kayıt Id',
        loading: n.loadingDetail,
        error: n.detailError,
        footer: [
          if (transferred)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Bu oturumda PharMed\'e aktarıldı. Tekrar aktarılırsa PharMed\'de yeni bir hasta oluşur.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          FilledButton.icon(
            onPressed: p == null || n.loadingDetail ? null : () => _transfer(context, ref, p),
            icon: const Icon(Icons.send_outlined),
            label: const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Text('PharMed\'e aktar')),
          ),
        ],
      ),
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
      detail: PatientDetailPanel(patient: n.selected, idLabel: 'PharMed Hasta Id'),
    );
  }
}
