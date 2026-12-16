// [SWREQ-CLI-AUTH-005] [IEC 62304 §5.5]
// Bekleme ekranı: oturum kapalıyken (manuel çıkış, hareketsizlik zaman aşımı,
// sunucu oturumu düşürdü) kilitli dashboard yerine gösterilir. Hasta adı
// göstermez — yalnızca sayılar, saat, kabin/ortam durumu. Ekrana dokunmak giriş
// dialogunu açar; giriş başarılı olunca router servis seçimine/dashboard'a geçer.
// Veri dashboard notifier'ından ve kabin donanım provider'larından okunur;
// bu ekran kendi isteğini atmaz.
// Sınıf: Class B (yalnızca gösterim; iş mantığını etkilemez)

import 'dart:async';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/hardware/hardware.dart';
import '../../auth/auth.dart';
import '../../dashboard/presentation/notifier/dashboard_notifier.dart';

/// Derleme sürümü (`--dart-define=APP_VERSION=…`, README).
const String _appVersion = String.fromEnvironment('APP_VERSION', defaultValue: 'dev');

class ScreenSaverScreen extends ConsumerStatefulWidget {
  const ScreenSaverScreen({super.key});

  @override
  ConsumerState<ScreenSaverScreen> createState() => _ScreenSaverScreenState();
}

class _ScreenSaverScreenState extends ConsumerState<ScreenSaverScreen> {
  @override
  void initState() {
    super.initState();
    // Dashboard verisi oturumdan bağımsız tutulur (periyodik yenileme sürer).
    // Hiç yüklenmemişse (ör. dashboard hiç açılmadan oturum düştü) yükle;
    // yüklüyse yaklaşan tedavi/aktivite sayılarını tazele.
    Future.microtask(() {
      if (!mounted) return;
      final dashboard = ref.read(dashboardNotifierProvider);
      if (dashboard.station == null) {
        if (!dashboard.isMainDataLoading) dashboard.initialize();
      } else {
        dashboard.refresh(forceRefresh: false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = ref.watch(dashboardNotifierProvider);
    final station = dashboard.station;

    return Scaffold(
      backgroundColor: MedColors.bg,
      body: GestureDetector(
        // Ekranın her yerine dokunmak girişi açar.
        behavior: HitTestBehavior.opaque,
        onTap: () => showLoginDialog(context),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final leftWidth = (constraints.maxWidth * 0.34).clamp(420.0, 620.0);
            return Padding(
              padding: const EdgeInsets.fromLTRB(56, 44, 56, 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Header(),
                  const SizedBox(height: 32),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: leftWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 20, child: _UpcomingCard(treatments: dashboard.upcomingTreatments)),
                              const SizedBox(height: 16),
                              Expanded(flex: 20, child: _ActivityCard(movements: dashboard.drugActivities)),
                              const SizedBox(height: 16),
                              Expanded(flex: 27, child: _CabinCard(data: dashboard.primaryCabinData())),
                              const SizedBox(height: 16),
                              const Expanded(flex: 23, child: _EnvironmentCard()),
                            ],
                          ),
                        ),
                        const SizedBox(width: 40),
                        const Expanded(child: _ClockPanel()),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  _Footer(serviceName: station?.service?.name, stationName: station?.name),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ── Üst bar ──────────────────────────────────────────────────────────────────

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final attention = _needsAttention(ref);
    return SizedBox(
      height: 64,
      child: Row(
        children: [
          const PharmedMark(size: 52),
          const SizedBox(width: 16),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pharmed',
                style: TextStyle(
                  fontFamily: MedFonts.title,
                  fontSize: 34,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.5,
                  height: 1,
                  color: MedColors.brand,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.screenSaver_tagline.toUpperCase(),
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2.4,
                  color: MedColors.text3,
                ),
              ),
            ],
          ),
          const Spacer(),
          _Pill(
            leading: _BreathingDot(color: attention ? MedColors.amber : MedColors.green),
            label: attention ? l10n.screenSaver_systemsAttention : l10n.screenSaver_systemsNormal,
            color: attention ? MedColors.amberText : MedColors.greenText,
            weight: FontWeight.w600,
          ),
          const SizedBox(width: 12),
          ValueListenableBuilder<bool?>(
            valueListenable: ServerReachability.reachable,
            builder: (context, reachable, _) => _Pill(
              leading: Icon(
                reachable == false ? PhosphorIcons.wifiSlash() : PhosphorIcons.wifiHigh(),
                size: 20,
                color: reachable == false ? MedColors.red : MedColors.text2,
              ),
              label: switch (reachable) {
                true => l10n.screenSaver_networkOnline,
                false => l10n.screenSaver_networkOffline,
                null => l10n.screenSaver_networkUnknown,
              },
              color: reachable == false ? MedColors.redText : MedColors.text2,
              weight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kabin bağlantı hatası, aralık dışı ortam değeri, kritik akü veya sunucuya
/// ulaşılamaması → "Dikkat gerektiren durum var".
bool _needsAttention(WidgetRef ref) {
  final conn = ref.watch(cabinConnectionProvider.select((c) => c.status));
  final sensor = ref.watch(cabinSensorProvider);
  final reading = sensor.reading;
  final outOfRange =
      sensor.thresholds.temperatureStatus(reading?.temperature) == SensorStatus.outOfRange ||
      sensor.thresholds.humidityStatus(reading?.humidity) == SensorStatus.outOfRange ||
      (reading?.isBatteryCritical ?? false);
  return conn == CabinConnectionStatus.error || outOfRange || ServerReachability.reachable.value == false;
}

class _Pill extends StatelessWidget {
  const _Pill({required this.leading, required this.label, required this.color, required this.weight});

  final Widget leading;
  final String label;
  final Color color;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: MedColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          leading,
          Text(label, style: TextStyle(fontFamily: MedFonts.sans, fontSize: 16, fontWeight: weight, color: color)),
        ],
      ),
    );
  }
}

// ── Sol kolon kartları ───────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 20)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: MedShadows.sm,
      ),
      child: child,
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon, this.size = 52, this.accent = false});

  final IconData icon;
  final double size;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent ? MedColors.blueLight : MedColors.surface3,
        borderRadius: BorderRadius.circular(size >= 52 ? 14 : 12),
      ),
      child: Icon(icon, size: size * 0.48, color: accent ? MedColors.blue : MedColors.text2),
    );
  }
}

const _cardTitleStyle = TextStyle(
  fontFamily: MedFonts.sans,
  fontSize: 16,
  fontWeight: FontWeight.w600,
  color: MedColors.text2,
);

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({required this.treatments});

  final List<UpcomingTreatment>? treatments;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = treatments ?? const <UpcomingTreatment>[];
    final patients = list.length;
    final items = list.fold<int>(0, (sum, t) => sum + (t.treatmentCount ?? 0));
    // Sıradaki = en erken ilk tedavi saati (gecikmiş olabilir). Hasta adı yok, yalnızca oda.
    final next = list.where((t) => t.firstTreatmentTime != null).sortedBy((t) => t.firstTreatmentTime!).firstOrNull;

    return _Card(
      child: Row(
        children: [
          _IconTile(icon: PhosphorIcons.clockCountdown(), accent: true),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.screenSaver_upcomingTitle, style: _cardTitleStyle),
                const SizedBox(height: 6),
                if (treatments == null)
                  const _ValueSkeleton()
                else if (patients == 0)
                  _EmptyLines(title: l10n.screenSaver_upcomingEmpty, hint: l10n.screenSaver_upcomingEmptyHint)
                else
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '$patients ',
                          style: const TextStyle(fontFamily: MedFonts.title, fontSize: 40, fontWeight: FontWeight.w600),
                        ),
                        TextSpan(
                          text: l10n.screenSaver_patientsUnit,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        TextSpan(
                          text: '  ${l10n.screenSaver_itemsSuffix(items.toString())}',
                          style: const TextStyle(fontSize: 16, color: MedColors.text3),
                        ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: MedFonts.sans, color: MedColors.text, height: 1),
                  ),
              ],
            ),
          ),
          if (next != null) ...[
            const SizedBox(width: 12),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 4,
              children: [
                Text(
                  next.isDelayed ? l10n.screenSaver_delayed : l10n.screenSaver_next,
                  style: TextStyle(
                    fontFamily: MedFonts.mono,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1,
                    color: next.isDelayed ? MedColors.redText : MedColors.text3,
                  ),
                ),
                Text(
                  DateFormat('HH:mm').format(next.firstTreatmentTime!),
                  style: TextStyle(
                    fontFamily: MedFonts.mono,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: next.isDelayed ? MedColors.red : MedColors.blue,
                  ),
                ),
                if (next.roomName case final room? when room.isNotEmpty)
                  Text(room, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text2)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.movements});

  final List<PrescriptionItemMovement>? movements;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final list = movements ?? const <PrescriptionItemMovement>[];
    final last = list.where((m) => m.createdAt != null).sortedBy((m) => m.createdAt!).lastOrNull;

    return _Card(
      child: Row(
        children: [
          _IconTile(icon: PhosphorIcons.pulse()),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.screenSaver_activityTitle, style: _cardTitleStyle),
                const SizedBox(height: 6),
                if (movements == null)
                  const _ValueSkeleton()
                else if (list.isEmpty)
                  _EmptyLines(title: l10n.screenSaver_activityEmpty, hint: l10n.screenSaver_activityEmptyHint)
                else
                  _EmptyLines(
                    title: l10n.screenSaver_activityCount(list.length.toString()),
                    hint: last == null ? null : l10n.screenSaver_activityLast(DateFormat('HH:mm').format(last.createdAt!)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyLines extends StatelessWidget {
  const _EmptyLines({required this.title, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 20, fontWeight: FontWeight.w600, color: MedColors.text),
        ),
        if (hint != null)
          Text(
            hint!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text3),
          ),
      ],
    );
  }
}

class _ValueSkeleton extends StatelessWidget {
  const _ValueSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: 28,
      decoration: BoxDecoration(color: MedColors.skeleton, borderRadius: BorderRadius.circular(6)),
    );
  }
}

// ── Kabin durumu ─────────────────────────────────────────────────────────────

class _CabinCard extends ConsumerWidget {
  const _CabinCard({required this.data});

  final CabinVisualizerData? data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status = ref.watch(cabinConnectionProvider.select((c) => c.status));
    final rows = _cabinRows(data?.slots ?? const []);
    final counts = {for (final s in DrawerStatus.values) s: 0};
    for (final row in rows) {
      for (final cell in row) {
        counts[cell] = counts[cell]! + 1;
      }
    }

    final (connLabel, connColor, connBg) = switch (status) {
      CabinConnectionStatus.connected => (
        l10n.dashboard_cabinConnectionStatus_connected,
        MedColors.greenText,
        MedColors.greenLight,
      ),
      CabinConnectionStatus.connecting => (
        l10n.dashboard_cabinConnectionStatus_connecting,
        MedColors.amberText,
        MedColors.amberLight,
      ),
      CabinConnectionStatus.error => (
        l10n.dashboard_cabinConnectionStatus_error,
        MedColors.redText,
        MedColors.redLight,
      ),
      CabinConnectionStatus.disconnected => (
        l10n.dashboard_cabinConnectionStatus_disconnected,
        MedColors.text2,
        MedColors.surface3,
      ),
    };

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _IconTile(icon: PhosphorIcons.squaresFour(), size: 40),
              const SizedBox(width: 14),
              Expanded(child: Text(l10n.screenSaver_cabinTitle, style: _cardTitleStyle)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: connBg, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: connColor, shape: BoxShape.circle),
                    ),
                    Text(
                      connLabel,
                      style: TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: connColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: rows.isEmpty
                ? Center(
                    child: Text(
                      l10n.screenSaver_noData,
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text3),
                    ),
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _CabinMiniGrid(rows: rows)),
                      const SizedBox(width: 24),
                      SizedBox(
                        width: 170,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 10,
                          children: [
                            _LegendRow(color: MedColors.blue, label: l10n.drawerStatus_full, count: counts[DrawerStatus.full]!),
                            _LegendRow(color: MedColors.amber, label: l10n.drawerStatus_low, count: counts[DrawerStatus.low]!),
                            _LegendRow(
                              color: MedColors.red,
                              label: l10n.drawerStatus_critical,
                              count: counts[DrawerStatus.critical]!,
                            ),
                            _LegendRow(
                              color: MedColors.cellEmptyBorder,
                              label: l10n.drawerStatus_empty,
                              count: counts[DrawerStatus.empty]!,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Her fiziksel çekmece bir satır; satırdaki kutular gözlerin stok durumu.
/// Kübikte iade kutusu birleşik tek kutu olarak eklenir; mobil çekmecelerde
/// göz bazlı stok görseli olmadığından çekmece tek "dolu" kutu çizilir
/// (dashboard'daki kabin özetiyle aynı).
List<List<DrawerStatus>> _cabinRows(List<DrawerSlotVisual> slots) => [
  for (final slot in slots)
    switch (slot) {
      KubicSlotVisual(:final cells, :final mergedReturnStatus) => [...cells, ?mergedReturnStatus],
      UnitDoseSlotVisual(:final cells) => cells,
      SerumSlotVisual(:final status) => [status],
      MobileSlotVisual() => [DrawerStatus.full],
    },
].where((r) => r.isNotEmpty).toList();

class _CabinMiniGrid extends StatelessWidget {
  const _CabinMiniGrid({required this.rows});

  final List<List<DrawerStatus>> rows;

  static (Color, Color) _colors(DrawerStatus s) => switch (s) {
    DrawerStatus.full => (MedColors.cellFull, MedColors.cellFullBorder),
    DrawerStatus.low => (MedColors.cellLow, MedColors.cellLowBorder),
    DrawerStatus.critical => (MedColors.cellCritical, MedColors.cellCriticalBorder),
    DrawerStatus.empty => (MedColors.cellEmpty, MedColors.cellEmptyBorder),
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: MedColors.surface2,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MedColors.border2),
      ),
      child: Column(
        spacing: 6,
        children: [
          for (final row in rows)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: row.length > 12 ? 3 : 6,
                children: [
                  for (final cell in row)
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: _colors(cell).$1,
                          borderRadius: BorderRadius.circular(row.length > 12 ? 3 : 6),
                          border: Border.all(color: _colors(cell).$2, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({required this.color, required this.label, required this.count});

  final Color color;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
        ),
        Expanded(
          child: Text(label, style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text2)),
        ),
        Text(
          '$count',
          style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 15, fontWeight: FontWeight.w500, color: MedColors.text),
        ),
      ],
    );
  }
}

// ── Ortam koşulları ──────────────────────────────────────────────────────────

class _EnvironmentCard extends ConsumerWidget {
  const _EnvironmentCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(cabinSensorProvider);
    final t = state.thresholds;
    final r = state.reading;
    final nf1 = NumberFormat('0.0', Localizations.localeOf(context).toString());

    final tempOk = t.temperatureStatus(r?.temperature) != SensorStatus.outOfRange;
    final humOk = t.humidityStatus(r?.humidity) != SensorStatus.outOfRange;
    final batteryOk = !(r?.isBatteryCritical ?? false);
    final hasData = r != null && (r.hasTempHumidity || r.hasBattery);

    String range(double? min, double? max, String unit) =>
        (min == null || max == null) ? '' : l10n.screenSaver_range('${min.toStringAsFixed(0)}–${max.toStringAsFixed(0)} $unit');

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _IconTile(icon: PhosphorIcons.thermometerSimple(), size: 40),
              const SizedBox(width: 14),
              Expanded(child: Text(l10n.screenSaver_envTitle, style: _cardTitleStyle)),
              Text(
                !hasData
                    ? l10n.screenSaver_noData
                    : (tempOk && humOk && batteryOk ? l10n.screenSaver_envAllInRange : l10n.screenSaver_envOutOfRange),
                style: TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 14,
                  fontWeight: hasData && !(tempOk && humOk && batteryOk) ? FontWeight.w600 : FontWeight.w400,
                  color: hasData && !(tempOk && humOk && batteryOk) ? MedColors.redText : MedColors.text3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Expanded(
                  child: _EnvTile(
                    label: l10n.dashboard_sensor_temperature,
                    value: r?.temperature == null ? '—' : nf1.format(r!.temperature),
                    unit: '°C',
                    caption: range(t.tempMin, t.tempMax, '°C'),
                    fill: _position(r?.temperature, t.tempMin, t.tempMax),
                    ok: tempOk,
                  ),
                ),
                Expanded(
                  child: _EnvTile(
                    label: l10n.dashboard_sensor_humidity,
                    value: r?.humidity == null ? '—' : r!.humidity!.toStringAsFixed(0),
                    unit: '%',
                    caption: range(t.humidityMin, t.humidityMax, '%'),
                    fill: _position(r?.humidity, t.humidityMin, t.humidityMax),
                    ok: humOk,
                  ),
                ),
                Expanded(
                  child: _EnvTile(
                    label: l10n.dashboard_sensor_battery,
                    value: r?.batteryVolts == null ? '—' : nf1.format(r!.batteryVolts),
                    unit: 'V',
                    caption: r?.batteryPercent == null
                        ? ''
                        : l10n.screenSaver_batteryCharge(r!.batteryPercent!.toStringAsFixed(0)),
                    fill: r?.batteryPercent == null ? null : (r!.batteryPercent! / 100).clamp(0.0, 1.0),
                    ok: batteryOk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Değerin aralık içindeki konumu (0–1). Aralık yoksa null (çubuk boş).
  static double? _position(double? value, double? min, double? max) {
    if (value == null || min == null || max == null || max <= min) return null;
    return ((value - min) / (max - min)).clamp(0.0, 1.0);
  }
}

class _EnvTile extends StatelessWidget {
  const _EnvTile({
    required this.label,
    required this.value,
    required this.unit,
    required this.caption,
    required this.fill,
    required this.ok,
  });

  final String label;
  final String value;
  final String unit;
  final String caption;
  final double? fill;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final color = ok ? MedColors.green : MedColors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: ok ? MedColors.surface2 : MedColors.redLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ok ? MedColors.border2 : MedColors.cellCriticalBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, fontWeight: FontWeight.w500, color: MedColors.text3),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: value,
                    style: const TextStyle(fontFamily: MedFonts.title, fontSize: 30, fontWeight: FontWeight.w600),
                  ),
                  TextSpan(
                    text: ' $unit',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: MedColors.text2),
                  ),
                ],
              ),
              style: const TextStyle(fontFamily: MedFonts.sans, color: MedColors.text, height: 1),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: SizedBox(
                  height: 6,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const ColoredBox(color: MedColors.track),
                      if (fill != null)
                        FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: math.max(fill!, 0.02),
                          child: ColoredBox(color: color),
                        ),
                    ],
                  ),
                ),
              ),
              Text(
                caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12, color: MedColors.text3),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Saat + dokun çağrısı ─────────────────────────────────────────────────────

class _ClockPanel extends StatefulWidget {
  const _ClockPanel();

  @override
  State<_ClockPanel> createState() => _ClockPanelState();
}

class _ClockPanelState extends State<_ClockPanel> {
  late DateTime _now = ServerClock.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = ServerClock.now();
      // Yalnızca dakika değişince yeniden çiz.
      if (now.minute != _now.minute || now.day != _now.day) setState(() => _now = now);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final date = DateFormat('d MMMM y, EEEE', locale).format(_now);
    final time = DateFormat('HH:mm').format(_now);

    return Container(
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: MedColors.border),
        boxShadow: MedShadows.sm,
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            date,
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 26, fontWeight: FontWeight.w500, color: MedColors.text2),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                time,
                style: const TextStyle(
                  fontFamily: MedFonts.title,
                  fontSize: 184,
                  fontWeight: FontWeight.w300,
                  height: 1,
                  letterSpacing: -4,
                  fontFeatures: [FontFeature.tabularFigures()],
                  color: MedColors.text,
                ),
              ),
            ),
          ),
          const SizedBox(height: 56),
          const _TapPrompt(),
        ],
      ),
    );
  }
}

class _TapPrompt extends StatelessWidget {
  const _TapPrompt();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 96,
      padding: const EdgeInsets.only(left: 14, right: 40),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(48),
        border: Border.all(color: MedColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x1A1E325A), blurRadius: 32, offset: Offset(0, 12)),
          BoxShadow(color: Color(0x0D1E325A), blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _PulsingTouchIcon(),
          const SizedBox(width: 22),
          Flexible(
            child: Text(
              context.l10n.screenSaver_tapToStart,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 28, fontWeight: FontWeight.w600, color: MedColors.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dokunma çağrısındaki ikon: genişleyip sönen iki halka (hareket azaltma
/// açıksa durağan).
class _PulsingTouchIcon extends StatefulWidget {
  const _PulsingTouchIcon();

  @override
  State<_PulsingTouchIcon> createState() => _PulsingTouchIconState();
}

class _PulsingTouchIconState extends State<_PulsingTouchIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2800));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _ring(double t) {
    final eased = Curves.easeOutCubic.transform(t);
    return Transform.scale(
      scale: 1 + 0.9 * eased,
      child: Opacity(
        opacity: 0.35 * (1 - t),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: MedColors.brand, width: 2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68,
      height: 68,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) => Stack(
          fit: StackFit.expand,
          children: [
            if (_c.isAnimating) ...[_ring(_c.value), _ring((_c.value + 0.5) % 1)],
            child!,
          ],
        ),
        child: Container(
          decoration: const BoxDecoration(color: MedColors.brand, shape: BoxShape.circle),
          child: Icon(PhosphorIcons.handTap(), size: 32, color: Colors.white),
        ),
      ),
    );
  }
}

class _BreathingDot extends StatefulWidget {
  const _BreathingDot({required this.color});

  final Color color;

  @override
  State<_BreathingDot> createState() => _BreathingDotState();
}

class _BreathingDotState extends State<_BreathingDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 3));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => Opacity(
        opacity: 1 - 0.45 * math.sin(math.pi * _c.value),
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

// ── Alt bar ──────────────────────────────────────────────────────────────────

class _Footer extends StatelessWidget {
  const _Footer({required this.serviceName, required this.stationName});

  final String? serviceName;
  final String? stationName;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          Icon(PhosphorIcons.mapPin(), size: 22, color: MedColors.text2),
          const SizedBox(width: 14),
          if (serviceName case final service? when service.isNotEmpty) ...[
            Text(
              service,
              style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 18, fontWeight: FontWeight.w600, color: MedColors.text),
            ),
            Container(width: 1, height: 20, margin: const EdgeInsets.symmetric(horizontal: 14), color: MedColors.divider),
          ],
          Text(
            stationName ?? '',
            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 17, color: MedColors.text2),
          ),
          const Spacer(),
          const Text(
            _appVersion,
            style: TextStyle(fontFamily: MedFonts.mono, fontSize: 14, color: MedColors.text3),
          ),
        ],
      ),
    );
  }
}
