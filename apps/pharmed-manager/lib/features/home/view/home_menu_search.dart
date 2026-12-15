part of 'home_screen.dart';

/// Menü arama (Ctrl K, tasarım G02): yazdıkça ekran adlarında arar;
/// ↑/↓ ile gezilir, Enter açar, Esc kapatır. Arama boşken tüm menüler gruplu.
Future<void> showMenuSearch(BuildContext context) {
  final notifier = context.read<HomeNotifier>();
  return showDialog<void>(
    context: context,
    barrierColor: MedColors.scrim,
    builder: (dialogContext) => ChangeNotifierProvider.value(
      value: notifier,
      // Açılan ekran eylemse (şifre değiştir) dialog ana bağlamda açılsın.
      child: _MenuSearchDialog(onSelect: (item) => _onSelect(context, item)),
    ),
  );
}

class _MenuSearchDialog extends StatefulWidget {
  const _MenuSearchDialog({required this.onSelect});

  final ValueChanged<MenuItem> onSelect;

  @override
  State<_MenuSearchDialog> createState() => _MenuSearchDialogState();
}

class _MenuSearchDialogState extends State<_MenuSearchDialog> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  String _query = '';
  int _highlight = 0;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Türkçe büyük/küçük harf ve aksanlardan bağımsız karşılaştırma.
  static String _fold(String s) {
    const map = {'ı': 'i', 'İ': 'i', 'ş': 's', 'Ş': 's', 'ğ': 'g', 'Ğ': 'g', 'ü': 'u', 'Ü': 'u', 'ö': 'o', 'Ö': 'o', 'ç': 'c', 'Ç': 'c', 'I': 'i'};
    final b = StringBuffer();
    for (final ch in s.split('')) {
      b.write(map[ch] ?? ch.toLowerCase());
    }
    return b.toString();
  }

  List<MenuItem> _matches(HomeNotifier notifier, Locale locale) {
    final q = _fold(_query.trim());
    if (q.isEmpty) return notifier.navigableMenus;
    return [
      for (final m in notifier.navigableMenus)
        if (_fold(m.localizedName(locale)).contains(q) ||
            _fold(notifier.parentOf(m)?.localizedName(locale) ?? '').contains(q))
          m,
    ];
  }

  void _open(MenuItem item) {
    Navigator.of(context).pop();
    widget.onSelect(item);
  }

  KeyEventResult _onKey(List<MenuItem> items, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    if (items.isEmpty) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(() => _highlight = (_highlight + 1) % items.length);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(() => _highlight = (_highlight - 1 + items.length) % items.length);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter || event.logicalKey == LogicalKeyboardKey.numpadEnter) {
      _open(items[_highlight.clamp(0, items.length - 1)]);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<HomeNotifier>();
    final locale = Localizations.localeOf(context);
    final l10n = context.l10n;
    final items = _matches(notifier, locale);
    final searching = _query.trim().isNotEmpty;

    return Align(
      alignment: const Alignment(0, -0.55),
      child: Material(
        color: MedColors.surface,
        elevation: 12,
        shadowColor: MedColors.shadowDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: MedColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          width: 560,
          height: 460,
          child: Column(
            children: [
              Focus(
                onKeyEvent: (_, event) => _onKey(items, event),
                child: Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: MedColors.border2))),
                  child: Row(
                    children: [
                      Icon(PhosphorIcons.magnifyingGlass(), size: 18, color: MedColors.text3),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          autofocus: true,
                          onChanged: (v) => setState(() {
                            _query = v;
                            _highlight = 0;
                          }),
                          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: l10n.managerShell_menuSearchHint,
                            hintStyle: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text4),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      const _KeyHint('Esc'),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: Text(
                          l10n.managerShell_menuSearchEmpty,
                          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                        ),
                      )
                    : ListView(
                        controller: _scroll,
                        padding: const EdgeInsets.all(8),
                        children: [
                          _SectionLabel(searching ? l10n.managerShell_menuSearchMatches : l10n.managerShell_menuSearchAll),
                          for (var i = 0; i < items.length; i++)
                            _ResultRow(
                              label: items[i].localizedName(locale),
                              group: notifier.parentOf(items[i])?.localizedName(locale),
                              highlighted: i == _highlight,
                              onHover: () => setState(() => _highlight = i),
                              onTap: () => _open(items[i]),
                            ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
    child: Text(
      text,
      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 11, fontWeight: FontWeight.w600, color: MedColors.text3, letterSpacing: 0.4),
    ),
  );
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.label,
    required this.group,
    required this.highlighted,
    required this.onHover,
    required this.onTap,
  });

  final String label;
  final String? group;
  final bool highlighted;
  final VoidCallback onHover;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => onHover(),
      child: Material(
        color: highlighted ? MedColors.blueLight : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: SizedBox(
            height: 38,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 14,
                        fontWeight: highlighted ? FontWeight.w600 : FontWeight.w400,
                        color: highlighted ? MedColors.blueText : MedColors.text,
                      ),
                    ),
                  ),
                  if (group != null)
                    Text(group!, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text3)),
                  if (highlighted) ...[const SizedBox(width: 10), const _KeyHint('Enter')],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KeyHint extends StatelessWidget {
  const _KeyHint(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(border: Border.all(color: MedColors.border), borderRadius: BorderRadius.circular(4)),
    child: Text(label, style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 11, color: MedColors.text3)),
  );
}
