import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/clinical_sources.dart';
import '../../core/format.dart';
import '../../core/providers.dart';
import '../../l10n/l10n.dart';
import 'admission_dialog.dart';
import 'clinical_section.dart' show EmptyState;
import 'prescription_items_dialog.dart';
import 'prescription_status.dart';

/// PharMed hastasının yatışları ve reçeteleri. Aktarılan kayıtların PharMed'e doğru
/// gittiğini görmek için; yatış burada da düzenlenebilir (servis / oda / yatak) ve
/// değişiklik simülatördeki karşılığına (TC + yatış kodu) yansıtılır.
class PharmedClinicalNotifier extends ChangeNotifier {
  PharmedClinicalNotifier({
    required this.patient,
    required PharmedClinicalRepository repository,
    required DemoMirrorService mirror,
    required this.names,
  }) : _repo = repository,
       _mirror = mirror;

  final Patient patient;
  final PharmedClinicalRepository _repo;
  final DemoMirrorService _mirror;
  final ReferenceNames names;

  /// Yatış kodu → simülatördeki karşılığı.
  Map<int, Hospitalization> _demoHosps = const {};

  bool _busy = false;
  bool get busy => _busy;

  /// PharMed yatışının simülatördeki karşılığı; yoksa null.
  Hospitalization? demoHospitalization(Hospitalization pharmed) => _demoHosps[pharmed.code];

  /// Simülatördeki karşılığın servis / oda / yatak / doktoru farklı mı?
  bool demoOutOfSync(Hospitalization pharmed) {
    final d = demoHospitalization(pharmed);
    return d != null && hospitalizationPlacementDiffers(d, pharmed);
  }

  /// PharMed yatışını simülatördeki karşılığına yazar, ardından yeniler.
  /// Hata mesajı ya da null.
  Future<String?> mirror(Hospitalization pharmed) async {
    if (_busy) return simL10n().clinical_otherOperationError;
    _busy = true;
    _notify();
    final r = await _mirror.syncHospitalization(patient, pharmed);
    if (_disposed) return null;
    _busy = false;
    _notify();
    await load();
    return r.when(ok: (_) => null, error: (e) => e.message);
  }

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

    var demoHosps = const <int, Hospitalization>{};
    if (tree.isNotEmpty) {
      final rm = await _mirror.hospitalizationsOf(patient);
      if (_disposed) return;
      rm.when(
        ok: (m) => demoHosps = m,
        error: (e) => _error ??= simL10n().pharmedEdit_mirrorCheckError(e.message),
      );
    }

    _tree = tree;
    _items = items;
    _demoHosps = demoHosps;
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
      mirror: ref.read(demoMirrorProvider),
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

  /// PharMed'de servis / oda / yatak değişikliği (manager'daki yatış düzenleme ile
  /// aynı servis); simülatörde karşılığı varsa oraya da yansıtılır.
  Future<void> _edit(Hospitalization ph) async {
    final s = context.sim;
    final mirrored = _n.demoHospitalization(ph) != null;
    final updated = await AdmissionDialog.show(
      context,
      widget.patient,
      hospitalization: ph,
      updater: ref.read(pharmedHospitalizationRepositoryProvider).updateHospitalization,
      info: mirrored ? s.pharmedEdit_infoMirrored : s.pharmedEdit_info,
    );
    if (updated == null || !mounted) return;
    final code = updated.code ?? '-';
    if (!mirrored) {
      _snack(context.sim.admissionEdit_syncedMessage(code));
      await _n.load();
      return;
    }
    final err = await _n.mirror(updated);
    if (!mounted) return;
    if (err == null) {
      _snack(context.sim.pharmedEdit_mirroredMessage(code));
    } else {
      _snack(context.sim.pharmedEdit_mirrorFailedError(code, err), error: true);
    }
  }

  Future<void> _mirror(Hospitalization ph) async {
    final err = await _n.mirror(ph);
    if (!mounted) return;
    if (err == null) {
      _snack(context.sim.pharmedEdit_mirrorSuccess(ph.code ?? '-'));
    } else {
      _snack(context.sim.pharmedEdit_mirrorFailedError(ph.code ?? '-', err), error: true);
    }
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
                  onPressed: n.loading || n.busy ? null : n.load,
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            if (n.loading || n.busy) const LinearProgressIndicator(minHeight: 2) else const SizedBox(height: 2),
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
            if (n.demoOutOfSync(h))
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
                    Expanded(child: Text(s.pharmedEdit_outOfSyncWarning, style: theme.textTheme.bodySmall)),
                    TextButton(
                      onPressed: n.busy || n.loading ? null : () => _mirror(h),
                      child: Text(s.pharmedEdit_mirrorButton),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            if (prescriptions.isEmpty)
              Text(s.common_noPrescriptions, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline)),
            for (final p in prescriptions) _prescriptionRow(context, p),
            // Taburcu yatış düzenlenmez.
            if (!discharged)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: n.busy || n.loading ? null : () => _edit(h),
                  icon: const Icon(Icons.swap_horiz, size: 18),
                  label: Text(s.admissionEdit_button),
                ),
              ),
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
