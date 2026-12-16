// [SWREQ-UI-TOP-001] [IEC 62304 §5.5]
// Kiosk üst barlarının ortak öğeleri (Claude Design C06/C12): sistem durumu
// hapı, saat hapı, kullanıcı çipi + menüsü. Dashboard app bar'ı ve kapı
// ekranları (servis seçimi vb.) aynı öğeleri kullanır.
// Sınıf: Class A (yalnızca gösterim / gezinme)

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_data/pharmed_data.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../core/hardware/hardware.dart';
import '../features/auth/auth.dart';

/// Yuvarlak kenarlı beyaz hap kabuğu (44 px).
class TopBarPill extends StatelessWidget {
  const TopBarPill({super.key, required this.child, this.background, this.borderColor});

  final Widget child;
  final Color? background;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: background ?? MedColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor ?? MedColors.border),
      ),
      child: child,
    );
  }
}

/// "Sistem normal" / "Dikkat gerektiren durum var" / "Sunucuya bağlanılamıyor".
/// Sunucu erişimi uygulamanın kendi isteklerinden gözlenir; kabin bağlantı
/// hatası ya da aralık dışı ortam değeri "dikkat" sayılır.
class TopBarSystemPill extends ConsumerWidget {
  const TopBarSystemPill({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final conn = ref.watch(cabinConnectionProvider.select((c) => c.status));
    final sensor = ref.watch(cabinSensorProvider);
    final reading = sensor.reading;
    final sensorAlert =
        sensor.thresholds.temperatureStatus(reading?.temperature) == SensorStatus.outOfRange ||
        sensor.thresholds.humidityStatus(reading?.humidity) == SensorStatus.outOfRange ||
        (reading?.isBatteryCritical ?? false);
    final attention = conn == CabinConnectionStatus.error || sensorAlert;

    return ValueListenableBuilder<bool?>(
      valueListenable: ServerReachability.reachable,
      builder: (context, reachable, _) {
        final (Color dot, Color text, String label) = reachable == false
            ? (MedColors.red, MedColors.redText, l10n.topBar_serverUnreachable)
            : attention
            ? (MedColors.amber, MedColors.amberText, l10n.screenSaver_systemsAttention)
            : (MedColors.green, MedColors.greenText, l10n.topBar_systemNormal);
        return TopBarPill(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              _BreathingDot(color: dot),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(fontFamily: MedFonts.sans, fontSize: 16, fontWeight: FontWeight.w600, color: text),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Saat hapı (sunucu saati, dakikada bir güncellenir).
class TopBarClockPill extends StatefulWidget {
  const TopBarClockPill({super.key});

  @override
  State<TopBarClockPill> createState() => _TopBarClockPillState();
}

class _TopBarClockPillState extends State<TopBarClockPill> {
  late DateTime _now = ServerClock.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = ServerClock.now();
      if (now.minute != _now.minute) setState(() => _now = now);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TopBarPill(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Icon(PhosphorIcons.clock(), size: 18, color: MedColors.text2),
          Text(
            DateFormat('HH:mm').format(_now),
            style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 17, fontWeight: FontWeight.w500, color: MedColors.text),
          ),
        ],
      ),
    );
  }
}

/// Kullanıcı çipi menüsündeki bir eylem.
class TopBarMenuAction {
  const TopBarMenuAction({required this.icon, required this.label, required this.onTap, this.destructive = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;
}

/// Oturumdaki kullanıcı (baş harfler, ad, rol); dokununca [actions] menüsü.
/// [actions] verilmezse yalnızca "Çıkış Yap".
class TopBarUserChip extends ConsumerWidget {
  const TopBarUserChip({super.key, this.actions});

  final List<TopBarMenuAction>? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider.select((s) => s is AuthLoggedIn ? s.user : null));
    if (user == null) return const SizedBox.shrink();

    final items =
        actions ??
        [
          TopBarMenuAction(
            icon: PhosphorIcons.signOut(),
            label: context.l10n.stationAccess_logoutButton,
            destructive: true,
            onTap: () => ref.read(authNotifierProvider.notifier).logout(),
          ),
        ];

    return MenuAnchor(
      alignmentOffset: const Offset(0, 6),
      style: MenuStyle(
        backgroundColor: const WidgetStatePropertyAll(MedColors.surface),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        side: const WidgetStatePropertyAll(BorderSide(color: MedColors.border)),
      ),
      menuChildren: [
        for (final a in items)
          MenuItemButton(
            leadingIcon: Icon(a.icon, size: 20, color: a.destructive ? MedColors.redText : MedColors.text2),
            onPressed: a.onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 180, minHeight: 48),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  a.label,
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 16,
                    color: a.destructive ? MedColors.redText : MedColors.text,
                  ),
                ),
              ),
            ),
          ),
      ],
      builder: (context, controller, _) => _UserChipFace(
        user: user,
        onTap: () => controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

class _UserChipFace extends StatelessWidget {
  const _UserChipFace({required this.user, required this.onTap});

  final AppUser user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final initials = [user.name, user.surname]
        .where((p) => p.trim().isNotEmpty)
        .map((p) => p.trim().characters.first.toUpperCase())
        .join();
    final name = user.fullName.isNotEmpty ? user.fullName : '${user.name} ${user.surname}'.trim();

    return Material(
      color: MedColors.surface,
      shape: const StadiumBorder(side: BorderSide(color: MedColors.border)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: MedColors.blueLight, shape: BoxShape.circle),
                child: Text(
                  initials,
                  style: const TextStyle(
                    fontFamily: MedFonts.title,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: MedColors.blueText,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontFamily: MedFonts.sans,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: MedColors.text,
                    ),
                  ),
                  if (user.roleName.isNotEmpty)
                    Text(
                      user.roleName,
                      style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text3),
                    ),
                ],
              ),
              Icon(PhosphorIcons.caretDown(), size: 16, color: MedColors.text3),
            ],
          ),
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
