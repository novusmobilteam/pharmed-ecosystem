import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

// ─────────────────────────────────────────────────────────────────
// Tablo araç çubuğu bileşenleri
// [SWREQ-UI-TABLE-002]
//
// Claude Design "Rapor – Client tablo kiti · Araç çubuğu ve toplu işlem"
// ve "Rapor – Manager tablo kiti · GridToolbar".
// Kontroller tek satırda durur: kiosk 52 px, manager 34 px.
//
// - MedDateRangeButton: tarih aralığı düğmesi (dokununca takvim — çağıran açar)
// - MedToolbarSelectButton: "İstasyon · 3 seçili" gibi seçim düğmesi
// - MedSearchField    : hap biçimli arama alanı
// - MedFilterButton   : aktif filtre sayaçlı "Filtreler" düğmesi
// - MedSelectionBar   : satır seçiliyken araç çubuğunun altında toplu işlem
// - MedTableToolbar   : bunları tek satırda dizer
//
// Sayaçlı tür sekmeleri için: MedSegmentedButton(counts: ...)
//
// Sınıf: Class A (görsel)
// ─────────────────────────────────────────────────────────────────

double _controlHeight(bool compact) => compact ? 34 : 52;

/// Dış kenarlı araç çubuğu düğmesi iskeleti (tarih, filtre).
class _ToolbarButton extends StatefulWidget {
  const _ToolbarButton({required this.child, required this.onPressed, this.active = false});
  final Widget child;
  final VoidCallback? onPressed;
  final bool active;

  @override
  State<_ToolbarButton> createState() => _ToolbarButtonState();
}

class _ToolbarButtonState extends State<_ToolbarButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final highlighted = _pressed || widget.active;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onPressed == null ? null : (_) => setState(() => _pressed = true),
        onTapUp: widget.onPressed == null ? null : (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onPressed,
        child: MouseRegion(
          cursor: widget.onPressed == null ? SystemMouseCursors.basic : SystemMouseCursors.click,
          child: AnimatedContainer(
            duration: MedMotion.instant,
            height: _controlHeight(compact),
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 18),
            decoration: BoxDecoration(
              color: highlighted ? MedColors.blueLight : MedColors.surface,
              borderRadius: BorderRadius.circular(compact ? 8 : 12),
              border: Border.all(
                color: highlighted ? MedColors.blueText : MedColors.border,
                width: compact ? 1 : 1.5,
              ),
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Seçim açan araç çubuğu düğmesi: ikon, isteğe bağlı başlık, değer, ok.
/// Manager'da "İstasyon · 3 seçili" gibi; seçim listesini çağıran açar.
class MedToolbarSelectButton extends StatelessWidget {
  const MedToolbarSelectButton({
    super.key,
    required this.icon,
    required this.value,
    required this.onPressed,
    this.title,
  });

  final IconData icon;
  final String value;

  /// Değerin önündeki soluk başlık, ör. "Tarih", "İstasyon".
  final String? title;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final fontSize = compact ? 13.0 : 16.0;
    return _ToolbarButton(
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 15 : 20, color: compact ? MedColors.text3 : MedColors.blueText),
          SizedBox(width: compact ? 8 : 10),
          if (title != null) ...[
            Text(
              title!,
              style: TextStyle(fontFamily: MedFonts.sans, fontSize: fontSize, color: MedColors.text3),
            ),
            SizedBox(width: compact ? 8 : 6),
          ],
          Text(
            value,
            style: TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: MedColors.text,
            ),
          ),
          SizedBox(width: compact ? 8 : 10),
          Icon(PhosphorIcons.caretDown(), size: compact ? 13 : 18, color: MedColors.text3),
        ],
      ),
    );
  }
}

/// Tarih aralığı düğmesi. Takvimi çağıran açar ([onPressed]).
class MedDateRangeButton extends StatelessWidget {
  const MedDateRangeButton({super.key, required this.label, required this.onPressed, this.title});

  /// Biçimlenmiş aralık, ör. "1 – 8 Aralık 2026".
  final String label;

  /// Manager'da etiketin önündeki başlık, ör. "Tarih".
  final String? title;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => MedToolbarSelectButton(
    icon: PhosphorIcons.calendarBlank(),
    title: title,
    value: label,
    onPressed: onPressed,
  );
}

/// Aktif filtre sayaçlı filtre düğmesi.
class MedFilterButton extends StatelessWidget {
  const MedFilterButton({super.key, required this.onPressed, this.activeCount = 0, this.label});

  final VoidCallback? onPressed;
  final int activeCount;

  /// null → "Filtreler".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    return _ToolbarButton(
      onPressed: onPressed,
      active: activeCount > 0 && compact,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(PhosphorIcons.funnelSimple(), size: compact ? 15 : 20, color: MedColors.text2),
          SizedBox(width: compact ? 6 : 10),
          Text(
            label ?? context.l10n.table_filtersButton,
            style: TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: compact ? 13 : 16,
              fontWeight: FontWeight.w600,
              color: MedColors.text2,
            ),
          ),
          if (activeCount > 0) ...[
            SizedBox(width: compact ? 6 : 10),
            MedCountBadge(count: activeCount, tone: MedTone.info),
          ],
        ],
      ),
    );
  }
}

/// Hap biçimli arama alanı (kiosk 52 px, manager 34 px).
class MedSearchField extends StatefulWidget {
  const MedSearchField({
    super.key,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.hintText,
    this.width,
    this.focusNode,
    this.onTap,
    this.readOnly = false,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? hintText;

  /// null → kiosk 320, manager 240.
  final double? width;
  final FocusNode? focusNode;

  /// Client'ta ekran klavyesini açmak için.
  final VoidCallback? onTap;

  /// Client'ta sistem klavyesi istenmediğinde (ekran klavyesi yazar).
  final bool readOnly;

  @override
  State<MedSearchField> createState() => _MedSearchFieldState();
}

class _MedSearchFieldState extends State<MedSearchField> {
  late final TextEditingController _controller = widget.controller ?? TextEditingController();
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() => setState(() => _focused = _focus.hasFocus);

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    if (widget.controller == null) _controller.dispose();
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final h = _controlHeight(compact);
    return SizedBox(
      width: widget.width ?? (compact ? 240 : 320),
      height: h,
      child: AnimatedContainer(
        duration: MedMotion.fast,
        decoration: BoxDecoration(
          color: MedColors.surface,
          borderRadius: BorderRadius.circular(h / 2),
          border: Border.all(
            color: _focused ? MedColors.blue : MedColors.border,
            width: compact ? 1 : 1.5,
          ),
          boxShadow: _focused ? const [BoxShadow(color: Color(0x1F1A6FD8), spreadRadius: 3)] : null,
        ),
        child: Row(
          children: [
            SizedBox(width: compact ? 10 : 16),
            Icon(PhosphorIcons.magnifyingGlass(), size: compact ? 15 : 20, color: MedColors.text3),
            SizedBox(width: compact ? 6 : 12),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                readOnly: widget.readOnly,
                onTap: widget.onTap,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                style: TextStyle(fontFamily: MedFonts.sans, fontSize: compact ? 13 : 16, color: MedColors.text),
                cursorColor: MedColors.blue,
                textAlignVertical: TextAlignVertical.center,
                // Uygulama temasındaki inputDecorationTheme kenarları hap kutusunun
                // içine sızmasın: tüm kenar durumları açıkça kapatılır.
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  hintText: widget.hintText ?? context.l10n.common_searchHint,
                  hintStyle: TextStyle(fontFamily: MedFonts.sans, fontSize: compact ? 13 : 16, color: MedColors.text4),
                ),
              ),
            ),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _controller,
              builder: (context, value, _) => value.text.isEmpty
                  ? SizedBox(width: compact ? 10 : 16)
                  : MedIconButton(
                      icon: PhosphorIcons.x(),
                      tooltip: context.l10n.common_clearButton,
                      size: MedButtonSize.sm,
                      variant: MedButtonVariant.text,
                      onPressed: () {
                        _controller.clear();
                        widget.onChanged?.call('');
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Satır seçiliyken görünen toplu işlem çubuğu.
class MedSelectionBar extends StatelessWidget {
  const MedSelectionBar({
    super.key,
    required this.selectedCount,
    required this.onClear,
    this.actions = const [],
    this.label,
  });

  final int selectedCount;
  final VoidCallback onClear;

  /// Sağdaki toplu işlem düğmeleri (MedButton).
  final List<Widget> actions;

  /// null → "{n} kalem seçildi".
  final String? label;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    return Container(
      height: compact ? 44 : 64,
      padding: EdgeInsets.fromLTRB(compact ? 12 : 20, 0, compact ? 8 : 12, 0),
      decoration: BoxDecoration(
        color: MedColors.blueLight,
        borderRadius: BorderRadius.circular(compact ? 10 : 14),
        border: Border.all(color: MedColors.blueText, width: compact ? 1 : 1.5),
      ),
      child: Row(
        children: [
          Icon(PhosphorIcons.checkSquare(PhosphorIconsStyle.fill), size: compact ? 16 : 22, color: MedColors.blueText),
          SizedBox(width: compact ? 10 : 16),
          Text(
            label ?? context.l10n.table_itemsSelected('$selectedCount'),
            style: TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: compact ? 13 : 17,
              fontWeight: FontWeight.w600,
              color: MedColors.text,
            ),
          ),
          SizedBox(width: compact ? 6 : 8),
          MedButton(
            label: context.l10n.table_clearSelection,
            variant: MedButtonVariant.text,
            size: MedButtonSize.sm,
            onPressed: onClear,
          ),
          const Spacer(),
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) SizedBox(width: compact ? 8 : 12),
            actions[i],
          ],
        ],
      ),
    );
  }
}

/// Araç çubuğu satırı: soldan sağa kontroller, en sağda [trailing].
class MedTableToolbar extends StatelessWidget {
  const MedTableToolbar({super.key, required this.children, this.trailing = const []});

  final List<Widget> children;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final gap = compact ? 8.0 : 12.0;
    return SizedBox(
      height: _controlHeight(compact),
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(width: gap), children[i]],
          const Spacer(),
          for (var i = 0; i < trailing.length; i++) ...[if (i > 0) SizedBox(width: gap), trailing[i]],
        ],
      ),
    );
  }
}
