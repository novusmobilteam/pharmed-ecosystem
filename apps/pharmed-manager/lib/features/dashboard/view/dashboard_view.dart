import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../../core/core.dart';
import '../../auth/notifier/auth_notifier.dart';
import '../../home/notifier/home_notifier.dart';
import '../dashboard.dart';

// [SWREQ-MGR-DASH-001]
// Manager ana sayfa (G01) — kurumun anlık özeti.
// 4×2 ızgara:
//   üst: Eksik stok bildirimleri (2 kolon, mobil kabin yoksa yok) · Kabinler · Uygulanmamış reçeteler
//   alt: Yaklaşan tedaviler · İlaç hareketleri · SKT geçmiş malzemeler (2 kolon)
// Sınıf: Class A

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => DashboardNotifier(
        getCabins: context.read(),
        getMissingStocks: context.read(),
        approveMissingStock: context.read(),
        rejectMissingStock: context.read(),
        getUnappliedPrescriptions: context.read(),
        getUpcomingTreatments: context.read(),
        getDrugActivities: context.read(),
        getExpiredStocks: context.read(),
      )..init(),
      child: Consumer<DashboardNotifier>(
        builder: (context, notifier, _) {
          if (notifier.isInitialLoading) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }
          if (notifier.showFullScreenError) {
            return _FullScreenError(
              message: notifier.cabinsError ?? context.l10n.dashboard_cabinsLoadErrorFallback,
              onRetry: notifier.fetchCabins,
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(notifier: notifier),
              const SizedBox(height: 16),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) => _Grid(notifier: notifier, maxWidth: constraints.maxWidth),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.notifier});

  final DashboardNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = <DashboardStation?>[null, ...notifier.stations];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.managerShell_home,
              style: const TextStyle(
                fontFamily: MedFonts.title,
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: MedColors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.managerDash_subtitle,
              style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13.5, color: MedColors.text3),
            ),
          ],
        ),
        const SizedBox(width: 24),
        MedToolbarSelect<DashboardStation?>(
          title: l10n.report_stationLabel,
          icon: PhosphorIcons.buildings(),
          options: options,
          labelOf: (s) => s?.name ?? l10n.report_allOption,
          value: notifier.selectedStation,
          placeholder: l10n.report_allOption,
          onChanged: (s) => notifier.selectStation(s?.id),
        ),
        const SizedBox(width: 8),
        MedIconButton(
          icon: PhosphorIcons.arrowClockwise(),
          tooltip: l10n.managerDash_refresh,
          variant: MedButtonVariant.secondary,
          size: MedButtonSize.sm,
          isLoading: notifier.cabinsLoading,
          onPressed: notifier.cabinsLoading ? null : notifier.refresh,
        ),
      ],
    );
  }
}

/// 4 kolon × 2 satır. Mobil kabin yoksa üst satır: Kabinler (2) · Uygulanmamış (2).
class _Grid extends StatelessWidget {
  const _Grid({required this.notifier, required this.maxWidth});

  final DashboardNotifier notifier;
  final double maxWidth;

  static const double gap = 16;

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthNotifier>().isLoggedIn;
    final showShortage = notifier.hasMobileCabins;

    Widget row(List<(int, Widget)> cells) => Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cells.length; i++) ...[
            if (i > 0) const SizedBox(width: gap),
            Expanded(flex: cells[i].$1, child: cells[i].$2),
          ],
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row([
          if (showShortage) (2, _ShortagePanel(notifier: notifier, canAct: isLoggedIn)),
          (showShortage ? 1 : 2, _CabinsPanel(notifier: notifier)),
          (showShortage ? 1 : 2, _UnappliedPanel(notifier: notifier)),
        ]),
        const SizedBox(height: gap),
        row([
          (1, _UpcomingPanel(notifier: notifier)),
          (1, _ActivitiesPanel(notifier: notifier)),
          (2, _ExpiredPanel(notifier: notifier)),
        ]),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Panel çerçevesi ve satırlar
// ─────────────────────────────────────────────────────────────────

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.body, this.subtitle, this.trailing = const []});

  final String title;
  final String? subtitle;
  final List<Widget> trailing;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MedColors.border),
        boxShadow: MedShadows.sm,
      ),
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
                    if (subtitle != null) ...[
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
              ...trailing,
            ],
          ),
          const SizedBox(height: 12),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// Bölüm durumu: ilk yükleme, panel-içi hata, boş, satırlar.
class _SectionBody<T> extends StatelessWidget {
  const _SectionBody({required this.section, required this.rowBuilder, this.onRetry, this.header});

  final DashboardSection<List<T>> section;
  final Widget Function(T item) rowBuilder;
  final VoidCallback? onRetry;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (section.isInitialLoading || (section.data == null && section.error == null)) {
      return const Center(child: SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2)));
    }
    if (section.showError) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              section.error!,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12.5, color: MedColors.text3),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 8),
              MedButton(
                label: l10n.common_retryButton,
                size: MedButtonSize.sm,
                variant: MedButtonVariant.secondary,
                prefixIcon: Icon(PhosphorIcons.arrowClockwise(), size: 14),
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      );
    }
    final items = section.data ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) ...[header!, const SizedBox(height: 8)],
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text(
                    l10n.managerDash_empty,
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text4),
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: items.length,
                  itemBuilder: (context, i) => rowBuilder(items[i]),
                ),
        ),
      ],
    );
  }
}

/// Panel satırı: sabit yükseklik, alt çizgi, isteğe bağlı tıklama.
class _Row extends StatelessWidget {
  const _Row({required this.children, this.minHeight = 40, this.onTap});

  final List<Widget> children;
  final double minHeight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: MedColors.border2))),
      child: Row(spacing: 10, children: children),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, borderRadius: BorderRadius.circular(6), child: row);
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.text, {this.width, this.strong = false, this.mono = false, this.color, this.align});

  final String text;
  final double? width;
  final bool strong;
  final bool mono;
  final Color? color;
  final TextAlign? align;

  @override
  Widget build(BuildContext context) {
    final t = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: align,
      style: TextStyle(
        fontFamily: mono ? MedFonts.mono : MedFonts.sans,
        fontSize: mono ? 12.5 : 13,
        fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
        color: color ?? (strong ? MedColors.text : MedColors.text2),
      ),
    );
    return width == null ? Expanded(child: t) : SizedBox(width: width, child: t);
  }
}

/// İlgili tam ekranı açan "Tümü" bağlantısı; kullanıcının o menüye yetkisi
/// yoksa çizilmez.
class _ViewAll extends StatelessWidget {
  const _ViewAll({required this.route});

  final String route;

  @override
  Widget build(BuildContext context) {
    final home = context.read<HomeNotifier>();
    final menu = home.navigableMenus.where((m) => m.route == route).firstOrNull;
    if (menu == null) return const SizedBox.shrink();
    return MedButton(
      label: context.l10n.managerDash_viewAll,
      variant: MedButtonVariant.text,
      size: MedButtonSize.sm,
      onPressed: () => home.selectChild(menu),
    );
  }
}

String _hhmm(DateTime? d) => d == null ? '--:--' : d.formattedTime;

// ─────────────────────────────────────────────────────────────────
// Paneller
// ─────────────────────────────────────────────────────────────────

/// [SWREQ-MGR-DASH-005] Eksik stok bildirimleri — eylem gerektiren tek panel.
class _ShortagePanel extends StatelessWidget {
  const _ShortagePanel({required this.notifier, required this.canAct});

  final DashboardNotifier notifier;
  final bool canAct;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = notifier.shortage.data ?? const <PrescriptionItem>[];
    final pending = items.where((i) => i.status == PrescriptionMovementType.shortageReported).length;
    return _Panel(
      title: l10n.managerDash_shortageTitle,
      subtitle: l10n.managerDash_shortageSubtitle,
      trailing: [if (pending > 0) MedStatusPill(label: l10n.managerDash_pendingCount('$pending'), tone: MedTone.error)],
      body: _SectionBody<PrescriptionItem>(
        section: notifier.shortage,
        onRetry: notifier.retryShortage,
        rowBuilder: (item) {
          final id = item.id;
          final busy = id != null && notifier.isProcessing(id);
          final actionable = canAct && id != null && item.status == PrescriptionMovementType.shortageReported;
          return _Row(
            minHeight: 48,
            children: [
              _Cell(_hhmm(item.activityDate), width: 48, mono: true),
              _Cell(item.prescription?.hospitalization?.patient?.fullName ?? '-', strong: true),
              _Cell(item.medicine?.name ?? '-', color: MedColors.text),
              _Cell(item.physicalService?.name ?? '-', width: 110),
              SizedBox(
                width: 186,
                child: actionable
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        spacing: 6,
                        children: [
                          MedButton(
                            label: l10n.dashboard_missingStockRejectButton,
                            size: MedButtonSize.sm,
                            variant: MedButtonVariant.secondary,
                            prefixIcon: Icon(PhosphorIcons.x(), size: 14),
                            onPressed: busy ? null : () => notifier.rejectMissingStock(id),
                          ),
                          MedButton(
                            label: l10n.dashboard_missingStockApproveButton,
                            size: MedButtonSize.sm,
                            prefixIcon: Icon(PhosphorIcons.check(), size: 14, color: Colors.white),
                            isLoading: busy,
                            onPressed: busy ? null : () => notifier.approveMissingStock(id),
                          ),
                        ],
                      )
                    : Align(
                        alignment: Alignment.centerRight,
                        child: item.status == null
                            ? const SizedBox.shrink()
                            : MedStatusPill(label: item.status!.label(context), tone: item.status!.tone),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Kabinler — istasyona göre gruplu; satıra tıklamak istasyon filtresini seçer.
class _CabinsPanel extends StatelessWidget {
  const _CabinsPanel({required this.notifier});

  final DashboardNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final loadedAt = notifier.cabinsLoadedAt;
    return _Panel(
      title: l10n.managerDash_cabinsTitle,
      body: _SectionBody<DashboardStation>(
        section: DashboardSection(data: notifier.stations),
        header: notifier.cabinsStale
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(color: MedColors.amberLight, borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    Icon(PhosphorIcons.warning(), size: 14, color: MedColors.amberText),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.managerDash_cabinsStale(_hhmm(loadedAt)),
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12.5, color: MedColors.amberText),
                      ),
                    ),
                  ],
                ),
              )
            : null,
        rowBuilder: (s) {
          final selected = notifier.selectedStationId == s.id;
          return _Row(
            onTap: () => notifier.selectStation(selected ? null : s.id),
            children: [
              _Cell(s.name, strong: true, color: selected ? MedColors.blueText : null),
              _Cell(l10n.managerDash_cabinCount('${s.cabins.length}'), width: 64, color: MedColors.text3),
              SizedBox(
                width: 84,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: s.passiveCount > 0
                      ? MedStatusPill(label: l10n.managerDash_cabinsPassive('${s.passiveCount}'), tone: MedTone.warning)
                      : MedStatusPill(label: l10n.managerDash_cabinsActive, tone: MedTone.success),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Uygulanmamış reçeteler — hastaya göre gruplu (kurum geneli).
class _UnappliedPanel extends StatelessWidget {
  const _UnappliedPanel({required this.notifier});

  final DashboardNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final section = notifier.unappliedPrescriptions;
    final now = ServerClock.now();
    final groups = <Object, List<PrescriptionItem>>{};
    for (final item in section.data ?? const <PrescriptionItem>[]) {
      final h = item.prescription?.hospitalization;
      groups.putIfAbsent(h?.id ?? h?.patient?.fullName ?? identityHashCode(item), () => []).add(item);
    }
    final rows = groups.values.toList()
      ..sort((a, b) {
        DateTime first(List<PrescriptionItem> l) =>
            l.map((i) => i.time).whereType<DateTime>().fold(DateTime(9999), (m, t) => t.isBefore(m) ? t : m);
        return first(a).compareTo(first(b));
      });

    return _Panel(
      title: l10n.managerDash_unappliedTitle,
      trailing: [
        if (groups.isNotEmpty) MedCountBadge(count: groups.length, tone: MedTone.warning),
        const _ViewAll(route: 'unappliedPrescriptions'),
      ],
      body: _SectionBody<List<PrescriptionItem>>(
        section: DashboardSection(data: section.data == null ? null : rows, isLoading: section.isLoading, error: section.error),
        onRetry: notifier.retryUnapplied,
        rowBuilder: (items) {
          final overdue = items.any((i) => i.time != null && i.time!.isBefore(now));
          return _Row(
            children: [
              _Cell(items.first.prescription?.hospitalization?.patient?.fullName ?? '-', strong: true),
              _Cell(l10n.managerDash_itemCount('${items.length}'), width: 56, color: MedColors.text3),
              SizedBox(
                width: 84,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: overdue
                      ? MedStatusPill(label: l10n.managerDash_overdue, tone: MedTone.error)
                      : MedStatusPill(label: l10n.managerDash_waiting, tone: MedTone.warning),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _UpcomingPanel extends StatelessWidget {
  const _UpcomingPanel({required this.notifier});

  final DashboardNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _Panel(
      title: l10n.managerDash_upcomingTitle,
      subtitle: l10n.managerDash_upcomingSubtitle('${DashboardNotifier.upcomingWindow.inHours}'),
      body: _SectionBody<UpcomingDose>(
        section: notifier.upcoming,
        onRetry: notifier.retryUpcoming,
        rowBuilder: (d) => _Row(
          children: [
            _Cell(_hhmm(d.time), width: 48, mono: true, color: MedColors.blueText),
            _Cell(d.patient, strong: true),
            _Cell(d.medicine),
          ],
        ),
      ),
    );
  }
}

class _ActivitiesPanel extends StatelessWidget {
  const _ActivitiesPanel({required this.notifier});

  final DashboardNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _Panel(
      title: l10n.managerDash_activitiesTitle,
      subtitle: notifier.selectedStation?.name ?? l10n.managerDash_allStations,
      trailing: const [_ViewAll(route: 'cabin-transaction-report')],
      body: _SectionBody<PrescriptionItemMovement>(
        section: notifier.drugActivities,
        onRetry: notifier.retryDrugActivities,
        rowBuilder: (m) {
          final medicine = m.prescriptionItem?.medicine;
          return _Row(
            children: [
              _Cell(_hhmm(m.createdAt), width: 48, mono: true),
              _Cell(medicine?.name ?? '-', color: MedColors.text),
              SizedBox(
                width: 96,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: MedStatusPill(label: m.type.label(context), tone: m.type.tone),
                ),
              ),
              _Cell(
                medicine?.dispensedQuantityLabel(m.quantity) ?? m.quantity.formatFractional,
                width: 56,
                mono: true,
                align: TextAlign.right,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// [SWREQ-MGR-DASH-010] SKT geçmiş malzemeler (master kabinli istasyonlar).
class _ExpiredPanel extends StatelessWidget {
  const _ExpiredPanel({required this.notifier});

  final DashboardNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = notifier.expiredStocks.data?.length ?? 0;
    return _Panel(
      title: l10n.managerDash_expiredTitle,
      trailing: [
        if (count > 0) MedCountBadge(count: count),
        const _ViewAll(route: 'expiring-materials-report'),
      ],
      body: _SectionBody<CabinStock>(
        section: notifier.expiredStocks,
        onRetry: notifier.retryExpiredStocks,
        rowBuilder: (stock) {
          final location = [
            stock.assignment?.cabin?.name,
            [stock.shelfNo, stock.corpartmentNo].whereType<Object>().join(' · '),
          ].whereType<String>().where((e) => e.isNotEmpty).join(' · ');
          final miad = stock.miadDate;
          return _Row(
            children: [
              _Cell(stock.medicine?.name ?? '-', strong: true),
              _Cell(location.isEmpty ? '-' : location, width: 160, color: MedColors.text3),
              _Cell(
                stock.medicine?.stockLabel(stock.quantity) ?? stock.quantity.formatFractional,
                width: 64,
                mono: true,
                align: TextAlign.right,
              ),
              _Cell(
                miad == null ? '-' : '${miad.month.toString().padLeft(2, '0')}.${miad.year}',
                width: 70,
                mono: true,
                color: MedColors.redText,
                align: TextAlign.right,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FullScreenError extends StatelessWidget {
  const _FullScreenError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(PhosphorIcons.warningCircle(), size: 40, color: MedColors.text3),
          const SizedBox(height: 12),
          Text(message, style: MedTextStyles.bodyMd(color: MedColors.text2), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          MedButton(
            label: context.l10n.common_retryButton,
            prefixIcon: Icon(PhosphorIcons.arrowClockwise(), size: 16),
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
