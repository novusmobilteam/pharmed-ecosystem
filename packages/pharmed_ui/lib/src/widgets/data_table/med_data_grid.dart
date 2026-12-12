import 'dart:math' as math;

import 'package:flutter/gestures.dart' show DragStartBehavior, kDoubleTapTimeout, PointerScrollEvent, PointerSignalEvent;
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
// 4. Başlık ayraçlarından sürükleyerek genişlik; sıra ve görünürlük
//    MedGridColumnsButton ile. Tercih MedGridLayout olarak bildirilir,
//    kullanıcıya kaydı çağıranın işidir (toJson / decode).
// 5. Geniş tabloda yatay kaydırma; sabit (pinned) sütunlar solda kalır, kayan
//    bölümün kenarında gölge belirir. Eylem sütunu sağda sabittir.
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
    this.layout,
    this.onLayoutChanged,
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

  /// Sütun tercihi. null → tablo kendi içinde tutar (yalnızca sürükleme).
  final MedGridLayout? layout;

  /// Genişlik sürüklenince ya da tercih değişince (kaydetmek için).
  final ValueChanged<MedGridLayout>? onLayoutChanged;

  static const double headerHeight = 36;
  static const double rowHeight = 40;
  static const double comfortableRowHeight = 48;
  static const double checkboxColumnWidth = 36;
  static const double actionsColumnWidth = 70;
  static const double cellPadding = 10;
  static const double minColumnWidth = 48;

  @override
  State<MedDataGrid<T>> createState() => _MedDataGridState<T>();
}

class _MedDataGridState<T> extends State<MedDataGrid<T>> {
  late final ScrollController _scroll = widget.scrollController ?? ScrollController();
  final ScrollController _hScroll = ScrollController();

  /// Kayan bölümün yatay kayması (başlık ve tüm satırlar birlikte kayar).
  final ValueNotifier<double> _hOffset = ValueNotifier(0);

  late MedGridLayout _layout = widget.layout ?? MedGridLayout.initial;

  /// Sürüklenirken anlık genişlikler (bırakınca tercihe yazılır).
  final Map<String, double> _dragWidths = {};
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
  void initState() {
    super.initState();
    _hScroll.addListener(() => _hOffset.value = _hScroll.hasClients ? _hScroll.offset : 0);
  }

  @override
  void didUpdateWidget(covariant MedDataGrid<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.layout != null && widget.layout != oldWidget.layout) _layout = widget.layout!;
    if (_focusedIndex != null && _focusedIndex! >= widget.rows.length) {
      _focusedIndex = widget.rows.isEmpty ? null : widget.rows.length - 1;
    }
  }

  @override
  void dispose() {
    if (widget.scrollController == null) _scroll.dispose();
    if (widget.focusNode == null) _focus.dispose();
    _hScroll.dispose();
    _hOffset.dispose();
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
  /// Görünür sütunların genişlikleri: sürüklenen / kayıtlı genişlik, yoksa
  /// sabit genişlik, yoksa esnek pay (en az [MedColumn.minWidth]).
  _GridGeometry<T> _geometry(double totalWidth) {
    final cols = _layout.visibleColumns(widget.columns);
    final lead = widget.selectable ? MedDataGrid.checkboxColumnWidth : 0.0;
    final trail = _hasActions ? MedDataGrid.actionsColumnWidth : 0.0;

    double? explicit(MedColumn<T> c) => _dragWidths[c.id] ?? _layout.widths[c.id] ?? c.width;

    final fixedSum = cols.fold<double>(0, (a, c) => a + (explicit(c) ?? 0));
    final flexCols = cols.where((c) => explicit(c) == null).toList();
    final totalFlex = flexCols.fold<double>(0, (a, c) => a + c.flex);
    final remaining = math.max(0.0, totalWidth - lead - trail - fixedSum);

    final widths = <String, double>{
      for (final c in cols)
        c.id: explicit(c) ?? math.max(c.minWidth, totalFlex == 0 ? c.minWidth : remaining * c.flex / totalFlex),
    };
    final pinned = cols.where((c) => c.pinned).toList();
    final scrolling = cols.where((c) => !c.pinned).toList();
    final pinnedWidth = pinned.fold<double>(0, (a, c) => a + widths[c.id]!);
    final contentWidth = scrolling.fold<double>(0, (a, c) => a + widths[c.id]!);
    final viewportWidth = math.max(0.0, totalWidth - lead - trail - pinnedWidth);
    return _GridGeometry(
      pinned: pinned,
      scrolling: scrolling,
      widths: widths,
      lead: lead,
      trail: trail,
      pinnedWidth: pinnedWidth,
      contentWidth: contentWidth,
      viewportWidth: viewportWidth,
    );
  }

  void _onResize(MedColumn<T> column, double width) {
    setState(() => _dragWidths[column.id] = math.max(math.max(column.minWidth, MedDataGrid.minColumnWidth), width));
  }

  void _onResizeEnd(MedColumn<T> column) {
    final w = _dragWidths.remove(column.id);
    if (w == null) return;
    setState(() => _layout = _layout.withWidth(column.id, w));
    widget.onLayoutChanged?.call(_layout);
  }

  /// Fare tekerleği / dokunmatik yüzey ile yatay kaydırma (Shift+teker dahil).
  void _onPointerSignal(PointerSignalEvent event, _GridGeometry<T> g) {
    if (event is! PointerScrollEvent || !_hScroll.hasClients) return;
    final dx = event.scrollDelta.dx != 0
        ? event.scrollDelta.dx
        : (HardwareKeyboard.instance.isShiftPressed ? event.scrollDelta.dy : 0.0);
    if (dx == 0) return;
    final pos = _hScroll.position;
    _hScroll.jumpTo((pos.pixels + dx).clamp(0.0, pos.maxScrollExtent));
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
                    final g = _geometry(constraints.maxWidth);
                    final overflow = g.contentWidth > g.viewportWidth + 0.5;
                    if (!overflow && _hOffset.value != 0) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (_hScroll.hasClients) _hScroll.jumpTo(0);
                        _hOffset.value = 0;
                      });
                    }
                    return Listener(
                      onPointerSignal: (e) => _onPointerSignal(e, g),
                      child: Stack(
                        children: [
                          Column(
                            children: [
                              _header(g),
                              Expanded(child: _body(context, state, g)),
                              if (overflow) _horizontalBar(g),
                            ],
                          ),
                          // Kayan bölüm sabitlerin altına girince kenarda gölge.
                          if (g.pinned.isNotEmpty && overflow)
                            Positioned(
                              left: g.lead + g.pinnedWidth,
                              top: 0,
                              bottom: 0,
                              width: 10,
                              child: IgnorePointer(
                                child: ValueListenableBuilder<double>(
                                  valueListenable: _hOffset,
                                  builder: (context, offset, _) => AnimatedOpacity(
                                    duration: MedMotion.instant,
                                    opacity: offset > 0 ? 1 : 0,
                                    child: const DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(colors: [Color(0x1F1E325A), Color(0x001E325A)]),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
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

  /// Kayan bölümün altında yatay kaydırma çubuğu.
  Widget _horizontalBar(_GridGeometry<T> g) {
    return Row(
      children: [
        SizedBox(width: g.lead + g.pinnedWidth),
        Expanded(
          child: Scrollbar(
            controller: _hScroll,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _hScroll,
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: g.contentWidth, height: 10),
            ),
          ),
        ),
        SizedBox(width: g.trail),
      ],
    );
  }

  /// Sabit sütunlar + kayan pencere + sağda eylem alanı.
  Widget _rowFrame({
    required _GridGeometry<T> g,
    Widget? leading,
    required Widget Function(MedColumn<T> column, double width) cell,
    Widget? trailing,
  }) {
    return Row(
      children: [
        if (g.lead > 0) SizedBox(width: g.lead, child: leading),
        for (final c in g.pinned) cell(c, g.widths[c.id]!),
        SizedBox(
          width: g.viewportWidth,
          child: ClipRect(
            child: ValueListenableBuilder<double>(
              valueListenable: _hOffset,
              builder: (context, offset, child) => Transform.translate(offset: Offset(-offset, 0), child: child),
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: g.contentWidth,
                maxWidth: math.max(g.contentWidth, g.viewportWidth),
                child: Row(children: [for (final c in g.scrolling) cell(c, g.widths[c.id]!)]),
              ),
            ),
          ),
        ),
        if (g.trail > 0) SizedBox(width: g.trail, child: trailing),
      ],
    );
  }

  Widget _header(_GridGeometry<T> g) {
    final keys = widget.rows.map(widget.rowKey).toSet();
    final selectedHere = keys.where(widget.selectedKeys.contains).length;
    final all = [...g.pinned, ...g.scrolling];
    return Container(
      height: MedDataGrid.headerHeight,
      decoration: const BoxDecoration(
        color: MedColors.surface2,
        border: Border(bottom: BorderSide(color: MedColors.border)),
      ),
      child: _rowFrame(
        g: g,
        leading: widget.selectable
            ? _CheckboxHit(
                onTap: widget.rows.isEmpty ? null : _toggleAll,
                child: MedGridCheckbox(
                  checked: keys.isNotEmpty && selectedHere == keys.length,
                  partial: selectedHere > 0 && selectedHere < keys.length,
                ),
              )
            : null,
        cell: (c, w) => SizedBox(
          width: w,
          child: _GridHeaderCell<T>(
            column: c,
            sortIndex: widget.sorts.indexWhere((s) => s.columnId == c.id),
            sort: widget.sorts.where((s) => s.columnId == c.id).firstOrNull,
            multiSort: widget.sorts.length > 1,
            filterActive: (widget.filters[c.id] ?? const {}).isNotEmpty,
            onSort: widget.onSortChanged == null || !c.sortable ? null : () => _onHeaderSort(c),
            onFilter: c.filter == null || widget.onFiltersChanged == null ? null : (ctx) => _onHeaderFilter(ctx, c),
            showDivider: c != all.last || _hasActions,
            onResize: (dx) => _onResize(c, (_dragWidths[c.id] ?? g.widths[c.id]!) + dx),
            onResizeEnd: () => _onResizeEnd(c),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, MedTableViewState state, _GridGeometry<T> g) {
    switch (state) {
      case MedTableViewState.loading:
        return SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: MedTableSkeletonRows(
            cellWidths: [
              if (widget.selectable) MedDataGrid.checkboxColumnWidth,
              for (final c in [...g.pinned, ...g.scrolling]) g.widths[c.id]! - MedDataGrid.cellPadding * 2,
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
                builder: (hoverOrFocus) => _rowFrame(
                  g: g,
                  leading: widget.selectable
                      ? _CheckboxHit(
                          onTap: () {
                            _anchorIndex = i;
                            _toggleKey(key);
                          },
                          child: MedGridCheckbox(checked: widget.selectedKeys.contains(key)),
                        )
                      : null,
                  cell: (c, w) => SizedBox(
                    width: w,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: MedDataGrid.cellPadding),
                      child: Align(
                        alignment: switch (c.align) {
                          MedColumnAlign.start => Alignment.centerLeft,
                          MedColumnAlign.center => Alignment.center,
                          MedColumnAlign.end => Alignment.centerRight,
                        },
                        child: c.cellBuilder(context, row),
                      ),
                    ),
                  ),
                  trailing: !_hasActions || !hoverOrFocus
                      ? null
                      : Builder(
                          builder: (ctx) => Row(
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
                        ),
                ),
              );
            },
          ),
        );
    }
  }
}

/// Hesaplanmış sütun yerleşimi.
class _GridGeometry<T> {
  const _GridGeometry({
    required this.pinned,
    required this.scrolling,
    required this.widths,
    required this.lead,
    required this.trail,
    required this.pinnedWidth,
    required this.contentWidth,
    required this.viewportWidth,
  });

  final List<MedColumn<T>> pinned;
  final List<MedColumn<T>> scrolling;
  final Map<String, double> widths;
  final double lead;
  final double trail;
  final double pinnedWidth;
  final double contentWidth;
  final double viewportWidth;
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
    this.onResize,
    this.onResizeEnd,
  });

  final MedColumn<T> column;
  final MedSort? sort;
  final int sortIndex;
  final bool multiSort;
  final bool filterActive;
  final VoidCallback? onSort;
  final void Function(BuildContext anchor)? onFilter;
  final bool showDivider;

  /// Sağ kenardaki ayraç sürüklenince yatay fark (px).
  final ValueChanged<double>? onResize;
  final VoidCallback? onResizeEnd;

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
            // Genişlik ayracı: kenardaki 8 px sürüklenebilir alan.
            if (widget.onResize != null)
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 8,
                child: MouseRegion(
                  cursor: SystemMouseCursors.resizeColumn,
                  child: GestureDetector(
                    key: ValueKey('resize-${widget.column.id}'),
                    behavior: HitTestBehavior.translucent,
                    dragStartBehavior: DragStartBehavior.down,
                    onHorizontalDragUpdate: (d) => widget.onResize!(d.delta.dx),
                    onHorizontalDragEnd: (_) => widget.onResizeEnd?.call(),
                    onHorizontalDragCancel: () => widget.onResizeEnd?.call(),
                  ),
                ),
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
    required this.builder,
    this.onSecondaryTap,
  });

  final double height;
  final bool selected;
  final bool focused;
  final VoidCallback onTap;
  final ValueChanged<Offset>? onSecondaryTap;

  /// Satır içeriği; parametre: üzerine gelindi mi ya da odakta mı
  /// (eylemler yalnızca o zaman görünür).
  final Widget Function(bool hoverOrFocus) builder;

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
          child: widget.builder(_hover || widget.focused),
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
