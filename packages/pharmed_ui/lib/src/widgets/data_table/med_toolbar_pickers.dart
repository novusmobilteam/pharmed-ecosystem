import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

// ─────────────────────────────────────────────────────────────────
// Araç çubuğu seçicileri (manager rapor şablonu)
// [SWREQ-UI-TABLE-002]
//
// Claude Design "Manager raporları · şablon": tarih aralığı seçici tüm
// raporlarda aynı bileşen, hızlı seçeneklerle (Bugün, Son 7 gün, Bu ay,
// Geçen ay, Özel aralık). İstasyon gibi tekli seçimler aynı düğme
// görünümünde açılır listeyle.
//
// Sınıf: Class A (görsel)
// ─────────────────────────────────────────────────────────────────

enum MedDateRangePreset { today, last7Days, thisMonth, lastMonth }

/// Hazır aralığın tarihleri ([now] gününe göre; bitiş günün sonu).
DateTimeRange medPresetRange(MedDateRangePreset preset, DateTime now) {
  DateTime day(int y, int m, int d) => DateTime(y, m, d);
  DateTime end(DateTime d) => DateTime(d.year, d.month, d.day, 23, 59, 59, 999);
  return switch (preset) {
    MedDateRangePreset.today => DateTimeRange(start: day(now.year, now.month, now.day), end: end(now)),
    MedDateRangePreset.last7Days => DateTimeRange(start: day(now.year, now.month, now.day - 6), end: end(now)),
    MedDateRangePreset.thisMonth => DateTimeRange(start: day(now.year, now.month, 1), end: end(now)),
    MedDateRangePreset.lastMonth => DateTimeRange(
      start: day(now.year, now.month - 1, 1),
      end: end(day(now.year, now.month, 0)),
    ),
  };
}

/// Tarih aralığı düğmesi + hızlı seçenekler. "Özel aralık" takvimi açar.
class MedDateRangeField extends StatelessWidget {
  const MedDateRangeField({super.key, required this.value, required this.onChanged, this.now, this.showTitle = true});

  /// null → "Tüm tarihler".
  final DateTimeRange? value;
  final ValueChanged<DateTimeRange> onChanged;

  /// Hazır aralıkların bugünü (sunucu saati için). null → DateTime.now().
  final DateTime Function()? now;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Builder(
      builder: (btnCtx) => MedToolbarSelectButton(
        icon: PhosphorIcons.calendarBlank(),
        title: showTitle ? l10n.dateRange_title : null,
        value: value == null ? l10n.dateRange_all : medFormatDateRange(context, value!),
        onPressed: () async {
          final today = (now ?? DateTime.now)();
          final choice = await showMedPopover<Object>(
            btnCtx,
            anchor: medGlobalRect(btnCtx),
            width: 220,
            builder: (_) => _PresetList(
              items: [
                (MedDateRangePreset.today, l10n.dateRange_today),
                (MedDateRangePreset.last7Days, l10n.dateRange_last7Days),
                (MedDateRangePreset.thisMonth, l10n.dateRange_thisMonth),
                (MedDateRangePreset.lastMonth, l10n.dateRange_lastMonth),
              ],
              customLabel: l10n.dateRange_custom,
            ),
          );
          if (!btnCtx.mounted || choice == null) return;
          if (choice is MedDateRangePreset) {
            onChanged(medPresetRange(choice, today));
          } else {
            final picked = await showMedDateRangePicker(btnCtx, initial: value, lastDate: today);
            if (picked != null) {
              onChanged(
                DateTimeRange(
                  start: DateTime(picked.start.year, picked.start.month, picked.start.day),
                  end: DateTime(picked.end.year, picked.end.month, picked.end.day, 23, 59, 59, 999),
                ),
              );
            }
          }
        },
      ),
    );
  }
}

class _PresetList extends StatelessWidget {
  const _PresetList({required this.items, required this.customLabel});
  final List<(MedDateRangePreset, String)> items;
  final String customLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (preset, label) in items) _PopoverOption(label: label, onTap: () => Navigator.of(context).pop(preset)),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Divider(height: 1, thickness: 1, color: MedColors.border2),
          ),
          _PopoverOption(
            label: customLabel,
            icon: PhosphorIcons.calendar(),
            onTap: () => Navigator.of(context).pop('custom'),
          ),
        ],
      ),
    );
  }
}

/// Tekli seçim düğmesi: "İstasyon · Acil Servis" ve açılır liste (çoksa arama).
class MedToolbarSelect<T> extends StatelessWidget {
  const MedToolbarSelect({
    super.key,
    required this.title,
    required this.options,
    required this.labelOf,
    required this.onChanged,
    this.value,
    this.icon,
    this.placeholder,
  });

  final String title;
  final List<T> options;
  final String Function(T option) labelOf;
  final T? value;
  final ValueChanged<T> onChanged;
  final IconData? icon;

  /// Seçim yokken; null → "Seçin".
  final String? placeholder;

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (btnCtx) => MedToolbarSelectButton(
        icon: icon ?? PhosphorIcons.buildings(),
        title: title,
        value: value == null ? (placeholder ?? context.l10n.report_selectPlaceholder) : labelOf(value as T),
        onPressed: options.isEmpty
            ? null
            : () async {
                final picked = await showMedPopover<T>(
                  btnCtx,
                  anchor: medGlobalRect(btnCtx),
                  width: 260,
                  builder: (_) => _OptionList<T>(options: options, labelOf: labelOf, selected: value),
                );
                if (picked != null) onChanged(picked);
              },
      ),
    );
  }
}

class _OptionList<T> extends StatefulWidget {
  const _OptionList({required this.options, required this.labelOf, required this.selected});
  final List<T> options;
  final String Function(T) labelOf;
  final T? selected;

  @override
  State<_OptionList<T>> createState() => _OptionListState<T>();
}

class _OptionListState<T> extends State<_OptionList<T>> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final q = _q.trim().toLowerCase();
    final shown = q.isEmpty
        ? widget.options
        : widget.options.where((o) => widget.labelOf(o).toLowerCase().contains(q)).toList();
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.options.length > 8)
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 2, 2, 6),
              child: MedSearchField(width: double.infinity, onChanged: (v) => setState(() => _q = v)),
            ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: ListView(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [
                for (final o in shown)
                  _PopoverOption(
                    label: widget.labelOf(o),
                    selected: o == widget.selected,
                    onTap: () => Navigator.of(context).pop(o),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PopoverOption extends StatefulWidget {
  const _PopoverOption({required this.label, required this.onTap, this.icon, this.selected = false});
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool selected;

  @override
  State<_PopoverOption> createState() => _PopoverOptionState();
}

class _PopoverOptionState extends State<_PopoverOption> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: widget.selected ? MedColors.blueLight : (_hover ? MedColors.rowHover : Colors.transparent),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 15, color: MedColors.text3),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 13,
                    fontWeight: widget.selected ? FontWeight.w600 : FontWeight.w400,
                    color: widget.selected ? MedColors.blueText : MedColors.text,
                  ),
                ),
              ),
              if (widget.selected) const Icon(Icons.check_rounded, size: 15, color: MedColors.blueText),
            ],
          ),
        ),
      ),
    );
  }
}

/// Çoklu seçim düğmesi: "İstasyon · Tümü / Acil Servis / 3 seçili"; işaret
/// kutulu liste, Temizle / Uygula (sütun filtresiyle aynı panel).
class MedToolbarMultiSelect<T> extends StatelessWidget {
  const MedToolbarMultiSelect({
    super.key,
    required this.title,
    required this.options,
    required this.idOf,
    required this.labelOf,
    required this.selectedIds,
    required this.onChanged,
    this.icon,
  });

  final String title;
  final List<T> options;
  final Object Function(T option) idOf;
  final String Function(T option) labelOf;

  /// Boş küme → filtre yok ("Tümü").
  final Set<Object> selectedIds;
  final ValueChanged<Set<Object>> onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = options.where((o) => selectedIds.contains(idOf(o))).toList();
    final value = switch (selected.length) {
      0 => l10n.report_allOption,
      1 => labelOf(selected.single),
      final n => l10n.report_selectedCount('$n'),
    };
    return Builder(
      builder: (btnCtx) => MedToolbarSelectButton(
        icon: icon ?? PhosphorIcons.buildings(),
        title: title,
        value: value,
        onPressed: options.isEmpty
            ? null
            : () async {
                final result = await showMedColumnFilter(
                  btnCtx,
                  anchor: medGlobalRect(btnCtx),
                  title: title,
                  filter: MedColumnFilter(
                    options: [for (final o in options) MedColumnFilterOption(value: idOf(o), label: labelOf(o))],
                  ),
                  selected: selectedIds,
                );
                if (result != null) onChanged(result);
              },
      ),
    );
  }
}
