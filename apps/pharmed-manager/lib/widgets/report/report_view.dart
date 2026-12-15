import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../core/core.dart';

// ─────────────────────────────────────────────────────────────────
// ReportView — manager rapor şablonu
// [SWREQ-UI-TABLE-004] [SWREQ-UI-TABLE-003]
//
// Claude Design "Manager raporları · şablon": 15 rapor tek şablon.
//   Başlık satırı : rapor adı + açıklama, sağda Excel'e aktar ve PDF
//   Filtre çubuğu : istasyon / tarih aralığı / tür gibi seçiciler + arama
//   Tablo         : MedDataGrid (sonsuz kaydırma, sütun ayarları). Sütunlar
//                   eski TableColumnDef listesinden gelir (medColumnsFromDefs);
//                   sıralama yüklenmiş satırlarda istemcide (eski MedTable gibi)
//   Durumlar      : seçim gerekiyor ("Bir istasyon seçin"), yükleniyor, boş,
//                   hata — MedDataGrid'in ortak durumları + seçim durumu
//
// Dışa aktarma yüklenmiş satırları sütunların exportValue'larıyla yazar
// (eski MedTable ile aynı davranış).
// ─────────────────────────────────────────────────────────────────

class ReportView<T> extends StatefulWidget {
  const ReportView({
    super.key,
    required this.menu,
    required this.columnDefs,
    required this.rows,
    required this.rowKey,
    this.filters = const [],
    this.onSearch,
    this.searchHint,
    this.needsSelection = false,
    this.selectionTitle,
    this.selectionMessage,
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
    this.onClearFilters,
    this.onOpenDetail,
    this.menuBuilder,
    this.exportFileName,
    this.pdfTitle,
    this.pdfHeaderBuilder,
    this.extraActions = const [],
    this.summary,
    this.exportSummaryRow,
    this.serverFilters = const {},
    this.onServerFiltersChanged,
  });

  final MenuItem menu;
  final List<TableColumnDef<T>> columnDefs;
  final List<T> rows;
  final Object Function(T row) rowKey;

  /// Filtre çubuğunun solundaki seçiciler (istasyon, tarih, tür).
  final List<Widget> filters;

  /// Verilirse sağda arama alanı (Ctrl+F ile odaklanır).
  final ValueChanged<String>? onSearch;
  final String? searchHint;

  /// true → tablo yerine "Bir istasyon seçin" durumu.
  final bool needsSelection;
  final String? selectionTitle;
  final String? selectionMessage;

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
  final VoidCallback? onClearFilters;

  /// Satır detayı (çift tık, Enter, göz ikonu).
  final ValueChanged<T>? onOpenDetail;
  final List<MedGridMenuItem> Function(T row)? menuBuilder;

  /// Dosya adı; null → menü adı.
  final String? exportFileName;
  final String? pdfTitle;
  final PdfHeaderBuilder? pdfHeaderBuilder;

  /// Başlık satırında dışa aktarma düğmelerinden önce gösterilen eylemler.
  final List<Widget> extraActions;

  /// Tablonun altında özet satırı (ör. toplam miktar).
  final Widget? summary;

  /// Excel/PDF çıktısının sonuna eklenen satır (sütun sayısı kadar).
  final List<String>? exportSummaryRow;

  /// Sütun başı sunucu filtreleri (alan adı → seçili değerler). Sütunda
  /// TableColumnDef.serverFilter tanımlıysa başlıkta huni çıkar.
  final Map<String, Set<Object>> serverFilters;
  final ValueChanged<Map<String, Set<Object>>>? onServerFiltersChanged;

  @override
  State<ReportView<T>> createState() => _ReportViewState<T>();
}

class _ReportViewState<T> extends State<ReportView<T>> {
  final FocusNode _searchFocus = FocusNode(debugLabel: 'ReportView.search');
  List<MedSort> _sorts = const [];

  @override
  void dispose() {
    _searchFocus.dispose();
    super.dispose();
  }

  String get _fileName => widget.exportFileName ?? widget.menu.localizedName(Localizations.localeOf(context));

  List<T> get _sortedRows => medSortRowsByDefs(widget.rows, _sorts, widget.columnDefs);

  List<String> get _headers => [for (final c in widget.columnDefs) c.title];

  /// Ekranda görünen sırayla, yüklenmiş tüm satırlar.
  List<List<String>> get _exportRows => [
    for (final r in _sortedRows) [for (final c in widget.columnDefs) c.displayValue?.call(r) ?? ''],
    if (widget.exportSummaryRow case final row? when row.length == widget.columnDefs.length) row,
  ];

  Future<void> _excel() => ExcelExportService.exportRows(
    fileName: _fileName,
    columns: _headers,
    rows: _exportRows,
    context: context,
  );

  Future<void> _pdf() => PdfExportService.exportRows(
    fileName: _fileName,
    columns: _headers,
    rows: _exportRows,
    context: context,
    title: widget.pdfTitle ?? _fileName,
    headerBuilder: widget.pdfHeaderBuilder,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canExport = widget.rows.isNotEmpty && !widget.needsSelection;

    return MedDesktopLayout(
      menu: widget.menu,
      actions: [
        ...widget.extraActions,
        MedButton(
          label: l10n.report_exportPdf,
          variant: MedButtonVariant.ghost,
          size: MedButtonSize.sm,
          prefixIcon: Icon(PhosphorIcons.filePdf(), size: 15),
          onPressed: canExport ? _pdf : null,
        ),
        MedButton(
          label: l10n.report_exportExcel,
          size: MedButtonSize.sm,
          prefixIcon: Icon(PhosphorIcons.microsoftExcelLogo(), size: 15),
          onPressed: canExport ? _excel : null,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.filters.isNotEmpty || widget.onSearch != null) ...[
            MedTableToolbar(
              children: widget.filters,
              trailing: [
                if (widget.onServerFiltersChanged != null && widget.serverFilters.values.any((v) => v.isNotEmpty))
                  MedButton(
                    label: l10n.table_clearFilters,
                    variant: MedButtonVariant.text,
                    size: MedButtonSize.sm,
                    prefixIcon: Icon(PhosphorIcons.x(), size: 14),
                    onPressed: () => widget.onServerFiltersChanged!(const {}),
                  ),
                if (widget.onSearch != null)
                  MedSearchField(focusNode: _searchFocus, hintText: widget.searchHint, onChanged: widget.onSearch),
              ],
            ),
            const SizedBox(height: 12),
          ],
          Expanded(
            child: widget.needsSelection
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      color: MedColors.surface,
                      borderRadius: MedRadius.midAll,
                      border: Border.all(color: MedColors.border),
                    ),
                    child: _SelectionPrompt(
                      title: widget.selectionTitle ?? l10n.report_selectStationTitle,
                      message: widget.selectionMessage ?? l10n.report_selectStationMessage,
                    ),
                  )
                : MedDataGrid<T>(
                    columns: medColumnsFromDefs(widget.columnDefs),
                    rows: _sortedRows,
                    sorts: _sorts,
                    onSortChanged: (s) => setState(() => _sorts = s),
                    filters: medGridFiltersFromServer(widget.columnDefs, widget.serverFilters),
                    onFiltersChanged: widget.onServerFiltersChanged == null
                        ? null
                        : (f) => widget.onServerFiltersChanged!(medServerFiltersFromGrid(widget.columnDefs, f)),
                    rowKey: widget.rowKey,
                    totalCount: widget.totalCount,
                    hasMore: widget.hasMore,
                    isLoading: widget.isLoading,
                    isLoadingMore: widget.isLoadingMore,
                    onLoadMore: widget.onLoadMore,
                    hasError: widget.hasError,
                    errorMessage: widget.errorMessage,
                    onRetry: widget.onRetry,
                    emptyTitle: widget.emptyTitle ?? l10n.report_emptyRangeTitle,
                    emptyMessage: widget.emptyMessage ?? l10n.report_emptyRangeMessage,
                    onClearFilters: widget.onClearFilters,
                    onOpenDetail: widget.onOpenDetail,
                    menuBuilder: widget.menuBuilder,
                    searchFocusNode: widget.onSearch == null ? null : _searchFocus,
                  ),
          ),
          if (widget.summary != null && !widget.needsSelection) ...[const SizedBox(height: 8), widget.summary!],
        ],
      ),
    );
  }
}

class _SelectionPrompt extends StatelessWidget {
  const _SelectionPrompt({required this.title, required this.message});
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(color: MedColors.blueLight, shape: BoxShape.circle),
            child: Icon(PhosphorIcons.funnelSimple(), size: 20, color: MedColors.blueText),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontFamily: MedFonts.title,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: MedColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(message, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3)),
        ],
      ),
    );
  }
}

/// İstasyon seçici (tek seçim).
class ReportStationSelect extends StatelessWidget {
  const ReportStationSelect({super.key, required this.stations, required this.value, required this.onChanged});

  final List<Station> stations;
  final Station? value;
  final ValueChanged<Station> onChanged;

  @override
  Widget build(BuildContext context) {
    return MedToolbarSelect<Station>(
      title: context.l10n.report_stationLabel,
      options: stations,
      labelOf: (s) => s.name ?? '-',
      value: value,
      onChanged: onChanged,
    );
  }
}
