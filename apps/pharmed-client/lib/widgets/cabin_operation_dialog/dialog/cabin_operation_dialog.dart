import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../widgets.dart';

// Claude Design B03: başlık (ikon + işlem adı + bağlam), 4 adımlı çubuk,
// durum bloğu (bekleme / eylem / hata), sayaç rozetleri, uyarılar, kalem
// listesi ve sağa hizalı eylemler.
class CabinOperationDialog extends StatelessWidget {
  const CabinOperationDialog({
    super.key,
    required this.type,
    required this.statusInput,
    required this.stats,
    required this.banners,
    required this.footerContent,
    required this.child,
    this.subtitle,
  });

  final CabinInventoryType type;
  final OperationStatusInput statusInput;
  final List<StatCellData> stats;
  final List<Widget> banners;
  final FooterContent footerContent;
  final Widget child;

  /// Başlık altı bağlam (örn. "Mobil kabin · Ç2 · G1 · Kemal Demir").
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: MedColors.surface,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(type: type, subtitle: subtitle),
              const SizedBox(height: 16),
              OperationStepBar(current: statusInput.step, failed: statusInput.stepFailed),
              const SizedBox(height: 18),
              _StatusBlock(input: statusInput),
              if (stats.isNotEmpty) ...[const SizedBox(height: 14), OperationStatsRow(cells: stats)],
              if (banners.isNotEmpty) ...[const SizedBox(height: 12), Column(children: banners)],
              const SizedBox(height: 12),
              Flexible(child: child),
              OperationDialogFooter(content: footerContent),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.type, this.subtitle});

  final CabinInventoryType type;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: MedColors.blueLight, borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.inventory_2_outlined, size: 20, color: MedColors.blue),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                type.title,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              if (subtitle case final text?)
                Text(text, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text2)),
            ],
          ),
        ),
      ],
    );
  }
}

/// 4 adımlı çubuk: Ön tarama → Çekmece açık → Kapanış taraması → Kayıt.
/// Mobil işlem dialoğu ve tutarsızlık çözümü (B12) ortak kullanır.
class OperationStepBar extends StatelessWidget {
  const OperationStepBar({super.key, required this.current, this.failed = false});

  /// Etkin adım (0..3); önceki adımlar tamamlandı sayılır.
  final int current;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labels = [l10n.mobileOp_stepPreScan, l10n.mobileOp_stepDrawerOpen, l10n.mobileOp_stepCloseScan, l10n.mobileOp_stepSave];

    Widget dot(int i) {
      final done = i < current;
      final active = i == current;
      final Color bg = done
          ? MedColors.green
          : active
          ? (failed ? MedColors.red : MedColors.blue)
          : MedColors.surface3;
      return Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
        child: done
            ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
            : active && failed
            ? const Icon(Icons.close_rounded, size: 16, color: Colors.white)
            : Text(
                '${i + 1}',
                style: TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : MedColors.text3,
                ),
              ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: MedColors.surface2, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0)
              Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  color: i <= current ? MedColors.green : MedColors.border,
                ),
              ),
            dot(i),
            const SizedBox(width: 8),
            Text(
              labels[i],
              style: TextStyle(
                fontFamily: MedFonts.sans,
                fontSize: 13,
                fontWeight: i == current ? FontWeight.w700 : FontWeight.w500,
                color: i <= current ? MedColors.text : MedColors.text2,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusBlock extends StatelessWidget {
  const _StatusBlock({required this.input});

  final OperationStatusInput input;

  @override
  Widget build(BuildContext context) {
    final (label, icon, _, _) = OperationStatusBadge.resolve(context, input);
    return OperationStatusBlock(kind: input.kind, icon: icon, title: label);
  }
}

/// Durum bloğu: daire içinde gösterge/ikon, BEKLEME/EYLEM/HATA, başlık ve
/// isteğe bağlı açıklama (B03 / B12).
class OperationStatusBlock extends StatelessWidget {
  const OperationStatusBlock({super.key, required this.kind, required this.icon, required this.title, this.subtitle});

  final OperationStatusKind kind;
  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (Color fg, Color bg, String eyebrow) = switch (kind) {
      OperationStatusKind.waiting => (MedColors.blue, MedColors.blueLight, l10n.cabinExecution_stageWaiting),
      OperationStatusKind.action => (MedColors.amberText, MedColors.amberLight, l10n.cabinExecution_stageAction),
      OperationStatusKind.error => (MedColors.red, MedColors.redLight, l10n.cabinExecution_stageError),
      OperationStatusKind.success => (MedColors.green, MedColors.greenLight, l10n.cabinExecution_stageAction),
    };

    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: kind == OperationStatusKind.waiting
              ? SizedBox.square(
                  dimension: 30,
                  child: CircularProgressIndicator(strokeWidth: 4, color: fg, backgroundColor: fg.withValues(alpha: 0.18)),
                )
              : Icon(icon, size: 30, color: fg),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (kind != OperationStatusKind.success)
                Text(
                  eyebrow,
                  style: TextStyle(fontFamily: MedFonts.mono, fontSize: 11, letterSpacing: 1.5, color: fg),
                ),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: MedFonts.title,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              if (subtitle case final text?)
                Text(text, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text2)),
            ],
          ),
        ),
      ],
    );
  }
}
