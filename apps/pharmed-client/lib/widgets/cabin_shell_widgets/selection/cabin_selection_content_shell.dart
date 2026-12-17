// Master kabin seçim ekranlarının (dolum, sayım...) sağ slotunun içerik
// kabuğu. MasterRefillSelectionPanel'in dış Container'ından çıkarıldı —
// hangi içeriğin (ilaç grid'i, çekmece rehberi vb.) gösterileceğini bilmiyor,
// tamamen slot tabanlı.

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../widgets.dart';

class CabinSelectionContentShell extends StatelessWidget {
  const CabinSelectionContentShell({
    super.key,
    this.extra,
    this.content,
    this.footer,
    required this.searchQuery,
    required this.onSearchQueryChanged,
    this.searchHint,
    this.isLoading = false,
    this.isEmpty = false,
    this.loadingMessage,
    this.emptyMessage,
    this.menu,
    this.menuTrailing,
    this.showSearch = true,
    this.footerLeading,
  }) : assert(isLoading || isEmpty || content != null, 'content is required unless isLoading or isEmpty is true');

  /// Genelde [CabinSelectionHeader].
  final Widget? extra;

  /// Asıl seçim alanı: ilaç grid'i, boş durum, ya da (sayımda) sol
  /// CabinLocationGuide + sağ grid kombinasyonu — tamamen çağıranın kararı.
  final Widget? content;

  /// true iken [content] yerine ortalanmış bir loading indicator gösterilir.
  /// Ekran ilk açılışta (notifier henüz state üretmediyse) kullanılır.
  final bool isLoading;

  /// true iken [content] yerine boş-durum mesajı gösterilir. [isLoading]'den
  /// sonra kontrol edilir; ikisi birden true ise loading kazanır.
  final bool isEmpty;

  /// Genelde [CabinSelectionStartBar]. null ise hiç render edilmez — ör.
  /// hiçbir seçim yokken "başlat" barının kapladığı boşluk bile kalmasın.
  final Widget? footer;

  final String searchQuery;
  final ValueChanged<String> onSearchQueryChanged;
  final String? searchHint;

  final String? loadingMessage;
  final String? emptyMessage;
  final bool showSearch;
  final MenuItem? menu;

  /// Alt çubuğun solu — genelde seçim özeti ("5 kalem · 3 çekmece · 1 kabin").
  /// Verilirse alt çubuk ayraçla ayrılır ve [footer] sağa yaslanır (M01).
  final Widget? footerLeading;

  /// [menu] başlığının en sağında gösterilen widget (ör. Yazdır butonu).
  final Widget? menuTrailing;

  Widget _buildBody(BuildContext context) {
    if (isLoading) {
      return Center(child: MedLoadingIndicator());
    }

    if (isEmpty && searchQuery.isEmpty) {
      return Center(child: EmptyStateWidget(title: emptyMessage));
    }

    if (isEmpty && searchQuery.isNotEmpty) {
      return Center(child: EmptyStateWidget(variant: EmptyStateVariant.noResults));
    }

    return content!;
  }

  @override
  Widget build(BuildContext context) {
    final hasFooter = footer != null || footerLeading != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (menu != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          menu!.name ?? '-',
                          style: const TextStyle(
                            fontFamily: MedFonts.title,
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: MedColors.text,
                          ),
                        ),
                        if ((menu!.description ?? '').isNotEmpty)
                          Text(
                            menu!.description!,
                            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text3),
                          ),
                      ],
                    ),
                  ),
                  ?menuTrailing,
                ],
              ),
            ),

          // M01: üst satır — solda sekmeler (extra), sağda arama.
          if (extra != null && showSearch)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 16,
                children: [
                  Flexible(child: extra!),
                  SizedBox(
                    width: 320,
                    child: CabinOperationSearchField(onChanged: onSearchQueryChanged, hintText: searchHint),
                  ),
                ],
              ),
            )
          else ...[
            ?extra,
            if (showSearch) ...[
              CabinOperationSearchField(onChanged: onSearchQueryChanged, hintText: searchHint),
              const SizedBox(height: 16.0),
            ],
          ],
          Expanded(child: _buildBody(context)),
          if (hasFooter) ...[
            const SizedBox(height: 16.0),
            const Divider(height: 1, thickness: 1, color: MedColors.border2),
            const SizedBox(height: 16.0),
            Row(
              children: [
                if (footerLeading != null) Expanded(child: footerLeading!) else const Spacer(),
                ?footer,
              ],
            ),
          ],
        ],
      ),
    );
  }
}
