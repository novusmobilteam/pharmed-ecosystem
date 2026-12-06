import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/clinical_sources.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import '../../l10n/l10n.dart';
import 'clinical_section.dart' show EmptyState;
import 'prescription_items_dialog.dart';
import 'prescription_status.dart';

/// PharMed hastasının yatışları ve reçeteleri (salt okunur). Aktarılan
/// kayıtların PharMed'e doğru gittiğini görmek için.
class PharmedClinicalNotifier extends ChangeNotifier {
  PharmedClinicalNotifier({required this.patient, required PharmedClinicalRepository repository, required this.names})
    : _repo = repository;

  final Patient patient;
  final PharmedClinicalRepository _repo;
  final ReferenceNames names;

  Map<Hospitalization, List<Prescription>> _tree = const {};
  Map<Hospitalization, List<Prescription>> get tree => _tree;

  /// prescriptionId → kalem satırları (hastanın tüm kalemleri tek istekte).
  Map<int, List<PrescriptionItem>> _items = const {};

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  bool _disposed = false;

  Future<void> load() async {
    _loading = true;
    _error = null;
    _notify();

    await names.ensureLoaded();
    if (_disposed) return;

    final rh = await _repo.hospitalizationsOf(patient);
    if (_disposed) return;
    final hosps = rh.when(
      ok: (l) => l,
      error: (e) {
        _error = simL10n().common_hospitalizationsLoadError(e.message);
        return <Hospitalization>[];
      },
    )..sort((a, b) => (b.admissionDate ?? DateTime(0)).compareTo(a.admissionDate ?? DateTime(0)));

    final tree = <Hospitalization, List<Prescription>>{};
    for (final h in hosps) {
      final rp = await _repo.prescriptionsOf(h);
      if (_disposed) return;
      tree[h] = rp.when(
        ok: (l) => [...l]..sort((a, b) => (b.prescriptionDate ?? DateTime(0)).compareTo(a.prescriptionDate ?? DateTime(0))),
        error: (e) {
          _error ??= simL10n().common_prescriptionsLoadError(e.message);
          return const <Prescription>[];
        },
      );
    }

    final items = <int, List<PrescriptionItem>>{};
    if (tree.values.any((l) => l.isNotEmpty)) {
      final ri = await _repo.itemsOf(patient);
      if (_disposed) return;
      ri.when(
        ok: (rows) {
          for (final r in rows) {
            final id = r.prescriptionId;
            if (id != null) items.putIfAbsent(id, () => []).add(r);
          }
        },
        error: (e) => _error ??= simL10n().common_prescriptionItemsLoadError(e.message),
      );
    }

    _tree = tree;
    _items = items;
    _loading = false;
    _notify();
  }

  List<PrescriptionItem> itemsOf(Prescription p) => _items[p.id] ?? const [];

  String placeOf(Hospitalization h) => names.placeOf(h);

  String doctorOf(Hospitalization h) => names.doctor(h.doctor);

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class PharmedClinicalView extends ConsumerStatefulWidget {
  const PharmedClinicalView({super.key, required this.patient});

  final Patient patient;

  @override
  ConsumerState<PharmedClinicalView> createState() => _PharmedClinicalViewState();
}

class _PharmedClinicalViewState extends ConsumerState<PharmedClinicalView> {
  late PharmedClinicalNotifier _n;

  @override
  void initState() {
    super.initState();
    _n = _create();
  }

  @override
  void didUpdateWidget(PharmedClinicalView old) {
    super.didUpdateWidget(old);
    if (old.patient.id != widget.patient.id) {
      _n.dispose();
      _n = _create();
    }
  }

  PharmedClinicalNotifier _create() {
    final n = PharmedClinicalNotifier(
      patient: widget.patient,
      repository: ref.read(pharmedClinicalRepositoryProvider),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: _n,
      builder: (context, _) {
        final n = _n;
        final s = context.sim;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.pharmedClinical_readOnlyLabel,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                  ),
                ),
                IconButton(
                  tooltip: s.common_refreshTooltip,
                  onPressed: n.loading ? null : n.load,
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            if (n.loading) const LinearProgressIndicator(minHeight: 2) else const SizedBox(height: 2),
            if (n.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(n.error!, style: TextStyle(color: theme.colorScheme.error, fontSize: 12)),
              ),
            const SizedBox(height: 12),
            if (!n.loading && n.tree.isEmpty)
              EmptyState(icon: Icons.local_hotel_outlined, text: s.pharmedClinical_emptyText),
            for (final e in n.tree.entries) _hospitalizationCard(context, e.key, e.value),
          ],
        );
      },
    );
  }

  Widget _hospitalizationCard(BuildContext context, Hospitalization h, List<Prescription> prescriptions) {
    final theme = Theme.of(context);
    final n = _n;
    final discharged = h.exitDate != null;
    final s = context.sim;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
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
                        '${formatDateTime(h.admissionDate)} · ${n.doctorOf(h)}'
                        '${discharged ? ' · ${s.pharmedClinical_dischargedLabel(formatDateTime(h.exitDate))}' : ''}',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                      ),
                    ],
                  ),
                ),
                _Badge(text: 'PharMed Id ${h.id ?? '-'}', color: discharged ? theme.colorScheme.outline : Colors.green.shade700),
              ],
            ),
            const SizedBox(height: 10),
            if (prescriptions.isEmpty)
              Text(s.common_noPrescriptions, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
            for (final p in prescriptions) _prescriptionRow(context, p),
          ],
        ),
      ),
    );
  }

  Widget _prescriptionRow(BuildContext context, Prescription p) {
    final theme = Theme.of(context);
    final rows = _n.itemsOf(p);
    final lines = groupPrescriptionItems(rows);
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
                  '${s.common_prescriptionTitle(p.code ?? '-')} · ${formatDateTime(p.prescriptionDate)} · '
                  '${s.pharmedClinical_itemCount(lines.length)}',
                  style: theme.textTheme.bodySmall,
                ),
                if (hasPrescriptionStatus(rows))
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 2),
                    child: PrescriptionStatusSummary(rows: rows),
                  ),
              ],
            ),
          ),
          _Badge(text: 'Id ${p.id ?? '-'}', color: theme.colorScheme.outline),
          IconButton(
            tooltip: s.common_itemsTooltip,
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => PrescriptionItemsDialog(
                title: s.pharmedClinical_itemsDialogTitle(p.code ?? '-'),
                load: () async => Result.ok(rows),
              ),
            ),
            icon: const Icon(Icons.list_alt, size: 18),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(border: Border.all(color: color), borderRadius: BorderRadius.circular(12)),
    child: Text(text, style: TextStyle(color: color, fontSize: 11)),
  );
}
