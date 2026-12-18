import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Kabin işlem ekranlarında hasta seçimi için kullanılan arama destekli
/// liste bileşeni.
///
/// [CabinActivePatientCard] üzerindeki değiştir butonu tetiklendiğinde
/// gösterilmek üzere tasarlanmıştır. İlaç alım, ilaç iade ve fire/imha
/// gibi hasta odaklı kabin işlemlerinde ortak kullanılır.
///
/// ## Davranış
///
/// - [assignments] boş gelirse [EmptyStateWidget] gösterilir.
/// - [assignments] dolu ama arama sonucu boşsa "eşleşen hasta bulunamadı"
///   mesajı gösterilir.
/// - Arama; hasta adı, protokol no, oda, yatak ve servis alanlarını kapsar
///   (büyük/küçük harf duyarsız, kısmi eşleşme).
/// - Bir ögeye dokunulduğunda [onSelected] tetiklenir ve karar
///   tamamen çağıran tarafa bırakılır.
///
/// ## Örnek
///
/// ```dart
/// CabinPatientPickerList(
///   assignments: state.assignments,
///   onSelected: (assignment) {
///     notifier.onPatientSelected(assignment);
///     Navigator.of(context).pop();
///   },
/// )
/// ```

class CabinPatientPickerList extends StatefulWidget {
  const CabinPatientPickerList({
    super.key,
    required this.assignments,
    required this.onSelected,
    this.title,
    this.subtitle,
    this.trailingOf,
  });

  /// Başlık — verilmezse "Hasta seçin" (B01).
  final String? title;

  /// Alt satır — verilmezse "Hasta seçilince gözü otomatik seçilir".
  final String? subtitle;

  /// Satırın sağındaki küçük rozet (örn. "3 ilaç").
  final String? Function(BedAssignment assignment)? trailingOf;

  /// Seçilebilir hasta-yatak atamalarının listesi.
  ///
  /// Boş gelirse [EmptyStateWidget] gösterilir.
  final List<BedAssignment> assignments;

  /// Kullanıcı bir hastaya dokunduğunda tetiklenir.
  ///
  /// Seçim sonrası navigasyon veya state güncellemesi
  /// bu callback üzerinden yönetilir.
  final ValueChanged<BedAssignment> onSelected;

  @override
  State<CabinPatientPickerList> createState() => _CabinPatientPickerListState();
}

class _CabinPatientPickerListState extends State<CabinPatientPickerList> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Hasta adı, protokol no, oda, yatak ve servis alanlarında kısmi eşleşme uygular.
  ///
  /// Sorgu boşsa tüm liste döner. Büyük/küçük harf duyarsızdır.
  List<BedAssignment> get _filtered {
    if (_query.trim().isEmpty) return widget.assignments;
    final q = _query.trim().toLowerCase();

    return widget.assignments.where((a) {
      final patient = a.hospitalization?.patient;
      final room = a.bed?.room;
      final serviceName = a.hospitalization?.physicalService?.name;

      final haystack = [
        patient?.fullName,
        patient?.name,
        patient?.surname,
        patient?.protocolNo,
        room?.name,
        a.bed?.name,
        serviceName,
      ].whereType<String>().join(' ').toLowerCase();

      return haystack.contains(q);
    }).toList();
  }

  // Claude Design B01: başlık + alt satır, arama, kart satırlar.
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filtered = _filtered;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.title ?? l10n.mobileCabin_pickPatientTitle,
          style: const TextStyle(
            fontFamily: MedFonts.sans,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: MedColors.text,
          ),
        ),
        Text(
          widget.subtitle ?? l10n.mobileCabin_pickPatientSubtitle,
          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
        ),
        const SizedBox(height: 14),
        if (widget.assignments.isEmpty)
          const Expanded(child: EmptyStateWidget(variant: EmptyStateVariant.noPatient))
        else ...[
          MedSearchField(
            controller: _searchController,
            hintText: l10n.cabinPatientPicker_searchHint,
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.common_search_noPatientResults,
                        style: MedTextStyles.bodyMd(color: MedColors.text3),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) => CabinPatientPickerItem(
                      assignment: filtered[i],
                      trailing: widget.trailingOf?.call(filtered[i]),
                      onTap: () => widget.onSelected(filtered[i]),
                    ),
                  ),
          ),
        ],
      ],
    );
  }
}

/// [CabinPatientPickerList] içindeki tek hasta satırı.
///
/// Avatar monogramı, hasta adı ve konum bilgisini gösterir.
/// Dokunulduğunda [onTap] tetiklenir.
///
/// Bu widget doğrudan kullanılmaz; [CabinPatientPickerList] tarafından
/// yönetilir.
class CabinPatientPickerItem extends StatelessWidget {
  const CabinPatientPickerItem({super.key, required this.assignment, required this.onTap, this.trailing});

  final BedAssignment assignment;
  final VoidCallback onTap;

  /// Sağdaki küçük rozet metni.
  final String? trailing;

  /// Hasta adını döndürür. Hasta verisi yoksa `'Bilinmeyen Hasta'` gösterilir.
  String _name(BuildContext context) {
    final p = assignment.hospitalization?.patient;
    if (p == null) return context.l10n.common_unknownPatientFallback;
    final full = p.fullName.trim();
    return full.isNotEmpty ? full : '—';
  }

  /// Oda ve yatak adını `·` ile birleştirir.
  ///
  /// Sadece biri mevcutsa tek başına gösterilir.
  /// Her ikisi de null ise `null` döner ve konum satırı gizlenir.
  String? get _location {
    final room = assignment.bed?.room?.name;
    final bed = assignment.bed?.name;
    if (room != null && bed != null) return '$room · $bed';
    return room ?? bed;
  }

  /// [_name] değerinden avatar monogramı üretir.
  ///
  /// Tek kelimeli isimde yalnızca ilk harf, çok kelimeli isimde
  /// ilk ve son kelimenin baş harfleri büyük harfle döndürülür.
  /// Boş veya geçersiz isimde `'?'` döner.

  @override
  Widget build(BuildContext context) {
    final protocol = assignment.hospitalization?.patient?.protocolNo;
    final details = [protocol, _location].whereType<String>().join(' · ');
    return Material(
      color: MedColors.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: MedColors.border),
          ),
          child: Row(
            children: [
              MedAvatar(
                initials: assignment.hospitalization?.patient?.initials ?? '?',
                palette: AvatarPalette.blue,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _name(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: MedColors.text,
                      ),
                    ),
                    if (details.isNotEmpty)
                      Text(
                        details,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: MedColors.text3),
                      ),
                  ],
                ),
              ),
              if (trailing case final text?)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(6)),
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text2,
                    ),
                  ),
                )
              else
                Icon(PhosphorIcons.caretRight(), size: 16, color: MedColors.text4),
            ],
          ),
        ),
      ),
    );
  }
}
