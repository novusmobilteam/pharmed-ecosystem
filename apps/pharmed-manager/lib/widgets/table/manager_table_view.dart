import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/core.dart';

/// Manager tanım/operasyon ekranlarının ortak tablosu (eski MedTable yerine).
///
/// Yerleşim (MedDesktopLayout, sağ form paneli) ekranda kalır; bu widget yalnızca
/// araç çubuğu + [MedDataGrid] çizer:
/// - Araç çubuğu: [filters] solda; sağda sütun filtresi temizleme, arama,
///   [toolbarActions] ve Excel/PDF.
/// - Satır eylemleri: [rowActions] (eski TableActionItem'lar) sağ tık / ⋯
///   menüsüne taşınır; [onOpenDetail] çift tık ve Enter'a bağlanır.
/// - Sayfalama: notifier `accumulatePages` ile sayfaları biriktirir; tablo
///   aşağı kaydırdıkça [onLoadMore] çağırır.
/// - Arama: [onSearch] verilirse sunucuda; verilmezse yüklü satırlarda
///   görünen değerler üzerinden yerel süzme.
/// - Sıralama yüklü satırlar üzerinde (istemci tarafı), eski tabloyla aynı.
class ManagerTableView<T extends Object> extends StatefulWidget {
  const ManagerTableView({
    super.key,
    required this.columnDefs,
    required this.rows,
    required this.rowKey,
    this.filters = const [],
    this.enableSearch = true,
    this.onSearch,
    this.searchHint,
    this.toolbarActions = const [],
    this.rowActions = const [],
    this.menuBuilder,
    this.onOpenDetail,
    this.onRowTap,
    this.activeRowKey,
    this.selectable = false,
    this.selectedKeys = const {},
    this.onSelectionChanged,
    this.totalCount,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.onLoadMore,
    this.hasError = false,
    this.errorMessage,
    this.onRetry,
    this.emptyTitle,
    this.emptyMessage,
    this.serverFilters = const {},
    this.onServerFiltersChanged,
    this.enableExcel = true,
    this.enablePdf = false,
    this.exportFileName,
    this.pdfTitle,
    this.pdfHeaderBuilder,
    this.header,
  });

  final List<TableColumnDef<T>> columnDefs;
  final List<T> rows;
  final Object Function(T row) rowKey;

  /// Araç çubuğunun solundaki filtreler (istasyon, tarih, sekmeler…).
  final List<Widget> filters;
  final bool enableSearch;
  final ValueChanged<String>? onSearch;
  final String? searchHint;

  /// Araç çubuğunun sağındaki ek düğmeler (arama ile dışa aktarma arasında).
  final List<Widget> toolbarActions;

  final List<TableActionItem<T>> rowActions;
  final List<MedGridMenuItem> Function(T row)? menuBuilder;
  final ValueChanged<T>? onOpenDetail;
  final ValueChanged<T>? onRowTap;
  final Object? activeRowKey;

  final bool selectable;
  final Set<Object> selectedKeys;
  final ValueChanged<Set<Object>>? onSelectionChanged;

  final int? totalCount;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final VoidCallback? onLoadMore;
  final bool hasError;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final String? emptyTitle;
  final String? emptyMessage;

  /// Sütun başı sunucu filtreleri (alan adı → seçili değerler).
  final Map<String, Set<Object>> serverFilters;
  final ValueChanged<Map<String, Set<Object>>>? onServerFiltersChanged;

  final bool enableExcel;
  final bool enablePdf;
  final String? exportFileName;
  final String? pdfTitle;
  final PdfHeaderBuilder? pdfHeaderBuilder;

  /// Araç çubuğu ile tablo arasındaki şerit (bilgi satırları, toplu eylem çubuğu).
  final Widget? header;

  @override
  State<ManagerTableView<T>> createState() => _ManagerTableViewState<T>();
}

class _ManagerTableViewState<T extends Object> extends State<ManagerTableView<T>> {
  final FocusNode _searchFocus = FocusNode(debugLabel: 'ManagerTableView.search');
  List<MedSort> _sorts = const [];
  String _localQuery = '';

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  bool get _localSearch => widget.enableSearch && widget.onSearch == null;

  List<T> get _visibleRows {
    var rows = widget.rows;
    final q = _localQuery.trim().toLowerCase();
    if (_localSearch && q.isNotEmpty) {
      rows = [
        for (final r in rows)
          if (widget.columnDefs.any((c) => (c.displayValue?.call(r) ?? '').toLowerCase().contains(q))) r,
      ];
    }
    return medSortRowsByDefs(rows, _sorts, widget.columnDefs);
  }

  String _fileName(BuildContext context) => widget.exportFileName ?? widget.pdfTitle ?? 'Pharmed';

  List<List<String>> _exportRows() => [
    for (final r in _visibleRows) [for (final c in widget.columnDefs) c.displayValue?.call(r) ?? ''],
  ];

  Future<void> _excel() => ExcelExportService.exportRows(
    fileName: _fileName(context),
    columns: [for (final c in widget.columnDefs) c.title],
    rows: _exportRows(),
    context: context,
  );

  Future<void> _pdf() => PdfExportService.exportRows(
    fileName: _fileName(context),
    columns: [for (final c in widget.columnDefs) c.title],
    rows: _exportRows(),
    context: context,
    title: widget.pdfTitle ?? context.l10n.table_defaultPdfReportTitle,
    headerBuilder: widget.pdfHeaderBuilder,
  );

  List<MedGridMenuItem> Function(T row)? get _menuBuilder {
    if (widget.rowActions.isEmpty) return widget.menuBuilder;
    return (row) => [
      ...?widget.menuBuilder?.call(row),
      ...medMenuFromActions(widget.rowActions, row),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = _visibleRows;
    final canExport = rows.isNotEmpty;
    final hasColumnFilter = widget.serverFilters.values.any((v) => v.isNotEmpty);

    final trailing = <Widget>[
      if (widget.onServerFiltersChanged != null && hasColumnFilter)
        MedButton(
          label: l10n.table_clearFilters,
          variant: MedButtonVariant.text,
          size: MedButtonSize.sm,
          prefixIcon: Icon(PhosphorIcons.x(), size: 14),
          onPressed: () => widget.onServerFiltersChanged!(const {}),
        ),
      if (widget.enableSearch)
        MedSearchField(
          focusNode: _searchFocus,
          hintText: widget.searchHint,
          onChanged: widget.onSearch ?? (q) => setState(() => _localQuery = q),
        ),
      ...widget.toolbarActions,
      if (widget.enableExcel)
        MedButton(
          label: l10n.report_exportExcel,
          variant: MedButtonVariant.secondary,
          size: MedButtonSize.sm,
          prefixIcon: Icon(PhosphorIcons.microsoftExcelLogo(), size: 15),
          onPressed: canExport ? _excel : null,
        ),
      if (widget.enablePdf)
        MedButton(
          label: l10n.report_exportPdf,
          variant: MedButtonVariant.secondary,
          size: MedButtonSize.sm,
          prefixIcon: Icon(PhosphorIcons.filePdf(), size: 15),
          onPressed: canExport ? _pdf : null,
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.filters.isNotEmpty || trailing.isNotEmpty) ...[
          MedTableToolbar(children: widget.filters, trailing: trailing),
          const SizedBox(height: 12),
        ],
        if (widget.header != null) ...[widget.header!, const SizedBox(height: 8)],
        Expanded(
          child: MedDataGrid<T>(
            columns: medColumnsFromDefs(widget.columnDefs),
            rows: rows,
            rowKey: widget.rowKey,
            sorts: _sorts,
            onSortChanged: (s) => setState(() => _sorts = s),
            filters: medGridFiltersFromServer(widget.columnDefs, widget.serverFilters),
            onFiltersChanged: widget.onServerFiltersChanged == null
                ? null
                : (f) => widget.onServerFiltersChanged!(medServerFiltersFromGrid(widget.columnDefs, f)),
            selectable: widget.selectable,
            selectedKeys: widget.selectedKeys,
            onSelectionChanged: widget.onSelectionChanged,
            activeRowKey: widget.activeRowKey,
            onRowTap: widget.onRowTap,
            onOpenDetail: widget.onOpenDetail,
            menuBuilder: _menuBuilder,
            totalCount: _localSearch && _localQuery.isNotEmpty ? rows.length : widget.totalCount,
            hasMore: widget.hasMore,
            isLoading: widget.isLoading,
            isLoadingMore: widget.isLoadingMore,
            onLoadMore: widget.onLoadMore,
            hasError: widget.hasError,
            errorMessage: widget.errorMessage,
            onRetry: widget.onRetry,
            emptyTitle: widget.emptyTitle,
            emptyMessage: widget.emptyMessage,
            searchFocusNode: widget.enableSearch ? _searchFocus : null,
          ),
        ),
      ],
    );
  }
}

/// Eski satır ikon düğmelerini ([TableActionItem]) satır menüsü öğelerine çevirir.
/// Görünmeyen eylemler atlanır; kırmızı renkli (sil) eylem yıkıcı ve ayraçlı çizilir.
List<MedGridMenuItem> medMenuFromActions<T extends Object>(List<TableActionItem<T>> actions, T row) {
  final visible = [for (final a in actions) if (a.isVisible?.call(row) ?? true) a];
  // Yıkıcı eylemler sonda; aralarında ayraç.
  final safe = [for (final a in visible) if (!_isDestructive(a)) a];
  final destructive = [for (final a in visible) if (_isDestructive(a)) a];
  return [
    for (final a in safe) MedGridMenuItem(label: a.tooltip, icon: a.icon, onSelected: () => a.onPressed(row)),
    for (var i = 0; i < destructive.length; i++)
      MedGridMenuItem(
        label: destructive[i].tooltip,
        icon: destructive[i].icon,
        destructive: true,
        dividerBefore: i == 0 && safe.isNotEmpty,
        onSelected: () => destructive[i].onPressed(row),
      ),
  ];
}

bool _isDestructive(TableActionItem a) {
  final c = a.color;
  if (c == null) return false;
  // TableActionItem.delete Colors.red kullanır; tasarım sistemi kırmızısı da sayılır.
  return c.toARGB32() == Colors.red.toARGB32() || c.toARGB32() == MedColors.red.toARGB32();
}

/// İki seviyeli yan kategori ağacının (istasyon → kabin) araç çubuğu karşılığı:
/// yalnızca alt öğeler seçilebilir, etiket "Üst · Alt" biçimindedir.
class ManagerTreeSelect extends StatelessWidget {
  const ManagerTreeSelect({
    super.key,
    required this.title,
    required this.categories,
    required this.selectedId,
    required this.onChanged,
  });

  final String title;
  final List<TableSideCategory> categories;
  final String? selectedId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = [
      for (final parent in categories)
        for (final child in parent.children ?? const <TableSideCategory>[])
          (id: child.id, label: '${parent.label} · ${child.label}'),
    ];
    return MedToolbarSelect<({String id, String label})>(
      title: title,
      options: options,
      labelOf: (o) => o.label,
      value: options.where((o) => o.id == selectedId).firstOrNull,
      onChanged: (o) => onChanged(o.id),
    );
  }
}
