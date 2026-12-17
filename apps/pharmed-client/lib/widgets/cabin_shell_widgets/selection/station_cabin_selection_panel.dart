// [SWREQ-UI-STATIONSCOPE-001] [IEC 62304 §5.5]
//
// İstasyon geneli seçim ekranlarının sol paneli: üstte istasyondaki tüm
// kabinlerin mini görselleri (kabin şeridi), altta görüntülenen kabinin iç
// yerleşimi. Kabine dokunmak yalnızca hangi kabinin iç yerleşiminin
// gösterileceğini değiştirir — seçim kabinler arası korunur. Rozet, o
// kabinde seçili kalem sayısını gösterir.
//
// Sınıf: Class B

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class StationCabinSelectionPanel extends StatelessWidget {
  const StationCabinSelectionPanel({
    super.key,
    required this.cabins,
    required this.viewedCabinId,
    required this.onCabinTap,
    required this.interior,
    this.selectedCountByCabin = const {},
    this.subtitleOf,
  });

  final List<Cabin> cabins;
  final int? viewedCabinId;
  final ValueChanged<int> onCabinTap;
  final Map<int, int> selectedCountByCabin;

  /// Kabin kartının alt satırı (ör. "5 çekmece"). null → kabin tipi.
  final String? Function(Cabin cabin)? subtitleOf;

  /// Görüntülenen kabinin iç yerleşimi — genelde [CabinOverviewSelectionPanel].
  final Widget interior;

  // Claude Design M01: tek beyaz panel — "Kabin alanı" başlığı, kabin
  // kartları, ince ayraç, altta görüntülenen kabinin iç yerleşimi.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 16),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.cabinSelection_areaTitle,
            style: const TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: MedColors.text,
            ),
          ),
          const SizedBox(height: 14),
          StationCabinStrip(
            cabins: cabins,
            viewedCabinId: viewedCabinId,
            selectedCountByCabin: selectedCountByCabin,
            onCabinTap: onCabinTap,
            subtitleOf: subtitleOf,
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, thickness: 1, color: MedColors.border2),
          const SizedBox(height: 14),
          Expanded(child: interior),
        ],
      ),
    );
  }
}

class StationCabinStrip extends StatelessWidget {
  const StationCabinStrip({
    super.key,
    required this.cabins,
    required this.viewedCabinId,
    required this.onCabinTap,
    this.selectedCountByCabin = const {},
    this.subtitleOf,
    this.fitWidth = false,
  });

  final List<Cabin> cabins;
  final int? viewedCabinId;
  final ValueChanged<int> onCabinTap;
  final Map<int, int> selectedCountByCabin;
  final String? Function(Cabin cabin)? subtitleOf;

  /// true → kartlar alana bölünür (yürütme "Konum" kartı); sığmazsa en az
  /// [_minCardWidth] genişlikte kaydırılır.
  final bool fitWidth;

  static const double _cardWidth = 212;
  static const double _minCardWidth = 132;
  static const double _cardHeight = 76;

  @override
  Widget build(BuildContext context) {
    Widget card(Cabin cabin, double width) {
      final id = cabin.id;
      return _StripCard(
        cabin: cabin,
        width: width,
        subtitle: subtitleOf?.call(cabin) ?? cabin.type?.label,
        isViewed: id != null && id == viewedCabinId,
        selectedCount: id == null ? 0 : (selectedCountByCabin[id] ?? 0),
        onTap: id == null ? null : () => onCabinTap(id),
      );
    }

    return SizedBox(
      // Rozet kartın üst kenarından taşar.
      height: _cardHeight + 10,
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 10.0;
          final available = constraints.maxWidth - 10;
          final fitted = cabins.isEmpty ? _cardWidth : (available - gap * (cabins.length - 1)) / cabins.length;
          final width = fitWidth ? fitted.clamp(_minCardWidth, _cardWidth) : _cardWidth;
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(top: 10, right: 10),
            clipBehavior: Clip.none,
            itemCount: cabins.length,
            separatorBuilder: (_, _) => const SizedBox(width: gap),
            itemBuilder: (context, index) => card(cabins[index], width),
          );
        },
      ),
    );
  }
}

class _StripCard extends StatelessWidget {
  const _StripCard({
    required this.cabin,
    required this.width,
    required this.subtitle,
    required this.isViewed,
    required this.selectedCount,
    this.onTap,
  });

  final Cabin cabin;
  final double width;
  final String? subtitle;
  final bool isViewed;
  final int selectedCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isViewed,
      label: cabin.name,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: isViewed ? MedColors.blueLight : MedColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: isViewed ? MedColors.blue : MedColors.border, width: isViewed ? 2 : 1),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: SizedBox(
                width: width,
                height: StationCabinStrip._cardHeight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    spacing: 12,
                    children: [
                      // Dar kartta simge yerine ad sığsın.
                      if (width >= 170) const _CabinGlyph(),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(
                              cabin.name ?? '—',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: MedFonts.sans,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: MedColors.text,
                              ),
                            ),
                            if (subtitle != null && subtitle!.isNotEmpty)
                              Text(
                                subtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text3),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (selectedCount > 0)
            Positioned(
              top: -9,
              right: -9,
              child: Container(
                constraints: const BoxConstraints(minWidth: 24),
                height: 24,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: MedColors.blue,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: MedColors.surface, width: 2),
                ),
                child: Text(
                  '$selectedCount',
                  style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Kabin kartındaki küçük kabin simgesi: gri gövde, çekmece çizgileri.
class _CabinGlyph extends StatelessWidget {
  const _CabinGlyph();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
      decoration: BoxDecoration(
        color: MedColors.surface3,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: MedColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < 4; i++)
            Container(
              height: 5,
              decoration: BoxDecoration(
                color: MedColors.surface,
                borderRadius: BorderRadius.circular(1.5),
                border: Border.all(color: MedColors.border, width: 0.8),
              ),
            ),
        ],
      ),
    );
  }
}

/// Sağ listenin kabin filtresi: "Tümü" + her kabin.
class StationCabinFilterBar extends StatelessWidget {
  const StationCabinFilterBar({
    super.key,
    required this.cabins,
    required this.selectedCabinId,
    required this.onChanged,
    this.totalCount,
    this.countByCabin,
  });

  final List<Cabin> cabins;

  /// null → Tümü.
  final int? selectedCabinId;
  final ValueChanged<int?> onChanged;

  /// Sekme sayaçları: "Tümü" ve kabin başına kalem sayısı (M01).
  final int? totalCount;
  final Map<int, int>? countByCabin;

  // Kabin adları uzun olabildiği için sekme yerine açılır seçici: tek hap
  // (seçili kabin + sayı), menüde her kabin kendi sayısıyla.
  @override
  Widget build(BuildContext context) {
    if (cabins.length < 2) return const SizedBox.shrink();
    final l10n = context.l10n;
    final selected = cabins.firstWhereOrNull((c) => c.id == selectedCabinId);
    final label = selected?.name ?? l10n.cabinSelection_allCabins;
    final count = selected == null ? totalCount : countByCabin?[selected.id];

    Widget row(String name, int? n, bool active) => Row(
      spacing: 12,
      children: [
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 16,
              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
              color: active ? MedColors.blueText : MedColors.text,
            ),
          ),
        ),
        if (n != null) Text('$n', style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: MedColors.text3)),
      ],
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: PopupMenuButton<int>(
        tooltip: '',
        position: PopupMenuPosition.under,
        color: MedColors.surface,
        constraints: const BoxConstraints(minWidth: 300, maxWidth: 420),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: MedColors.border),
        ),
        onSelected: (v) => onChanged(v < 0 ? null : v),
        itemBuilder: (context) => [
          PopupMenuItem<int>(
            value: -1,
            height: 52,
            child: row(l10n.cabinSelection_allCabins, totalCount, selected == null),
          ),
          for (final c in cabins)
            if (c.id != null)
              PopupMenuItem<int>(
                value: c.id!,
                height: 52,
                child: row(c.name ?? '—', countByCabin?[c.id], c.id == selectedCabinId),
              ),
        ],
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: selected == null ? MedColors.surface : MedColors.blueLight,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: selected == null ? MedColors.border : MedColors.blueText, width: 1.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              Icon(PhosphorIcons.funnel(), size: 18, color: selected == null ? MedColors.text3 : MedColors.blueText),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: selected == null ? MedColors.text : MedColors.blueText,
                  ),
                ),
              ),
              if (count != null)
                Text('$count', style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: MedColors.text3)),
              Icon(PhosphorIcons.caretDown(), size: 16, color: MedColors.text3),
            ],
          ),
        ),
      ),
    );
  }
}
