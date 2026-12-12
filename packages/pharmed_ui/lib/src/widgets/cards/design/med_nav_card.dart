import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

// ─────────────────────────────────────────────────────────────────
// MedNavCard
// [SWREQ-UI-ATOM-CARD-004]
// Ana ekranda bir modüle giden özet kart. Dört durum aynı yükseklikte:
//   data    → başlık, büyük değer + birim + ek bilgi, sağda öncelikli bilgi, ok
//   empty   → başlık (büyük) + açıklama
//   loading → iskelet
//   error   → başlık + açıklama + "Yeniden dene"
// Görsel kaynak: Claude Design "03 · Kartlar ve veri" (#498).
// ─────────────────────────────────────────────────────────────────
enum MedNavCardState { data, empty, loading, error }

class MedNavCard extends StatelessWidget {
  const MedNavCard({
    super.key,
    required this.icon,
    required this.title,
    this.iconTone = MedTone.info,
    this.state = MedNavCardState.data,
    this.value,
    this.unit,
    this.caption,
    this.trailing,
    this.emptyTitle,
    this.message,
    this.retryLabel,
    this.onTap,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final MedTone iconTone;
  final MedNavCardState state;

  /// data: büyük sayı ("3"), birim ("hasta"), ek bilgi ("· 7 kalem · sonraki 2 saat").
  final String? value;
  final String? unit;
  final String? caption;

  /// data: sağdaki öncelikli bilgi bloğu (ör. [MedNavCardHighlight]).
  final Widget? trailing;

  /// empty / error başlığı ("Henüz kayıt yok", "Veriler alınamadı").
  final String? emptyTitle;

  /// empty / error açıklaması.
  final String? message;

  /// error: yeniden dene etiketi.
  final String? retryLabel;
  final VoidCallback? onTap;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final tappable = onTap != null && state == MedNavCardState.data;

    final body = switch (state) {
      MedNavCardState.loading => _Loading(compact: compact),
      MedNavCardState.data => _Data(card: this, compact: compact),
      MedNavCardState.empty || MedNavCardState.error => _Message(card: this, compact: compact),
    };

    final card = Container(
      padding: compact ? const EdgeInsets.all(16) : const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: medCardDecoration(compact: compact),
      child: Row(
        children: [
          if (state == MedNavCardState.loading)
            MedSkeleton(width: compact ? 40 : 52, height: compact ? 40 : 52, radius: compact ? 12 : 14)
          else
            MedIconTile(
              icon: icon,
              tone: state == MedNavCardState.error ? MedTone.error : iconTone,
              size: MedIconTileSize.large,
            ),
          SizedBox(width: compact ? 14 : 20),
          Expanded(child: body),
          if (state == MedNavCardState.data && trailing != null) ...[const SizedBox(width: 12), trailing!],
          if (state == MedNavCardState.error && onRetry != null) ...[
            const SizedBox(width: 12),
            MedButton(
              label: retryLabel ?? '',
              size: MedButtonSize.sm,
              variant: MedButtonVariant.ghost,
              prefixIcon: const Icon(Icons.refresh_rounded),
              onPressed: onRetry,
            ),
          ],
          if (tappable) ...[
            const SizedBox(width: 12),
            Icon(Icons.chevron_right_rounded, size: compact ? 18 : 22, color: MedColors.text3),
          ],
        ],
      ),
    );

    if (!tappable) return card;
    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: card),
    );
  }
}

/// Sağdaki öncelikli bilgi: üst etiket (SIRADAKİ), mono değer, alt satır.
///
/// [overline] çağıran tarafından büyük harfle verilir (l10n): Dart'ın
/// toUpperCase'i Türkçe i/İ dönüşümünü yanlış yapar.
class MedNavCardHighlight extends StatelessWidget {
  const MedNavCardHighlight({super.key, required this.overline, required this.value, this.caption});

  final String overline;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          overline,
          style: TextStyle(
            fontFamily: MedFonts.mono,
            fontSize: compact ? 10 : 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 1,
            color: MedColors.text3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontFamily: MedFonts.mono,
            fontSize: compact ? 16 : 20,
            fontWeight: FontWeight.w500,
            color: MedColors.blueText,
          ),
        ),
        if (caption != null) ...[
          const SizedBox(height: 4),
          Text(caption!, style: TextStyle(fontFamily: MedFonts.sans, fontSize: compact ? 12 : 14, color: MedColors.text2)),
        ],
      ],
    );
  }
}

class _Data extends StatelessWidget {
  const _Data({required this.card, required this.compact});

  final MedNavCard card;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          card.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: MedFonts.sans,
            fontSize: compact ? 14 : 16,
            fontWeight: FontWeight.w600,
            color: MedColors.text2,
          ),
        ),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: card.value ?? '—',
                style: TextStyle(
                  fontFamily: MedFonts.title,
                  fontSize: compact ? 28 : 40,
                  fontWeight: FontWeight.w600,
                  height: 1,
                  color: MedColors.text,
                ),
              ),
              if (card.unit != null)
                TextSpan(
                  text: '  ${card.unit}',
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: compact ? 14 : 18,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
              if (card.caption != null)
                TextSpan(
                  text: '  ${card.caption}',
                  style: TextStyle(fontFamily: MedFonts.sans, fontSize: compact ? 13 : 16, color: MedColors.text3),
                ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.card, required this.compact});

  final MedNavCard card;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          card.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: MedFonts.sans,
            fontSize: compact ? 14 : 16,
            fontWeight: FontWeight.w600,
            color: MedColors.text2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          card.emptyTitle ?? '',
          style: TextStyle(
            fontFamily: MedFonts.sans,
            fontSize: compact ? 16 : 20,
            fontWeight: FontWeight.w600,
            color: MedColors.text,
          ),
        ),
        if (card.message != null) ...[
          const SizedBox(height: 4),
          Text(card.message!, style: TextStyle(fontFamily: MedFonts.sans, fontSize: compact ? 13 : 15, color: MedColors.text3)),
        ],
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        MedSkeleton(width: compact ? 120 : 180, height: compact ? 12 : 14),
        const SizedBox(height: 10),
        MedSkeleton(width: compact ? 200 : 320, height: compact ? 22 : 28, radius: 8),
        const SizedBox(height: 10),
        MedSkeleton(width: compact ? 150 : 240, height: compact ? 10 : 12),
      ],
    );
  }
}
