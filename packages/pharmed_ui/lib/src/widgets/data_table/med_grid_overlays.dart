import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

// ─────────────────────────────────────────────────────────────────
// MedDataGrid yüzen öğeleri: popover, bağlam menüsü, sütun filtresi
// [SWREQ-UI-TABLE-004]
//
// Claude Design "Rapor – Manager tablo kiti · Başlık, hücre ve açılır
// öğeler". Filtre ve sağ tık menüsü tablonun üstünde yüzer; aynı anda tek
// menü açık kalır (her biri modal rota olarak açılır, dışarı tıklamak kapatır).
//
// Sınıf: Class A (görsel)
// ─────────────────────────────────────────────────────────────────

/// [anchor] (genel koordinat) altında yüzen bir kutu açar. Ekranın altına
/// sığmazsa üstte, sağına sığmazsa sola kayarak açılır.
Future<R?> showMedPopover<R>(
  BuildContext context, {
  required Rect anchor,
  required WidgetBuilder builder,
  double width = 240,
}) {
  return Navigator.of(context).push<R>(
    _PopoverRoute<R>(
      anchor: anchor,
      width: width,
      builder: builder,
      capturedThemes: InheritedTheme.capture(from: context, to: Navigator.of(context).context),
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    ),
  );
}

class _PopoverRoute<R> extends PopupRoute<R> {
  _PopoverRoute({
    required this.anchor,
    required this.width,
    required this.builder,
    required this.capturedThemes,
    required this.barrierLabel,
  });

  final Rect anchor;
  final double width;
  final WidgetBuilder builder;
  final CapturedThemes capturedThemes;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => MedMotion.instant;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation) {
    return capturedThemes.wrap(
      CustomSingleChildLayout(
        delegate: _PopoverLayout(anchor),
        child: FadeTransition(
          opacity: animation,
          child: SizedBox(
            width: width,
            child: Material(
              type: MaterialType.transparency,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: MedColors.surface,
                  borderRadius: MedRadius.midAll,
                  border: Border.all(color: MedColors.border),
                  boxShadow: MedShadows.lg,
                ),
                child: ClipRRect(borderRadius: MedRadius.midAll, child: Builder(builder: builder)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PopoverLayout extends SingleChildLayoutDelegate {
  _PopoverLayout(this.anchor);
  final Rect anchor;
  static const double _gap = 4;
  static const double _margin = 8;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.loose(constraints.biggest).deflate(const EdgeInsets.all(_margin));

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    var x = anchor.left;
    if (x + childSize.width > size.width - _margin) x = size.width - _margin - childSize.width;
    var y = anchor.bottom + _gap;
    if (y + childSize.height > size.height - _margin) {
      final above = anchor.top - _gap - childSize.height;
      y = above >= _margin ? above : size.height - _margin - childSize.height;
    }
    return Offset(x.clamp(_margin, size.width), y.clamp(_margin, size.height));
  }

  @override
  bool shouldRelayout(_PopoverLayout old) => old.anchor != anchor;
}

/// Bağlam menüsü öğesi (sağ tık / üç nokta).
class MedGridMenuItem {
  const MedGridMenuItem({
    required this.label,
    required this.onSelected,
    this.icon,
    this.shortcutLabel,
    this.activator,
    this.destructive = false,
    this.dividerBefore = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onSelected;

  /// Sağda gösterilen kısayol metni, ör. "Ctrl+P".
  final String? shortcutLabel;

  /// Odaktaki satırda bu tuş kombinasyonu öğeyi çalıştırır.
  final ShortcutActivator? activator;

  /// Kırmızı (geri alınamaz eylem).
  final bool destructive;
  final bool dividerBefore;
}

/// Bağlam menüsünü [anchor] altında açar; seçilen öğeyi çalıştırır.
Future<void> showMedGridMenu(BuildContext context, {required Rect anchor, required List<MedGridMenuItem> items}) async {
  final chosen = await showMedPopover<MedGridMenuItem>(
    context,
    anchor: anchor,
    width: 248,
    builder: (ctx) => _GridMenu(items: items),
  );
  chosen?.onSelected();
}

class _GridMenu extends StatelessWidget {
  const _GridMenu({required this.items});
  final List<MedGridMenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in items) ...[
            if (item.dividerBefore)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Divider(height: 1, thickness: 1, color: MedColors.border2),
              ),
            _GridMenuTile(item: item, onTap: () => Navigator.of(context).pop(item)),
          ],
        ],
      ),
    );
  }
}

class _GridMenuTile extends StatefulWidget {
  const _GridMenuTile({required this.item, required this.onTap});
  final MedGridMenuItem item;
  final VoidCallback onTap;

  @override
  State<_GridMenuTile> createState() => _GridMenuTileState();
}

class _GridMenuTileState extends State<_GridMenuTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.item.destructive ? MedColors.redText : MedColors.text;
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
            color: _hover ? MedColors.rowHover : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              if (widget.item.icon != null) ...[
                Icon(widget.item.icon, size: 15, color: widget.item.destructive ? MedColors.redText : MedColors.text3),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  widget.item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: color),
                ),
              ),
              if (widget.item.shortcutLabel != null)
                Text(
                  widget.item.shortcutLabel!,
                  style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 11, color: MedColors.text3),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sütun başı değer filtresini açar. Uygula → yeni seçim; Temizle → boş
/// küme; dışarı tıklama → null (değişiklik yok).
Future<Set<Object>?> showMedColumnFilter(
  BuildContext context, {
  required Rect anchor,
  required String title,
  required MedColumnFilter filter,
  required Set<Object> selected,
}) {
  return showMedPopover<Set<Object>>(
    context,
    anchor: anchor,
    width: 224,
    builder: (ctx) => _ColumnFilterPanel(title: title, filter: filter, initial: selected),
  );
}

class _ColumnFilterPanel extends StatefulWidget {
  const _ColumnFilterPanel({required this.title, required this.filter, required this.initial});
  final String title;
  final MedColumnFilter filter;
  final Set<Object> initial;

  @override
  State<_ColumnFilterPanel> createState() => _ColumnFilterPanelState();
}

class _ColumnFilterPanelState extends State<_ColumnFilterPanel> {
  late final Set<Object> _selected = {...widget.initial};
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final options = q.isEmpty
        ? widget.filter.options
        : widget.filter.options.where((o) => o.label.toLowerCase().contains(q)).toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            widget.title,
            style: const TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
              color: MedColors.text3,
            ),
          ),
        ),
        if (widget.filter.options.length > 6)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
            child: MedSearchField(width: double.infinity, onChanged: (v) => setState(() => _query = v)),
          ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 260),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            children: [
              for (final o in options)
                _FilterOptionTile(
                  option: o,
                  checked: _selected.contains(o.value),
                  onTap: () => setState(() {
                    if (!_selected.remove(o.value)) _selected.add(o.value);
                  }),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: MedColors.border2))),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              MedButton(
                label: context.l10n.common_clearButton,
                variant: MedButtonVariant.text,
                size: MedButtonSize.sm,
                onPressed: () => Navigator.of(context).pop(<Object>{}),
              ),
              MedButton(
                label: context.l10n.table_applyButton,
                size: MedButtonSize.sm,
                onPressed: () => Navigator.of(context).pop(_selected),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterOptionTile extends StatefulWidget {
  const _FilterOptionTile({required this.option, required this.checked, required this.onTap});
  final MedColumnFilterOption option;
  final bool checked;
  final VoidCallback onTap;

  @override
  State<_FilterOptionTile> createState() => _FilterOptionTileState();
}

class _FilterOptionTileState extends State<_FilterOptionTile> {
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
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: _hover ? MedColors.rowHover : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              MedGridCheckbox(checked: widget.checked),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text),
                ),
              ),
              if (widget.option.count != null)
                Text(
                  '${widget.option.count}',
                  style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: MedColors.text3),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 16 px masaüstü işaret kutusu (yalnızca görünüm).
class MedGridCheckbox extends StatelessWidget {
  const MedGridCheckbox({super.key, required this.checked, this.partial = false});
  final bool checked;
  final bool partial;

  @override
  Widget build(BuildContext context) {
    final on = checked || partial;
    return AnimatedContainer(
      duration: MedMotion.instant,
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: on ? MedColors.blue : MedColors.surface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: on ? MedColors.blue : MedColors.checkboxBorder, width: 1.5),
      ),
      child: on
          ? Icon(partial ? Icons.remove_rounded : Icons.check_rounded, size: 12, color: Colors.white)
          : null,
    );
  }
}

/// Bir widget'ın ekrandaki dikdörtgeni (popover çapası için).
Rect medGlobalRect(BuildContext context) {
  final box = context.findRenderObject()! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Masaüstü satırı için Ctrl (Windows/Linux) ya da Cmd (macOS) basılı mı.
bool medIsControlPressed() =>
    HardwareKeyboard.instance.isControlPressed || HardwareKeyboard.instance.isMetaPressed;

/// Menü ikonları için kısa yol.
abstract final class MedGridIcons {
  static IconData get detail => PhosphorIcons.eye();
  static IconData get more => PhosphorIcons.dotsThreeVertical();
  static IconData get print => PhosphorIcons.printer();
  static IconData get export => PhosphorIcons.export();
  static IconData get filter => PhosphorIcons.funnelSimple();
  static IconData get cancel => PhosphorIcons.prohibit();
}
