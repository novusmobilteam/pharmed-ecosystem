import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

// ─────────────────────────────────────────────────────────────────
// Tablo durumları ve alt bilgi (client ve manager ortak)
// [SWREQ-UI-TABLE-003]
//
// - İlk yüklemede iskelet satırlar
// - Sonuç yoksa "Sonuç bulunamadı" + isteğe bağlı "Filtreleri temizle"
// - Hatada açıklama + "Tekrar Dene"
// - Sonsuz kaydırma: altta kayıt sayısı ve "Başa dön" / "Yukarı";
//   yeni sayfa yüklenirken tablo kilitlenmez, altta spinner döner.
//
// Sınıf: Class A (görsel)
// ─────────────────────────────────────────────────────────────────

/// Tablonun ne göstereceği.
enum MedTableViewState { data, loading, empty, error }

/// Satır listesi ve bayraklardan görünüm durumunu türetir.
MedTableViewState medTableViewState({required bool isEmpty, required bool isLoading, required bool hasError}) {
  if (hasError && isEmpty) return MedTableViewState.error;
  if (isLoading && isEmpty) return MedTableViewState.loading;
  if (isEmpty) return MedTableViewState.empty;
  return MedTableViewState.data;
}

/// İskelet satırlar. [cellWidths]'teki null genişlik esnek hücredir.
class MedTableSkeletonRows extends StatelessWidget {
  const MedTableSkeletonRows({
    super.key,
    required this.cellWidths,
    required this.rowHeight,
    this.rowCount = 6,
    this.horizontalPadding = 20,
    this.gap = 20,
  });

  final List<double?> cellWidths;
  final double rowHeight;
  final int rowCount;
  final double horizontalPadding;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < rowCount; r++)
          Container(
            height: rowHeight,
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: MedColors.border2))),
            child: Row(
              children: [
                for (var c = 0; c < cellWidths.length; c++) ...[
                  if (c > 0) SizedBox(width: gap),
                  if (cellWidths[c] == null)
                    Expanded(
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: (r % 3 == 0) ? 0.7 : (r % 3 == 1 ? 0.5 : 0.85),
                        child: const MedSkeleton(height: 14),
                      ),
                    )
                  else
                    SizedBox(
                      width: cellWidths[c],
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: 0.75,
                        child: const MedSkeleton(height: 14),
                      ),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Sonuç yok / hata gövdesi.
class MedTableMessage extends StatelessWidget {
  const MedTableMessage._({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.tone = MedTone.neutral,
  });

  /// Sonuç yok. [onClearFilters] verilirse "Filtreleri temizle" düğmesi çıkar.
  factory MedTableMessage.empty(
    BuildContext context, {
    String? title,
    String? message,
    VoidCallback? onClearFilters,
  }) => MedTableMessage._(
    icon: PhosphorIcons.magnifyingGlass(),
    title: title ?? context.l10n.common_noResultsTitle,
    message: message ?? (onClearFilters != null ? context.l10n.table_emptyFilteredMessage : null),
    actionLabel: onClearFilters != null ? context.l10n.table_clearFilters : null,
    onAction: onClearFilters,
  );

  /// Yükleme hatası; [onRetry] ile "Tekrar Dene".
  factory MedTableMessage.error(BuildContext context, {String? title, String? message, VoidCallback? onRetry}) =>
      MedTableMessage._(
        icon: PhosphorIcons.warningCircle(),
        title: title ?? context.l10n.table_loadErrorTitle,
        message: message ?? context.l10n.table_loadErrorMessage,
        actionLabel: onRetry != null ? context.l10n.common_retryButton : null,
        onAction: onRetry,
        tone: MedTone.error,
      );

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final MedTone tone;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    final isError = tone == MedTone.error;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: compact ? 40 : 56,
                height: compact ? 40 : 56,
                decoration: BoxDecoration(
                  color: isError ? MedColors.redLight : MedColors.surface3,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: compact ? 20 : 26, color: isError ? MedColors.redText : MedColors.text3),
              ),
              SizedBox(height: compact ? 10 : 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: MedFonts.title,
                  fontSize: compact ? 15 : 18,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: 6),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: compact ? 13 : 15,
                    height: 1.45,
                    color: MedColors.text3,
                  ),
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                SizedBox(height: compact ? 12 : 18),
                MedButton(
                  label: actionLabel!,
                  variant: isError ? MedButtonVariant.primary : MedButtonVariant.ghost,
                  size: compact ? MedButtonSize.sm : MedButtonSize.md,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Sonsuz kaydırma alt bilgisi: sayaç + başa dön.
class MedTableFooter extends StatelessWidget {
  const MedTableFooter({super.key, required this.label, required this.onScrollTop});

  final String label;

  /// null → düğme gizli (zaten en üstte ya da tek ekran).
  final VoidCallback? onScrollTop;

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    return Container(
      height: compact ? 40 : 56,
      padding: EdgeInsets.fromLTRB(compact ? 12 : 20, 0, compact ? 8 : 12, 0),
      decoration: BoxDecoration(
        color: compact ? MedColors.surface2 : MedColors.surface,
        border: const Border(top: BorderSide(color: MedColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontFamily: MedFonts.sans, fontSize: compact ? 12.5 : 15, color: MedColors.text3),
            ),
          ),
          if (onScrollTop != null)
            MedButton(
              label: compact ? context.l10n.table_scrollUp : context.l10n.table_backToTop,
              variant: compact ? MedButtonVariant.text : MedButtonVariant.ghost,
              size: MedButtonSize.sm,
              prefixIcon: Icon(PhosphorIcons.arrowUp(), size: compact ? 13 : 16),
              onPressed: onScrollTop,
            ),
        ],
      ),
    );
  }
}

/// Liste sonunda yeni sayfa yüklenirken dönen gösterge.
class MedTableLoadingMore extends StatelessWidget {
  const MedTableLoadingMore({super.key});

  @override
  Widget build(BuildContext context) {
    final compact = MedDensity.of(context).isCompact;
    return SizedBox(
      height: compact ? 40 : 64,
      child: Center(
        child: SizedBox(
          width: compact ? 16 : 24,
          height: compact ? 16 : 24,
          child: const CircularProgressIndicator(strokeWidth: 2.5, color: MedColors.blue),
        ),
      ),
    );
  }
}

/// Liste sonuna yaklaşınca sıradaki sayfayı ister. Aynı yükleme sırasında
/// tekrar çağırmaz ([isLoadingMore] ile korunur).
bool medShouldLoadMore(
  ScrollNotification n, {
  required bool hasMore,
  required bool isLoadingMore,
  double threshold = 400,
}) {
  if (!hasMore || isLoadingMore) return false;
  if (n.metrics.axis != Axis.vertical) return false;
  return n.metrics.extentAfter < threshold;
}
