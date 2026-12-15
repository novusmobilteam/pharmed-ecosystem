import 'dart:async';

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../core/core.dart';

/// Tanım dialogunun bir tip için ihtiyaç duyduğu her şey (G15: "Etken Madde,
/// Farmasötik Form, İlaç Sınıfı, İlaç Tipi, Birim, Malzeme Tipi aynı bileşen").
class DefinitionAdapter<T> {
  const DefinitionAdapter({
    required this.title,
    required this.selectTitle,
    required this.icon,
    required this.fetch,
    required this.create,
    required this.update,
    required this.delete,
    required this.idOf,
    required this.nameOf,
    required this.isActiveOf,
    required this.build,
  });

  final String title;
  final String selectTitle;
  final IconData icon;
  final Future<Result<ApiResponse<List<T>>>> Function(PagedQueryParams params) fetch;
  final Future<Result<void>> Function(T item) create;
  final Future<Result<void>> Function(T item) update;
  final Future<Result<void>> Function(T item) delete;
  final int? Function(T item) idOf;
  final String Function(T item) nameOf;
  final bool Function(T item) isActiveOf;

  /// [base] null → yeni kayıt.
  final T Function(T? base, String name, bool active) build;
}

/// Tanım dialogunu açar. [forSelection] true ise "Seç ve kapat" ile seçilen
/// kayıt döner (çift tık da seçer); değilse yalnızca yönetim.
Future<T?> showDefinitionDialog<T extends Object>(
  BuildContext context, {
  required DefinitionAdapter<T> adapter,
  bool forSelection = false,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) => ChangeNotifierProvider(
      create: (_) => DefinitionController<T>(adapter)..load(),
      child: _DefinitionDialog<T>(adapter: adapter, forSelection: forSelection),
    ),
  );
}

/// Liste + form durumu. Liste sunucuda aranır, kaydırdıkça sayfa eklenir.
class DefinitionController<T extends Object> extends ChangeNotifier {
  DefinitionController(this.adapter);

  final DefinitionAdapter<T> adapter;

  static const int pageSize = 50;

  List<T> _items = [];
  List<T> get items => _items;
  int _total = 0;
  bool get hasMore => _items.length < _total;

  bool _loading = false;
  bool get loading => _loading;
  bool _loadingMore = false;
  String? _loadError;
  String? get loadError => _loadError;

  String _query = '';
  Timer? _debounce;
  int _generation = 0;

  /// Seçili (düzenlenen) kayıt; null → yeni kayıt formu.
  T? _selected;
  T? get selected => _selected;

  String _name = '';
  String get name => _name;
  bool _active = true;
  bool get active => _active;

  bool _saving = false;
  bool get saving => _saving;
  bool _deleting = false;
  bool get deleting => _deleting;

  bool _disposed = false;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> load() async {
    final gen = ++_generation;
    _loading = true;
    _loadError = null;
    _notify();
    final result = await adapter.fetch(PagedQueryParams(skip: 0, take: pageSize, searchQuery: _query));
    if (_disposed || gen != _generation) return;
    result.when(
      ok: (r) {
        _items = [...?r.data];
        _total = r.totalCount ?? _items.length;
      },
      error: (e) => _loadError = e.message,
    );
    _loading = false;
    // Seçili kayıt listede güncellendiyse yenisini kullan.
    final sel = _selected;
    if (sel != null) {
      _selected = _items.where((i) => adapter.idOf(i) == adapter.idOf(sel)).firstOrNull ?? sel;
    }
    _notify();
  }

  Future<void> loadMore() async {
    if (_loadingMore || _loading || !hasMore) return;
    _loadingMore = true;
    final gen = _generation;
    final result = await adapter.fetch(PagedQueryParams(skip: _items.length, take: pageSize, searchQuery: _query));
    _loadingMore = false;
    if (_disposed || gen != _generation) return;
    result.when(ok: (r) => _items = [..._items, ...?r.data], error: (_) {});
    _notify();
  }

  void search(String query) {
    _query = query.trim();
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), load);
  }

  void select(T item) {
    _selected = item;
    _name = adapter.nameOf(item);
    _active = adapter.isActiveOf(item);
    _notify();
  }

  void startNew() {
    _selected = null;
    _name = '';
    _active = true;
    _notify();
  }

  void setName(String v) {
    _name = v;
    _notify();
  }

  void setActive(bool v) {
    _active = v;
    _notify();
  }

  /// Kaydeder; hata mesajı ya da null döner.
  Future<String?> save() async {
    if (_saving) return null;
    _saving = true;
    _notify();
    final entity = adapter.build(_selected, _name.trim(), _active);
    final isNew = _selected == null;
    final result = isNew ? await adapter.create(entity) : await adapter.update(entity);
    _saving = false;
    if (_disposed) return null;
    final error = result.when(ok: (_) => null, error: (e) => e.message);
    if (error == null) {
      await load();
      // Yeni kayıt: listede adıyla bulunursa seçili kalır.
      if (isNew) {
        final name = _name.trim();
        final created = _items.where((i) => adapter.nameOf(i) == name);
        if (created.isNotEmpty) select(created.first);
      }
    }
    _notify();
    return error;
  }

  Future<String?> deleteSelected() async {
    final sel = _selected;
    if (sel == null || _deleting) return null;
    _deleting = true;
    _notify();
    final result = await adapter.delete(sel);
    _deleting = false;
    if (_disposed) return null;
    final error = result.when(ok: (_) => null, error: (e) => e.message);
    if (error == null) {
      startNew();
      await load();
    }
    _notify();
    return error;
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    super.dispose();
  }
}

class _DefinitionDialog<T extends Object> extends StatefulWidget {
  const _DefinitionDialog({required this.adapter, required this.forSelection});

  final DefinitionAdapter<T> adapter;
  final bool forSelection;

  @override
  State<_DefinitionDialog<T>> createState() => _DefinitionDialogState<T>();
}

class _DefinitionDialogState<T extends Object> extends State<_DefinitionDialog<T>> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _scroll = ScrollController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 200) context.read<DefinitionController<T>>().loadMore();
    });
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _syncName(DefinitionController<T> c) {
    if (_nameCtrl.text != c.name) {
      _nameCtrl.value = TextEditingValue(text: c.name, selection: TextSelection.collapsed(offset: c.name.length));
    }
  }

  Future<void> _save(DefinitionController<T> c) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _error = null);
    final error = await c.save();
    if (!mounted) return;
    if (error != null) {
      setState(() => _error = error);
    } else {
      MessageUtils.showSuccessSnackbar(context, context.l10n.common_operationSuccessMessage);
    }
  }

  void _delete(DefinitionController<T> c) {
    MessageUtils.showConfirmDeleteDialog(
      context: context,
      onConfirm: () async {
        final error = await c.deleteSelected();
        if (!mounted) return;
        setState(() => _error = error);
      },
    );
  }

  void _pick(T item) {
    if (widget.forSelection && widget.adapter.isActiveOf(item)) Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.watch<DefinitionController<T>>();
    final a = widget.adapter;
    _syncName(c);
    final sel = c.selected;
    final busy = c.saving || c.deleting;
    final canPick = widget.forSelection && sel != null && a.isActiveOf(sel);

    return MedDialog(
      width: 760,
      icon: a.icon,
      title: widget.forSelection ? a.selectTitle : a.title,
      onClose: () => Navigator.of(context).pop(),
      padded: false,
      child: SizedBox(
        height: 460,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Liste ──
                  Container(
                    width: 300,
                    decoration: const BoxDecoration(border: Border(right: BorderSide(color: MedColors.border2))),
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        MedSearchField(hintText: l10n.defDialog_searchHint, width: 272, onChanged: c.search),
                        const SizedBox(height: 8),
                        Expanded(child: _buildList(c)),
                      ],
                    ),
                  ),
                  // ── Form ──
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              sel == null ? l10n.defDialog_newItemTitle : a.nameOf(sel),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: MedFonts.sans,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: MedColors.text,
                              ),
                            ),
                            const SizedBox(height: 14),
                            if (_error != null) ...[
                              MedBanner(title: _error!, tone: MedTone.error),
                              const SizedBox(height: 12),
                            ],
                            MedTextInputField(
                              controller: _nameCtrl,
                              label: '${l10n.defDialog_nameLabel} *',
                              validator: Validators.cannotBlankValidator,
                              onChanged: (v) => c.setName(v ?? ''),
                              onFieldSubmitted: (_) => _save(c),
                            ),
                            const SizedBox(height: 16),
                            MedToggle(value: c.active, onChanged: c.setActive, label: l10n.defDialog_activeLabel),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ── Alt çubuk ──
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 20, 14),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: MedColors.border2))),
              child: Row(
                spacing: 8,
                children: [
                  if (sel != null)
                    MedButton(
                      label: l10n.common_deleteTooltip,
                      variant: MedButtonVariant.danger,
                      size: MedButtonSize.sm,
                      isLoading: c.deleting,
                      prefixIcon: Icon(PhosphorIcons.trash(), size: 14, color: Colors.white),
                      onPressed: busy ? null : () => _delete(c),
                    ),
                  const Spacer(),
                  MedButton(
                    label: l10n.defDialog_new,
                    variant: MedButtonVariant.secondary,
                    size: MedButtonSize.sm,
                    prefixIcon: Icon(PhosphorIcons.plus(), size: 14),
                    onPressed: busy
                        ? null
                        : () {
                            setState(() => _error = null);
                            c.startNew();
                          },
                  ),
                  MedButton(
                    label: l10n.common_saveButton,
                    variant: widget.forSelection ? MedButtonVariant.secondary : MedButtonVariant.primary,
                    size: MedButtonSize.sm,
                    isLoading: c.saving,
                    onPressed: busy ? null : () => _save(c),
                  ),
                  if (widget.forSelection)
                    MedButton(
                      label: l10n.defDialog_selectAndClose,
                      size: MedButtonSize.sm,
                      prefixIcon: Icon(PhosphorIcons.check(), size: 14, color: Colors.white),
                      onPressed: canPick && !busy ? () => Navigator.of(context).pop(sel) : null,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(DefinitionController<T> c) {
    final l10n = context.l10n;
    final a = widget.adapter;
    if (c.loading && c.items.isEmpty) {
      return const Center(child: SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2)));
    }
    if (c.loadError != null && c.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              c.loadError!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12.5, color: MedColors.text3),
            ),
            const SizedBox(height: 8),
            MedButton(
              label: l10n.common_retryButton,
              size: MedButtonSize.sm,
              variant: MedButtonVariant.secondary,
              onPressed: c.load,
            ),
          ],
        ),
      );
    }
    if (c.items.isEmpty) {
      return Center(
        child: Text(
          l10n.managerDash_empty,
          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text4),
        ),
      );
    }
    final selId = c.selected == null ? null : a.idOf(c.selected as T);
    return ListView.builder(
      controller: _scroll,
      itemCount: c.items.length,
      itemBuilder: (context, i) {
        final item = c.items[i];
        final selected = selId != null && a.idOf(item) == selId;
        final active = a.isActiveOf(item);
        return Material(
          color: selected ? MedColors.blueLight : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () {
              setState(() => _error = null);
              c.select(item);
            },
            onDoubleTap: () => _pick(item),
            child: Container(
              constraints: const BoxConstraints(minHeight: 36),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      a.nameOf(item),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 13,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                        color: active ? (selected ? MedColors.blueText : MedColors.text) : MedColors.text4,
                      ),
                    ),
                  ),
                  if (!active) MedStatusPill(label: l10n.defDialog_inactive),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
