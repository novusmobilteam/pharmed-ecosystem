import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

// ─────────────────────────────────────────────────────────────────
// MedTouchTable — client dokunmatik tablo
// [SWREQ-UI-TABLE-001] [SWREQ-UI-TABLE-003]
//
// Claude Design "Rapor – Client tablo kiti". Manager'daki MedDataGrid'den
// ayrı bir bileşendir; sütun tanımı (MedColumn), sıralama (MedSort) ve
// sonsuz kaydırma modelini onunla paylaşır.
//
// 1. Başlık 52 px, satır en az 64 px (iki satırlı hücrede 72'ye uzar).
// 2. Sıralama tüm başlık hücresine dokunarak; sıralanabilir sütunda soluk ok,
//    aktif sütun mavi ve yönü belli. Aynı anda tek sütun.
// 3. En fazla 6–7 sütun, yatay kaydırma yok. İkincil bilgi ana değerin altına.
// 4. Satıra dokunmak detayı açar (MedTableDetailLayout: sağda 460 px panel).
//    Çoklu seçim için solda 44 px işaret kutusu.
// 5. Sayfalama yok, sonsuz kaydırma. Altta kayıt sayısı ve "Başa dön".
//    Yeni sayfa yüklenirken tablo kilitlenmez, altta spinner döner.
// 6. Durumlar: iskelet, sonuç yok (filtreleri temizle), hata (yeniden dene).
//
// Sıralama ve sayfalama sunucudadır; tablo kontrollüdür.
//
// Sınıf: Class A (görsel)
// ─────────────────────────────────────────────────────────────────

class MedTouchTable<T> extends StatefulWidget {
  const MedTouchTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.rowKey,
    this.sort,
    this.onSortChanged,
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
    this.errorTitle,
    this.errorMessage,
    this.onRetry,
    this.emptyTitle,
    this.emptyMessage,
    this.onClearFilters,
    this.scrollController,
    this.footerLabel,
  }) : assert(columns.length <= 7, 'Dokunmatik tabloda en fazla 7 sütun (tasarım kuralı).');

  final List<MedColumn<T>> columns;
  final List<T> rows;

  /// Satırın kararlı kimliği (seçim ve detay vurgusu için).
  final Object Function(T row) rowKey;

  final MedSort? sort;
  final ValueChanged<MedSort>? onSortChanged;

  /// Satıra dokunma — genellikle detay panelini açar.
  final ValueChanged<T>? onRowTap;

  /// Detayı açık satır (vurgulu gösterilir).
  final Object? activeRowKey;

  /// Solda 44 px işaret kutusu sütunu.
  final bool selectable;
  final Set<Object> selectedKeys;
  final ValueChanged<Set<Object>>? onSelectionChanged;

  /// Sunucudaki toplam kayıt (alt bilgide).
  final int? totalCount;
  final bool hasMore;

  /// İlk yükleme (satır yokken iskelet gösterilir).
  final bool isLoading;

  /// Sıradaki sayfa yükleniyor (altta spinner).
  final bool isLoadingMore;
  final VoidCallback? onLoadMore;

  final bool hasError;
  final String? errorTitle;
  final String? errorMessage;
  final VoidCallback? onRetry;

  final String? emptyTitle;
  final String? emptyMessage;

  /// Verilirse boş durumda "Filtreleri temizle" düğmesi çıkar.
  final VoidCallback? onClearFilters;

  final ScrollController? scrollController;

  /// Alt bilgideki metin. null → "N kayıttan M tanesi gösteriliyor".
  final String? footerLabel;

  static const double headerHeight = 52;
  static const double rowMinHeight = 64;
  static const double checkboxColumnWidth = 44;
  static const double horizontalPadding = 20;
  static const double columnGap = 20;

  @override
  State<MedTouchTable<T>> createState() => _MedTouchTableState<T>();
}

class _MedTouchTableState<T> extends State<MedTouchTable<T>> {
  late final ScrollController _scroll = widget.scrollController ?? ScrollController();

  @override
  void dispose() {
    if (widget.scrollController == null) _scroll.dispose();
    super.dispose();
  }

  void _toggleRow(Object key) {
    final next = {...widget.selectedKeys};
    if (!next.remove(key)) next.add(key);
    widget.onSelectionChanged?.call(next);
  }

  void _toggleAll() {
    final keys = widget.rows.map(widget.rowKey).toSet();
    final allSelected = keys.isNotEmpty && keys.every(widget.selectedKeys.contains);
    widget.onSelectionChanged?.call(allSelected ? <Object>{} : {...widget.selectedKeys, ...keys});
  }

  /// Satır düzeni: işaret kutusu + sütunlar, 20 px aralıkla.
  Widget _rowLayout(List<Widget> cells, {Widget? leading}) {
    final children = <Widget>[];
    if (widget.selectable) {
      children.add(SizedBox(width: MedTouchTable.checkboxColumnWidth, child: leading));
    }
    for (var i = 0; i < widget.columns.length; i++) {
      if (children.isNotEmpty) children.add(const SizedBox(width: MedTouchTable.columnGap));
      final col = widget.columns[i];
      final aligned = Align(alignment: _alignment(col.align), child: cells[i]);
      children.add(
        col.isFixed
            ? SizedBox(width: col.width, child: aligned)
            : Expanded(flex: (col.flex * 100).round(), child: aligned),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: MedTouchTable.horizontalPadding),
      child: Row(children: children),
    );
  }

  static Alignment _alignment(MedColumnAlign a) => switch (a) {
    MedColumnAlign.start => Alignment.centerLeft,
    MedColumnAlign.center => Alignment.center,
    MedColumnAlign.end => Alignment.centerRight,
  };

  Widget _header() {
    final keys = widget.rows.map(widget.rowKey).toSet();
    final selectedHere = keys.where(widget.selectedKeys.contains).length;
    final MedTableCheckState headState = selectedHere == 0
        ? MedTableCheckState.none
        : (selectedHere == keys.length ? MedTableCheckState.all : MedTableCheckState.partial);

    return Container(
      height: MedTouchTable.headerHeight,
      decoration: const BoxDecoration(
        color: MedColors.surface2,
        border: Border(bottom: BorderSide(color: MedColors.border)),
      ),
      child: _rowLayout(
        [for (final c in widget.columns) _TouchHeaderCell(column: c, sort: widget.sort, onSort: widget.onSortChanged)],
        leading: widget.selectable
            ? MedTableCheckbox(state: headState, onTap: widget.rows.isEmpty ? null : _toggleAll)
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = medTableViewState(
      isEmpty: widget.rows.isEmpty,
      isLoading: widget.isLoading,
      hasError: widget.hasError,
    );

    final Widget body = switch (state) {
      MedTableViewState.loading => SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: MedTableSkeletonRows(
          cellWidths: [
            if (widget.selectable) MedTouchTable.checkboxColumnWidth,
            for (final c in widget.columns) c.width,
          ],
          rowHeight: MedTouchTable.rowMinHeight,
        ),
      ),
      MedTableViewState.error => MedTableMessage.error(
        context,
        title: widget.errorTitle,
        message: widget.errorMessage,
        onRetry: widget.onRetry,
      ),
      MedTableViewState.empty => MedTableMessage.empty(
        context,
        title: widget.emptyTitle,
        message: widget.emptyMessage,
        onClearFilters: widget.onClearFilters,
      ),
      MedTableViewState.data => NotificationListener<ScrollNotification>(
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
            return _TouchRow(
              selected: widget.selectedKeys.contains(key),
              active: widget.activeRowKey == key,
              onTap: widget.onRowTap == null ? null : () => widget.onRowTap!(row),
              child: _rowLayout(
                [for (final c in widget.columns) c.cellBuilder(context, row)],
                leading: widget.selectable
                    ? MedTableCheckbox(
                        state: widget.selectedKeys.contains(key) ? MedTableCheckState.all : MedTableCheckState.none,
                        onTap: () => _toggleRow(key),
                      )
                    : null,
              ),
            );
          },
        ),
      ),
    };

    final total = widget.totalCount ?? widget.rows.length;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: MedRadius.xl2All,
        boxShadow: MedShadows.sm,
      ),
      foregroundDecoration: BoxDecoration(borderRadius: MedRadius.xl2All, border: Border.all(color: MedColors.border)),
      child: ClipRRect(
        borderRadius: MedRadius.xl2All,
        child: Column(
          children: [
            _header(),
            Expanded(child: body),
            if (state == MedTableViewState.data)
              MedTableFooter(
                label: widget.footerLabel ?? context.l10n.table_showingOfTotal('$total', '${widget.rows.length}'),
                onScrollTop: () {
                  if (_scroll.hasClients) {
                    _scroll.animateTo(0, duration: MedMotion.medium, curve: MedMotion.standard);
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _TouchHeaderCell extends StatelessWidget {
  const _TouchHeaderCell({required this.column, required this.sort, required this.onSort});

  final MedColumn column;
  final MedSort? sort;
  final ValueChanged<MedSort>? onSort;

  @override
  Widget build(BuildContext context) {
    final active = sort?.columnId == column.id;
    final canSort = column.sortable && onSort != null;
    final color = active ? MedColors.blueText : MedColors.text3;

    final label = Text(
      column.title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: MedFonts.mono,
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.2,
        color: color,
      ),
    );

    if (!canSort) return label;

    final IconData arrow = !active
        ? PhosphorIcons.arrowsDownUp()
        : (sort!.descending ? PhosphorIcons.arrowDown() : PhosphorIcons.arrowUp());

    final cell = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: label),
        const SizedBox(width: 6),
        Icon(arrow, size: 14, color: active ? MedColors.blueText : MedColors.text4),
      ],
    );

    return Semantics(
      button: true,
      label: column.title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSort!(medNextSort(sort, column)),
        child: SizedBox(
          height: MedTouchTable.headerHeight,
          // Tüm başlık hücresi dokunma alanıdır.
          child: Align(
            alignment: column.align == MedColumnAlign.end ? Alignment.centerRight : Alignment.centerLeft,
            child: cell,
          ),
        ),
      ),
    );
  }
}

class _TouchRow extends StatefulWidget {
  const _TouchRow({required this.child, required this.selected, required this.active, this.onTap});
  final Widget child;
  final bool selected;
  final bool active;
  final VoidCallback? onTap;

  @override
  State<_TouchRow> createState() => _TouchRowState();
}

class _TouchRowState extends State<_TouchRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.selected || widget.active
        ? MedColors.blueLight
        : (_pressed ? MedColors.surface2 : MedColors.surface);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null ? null : (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: MedMotion.instant,
        constraints: const BoxConstraints(minHeight: MedTouchTable.rowMinHeight),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          border: Border(
            bottom: const BorderSide(color: MedColors.border2),
            left: widget.active
                ? const BorderSide(color: MedColors.blue, width: 3)
                : BorderSide.none,
          ),
        ),
        alignment: Alignment.centerLeft,
        child: widget.child,
      ),
    );
  }
}

/// Tablo işaret kutusu durumu.
enum MedTableCheckState { none, partial, all }

/// 44 px dokunma alanlı, 24 px işaret kutusu (manager'da 16 px).
class MedTableCheckbox extends StatelessWidget {
  const MedTableCheckbox({super.key, required this.state, this.onTap});
  final MedTableCheckState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final box = compact ? 16.0 : 24.0;
    final area = compact ? 28.0 : 44.0;
    final on = state != MedTableCheckState.none;
    return Semantics(
      checked: state == MedTableCheckState.all,
      mixed: state == MedTableCheckState.partial,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: area,
          height: area,
          child: Center(
            child: AnimatedContainer(
              duration: MedMotion.instant,
              width: box,
              height: box,
              decoration: BoxDecoration(
                color: on ? MedColors.blue : MedColors.surface,
                borderRadius: BorderRadius.circular(compact ? 4 : 6),
                border: Border.all(color: on ? MedColors.blue : MedColors.text4, width: compact ? 1.5 : 2),
              ),
              child: on
                  ? Icon(
                      state == MedTableCheckState.partial ? Icons.remove_rounded : Icons.check_rounded,
                      size: compact ? 12 : 18,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tablo + sağda açılan detay paneli (460 px). Panel açılınca tablo daralır,
/// liste görünür kalır.
class MedTableDetailLayout extends StatelessWidget {
  const MedTableDetailLayout({super.key, required this.table, this.detail, this.detailWidth = 460, this.gap = 20});

  final Widget table;

  /// null → panel kapalı.
  final Widget? detail;
  final double detailWidth;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: table),
        AnimatedSwitcher(
          duration: MedMotion.medium,
          transitionBuilder: (child, animation) => SizeTransition(
            sizeFactor: animation,
            axis: Axis.horizontal,
            axisAlignment: -1,
            child: child,
          ),
          child: detail == null
              ? const SizedBox.shrink()
              : Padding(
                  key: const ValueKey('detail'),
                  padding: EdgeInsets.only(left: gap),
                  child: SizedBox(
                    width: detailWidth,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: MedColors.surface,
                        borderRadius: MedRadius.xl2All,
                        boxShadow: MedShadows.sm,
                      ),
                      foregroundDecoration: BoxDecoration(borderRadius: MedRadius.xl2All, border: Border.all(color: MedColors.border)),
                      child: ClipRRect(borderRadius: MedRadius.xl2All, child: detail),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}
