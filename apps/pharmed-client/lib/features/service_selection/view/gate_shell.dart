// [SWREQ-CORE-AUTH-002] [IEC 62304 §5.5]
// Girişten sonra dashboard'a kadarki kapı ekranlarının (yetki kontrolü,
// servis seçimi, yetkisiz, cihaz kayıtlı değil, doğrulanamadı) ortak kabuğu
// (Claude Design C06/C18): üst bar (logo · istasyon · saat · kullanıcı menüsü)
// ve ortada içerik.
// Sınıf: Class B

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:pharmed_utils/pharmed_utils.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../auth/auth.dart';

class GateShell extends StatelessWidget {
  const GateShell({super.key, required this.stationName, required this.child});

  final String? stationName;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MedColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(40, 28, 40, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TopBar(stationName: stationName),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.stationName});

  final String? stationName;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          const PharmedMark(size: 40),
          const SizedBox(width: 12),
          const Text(
            'Pharmed',
            style: TextStyle(
              fontFamily: MedFonts.title,
              fontSize: 26,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.4,
              color: MedColors.brand,
            ),
          ),
          if (stationName case final name? when name.isNotEmpty) ...[
            Container(
              width: 1,
              height: 24,
              margin: const EdgeInsets.symmetric(horizontal: 18),
              color: MedColors.divider,
            ),
            Expanded(
              child: Text(
                name.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
            ),
          ],
          const Spacer(),
          const _ClockPill(),
          const SizedBox(width: 12),
          const _UserChip(),
        ],
      ),
    );
  }
}

class _ClockPill extends StatefulWidget {
  const _ClockPill();

  @override
  State<_ClockPill> createState() => _ClockPillState();
}

class _ClockPillState extends State<_ClockPill> {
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
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: MedColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Icon(PhosphorIcons.clock(), size: 18, color: MedColors.text2),
          Text(
            DateFormat('HH:mm').format(_now),
            style: const TextStyle(
              fontFamily: MedFonts.mono,
              fontSize: 17,
              fontWeight: FontWeight.w500,
              color: MedColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Oturumdaki kullanıcı; dokununca "Oturumu kapat" menüsü.
class _UserChip extends ConsumerWidget {
  const _UserChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider.select((s) => s is AuthLoggedIn ? s.user : null));
    if (user == null) return const SizedBox.shrink();
    final initials = [
      user.name,
      user.surname,
    ].where((p) => p.trim().isNotEmpty).map((p) => p.trim().characters.first.toUpperCase()).join();

    return MenuAnchor(
      alignmentOffset: const Offset(0, 6),
      menuChildren: [
        MenuItemButton(
          leadingIcon: Icon(PhosphorIcons.signOut(), size: 20, color: MedColors.redText),
          onPressed: () => ref.read(authNotifierProvider.notifier).logout(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              context.l10n.stationAccess_logoutButton,
              style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.redText),
            ),
          ),
        ),
      ],
      builder: (context, controller, _) => Material(
        color: MedColors.surface,
        shape: const StadiumBorder(side: BorderSide(color: MedColors.border)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => controller.isOpen ? controller.close() : controller.open(),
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
                      user.fullName.isNotEmpty ? user.fullName : '${user.name} ${user.surname}'.trim(),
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
      ),
    );
  }
}

/// C18 durum görünümü: büyük tonlu daire ikon, başlık, açıklama, eylemler.
class GateStatusView extends StatelessWidget {
  const GateStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.tone,
    this.busy = false,
    this.actions = const [],
  });

  final String title;
  final String? message;
  final IconData? icon;
  final MedTone? tone;

  /// true → ikon yerine ilerleme göstergesi (yetki kontrol ediliyor).
  final bool busy;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = tone == null ? null : MedSemanticColors.of(tone!);
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              if (busy)
                const SizedBox.square(dimension: 56, child: CircularProgressIndicator(strokeWidth: 4))
              else if (icon != null)
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(color: colors?.background ?? MedColors.blueLight, shape: BoxShape.circle),
                  child: Icon(icon, size: 44, color: colors?.foreground ?? MedColors.blueText),
                ),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: MedFonts.title,
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: MedColors.text,
                ),
              ),
              if (message != null)
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, height: 1.5, color: MedColors.text2),
                ),
              if (actions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(spacing: 12, runSpacing: 12, alignment: WrapAlignment.center, children: actions),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
