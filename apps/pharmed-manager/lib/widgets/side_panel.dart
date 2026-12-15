import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:pharmed_manager/core/core.dart';

/// Tablo + sağ form paneli yerleşimi (G14 kalıbı). Panel açıkken tablonun
/// yanında, 16 px aralıkla durur; tabloyu örtmez (önceden üstüne biniyordu).
class SidePanelWrapper extends StatelessWidget {
  const SidePanelWrapper({
    super.key,
    required this.isOpen,
    required this.width,
    required this.panel,
    required this.child,
  });

  static const double gap = 16;

  final bool isOpen;
  final double width;
  final Widget panel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Dar pencerede tablo için en az ~360 px kalsın.
        final panelWidth = constraints.maxWidth.isFinite
            ? width.clamp(0.0, (constraints.maxWidth - gap - 360).clamp(320.0, double.infinity))
            : width;
        final slot = panelWidth + gap;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: child),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              width: isOpen ? slot : 0,
              child: ClipRect(
                child: OverflowBox(
                  alignment: Alignment.centerRight,
                  minWidth: slot,
                  maxWidth: slot,
                  child: Padding(
                    padding: const EdgeInsets.only(left: gap),
                    child: isOpen ? panel : const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Sağ form paneli (G14): başlık + kapat, form, alt çubuk (Sil · Vazgeç · Kaydet).
class SidePanel extends StatelessWidget {
  const SidePanel({
    super.key,
    required this.title,
    this.subtitle,
    this.badge,
    required this.child,
    this.onClose,
    this.onSave,
    this.onDelete,
    this.saveLabel,
    this.isLoading = false,
    this.disableScroll = false,
    this.tabs,
    this.footerLeading,
  });

  final String title;
  final String? subtitle;

  /// Başlığın altında bilgi notu (ör. "HBYS'den gelir, düzenlenemez").
  final String? badge;
  final Widget child;
  final VoidCallback? onClose;
  final VoidCallback? onSave;

  /// Verilirse alt çubuğun solunda kırmızı "Sil".
  final VoidCallback? onDelete;
  final String? saveLabel;
  final bool isLoading;

  /// true → içerik kendi kaydırmasını yönetir.
  final bool disableScroll;

  /// Başlığın altında sabit duran sekme şeridi ([SidePanelTabs]).
  final Widget? tabs;

  /// Alt çubuğun solunda ek eylem (ör. "Taburcu et…"); [onDelete] yerine.
  final Widget? footerLeading;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MedColors.border),
        boxShadow: MedShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SidePanelHeader(title: title, subtitle: subtitle, badge: badge, onClose: onClose),
          if (tabs != null) tabs!,
          Expanded(
            child: disableScroll
                ? child
                : SingleChildScrollView(padding: const EdgeInsets.fromLTRB(18, 4, 18, 16), child: child),
          ),
          _SidePanelFooter(
            saveLabel: saveLabel,
            onSave: onSave,
            onClose: onClose,
            onDelete: onDelete,
            isLoading: isLoading,
            leading: footerLeading,
          ),
        ],
      ),
    );
  }
}

class _SidePanelHeader extends StatelessWidget {
  const _SidePanelHeader({required this.title, this.subtitle, this.badge, this.onClose});

  final String title;
  final String? subtitle;
  final String? badge;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: MedColors.text,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12.5, color: MedColors.text3),
                      ),
                    ],
                  ],
                ),
              ),
              if (onClose != null)
                MedIconButton(
                  icon: PhosphorIcons.x(),
                  tooltip: context.l10n.common_closeButton,
                  variant: MedButtonVariant.secondary,
                  size: MedButtonSize.sm,
                  onPressed: onClose,
                ),
            ],
          ),
          if (badge != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(color: MedColors.blueLight, borderRadius: BorderRadius.circular(8)),
              child: Row(
                children: [
                  Icon(PhosphorIcons.info(), size: 14, color: MedColors.blueText),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      badge!,
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12.5, color: MedColors.blueText),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SidePanelFooter extends StatelessWidget {
  const _SidePanelFooter({
    this.saveLabel,
    this.onSave,
    this.onClose,
    this.onDelete,
    this.isLoading = false,
    this.leading,
  });

  final Widget? leading;

  final String? saveLabel;
  final VoidCallback? onSave;
  final VoidCallback? onClose;
  final VoidCallback? onDelete;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: MedColors.border2))),
      child: Row(
        children: [
          if (leading != null) leading!,
          if (onDelete != null)
            MedButton(
              label: l10n.common_deleteTooltip,
              variant: MedButtonVariant.danger,
              size: MedButtonSize.sm,
              prefixIcon: Icon(PhosphorIcons.trash(), size: 14, color: Colors.white),
              onPressed: isLoading ? null : onDelete,
            ),
          const Spacer(),
          MedButton(
            label: l10n.common_dismissButton,
            variant: MedButtonVariant.secondary,
            size: MedButtonSize.sm,
            onPressed: isLoading ? null : onClose,
          ),
          if (onSave != null) ...[
            const SizedBox(width: 8),
            MedButton(
              label: saveLabel ?? l10n.common_saveButton,
              size: MedButtonSize.sm,
              prefixIcon: Icon(PhosphorIcons.check(), size: 14, color: Colors.white),
              onPressed: isLoading ? null : onSave,
              isLoading: isLoading,
            ),
          ],
        ],
      ),
    );
  }
}

/// Form paneli sekmeleri (G05/G15: "Genel · Güvenlik bayrakları · 5 · Muadil ve kısıtlar").
class SidePanelTabs extends StatelessWidget {
  const SidePanelTabs({super.key, required this.labels, required this.selected, required this.onChanged, this.counts});

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  /// Sekme yanında sayı (null → gösterilmez).
  final List<int?>? counts;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: MedColors.border2))),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            InkWell(
              onTap: () => onChanged(i),
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: i == selected ? MedColors.blue : Colors.transparent, width: 2),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      labels[i],
                      style: TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: i == selected ? MedColors.blueText : MedColors.text3,
                      ),
                    ),
                    if (counts != null && i < counts!.length && counts![i] != null) ...[
                      const SizedBox(width: 6),
                      MedCountBadge(count: counts![i]!, tone: MedTone.info),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Form paneli bölümü: küçük büyük harfli başlık + alanlar (G16 "İSTASYON İZİNLERİ").
class PanelSection extends StatelessWidget {
  const PanelSection({super.key, required this.title, required this.children, this.hint});

  final String title;
  final String? hint;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontFamily: MedFonts.sans,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
            color: MedColors.text3,
          ),
        ),
        const SizedBox(height: 10),
        ...[
          for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 12), children[i]],
        ],
        if (hint != null) ...[
          const SizedBox(height: 8),
          Text(hint!, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text4)),
        ],
      ],
    );
  }
}
