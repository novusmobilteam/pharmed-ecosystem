// [SWREQ-CLI-DASH-001] [IEC 62304 §5.5]
// Kabin ortam koşulları kartı — cabinSensorProvider'dan okur, istek atmaz.
// Sınıf: Class B (yalnızca gösterim)

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../core/hardware/hardware.dart';

/// Kabin ortam koşulları kartı (sıcaklık, nem, akü): eşik aralığında konum
/// çubuğu; aralık dışı değer kırmızı. Bekleme ekranı ve ana sayfa kullanır.
class EnvironmentConditionsCard extends ConsumerWidget {
  const EnvironmentConditionsCard({super.key, this.subtitle});

  /// Başlığın altında gösterilecek kaynak (ör. ana kabin adı).
  final String? subtitle;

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

    String range(double? min, double? max, String unit) => (min == null || max == null)
        ? ''
        : l10n.screenSaver_range('${min.toStringAsFixed(0)}–${max.toStringAsFixed(0)} $unit');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: MedShadows.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: MedColors.surface3, borderRadius: BorderRadius.circular(12)),
                child: Icon(PhosphorIcons.thermometerSimple(), size: 19, color: MedColors.text2),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.screenSaver_envTitle,
                      style: const TextStyle(
                        fontFamily: MedFonts.sans,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: MedColors.text2,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
                      ),
                  ],
                ),
              ),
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
            style: const TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: MedColors.text3,
            ),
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

