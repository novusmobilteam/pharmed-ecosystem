import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// Ortak tablo veri modeli: MedColumn, MedSort, MedTableCell
// [SWREQ-UI-TABLE-001]
//
// Client dokunmatik tablosu (MedTouchTable) ve manager masaüstü tablosu
// (MedDataGrid) aynı sütun tanımını ve sıralama modelini kullanır; yalnızca
// görünüm katmanı ayrıdır (Claude Design "Rapor – Client tablo kiti",
// "Rapor – Manager tablo kiti").
//
// - Sıralama ve sayfalama sunucudadır: tablo [MedSort]'u yalnızca gösterir
//   ve değişikliği bildirir (kontrollü bileşen). Böylece PagedQueryParams /
//   Filter ile doğrudan eşlenir.
// - Hizalama hücre tipine bağlıdır: sayılar sağda, diğerleri solda.
//
// Sınıf: Class A (görsel)
// ─────────────────────────────────────────────────────────────────

/// Hücre ve başlık hizası.
enum MedColumnAlign { start, center, end }

/// Tek bir sütunun tanımı.
class MedColumn<T> {
  const MedColumn({
    required this.id,
    required this.title,
    required this.cellBuilder,
    this.width,
    this.flex = 1,
    this.minWidth = 80,
    this.align = MedColumnAlign.start,
    this.sortable = false,
    this.defaultDescending = false,
    this.exportValue,
    this.pinned = false,
    this.hideable = true,
    this.filter,
  });

  /// Sunucu sıralama/filtre alanı ve kullanıcı tercihi anahtarı.
  final String id;

  /// Başlık metni. Client başlığı büyük harfle gösterir; çağıran l10n'den
  /// büyük harfli metin vermelidir (Dart `toUpperCase` Türkçe İ'yi bozar).
  final String title;

  final Widget Function(BuildContext context, T row) cellBuilder;

  /// Sabit genişlik (px). Verilmezse [flex] ile kalan alandan pay alır.
  final double? width;
  final double flex;

  /// Manager'da sütun daraltılırken alt sınır.
  final double minWidth;

  final MedColumnAlign align;
  final bool sortable;

  /// İlk dokunuşta azalan sıralama (ör. tarih sütunları).
  final bool defaultDescending;

  /// Dışa aktarma metni (manager "Excel'e aktar").
  final String Function(T row)? exportValue;

  /// Manager: yatay kaydırmada solda sabit kalır.
  final bool pinned;

  /// Manager: "Sütunlar" menüsünden gizlenebilir.
  final bool hideable;

  /// Manager: sütun başındaki huni ile açılan sunucu filtresi.
  final MedColumnFilter? filter;

  bool get isFixed => width != null;
}

/// Sütun başı değer filtresi (sunucu tarafı, sayaçlı seçenekler).
class MedColumnFilter {
  const MedColumnFilter({required this.options});
  final List<MedColumnFilterOption> options;
}

class MedColumnFilterOption {
  const MedColumnFilterOption({required this.value, required this.label, this.count});

  /// Sunucuya giden değer.
  final Object value;
  final String label;

  /// Seçenek yanında gösterilen kayıt sayısı.
  final int? count;
}

/// Bir sütunun sıralaması.
@immutable
class MedSort {
  const MedSort(this.columnId, {this.descending = false});

  final String columnId;
  final bool descending;

  MedSort toggled() => MedSort(columnId, descending: !descending);

  @override
  bool operator ==(Object other) => other is MedSort && other.columnId == columnId && other.descending == descending;

  @override
  int get hashCode => Object.hash(columnId, descending);

  @override
  String toString() => 'MedSort($columnId, ${descending ? 'desc' : 'asc'})';
}

/// Sütun başlığına dokunulduğunda yeni sıralama: aynı sütunsa yön değişir,
/// farklı sütunsa sütunun varsayılan yönüyle başlar.
MedSort medNextSort(MedSort? current, MedColumn column) {
  if (current != null && current.columnId == column.id) return current.toggled();
  return MedSort(column.id, descending: column.defaultDescending);
}

/// Hücre tipleri. Ölçüler yoğunluğa göre değişir: kiosk 16 px birincil,
/// manager 13 px.
abstract final class MedTableCell {
  /// Tek satır metin. [emphasized] true → kalın birincil değer (ilaç adı),
  /// false → normal ağırlık (kullanıcı, açıklama).
  static Widget text(String? value, {bool emphasized = true}) =>
      value == null || value.isEmpty ? const _EmptyCell() : _TextCell(value, emphasized: emphasized);

  /// Ana değer + altında ikincil bilgi (protokol no, oda).
  static Widget twoLine(String primary, String? secondary) => _TwoLineCell(primary, secondary);

  /// Tarih, barkod, konum.
  static Widget mono(String? value) => value == null || value.isEmpty ? const _EmptyCell() : _MonoCell(value);

  /// Sağa yaslı sayı, isteğe bağlı birim. [tone] success ise artış yeşili,
  /// error ise azalış kırmızısı; varsayılan ana metin rengi.
  static Widget number(String value, {String? unit, MedTone? tone}) => _NumberCell(value, unit: unit, tone: tone);

  /// Durum / tür rozeti (noktalı).
  static Widget badge(String label, {MedTone tone = MedTone.neutral}) => _BadgeCell(label, tone);

  /// Değer yok.
  static Widget empty() => const _EmptyCell();

  /// Satır içi eylem.
  static Widget action(String label, {required VoidCallback? onPressed, IconData? icon}) =>
      _ActionCell(label, onPressed: onPressed, icon: icon);
}

/// Tonun ana (nokta / dolgu) rengi.
Color medToneBaseColor(MedTone tone) => switch (tone) {
  MedTone.error => MedColors.red,
  MedTone.warning => MedColors.amber,
  MedTone.info => MedColors.blue,
  MedTone.success => MedColors.green,
  MedTone.neutral => MedColors.text4,
};

Color _toneText(MedTone? tone) => switch (tone) {
  MedTone.success => MedColors.greenText,
  MedTone.error => MedColors.redText,
  MedTone.warning => MedColors.amberText,
  MedTone.info => MedColors.blueText,
  _ => MedColors.text,
};

class _TextCell extends StatelessWidget {
  const _TextCell(this.value, {this.emphasized = true});
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    return Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: MedFonts.sans,
        fontSize: compact ? 13 : 16,
        fontWeight: emphasized ? FontWeight.w600 : FontWeight.w400,
        color: MedColors.text,
      ),
    );
  }
}

class _TwoLineCell extends StatelessWidget {
  const _TwoLineCell(this.primary, this.secondary);
  final String primary;
  final String? secondary;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TextCell(primary),
        if (secondary != null && secondary!.isNotEmpty) ...[
          SizedBox(height: compact ? 1 : 3),
          Text(
            secondary!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontFamily: MedFonts.mono, fontSize: compact ? 11.5 : 13, color: MedColors.text3),
          ),
        ],
      ],
    );
  }
}

class _MonoCell extends StatelessWidget {
  const _MonoCell(this.value);
  final String value;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    return Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontFamily: MedFonts.mono, fontSize: compact ? 12.5 : 14, color: MedColors.text2),
    );
  }
}

class _NumberCell extends StatelessWidget {
  const _NumberCell(this.value, {this.unit, this.tone});
  final String value;
  final String? unit;
  final MedTone? tone;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: value,
            style: TextStyle(
              fontFamily: compact ? MedFonts.mono : MedFonts.title,
              fontSize: compact ? 12.5 : 18,
              fontWeight: FontWeight.w600,
              color: _toneText(tone),
            ),
          ),
          if (unit != null)
            TextSpan(
              text: ' $unit',
              style: TextStyle(fontFamily: MedFonts.sans, fontSize: compact ? 12 : 13, color: MedColors.text3),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.end,
    );
  }
}

class _BadgeCell extends StatelessWidget {
  const _BadgeCell(this.label, this.tone);
  final String label;
  final MedTone tone;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final colors = MedSemanticColors.of(tone);
    return Container(
      height: compact ? 22 : null,
      padding: compact ? const EdgeInsets.symmetric(horizontal: 8) : const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: colors.background, borderRadius: BorderRadius.circular(compact ? 11 : 16)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: compact ? 6 : 8,
            height: compact ? 6 : 8,
            decoration: BoxDecoration(color: medToneBaseColor(tone), shape: BoxShape.circle),
          ),
          SizedBox(width: compact ? 6 : 8),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: MedFonts.sans,
                fontSize: compact ? 12 : 14,
                fontWeight: FontWeight.w600,
                color: colors.foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCell extends StatelessWidget {
  const _EmptyCell();

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    return Text(
      '—',
      style: TextStyle(fontFamily: MedFonts.sans, fontSize: compact ? 13 : 16, color: MedColors.text4),
    );
  }
}

class _ActionCell extends StatelessWidget {
  const _ActionCell(this.label, {required this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    return MedButton(
      label: label,
      variant: MedButtonVariant.secondary,
      size: MedButtonSize.sm,
      prefixIcon: icon == null ? null : Icon(icon, size: compact ? 14 : 18),
      onPressed: onPressed,
    );
  }
}
