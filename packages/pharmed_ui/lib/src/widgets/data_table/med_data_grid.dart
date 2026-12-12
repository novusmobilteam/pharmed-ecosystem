import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

// ─────────────────────────────────────────────────────────────────
// MedDataGrid — manager masaüstü veri tablosu
// [SWREQ-UI-TABLE-004] [SWREQ-UI-TABLE-003]
//
// Claude Design "Rapor – Manager tablo kiti". Bugünkü MedTable'ın yerini
// alacak; çok sütunlu, yoğun ve fareyle/klavyeyle hızlı çalışmaya göre.
// MedTouchTable ile aynı sütun (MedColumn) ve sıralama (MedSort) modelini
// kullanır.
//
// 1. Başlık 36 px, satır 40 px, metin 13 px. [comfortable] → satır 48 px.
// 2. Başlığa tıklamak sıralar; Shift+tık çoklu sıralama. Huni ikonu sunucu
//    tarafı değer filtresini açar; aktif filtre mavi zeminle işaretlenir.
// 3. Fareyle üzerine gelince satır eylemleri (göz = detay, üç nokta = menü).
//    Sağ tık aynı menüyü açar, çift tık detayı açar.
// 4. Sütun genişliği/sırası/görünürlüğü ve sabit sütunlar: 3c (#509).
// 5. Geniş tabloda yatay kaydırma.
// 6. Shift/Ctrl ile çoklu seçim; ok tuşları satır değiştirir, Enter detayı
//    açar, Boşluk seçer, Ctrl+A tümünü seçer, Ctrl+F aramaya odaklanır.
//
// Sıralama, filtre ve sayfalama sunucudadır; tablo kontrollüdür.
//
// Sınıf: Class A (görsel)
// ─────────────────────────────────────────────────────────────────

class MedDataGrid<T> extends StatefulWidget {
  const MedDataGrid({
    super.key,
    required this.columns,
    required this.rows,
    required this.rowKey,
    this.sorts = const [],
    this.onSortChanged,
    this.filters = const {},
    this.onFiltersChanged,
    this.selectable = false,
    this.selectedKeys = const {},
    this.onSelectionChanged,
    this.activeRowKey,
    this.onRowTap,
    this.onOpenDetail,
    this.menuBuilder,
    this.comfortable = false,
    this.totalCount,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.onLoadMore,
    this.hasError = false,
    this.errorTitle,
    this.errorMessage,
    this.onRetry,
    this.emptyTitle,
    this.emptyMessage,
    this.onClearFilters,
    this.searchFocusNode,
    this.scrollController,
    this.focusNode,
  });

  final List<MedColumn<T>> columns;
  final List<T> rows;
  final Object Function(T row) rowKey;

  /// Öncelik sırasıyla sıralamalar (Shift+tık ile birden fazla).
  final List<MedSort> sorts;
  final ValueChanged<List<MedSort>>? onSortChanged;

  /// Sütun kimliği → seçili filtre değerleri.
  final Map<String, Set<Object>> filters;
  final ValueChanged<Map<String, Set<Object>>>? onFiltersChanged;

  /// Solda 16 px işaret kutusu sütunu.
  final bool selectable;
  final Set<Object> selectedKeys;
  final ValueChanged<Set<Object>>? onSelectionChanged;

  /// Detayı açık satır.
  final Object? activeRowKey;

  /// Tek tıklama.
  final ValueChanged<T>? onRowTap;

  /// Çift tık, Enter ve göz ikonu.
  final ValueChanged<T>? onOpenDetail;

  /// Sağ tık ve üç nokta menüsü. Öğelerin [MedGridMenuItem.activator]'ı
  /// odaktaki satırda klavye kısayolu olarak da çalışır.
  final List<MedGridMenuItem> Function(T row)? menuBuilder;

  /// Rahat yoğunluk: satır 48 px.
  final bool comfortable;

  final int? totalCount;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final VoidCallback? onLoadMore;

  final bool hasError;
  final String? errorTitle;
  final String? errorMessage;
  final VoidCallback? onRetry;

  final String? emptyTitle;
  final String? emptyMessage;
  final VoidCallback? onClearFilters;

  /// Ctrl+F ile odaklanacak arama alanı.
  final FocusNode? searchFocusNode;
  final ScrollController? scrollController;
  final FocusNode? focusNode;

  static const double headerHeight = 36;
  static const double rowHeight = 40;
  static const double comfortableRowHeight = 48;
  static const double checkboxColumnWidth = 36;
  static const double actionsColumnWidth = 70;
  static const double cellPadding = 10;

  @override
  State<MedDataGrid<T>> createState() => _MedDataGridState<T>();
}

class _MedDataGridState<T> extends State<MedDataGrid<T>> {
  late final ScrollController _scroll = widget.scrollController ?? ScrollController();
  final ScrollController _hScroll = ScrollController();
  late final FocusNode _focus = widget.focusNode ?? FocusNode(debugLabel: 'MedDataGrid');

  /// Klavye ile gezinilen satır.
  int? _focusedIndex;

  /// Shift aralık seçiminin başlangıcı.
  int? _anchorIndex;

  /// Çift tık algılama (tek tık gecikmesin diye tanıyıcı yerine zaman farkı).
  Object? _lastTapKey;
  DateTime? _lastTapAt;

  double get _rowHeight => widget.comfortable ? MedDataGrid.comfortableRowHeight : MedDataGrid.rowHeight;
  bool get _hasActions => widget.onOpenDetail != null || widget.menuBuilder != null;

  @override
  void didUpdateWidget(covariant MedDataGrid<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_focusedIndex != null && _focusedIndex! >= widget.rows.length) {
      _focusedIndex = widget.rows.isEmpty ? null : widget.rows.length - 1;
    }
  }

  @override
  void dispose() {
    if (widget.scrollController == null) _scroll.dispose();
    if (widget.focusNode == null) _focus.dispose();
    _hScroll.dispose();
    super.dispose();
  }

  // ── Sıralama ──────────────────────────────────────────────────
  void _onHeaderSort(MedColumn<T> column) {
    final cb = widget.onSortChanged;
    if (cb == null) return;
    final current = widget.sorts.where((s) => s.columnId == column.id).firstOrNull;
    if (HardwareKeyboard.instance.isShiftPressed) {
      final next = [...widget.sorts];
      final i = next.indexWhere((s) => s.columnId == column.id);
      if (i >= 0) {
        next[i] = next[i].toggled();
      } else {
        next.add(medNextSort(null, column));
      }
      cb(next);
    } else {
      cb([medNextSort(widget.sorts.length == 1 ? current : null, column)]);
    }
  }

  // ── Filtre ────────────────────────────────────────────────────
  Future<void> _onHeaderFilter(BuildContext anchorContext, MedColumn<T> column) async {
    final filter = column.filter;
    if (filter == null || widget.onFiltersChanged == null) return;
    final result = await showMedColumnFilter(
      anchorContext,
      anchor: medGlobalRect(anchorContext),
      title: column.title,
      filter: filter,
      selected: widget.filters[column.id] ?? const {},
    );
    if (result == null || !mounted) return;
    final next = {...widget.filters};
    if (result.isEmpty) {
      next.remove(column.id);
    } else {
      next[column.id] = result;
    }
    widget.onFiltersChanged!(next);
  }

  // ── Seçim ─────────────────────────────────────────────────────
  void _emitSelection(Set<Object> next) => widget.onSelectionChanged?.call(next);

  void _toggleKey(Object key) {
    final next = {...widget.selectedKeys};
    if (!next.remove(key)) next.add(key);
    _emitSelection(next);
  }

  void _selectRange(int from, int to) {
    final lo = math.min(from, to);
    final hi = math.max(from, to);
    _emitSelection({...widget.selectedKeys, for (var i = lo; i <= hi; i++) widget.rowKey(widget.rows[i])});
  }

  void _toggleAll() {
    final keys = widget.rows.map(widget.rowKey).toSet();
    final all = keys.isNotEmpty && keys.every(widget.selectedKeys.contains);
    _emitSelection(all ? <Object>{} : {...widget.selectedKeys, ...keys});
  }

  void _onRowTap(int index) {
    _focus.requestFocus();
    final row = widget.rows[index];
    final key = widget.rowKey(row);

    // Çift tık → detay.
    final now = DateTime.now();
    final isDouble =
        _lastTapKey == key && _lastTapAt != null && now.difference(_lastTapAt!) < kDoubleTapTimeout;
    _lastTapKey = key;
    _lastTapAt = now;

    if (widget.selectable && widget.onSelectionChanged != null) {
      if (HardwareKeyboard.instance.isShiftPressed && _anchorIndex != null) {
        _selectRange(_anchorIndex!, index);
      } else if (medIsControlPressed()) {
        _toggleKey(key);
        _anchorIndex = index;
      } else {
        _anchorIndex = index;
      }
    }
    setState(() => _focusedIndex = index);

    if (isDouble) {
      _lastTapKey = null;
      widget.onOpenDetail?.call(row);
    } else {
      widget.onRowTap?.call(row);
    }
  }

  Future<void> _openMenu(BuildContext ctx, T row, Rect anchor) async {
    final items = widget.menuBuilder?.call(row);
    if (items == null || items.isEmpty) return;
    await showMedGridMenu(ctx, anchor: anchor, items: items);
  }

  // ── Klavye ────────────────────────────────────────────────────
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    final rows = widget.rows;
    final key = event.logicalKey;
    final ctrl = medIsControlPressed();

    if (ctrl && key == LogicalKeyboardKey.keyF && widget.searchFocusNode != null) {
      widget.searchFocusNode!.requestFocus();
      return KeyEventResult.handled;
    }
    if (rows.isEmpty) return KeyEventResult.ignored;

    if (ctrl && key == LogicalKeyboardKey.keyA && widget.selectable) {
      _emitSelection(rows.map(widget.rowKey).toSet());
      return KeyEventResult.handled;
    }

    if (key == LogicalKeyboardKey.arrowDown || key == LogicalKeyboardKey.arrowUp) {
      final delta = key == LogicalKeyboardKey.arrowDown ? 1 : -1;
      final next = ((_focusedIndex ?? (delta > 0 ? -1 : rows.length)) + delta).clamp(0, rows.length - 1);
      if (HardwareKeyboard.instance.isShiftPressed && widget.selectable) {
        _anchorIndex ??= _focusedIndex ?? next;
        _selectRange(_anchorIndex!, next);
      } else {
        _anchorIndex = next;
      }
      setState(() => _focusedIndex = next);
      _ensureVisible(next);
      return KeyEventResult.handled;
    }

    final focused = _focusedIndex;
    if (focused == null) return KeyEventResult.ignored;
    final row = rows[focused];

    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.numpadEnter) {
      widget.onOpenDetail?.call(row);
      return widget.onOpenDetail == null ? KeyEventResult.ignored : KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.space && widget.selectable) {
      _toggleKey(widget.rowKey(row));
      return KeyEventResult.handled;
    }
    for (final item in widget.menuBuilder?.call(row) ?? const <MedGridMenuItem>[]) {
      if (item.activator != null && item.activator!.accepts(event, HardwareKeyboard.instance)) {
        item.onSelected();
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  void _ensureVisible(int index) {
    if (!_scroll.hasClients) return;
    final top = index * _rowHeight;
    final bottom = top + _rowHeight;
    final pos = _scroll.position;
    if (top < pos.pixels) {
      _scroll.jumpTo(top);
    } else if (bottom > pos.pixels + pos.viewportDimension) {
      _scroll.jumpTo(math.min(bottom - pos.viewportDimension, pos.maxScrollExtent));
    }
  }

  // ── Yerleşim ──────────────────────────────────────────────────
  /// Sütun genişlikleri: sabitler olduğu gibi, esnekler kalan alanı paylaşır
  /// (en az [MedColumn.minWidth]). Sığmazsa tablo yatay kayar.
  List<double> _columnWidths(double available) {
    final cols = widget.columns;
    final fixed = cols.where((c) => c.isFixed).fold<double>(0, (a, c) => a + c.width!);
    final flexCols = cols.where((c) => !c.isFixed).toList();
    final totalFlex = flexCols.fold<double>(0, (a, c) => a + c.flex);
    final remaining = math.max(0.0, available - fixed);
    return [
      for (final c in cols)
        c.isFixed ? c.width! : math.max(c.minWidth, totalFlex == 0 ? 0 : remaining * c.flex / totalFlex),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final state = medTableViewState(
      isEmpty: widget.rows.isEmpty,
      isLoading: widget.isLoading,
      hasError: widget.hasError,
    );
    final total = widget.totalCount ?? widget.rows.length;
    final fmt = NumberFormat.decimalPattern(Localizations.localeOf(context).toString());

    return Focus(
      focusNode: _focus,
      onKeyEvent: _onKey,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: MedColors.surface,
          borderRadius: MedRadius.midAll,
          border: Border.all(color: MedColors.border),
        ),
        child: ClipRRect(
          borderRadius: MedRadius.midAll,
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final lead = widget.selectable ? MedDataGrid.checkboxColumnWidth : 0.0;
                    final trail = _hasActions ? MedDataGrid.actionsColumnWidth : 0.0;
                    final widths = _columnWidths(constraints.maxWidth - lead - trail);
                    final tableWidth = math.max(constraints.maxWidth, lead + trail + widths.fold<double>(0, (a, w) => a + w));

                    final content = SizedBox(
                      width: tableWidth,
                      child: Column(
                        children: [
                          _header(widths),
                          Expanded(child: _body(context, state, widths)),
                        ],
                      ),
                    );

                    if (tableWidth <= constraints.maxWidth) return content;
                    return Scrollbar(
                      controller: _hScroll,
                      child: SingleChildScrollView(
                        controller: _hScroll,
                        scrollDirection: Axis.horizontal,
                        child: content,
                      ),
                    );
                  },
                ),
              ),
              if (state == MedTableViewState.data)
                MedTableFooter(
                  label: context.l10n.table_loadedOfTotal(fmt.format(total), fmt.format(widget.rows.length)),
                  onScrollTop: () {
                    if (_scroll.hasClients) {
                      _scroll.animateTo(0, duration: MedMotion.medium, curve: MedMotion.standard);
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(List<double> widths) {
    final keys = widget.rows.map(widget.rowKey).toSet();
    final selectedHere = keys.where(widget.selectedKeys.contains).length;
    return Container(
      height: MedDataGrid.headerHeight,
      decoration: const BoxDecoration(
        color: MedColors.surface2,
        border: Border(bottom: BorderSide(color: MedColors.border)),
      ),
      child: Row(
        children: [
          if (widget.selectable)
            SizedBox(
              width: MedDataGrid.checkboxColumnWidth,
              child: _CheckboxHit(
                onTap: widget.rows.isEmpty ? null : _toggleAll,
                child: MedGridCheckbox(
                  checked: keys.isNotEmpty && selectedHere == keys.length,
                  partial: selectedHere > 0 && selectedHere < keys.length,
                ),
              ),
            ),
          for (var i = 0; i < widget.columns.length; i++)
            SizedBox(
              width: widths[i],
              child: _GridHeaderCell<T>(
                column: widget.columns[i],
                sortIndex: widget.sorts.indexWhere((s) => s.columnId == widget.columns[i].id),
                sort: widget.sorts.where((s) => s.columnId == widget.columns[i].id).firstOrNull,
                multiSort: widget.sorts.length > 1,
                filterActive: (widget.filters[widget.columns[i].id] ?? const {}).isNotEmpty,
                onSort: widget.onSortChanged == null || !widget.columns[i].sortable
                    ? null
                    : () => _onHeaderSort(widget.columns[i]),
                onFilter: widget.columns[i].filter == null || widget.onFiltersChanged == null
                    ? null
                    : (ctx) => _onHeaderFilter(ctx, widget.columns[i]),
                showDivider: i < widget.columns.length - 1 || _hasActions,
              ),
            ),
          if (_hasActions) const SizedBox(width: MedDataGrid.actionsColumnWidth),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, MedTableViewState state, List<double> widths) {
    switch (state) {
      case MedTableViewState.loading:
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: MedTableSkeletonRows(
            cellWidths: [
              if (widget.selectable) MedDataGrid.checkboxColumnWidth,
              for (final w in widths) w - MedDataGrid.cellPadding * 2,
            ],
            rowHeight: _rowHeight,
            horizontalPadding: MedDataGrid.cellPadding,
            gap: MedDataGrid.cellPadding * 2,
            rowCount: 10,
          ),
        );
      case MedTableViewState.error:
        return MedTableMessage.error(
          context,
          title: widget.errorTitle,
          message: widget.errorMessage,
          onRetry: widget.onRetry,
        );
      case MedTableViewState.empty:
        return MedTableMessage.empty(
          context,
          title: widget.emptyTitle,
          message: widget.emptyMessage,
          onClearFilters: widget.onClearFilters,
        );
      case MedTableViewState.data:
        return NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (medShouldLoadMore(n, hasMore: widget.hasMore, isLoadingMore: widget.isLoadingMore)) {
              widget.onLoadMore?.call();
            }
            return false;
          },
          child: ListView.builder(
            controller: _scroll,
            padding: EdgeInsets.zero,
            itemExtent: null,
            itemCount: widget.rows.length + (widget.isLoadingMore ? 1 : 0),
            itemBuilder: (context, i) {
              if (i >= widget.rows.length) return const MedTableLoadingMore();
              final row = widget.rows[i];
              final key = widget.rowKey(row);
              return _GridRow(
                height: _rowHeight,
                selected: widget.selectedKeys.contains(key) || widget.activeRowKey == key,
                focused: _focusedIndex == i && _focus.hasFocus,
                onTap: () => _onRowTap(i),
                onSecondaryTap: widget.menuBuilder == null
                    ? null
                    : (pos) {
                        setState(() => _focusedIndex = i);
                        _openMenu(context, row, Rect.fromLTWH(pos.dx, pos.dy, 0, 0));
                      },
                leading: widget.selectable
                    ? _CheckboxHit(
                        onTap: () {
                          _anchorIndex = i;
                          _toggleKey(key);
                        },
                        child: MedGridCheckbox(checked: widget.selectedKeys.contains(key)),
                      )
                    : null,
                cells: [
                  for (var c = 0; c < widget.columns.length; c++)
                    SizedBox(
                      width: widths[c],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: MedDataGrid.cellPadding),
                        child: Align(
                          alignment: switch (widget.columns[c].align) {
                            MedColumnAlign.start => Alignment.centerLeft,
                            MedColumnAlign.center => Alignment.center,
                            MedColumnAlign.end => Alignment.centerRight,
                          },
                          child: widget.columns[c].cellBuilder(context, row),
                        ),
                      ),
                    ),
                ],
                actionsBuilder: !_hasActions
                    ? null
                    : (ctx) => Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (widget.onOpenDetail != null)
                            _RowActionButton(
                              icon: MedGridIcons.detail,
                              color: MedColors.blueText,
                              tooltip: MaterialLocalizations.of(ctx).showMenuTooltip,
                              onPressed: (_) => widget.onOpenDetail!(row),
                            ),
                          if (widget.menuBuilder != null) ...[
                            const SizedBox(width: 2),
                            _RowActionButton(
                              icon: MedGridIcons.more,
                              color: MedColors.text2,
                              tooltip: MaterialLocalizations.of(ctx).moreButtonTooltip,
                              onPressed: (btnCtx) => _openMenu(btnCtx, row, medGlobalRect(btnCtx)),
                            ),
                          ],
                          const SizedBox(width: 6),
                        ],
                      ),
              );
            },
          ),
        );
    }
  }
}

class _GridHeaderCell<T> extends StatefulWidget {
  const _GridHeaderCell({
    required this.column,
    required this.sort,
    required this.sortIndex,
    required this.multiSort,
    required this.filterActive,
    required this.onSort,
    required this.onFilter,
    required this.showDivider,
  });

  final MedColumn<T> column;
  final MedSort? sort;
  final int sortIndex;
  final bool multiSort;
  final bool filterActive;
  final VoidCallback? onSort;
  final void Function(BuildContext anchor)? onFilter;
  final bool showDivider;

  @override
  State<_GridHeaderCell<T>> createState() => _GridHeaderCellState<T>();
}

class _GridHeaderCellState<T> extends State<_GridHeaderCell<T>> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.sort != null;
    final end = widget.column.align == MedColumnAlign.end;

    final title = Flexible(
      child: Text(
        widget.column.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: MedFonts.sans,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: active ? MedColors.blueText : MedColors.text2,
        ),
      ),
    );

    Widget? sortIcon;
    if (widget.onSort != null) {
      sortIcon = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            !active
                ? PhosphorIcons.arrowsDownUp()
                : (widget.sort!.descending ? PhosphorIcons.arrowDown() : PhosphorIcons.arrowUp()),
            size: 13,
            color: active ? MedColors.blueText : (_hover ? MedColors.text3 : MedColors.text4),
          ),
          if (active && widget.multiSort)
            Text(
              '${widget.sortIndex + 1}',
              style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 10, color: MedColors.blueText),
            ),
        ],
      );
    }

    final filterButton = widget.onFilter == null
        ? null
        : Builder(
            builder: (btnCtx) => Tooltip(
              message: context.l10n.table_filtersButton,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.onFilter!(btnCtx),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: widget.filterActive ? MedColors.blueLight : Colors.transparent,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Icon(
                      widget.filterActive ? PhosphorIcons.funnelSimple(PhosphorIconsStyle.fill) : PhosphorIcons.funnelSimple(),
                      size: 13,
                      color: widget.filterActive ? MedColors.blueText : MedColors.text4,
                    ),
                  ),
                ),
              ),
            ),
          );

    final content = Row(
      mainAxisAlignment: end ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        title,
        if (sortIcon != null) ...[const SizedBox(width: 6), sortIcon],
        if (filterButton != null) ...[
          if (!end) const Spacer() else const SizedBox(width: 6),
          filterButton,
        ],
      ],
    );

    return MouseRegion(
      cursor: widget.onSort != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onSort,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: MedDataGrid.cellPadding),
              child: Align(alignment: end ? Alignment.centerRight : Alignment.centerLeft, child: content),
            ),
            if (widget.showDivider)
              const Positioned(
                right: 0,
                top: 9,
                bottom: 9,
                child: SizedBox(width: 1, child: ColoredBox(color: MedColors.border)),
              ),
          ],
        ),
      ),
    );
  }
}

class _GridRow extends StatefulWidget {
  const _GridRow({
    required this.height,
    required this.selected,
    required this.focused,
    required this.onTap,
    required this.cells,
    this.leading,
    this.onSecondaryTap,
    this.actionsBuilder,
  });

  final double height;
  final bool selected;
  final bool focused;
  final VoidCallback onTap;
  final ValueChanged<Offset>? onSecondaryTap;
  final Widget? leading;
  final List<Widget> cells;
  final WidgetBuilder? actionsBuilder;

  @override
  State<_GridRow> createState() => _GridRowState();
}

class _GridRowState extends State<_GridRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.selected ? MedColors.blueLight : (_hover ? MedColors.rowHover : MedColors.surface);
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onSecondaryTapUp: widget.onSecondaryTap == null ? null : (d) => widget.onSecondaryTap!(d.globalPosition),
        child: Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: bg,
            border: const Border(bottom: BorderSide(color: MedColors.border2)),
          ),
          // Klavye odağı: solda mavi çizgi (yerleşimi kaydırmaz).
          foregroundDecoration: widget.focused
              ? const BoxDecoration(border: Border(left: BorderSide(color: MedColors.blue, width: 2)))
              : null,
          child: Row(
            children: [
              if (widget.leading != null) SizedBox(width: MedDataGrid.checkboxColumnWidth, child: widget.leading),
              ...widget.cells,
              if (widget.actionsBuilder != null)
                SizedBox(
                  width: MedDataGrid.actionsColumnWidth,
                  // Eylemler yalnızca üzerine gelince ya da odakta görünür.
                  child: _hover || widget.focused ? Builder(builder: widget.actionsBuilder!) : null,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowActionButton extends StatelessWidget {
  const _RowActionButton({required this.icon, required this.color, required this.tooltip, required this.onPressed});
  final IconData icon;
  final Color color;
  final String tooltip;
  final void Function(BuildContext buttonContext) onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onPressed(context),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: MedColors.surface,
              borderRadius: BorderRadius.circular(6),
              boxShadow: const [BoxShadow(color: Color(0x141E325A), blurRadius: 2, offset: Offset(0, 1))],
            ),
            child: Icon(icon, size: 15, color: color),
          ),
        ),
      ),
    );
  }
}

class _CheckboxHit extends StatelessWidget {
  const _CheckboxHit({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: MouseRegion(
        cursor: onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
        child: Center(child: child),
      ),
    );
  }
}
