import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

// ─────────────────────────────────────────────────────────────────
// MedGridLayout — MedDataGrid sütun tercihi (genişlik, sıra, görünürlük)
// [SWREQ-UI-TABLE-005]
//
// Claude Design "Rapor – Manager tablo kiti" madde 4: başlık ayraçlarından
// sürüklenerek genişlik değişir; "Sütunlar" menüsünden gizle/göster ve
// sırala. Tercih kullanıcıya kaydedilir.
//
// Tablo yalnızca tercihi uygular ve değişikliği bildirir; saklama çağıranın
// işidir (toJson / fromJson ile kullanıcı ayarlarına yazılır).
// Sabit (pinned) sütunlar her zaman en solda kalır; sıralamaya katılmaz.
//
// Sınıf: Class A (görsel)
// ─────────────────────────────────────────────────────────────────

@immutable
class MedGridLayout {
  const MedGridLayout({this.order = const [], this.hidden = const {}, this.widths = const {}});

  /// Kullanıcının belirlediği sütun sırası (sütun kimlikleri). Listede olmayan
  /// sütunlar tanımdaki sıralarıyla sona eklenir.
  final List<String> order;

  /// Gizlenen sütun kimlikleri.
  final Set<String> hidden;

  /// Sürüklenerek verilmiş genişlikler (px).
  final Map<String, double> widths;

  static const MedGridLayout initial = MedGridLayout();

  bool get isDefault => order.isEmpty && hidden.isEmpty && widths.isEmpty;

  MedGridLayout copyWith({List<String>? order, Set<String>? hidden, Map<String, double>? widths}) =>
      MedGridLayout(order: order ?? this.order, hidden: hidden ?? this.hidden, widths: widths ?? this.widths);

  MedGridLayout withWidth(String columnId, double width) => copyWith(widths: {...widths, columnId: width});

  MedGridLayout toggledHidden(String columnId) {
    final next = {...hidden};
    if (!next.remove(columnId)) next.add(columnId);
    return copyWith(hidden: next);
  }

  /// Görünür sütunlar, uygulanacak sırada: önce sabitler, sonra diğerleri.
  List<MedColumn<T>> visibleColumns<T>(List<MedColumn<T>> columns) {
    return orderedColumns(columns).where((c) => !hidden.contains(c.id) || !c.hideable).toList();
  }

  /// Tüm sütunlar (gizliler dahil) uygulanacak sırada.
  List<MedColumn<T>> orderedColumns<T>(List<MedColumn<T>> columns) {
    final byId = {for (final c in columns) c.id: c};
    final ordered = <MedColumn<T>>[
      for (final id in order)
        if (byId[id] != null) byId[id]!,
      for (final c in columns)
        if (!order.contains(c.id)) c,
    ];
    return [...ordered.where((c) => c.pinned), ...ordered.where((c) => !c.pinned)];
  }

  Map<String, Object> toJson() => {
    'order': order,
    'hidden': hidden.toList()..sort(),
    'widths': widths,
  };

  String encode() => jsonEncode(toJson());

  factory MedGridLayout.fromJson(Map<String, dynamic> json) => MedGridLayout(
    order: [for (final e in (json['order'] as List? ?? const [])) e as String],
    hidden: {for (final e in (json['hidden'] as List? ?? const [])) e as String},
    widths: {
      for (final e in ((json['widths'] as Map?) ?? const {}).entries) e.key as String: (e.value as num).toDouble(),
    },
  );

  /// Bozuk ya da boş kayıtta varsayılan düzen.
  static MedGridLayout decode(String? source) {
    if (source == null || source.isEmpty) return initial;
    try {
      return MedGridLayout.fromJson(jsonDecode(source) as Map<String, dynamic>);
    } on Object {
      return initial;
    }
  }

  @override
  bool operator ==(Object other) => other is MedGridLayout && other.encode() == encode();

  @override
  int get hashCode => encode().hashCode;
}

/// Araç çubuğundaki "Sütunlar" düğmesi: gizle/göster, sırala, varsayılana dön.
class MedGridColumnsButton<T> extends StatelessWidget {
  const MedGridColumnsButton({super.key, required this.columns, required this.layout, required this.onChanged});

  final List<MedColumn<T>> columns;
  final MedGridLayout layout;
  final ValueChanged<MedGridLayout> onChanged;

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (btnCtx) => MedButton(
        label: context.l10n.table_columnsButton,
        variant: MedButtonVariant.ghost,
        size: MedButtonSize.sm,
        prefixIcon: Icon(PhosphorIcons.columns(), size: 15),
        onPressed: () => showMedPopover<void>(
          btnCtx,
          anchor: medGlobalRect(btnCtx),
          width: 260,
          builder: (_) => _ColumnsPanel<T>(columns: columns, initial: layout, onChanged: onChanged),
        ),
      ),
    );
  }
}

class _ColumnsPanel<T> extends StatefulWidget {
  const _ColumnsPanel({required this.columns, required this.initial, required this.onChanged});
  final List<MedColumn<T>> columns;
  final MedGridLayout initial;
  final ValueChanged<MedGridLayout> onChanged;

  @override
  State<_ColumnsPanel<T>> createState() => _ColumnsPanelState<T>();
}

class _ColumnsPanelState<T> extends State<_ColumnsPanel<T>> {
  late MedGridLayout _layout = widget.initial;

  void _set(MedGridLayout next) {
    setState(() => _layout = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final ordered = _layout.orderedColumns(widget.columns);
    final pinned = ordered.where((c) => c.pinned).toList();
    final movable = ordered.where((c) => !c.pinned).toList();
    final visibleCount = ordered.where((c) => !_layout.hidden.contains(c.id) || !c.hideable).length;

    Widget tile(MedColumn<T> c, {Widget? handle}) {
      final visible = !_layout.hidden.contains(c.id) || !c.hideable;
      // Son görünür sütun gizlenemez.
      final canToggle = c.hideable && !(visible && visibleCount == 1);
      return Container(
        key: ValueKey(c.id),
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            SizedBox(width: 18, child: handle),
            const SizedBox(width: 6),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: canToggle ? () => _set(_layout.toggledHidden(c.id)) : null,
              child: Opacity(opacity: canToggle ? 1 : 0.5, child: MedGridCheckbox(checked: visible)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                c.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text),
              ),
            ),
            if (c.pinned)
              Tooltip(
                message: context.l10n.table_pinnedColumn,
                child: Icon(PhosphorIcons.pushPin(PhosphorIconsStyle.fill), size: 13, color: MedColors.text4),
              ),
          ],
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            context.l10n.table_columnsButton,
            style: const TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: MedColors.text3,
            ),
          ),
        ),
        for (final c in pinned) tile(c),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: ReorderableListView(
            shrinkWrap: true,
            buildDefaultDragHandles: false,
            padding: EdgeInsets.zero,
            onReorder: (oldIndex, newIndex) {
              final ids = movable.map((c) => c.id).toList();
              if (newIndex > oldIndex) newIndex -= 1;
              ids.insert(newIndex, ids.removeAt(oldIndex));
              _set(_layout.copyWith(order: [...pinned.map((c) => c.id), ...ids]));
            },
            children: [
              for (var i = 0; i < movable.length; i++)
                tile(
                  movable[i],
                  handle: ReorderableDragStartListener(
                    index: i,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.grab,
                      child: Icon(PhosphorIcons.dotsSixVertical(), size: 15, color: MedColors.text4),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: MedColors.border2))),
          child: Row(
            children: [
              MedButton(
                label: context.l10n.table_resetColumns,
                variant: MedButtonVariant.text,
                size: MedButtonSize.sm,
                onPressed: _layout.isDefault ? null : () => _set(MedGridLayout.initial),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
