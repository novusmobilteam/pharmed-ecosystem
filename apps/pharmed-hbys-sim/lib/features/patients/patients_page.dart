import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/env.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import '../admission/send_to_pharmed_dialog.dart';
import 'create_patient_dialog.dart';
import 'patient_detail_panel.dart';
import 'patients_notifier.dart';

/// Ana ekran: solda HBYS hasta listesi, sağda seçili hastanın detayı.
class PatientsPage extends ConsumerStatefulWidget {
  const PatientsPage({super.key});

  @override
  ConsumerState<PatientsPage> createState() => _PatientsPageState();
}

class _PatientsPageState extends ConsumerState<PatientsPage> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => ref.read(patientsNotifierProvider).setSearch(v));
  }

  Future<void> _createPatient() async {
    final created = await CreatePatientDialog.show(context);
    if (created == null || !mounted) return;
    await ref.read(patientsNotifierProvider).onCreated(created);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${created.fullName} oluşturuldu.')));
  }

  Future<void> _sendToPharmed(Patient patient) async {
    final hosp = await SendToPharmedDialog.show(context, patient);
    if (hosp == null || !mounted) return;
    ref.read(patientsNotifierProvider).markSent(patient);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${patient.fullName} PharMed\'e gönderildi (yatış kodu ${hosp.code ?? '-'}).')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionProvider);
    final n = ref.watch(patientsNotifierProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('HBYS Simülatörü'),
        actions: [
          Center(
            child: Text(
              '${user?.fullName ?? ''} · ${AppEnv.instance.flavor}',
              style: theme.textTheme.bodyMedium,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(tooltip: 'Çıkış', icon: const Icon(Icons.logout), onPressed: () => signOut(ref)),
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: _onSearchChanged,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.search),
                            hintText: 'Hasta adına göre ara',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        tooltip: 'Yenile',
                        onPressed: n.loading ? null : n.load,
                        icon: const Icon(Icons.refresh),
                      ),
                      const SizedBox(width: 4),
                      FilledButton.icon(
                        onPressed: _createPatient,
                        icon: const Icon(Icons.person_add_alt_1),
                        label: const Text('Yeni hasta'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(child: _PatientTable(notifier: n)),
                  const SizedBox(height: 8),
                  _Pager(notifier: n),
                ],
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          SizedBox(
            width: 380,
            child: PatientDetailPanel(
              patient: n.selected,
              sent: n.selected != null && n.isSent(n.selected!),
              onSend: n.selected == null ? null : () => _sendToPharmed(n.selected!),
            ),
          ),
        ],
      ),
    );
  }
}

class _PatientTable extends StatelessWidget {
  const _PatientTable({required this.notifier});

  final PatientsNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final n = notifier;

    if (n.error != null && n.patients.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: theme.colorScheme.error, size: 32),
            const SizedBox(height: 8),
            Text(n.error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: n.load, child: const Text('Tekrar dene')),
          ],
        ),
      );
    }
    if (n.patients.isEmpty) {
      return Center(
        child: n.loading
            ? const CircularProgressIndicator()
            : Text(n.search.isEmpty ? 'Hasta yok.' : '"${n.search}" için hasta bulunamadı.'),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (n.loading) const LinearProgressIndicator(minHeight: 2) else const SizedBox(height: 2),
          const _Row(
            header: true,
            cells: ['Ad Soyad', 'TC Kimlik No', 'Protokol No', 'Doğum Tarihi', 'Cinsiyet', ''],
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              itemCount: n.patients.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final p = n.patients[i];
                final selected = n.selected?.id == p.id;
                return Material(
                  color: selected ? theme.colorScheme.primary.withValues(alpha: 0.08) : Colors.transparent,
                  child: InkWell(
                    onTap: () => n.select(p),
                    child: _Row(
                      cells: [
                        p.fullName,
                        orDash(p.tcNo),
                        orDash(p.protocolNo),
                        formatDate(p.birthDate),
                        genderLabel(p.gender),
                        n.isSent(p) ? 'Gönderildi' : '',
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.cells, this.header = false});

  final List<String> cells;
  final bool header;

  static const _flex = [3, 2, 2, 2, 2, 2];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = header
        ? theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)
        : theme.textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(
              flex: _flex[i],
              child: i == cells.length - 1 && !header && cells[i].isNotEmpty
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: Chip(
                        label: Text(cells[i]),
                        visualDensity: VisualDensity.compact,
                        avatar: const Icon(Icons.check, size: 16),
                      ),
                    )
                  : Text(cells[i], style: style, overflow: TextOverflow.ellipsis),
            ),
        ],
      ),
    );
  }
}

class _Pager extends StatelessWidget {
  const _Pager({required this.notifier});

  final PatientsNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final n = notifier;
    return Row(
      children: [
        Text('Toplam ${n.totalCount} hasta', style: Theme.of(context).textTheme.bodySmall),
        const Spacer(),
        IconButton(
          tooltip: 'Önceki sayfa',
          onPressed: n.hasPrev && !n.loading ? n.prevPage : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Text('${n.page + 1} / ${n.pageCount}'),
        IconButton(
          tooltip: 'Sonraki sayfa',
          onPressed: n.hasNext && !n.loading ? n.nextPage : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
