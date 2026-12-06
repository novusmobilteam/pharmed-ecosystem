import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../l10n/l10n.dart';
import 'patients_notifier.dart';

/// Arama + sayfalı hasta tablosu + sağda detay paneli. Sekmeler araç çubuğu
/// düğmelerini ([actions]) ve detay panelini ([detail]) kendisi verir.
class PatientBrowser extends StatefulWidget {
  const PatientBrowser({
    super.key,
    required this.notifier,
    required this.detail,
    this.actions = const [],
    this.statusLabel,
    this.searchHint,
    this.detailWidth = 380,
  });

  final PatientsNotifier notifier;
  final Widget detail;
  final List<Widget> actions;

  /// Satırın son sütununda gösterilecek etiket (ör. "Aktarıldı"); null → boş.
  final String? Function(PatientsNotifier n, int index)? statusLabel;
  /// null → varsayılan "hasta adına göre ara" ipucu.
  final String? searchHint;
  final double detailWidth;

  @override
  State<PatientBrowser> createState() => _PatientBrowserState();
}

class _PatientBrowserState extends State<PatientBrowser> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchCtrl.text = widget.notifier.search;
    // İlk yükleme bir sonraki kareye ertelenir: load() ilk await'ten önce
    // notifyListeners() çağırır; build/initState sırasında ChangeNotifierProvider
    // güncellenirse Riverpod "modify a provider while the widget tree was building"
    // assertion'ı atar (sekme geçişinde TabBarView yeni sekmeyi kurarken).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(widget.notifier.ensureLoaded());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => widget.notifier.setSearch(v));
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.notifier;
    return Row(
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
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: widget.searchHint ?? context.sim.patientBrowser_searchHint,
                          border: const OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(tooltip: context.sim.common_refreshTooltip, onPressed: n.loading ? null : n.load, icon: const Icon(Icons.refresh)),
                    for (final a in widget.actions) ...[const SizedBox(width: 4), a],
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(child: _PatientTable(notifier: n, statusLabel: widget.statusLabel)),
                const SizedBox(height: 8),
                _Pager(notifier: n),
              ],
            ),
          ),
        ),
        const VerticalDivider(width: 1),
        SizedBox(width: widget.detailWidth, child: widget.detail),
      ],
    );
  }
}

class _PatientTable extends StatelessWidget {
  const _PatientTable({required this.notifier, required this.statusLabel});

  final PatientsNotifier notifier;
  final String? Function(PatientsNotifier n, int index)? statusLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final n = notifier;
    final s = context.sim;

    if (n.error != null && n.patients.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: theme.colorScheme.error, size: 32),
            const SizedBox(height: 8),
            Text(n.error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: n.load, child: Text(s.common_retryButton)),
          ],
        ),
      );
    }
    if (n.patients.isEmpty) {
      return Center(
        child: n.loading
            ? const CircularProgressIndicator()
            : Text(n.search.isEmpty ? s.patientBrowser_noPatients : s.patientBrowser_noResults(n.search)),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (n.loading) const LinearProgressIndicator(minHeight: 2) else const SizedBox(height: 2),
          ColoredBox(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            child: _Row(
              header: true,
              cells: [
                s.patientBrowser_nameColumn,
                s.patientBrowser_tcNoColumn,
                s.patientBrowser_protocolNoColumn,
                s.patientBrowser_birthDateColumn,
                s.patientBrowser_genderColumn,
                '',
              ],
            ),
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
                  color: selected ? theme.colorScheme.primary.withValues(alpha: 0.10) : Colors.transparent,
                  shape: Border(
                    left: BorderSide(color: selected ? theme.colorScheme.primary : Colors.transparent, width: 3),
                  ),
                  child: InkWell(
                    onTap: () => n.select(p),
                    child: _Row(
                      cells: [
                        p.fullName,
                        orDash(p.tcNo),
                        orDash(p.protocolNo),
                        formatDate(p.birthDate),
                        genderLabel(s, p.gender),
                        statusLabel?.call(n, i) ?? '',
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
    final s = context.sim;
    return Row(
      children: [
        Text(s.patientBrowser_totalCount(n.totalCount), style: Theme.of(context).textTheme.bodySmall),
        const Spacer(),
        IconButton(
          tooltip: s.patientBrowser_prevPageTooltip,
          onPressed: n.hasPrev && !n.loading ? n.prevPage : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Text('${n.page + 1} / ${n.pageCount}'),
        IconButton(
          tooltip: s.patientBrowser_nextPageTooltip,
          onPressed: n.hasNext && !n.loading ? n.nextPage : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
