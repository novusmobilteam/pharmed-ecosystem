import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

// ─────────────────────────────────────────────────────────────────
// MedDetailPanel — tablo satırının sağda açılan detayı
// [SWREQ-UI-TABLE-006]
//
// Claude Design "Rapor – Client İlaç Aktivite" detay paneli: üstte durum
// rozeti, başlık (Sora 22) ve alt bilgi; kapat düğmesi (48 px). Gövdede
// etiket–değer satırları (MedDetailRow), bölüm başlığı (MedDetailSection) ve
// hareket geçmişi (MedTimeline). Altta eşit genişlikte eylem düğmeleri.
// MedTableDetailLayout içinde kullanılır (kutu ve gölge oradan gelir).
//
// Sınıf: Class A (görsel)
// ─────────────────────────────────────────────────────────────────

class MedDetailPanel extends StatelessWidget {
  const MedDetailPanel({
    super.key,
    required this.title,
    required this.onClose,
    required this.children,
    this.badge,
    this.subtitle,
    this.actions = const [],
  });

  final String title;
  final Widget? badge;
  final String? subtitle;
  final VoidCallback onClose;
  final List<Widget> children;

  /// Altta eşit paylaşılan düğmeler.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(24, 20, 20, 16),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: MedColors.border2))),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (badge != null) ...[badge!, const SizedBox(height: 6)],
                    Text(
                      title,
                      style: const TextStyle(
                        fontFamily: MedFonts.title,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                        color: MedColors.text,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        subtitle!,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text2),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 16),
              MedIconButton(
                icon: PhosphorIcons.x(),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                variant: MedButtonVariant.ghost,
                size: MedButtonSize.md,
                onPressed: onClose,
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 20), children[i]],
              ],
            ),
          ),
        ),
        if (actions.isNotEmpty)
          Container(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: MedColors.border2))),
            child: Row(
              children: [
                for (var i = 0; i < actions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(child: actions[i]),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Etiket solda, değer sağda; altında ince çizgi.
class MedDetailRow extends StatelessWidget {
  const MedDetailRow({super.key, required this.label, required this.value, this.mono = false});

  final String label;

  /// null ya da boş → "—".
  final String? value;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final v = (value == null || value!.isEmpty) ? '—' : value!;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: MedColors.border2))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text3)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: mono ? MedFonts.mono : MedFonts.sans,
                fontSize: mono ? 14 : 15,
                fontWeight: FontWeight.w600,
                color: v == '—' ? MedColors.text4 : MedColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Büyük harfli mono bölüm başlığı + içerik.
class MedDetailSection extends StatelessWidget {
  const MedDetailSection({super.key, required this.title, required this.child});

  /// Çağıran büyük harfli verir (Dart toUpperCase Türkçe İ'yi bozar).
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontFamily: MedFonts.mono,
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.2,
            color: MedColors.text3,
          ),
        ),
        const SizedBox(height: 14),
        child,
      ],
    );
  }
}

class MedTimelineItem {
  const MedTimelineItem({required this.title, this.subtitle, this.time, this.tone = MedTone.neutral});
  final String title;
  final String? subtitle;
  final String? time;
  final MedTone tone;
}

/// Dikey zaman çizelgesi: renkli nokta, başlık, "kişi · saat".
class MedTimeline extends StatelessWidget {
  const MedTimeline({super.key, required this.items});
  final List<MedTimelineItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 16,
                  child: Column(
                    children: [
                      const SizedBox(height: 3),
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: medToneBaseColor(items[i].tone),
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (i < items.length - 1)
                        const Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(top: 3),
                            child: SizedBox(width: 2, child: ColoredBox(color: MedColors.border)),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: i < items.length - 1 ? 18 : 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[i].title,
                          style: const TextStyle(
                            fontFamily: MedFonts.sans,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: MedColors.text,
                          ),
                        ),
                        if (items[i].subtitle != null || items[i].time != null) ...[
                          const SizedBox(height: 2),
                          Text.rich(
                            TextSpan(
                              style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text3),
                              children: [
                                if (items[i].subtitle != null) TextSpan(text: items[i].subtitle),
                                if (items[i].subtitle != null && items[i].time != null) const TextSpan(text: ' · '),
                                if (items[i].time != null)
                                  TextSpan(
                                    text: items[i].time,
                                    style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 13),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
