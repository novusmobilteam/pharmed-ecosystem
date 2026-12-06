import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';

import '../../core/format.dart';
import '../../l10n/l10n.dart';

/// Seçili hastanın kaydı: başlık (ad, TC, durum) + "Bilgiler" sekmesi; [clinical]
/// verilirse ikinci sekme olarak "Yatışlar ve reçeteler" eklenir.
class PatientDetailPanel extends StatelessWidget {
  const PatientDetailPanel({
    super.key,
    required this.patient,
    required this.idLabel,
    this.loading = false,
    this.error,
    this.status,
    this.actions = const [],
    this.clinical,
  });

  final Patient? patient;
  final String idLabel;
  final bool loading;
  final String? error;

  /// Başlığın altında gösterilen durum satırı (ör. PharMed durumu).
  final Widget? status;

  /// Bilgiler sekmesinin altındaki eylem düğmeleri.
  final List<Widget> actions;

  /// Yatışlar ve reçeteler sekmesi.
  final Widget? clinical;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = patient;

    if (p == null) {
      return ColoredBox(
        color: theme.colorScheme.surfaceContainerLowest,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.person_search_outlined, size: 40, color: theme.colorScheme.outline),
              const SizedBox(height: 8),
              Text(
                context.sim.patientDetail_emptyHint,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
              ),
            ],
          ),
        ),
      );
    }

    final header = _Header(patient: p, loading: loading, error: error, status: status);
    final info = _InfoTab(patient: p, idLabel: idLabel, actions: actions);

    if (clinical == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, const Divider(height: 1), Expanded(child: info)],
      );
    }

    return DefaultTabController(
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          TabBar(
            tabs: [
              Tab(icon: const Icon(Icons.badge_outlined, size: 18), text: context.sim.patientDetail_infoTab),
              Tab(icon: const Icon(Icons.receipt_long_outlined, size: 18), text: context.sim.patientDetail_clinicalTab),
            ],
          ),
          Expanded(child: TabBarView(children: [info, clinical!])),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.patient, required this.loading, required this.error, required this.status});

  final Patient patient;
  final bool loading;
  final String? error;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = patient;
    return Container(
      color: theme.colorScheme.surfaceContainerLowest,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: theme.colorScheme.primaryContainer,
                foregroundColor: theme.colorScheme.onPrimaryContainer,
                child: Text(p.initials),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.fullName, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      context.sim.patientDetail_subtitle(orDash(p.tcNo), orDash(p.protocolNo)),
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (status != null) ...[const SizedBox(height: 12), status!],
          const SizedBox(height: 8),
          if (loading) const LinearProgressIndicator(minHeight: 2) else const SizedBox(height: 2),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(context.sim.patientDetail_loadError(error!), style: TextStyle(color: theme.colorScheme.error)),
            ),
        ],
      ),
    );
  }
}

class _InfoTab extends StatelessWidget {
  const _InfoTab({required this.patient, required this.idLabel, required this.actions});

  final Patient patient;
  final String idLabel;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = patient;
    final s = context.sim;
    final fields = <(String, String)>[
      (s.patient_birthDateLabel, formatDate(p.birthDate)),
      (s.patient_genderLabel, genderLabel(s, p.gender)),
      (s.patient_weightLabel, p.weight == null ? '-' : '${p.weight} kg'),
      (s.patient_phoneLabel, orDash(p.phone)),
      (s.patient_motherNameLabel, orDash(p.motherName)),
      (s.patient_fatherNameLabel, orDash(p.fatherName)),
      (idLabel, orDash(p.id)),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(
              builder: (context, c) {
                final w = (c.maxWidth - 16) / 2;
                return Wrap(
                  spacing: 16,
                  runSpacing: 14,
                  children: [
                    for (final (label, value) in fields) SizedBox(width: w, child: _Field(label: label, value: value)),
                    SizedBox(width: c.maxWidth, child: _Field(label: s.patient_addressLabel, value: orDash(p.address))),
                    SizedBox(width: c.maxWidth, child: _Field(label: s.common_descriptionLabel, value: orDash(p.description))),
                  ],
                );
              },
            ),
          ),
        ),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline)),
        const SizedBox(height: 2),
        SelectableText(value, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}
