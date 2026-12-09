// Alagöz Holding — "Adalet Yönetim Sistemi" sunum ekran koruyucusu.
//
// NOT: Bu dosya yalnızca `feature/alagoz-screensaver` sunum build'i içindir;
// `dev`'e merge edilmez. Metinler bilerek ARB'ye taşınmadı (tek seferlik,
// kuruma özel sunum ekranı). Kurum için ürün geliştirilirse ayrı ele alınacak.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// Uygulama açılışında [AlagozScreensaver]'ı gösterir; ekranın herhangi bir
/// yerine dokunulunca [child] (mevcut uygulama akışı) aynen devam eder.
class AlagozScreensaverGate extends StatefulWidget {
  const AlagozScreensaverGate({super.key, required this.child});

  final Widget child;

  @override
  State<AlagozScreensaverGate> createState() => _AlagozScreensaverGateState();
}

class _AlagozScreensaverGateState extends State<AlagozScreensaverGate> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: _dismissed
          ? KeyedSubtree(key: const ValueKey('app'), child: widget.child)
          : AlagozScreensaver(
              key: const ValueKey('screensaver'),
              onDismiss: () => setState(() => _dismissed = true),
            ),
    );
  }
}

class AlagozScreensaver extends StatefulWidget {
  const AlagozScreensaver({super.key, required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  State<AlagozScreensaver> createState() => _AlagozScreensaverState();
}

class _AlagozScreensaverState extends State<AlagozScreensaver> with SingleTickerProviderStateMixin {
  static const _bg = Color(0xFFF0F1F3);
  static const _navy = Color(0xFF1E3A5F);
  static const _text = Color(0xFF1C1C1E);
  static const _textMuted = Color(0xFF4A4F57);
  static const _border = Color(0xFFE3E5E9);
  static const _green = Color(0xFF16875A);

  static const _months = [
    'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
    'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
  ];
  static const _weekdays = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];

  late DateTime _now;
  Timer? _timer;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      if (now.minute != _now.minute || now.day != _now.day) setState(() => _now = now);
    });
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  String get _date => '${_now.day} ${_months[_now.month - 1]} ${_now.year}, ${_weekdays[_now.weekday - 1]}';

  String get _time => '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onDismiss,
        child: LayoutBuilder(
          builder: (context, c) {
            // Referans tasarım 1920×1080; diğer çözünürlüklerde orantılı ölçeklenir.
            final double s = math.min(c.maxWidth / 1920, c.maxHeight / 1080).clamp(0.4, 3.0).toDouble();
            return Padding(
              padding: EdgeInsets.fromLTRB(57 * s, 54 * s, 57 * s, 36 * s),
              child: Column(
                children: [
                  _topBar(s),
                  SizedBox(height: 42 * s),
                  Expanded(child: _card(s)),
                  SizedBox(height: 40 * s),
                  _footer(s),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _topBar(double s) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _pill(
          s,
          children: [
            Container(
              width: 10 * s,
              height: 10 * s,
              decoration: const BoxDecoration(color: _green, shape: BoxShape.circle),
            ),
            SizedBox(width: 10 * s),
            Text(
              'Sistem çevrimiçi',
              style: TextStyle(fontFamily: MedFonts.sans, fontSize: 17 * s, fontWeight: FontWeight.w600, color: _green),
            ),
          ],
        ),
        SizedBox(width: 13 * s),
        _pill(
          s,
          children: [
            Icon(Icons.wifi_rounded, size: 20 * s, color: _textMuted),
            SizedBox(width: 9 * s),
            Text(
              'Ağ bağlı',
              style: TextStyle(fontFamily: MedFonts.sans, fontSize: 17 * s, fontWeight: FontWeight.w500, color: _text),
            ),
          ],
        ),
      ],
    );
  }

  Widget _pill(double s, {required List<Widget> children}) {
    return Container(
      height: 45 * s,
      padding: EdgeInsets.symmetric(horizontal: 18 * s),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }

  Widget _card(double s) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24 * s),
        border: Border.all(color: _border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/branding/alagoz_logo.png', height: 190 * s, filterQuality: FilterQuality.high),
          SizedBox(height: 30 * s),
          Text(
            'Adalet Yönetim Sistemi',
            style: TextStyle(
              fontFamily: MedFonts.title,
              fontSize: 50 * s,
              fontWeight: FontWeight.w700,
              color: _navy,
              letterSpacing: -0.5 * s,
            ),
          ),
          SizedBox(height: 40 * s),
          Container(width: 120 * s, height: 2 * s, color: _border),
          SizedBox(height: 36 * s),
          Text(
            _date,
            style: TextStyle(fontFamily: MedFonts.sans, fontSize: 27 * s, fontWeight: FontWeight.w500, color: _textMuted),
          ),
          SizedBox(height: 4 * s),
          Text(
            _time,
            style: TextStyle(
              fontFamily: MedFonts.title,
              fontSize: 168 * s,
              fontWeight: FontWeight.w400,
              height: 1.05,
              color: _text,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          SizedBox(height: 44 * s),
          _tapButton(s),
        ],
      ),
    );
  }

  Widget _tapButton(double s) {
    final iconSize = 68 * s;
    return Container(
      height: 96 * s,
      padding: EdgeInsets.only(left: 14 * s, right: 40 * s),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 24 * s, offset: Offset(0, 8 * s)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, _) {
                    final t = _pulse.value;
                    return Container(
                      width: iconSize * (1 + 0.7 * t),
                      height: iconSize * (1 + 0.7 * t),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _navy.withValues(alpha: 0.14 * (1 - t)),
                      ),
                    );
                  },
                ),
                Container(
                  width: iconSize,
                  height: iconSize,
                  decoration: const BoxDecoration(color: _navy, shape: BoxShape.circle),
                  child: Icon(Icons.back_hand_outlined, color: Colors.white, size: 32 * s),
                ),
              ],
            ),
          ),
          SizedBox(width: 26 * s),
          Text(
            'Başlamak için ekrana dokunun',
            style: TextStyle(fontFamily: MedFonts.sans, fontSize: 30 * s, fontWeight: FontWeight.w600, color: _text),
          ),
        ],
      ),
    );
  }

  Widget _footer(double s) {
    return Row(
      children: [
        Icon(Icons.folder_outlined, size: 26 * s, color: _textMuted),
        SizedBox(width: 14 * s),
        Text(
          'Adliye Arşivi',
          style: TextStyle(fontFamily: MedFonts.sans, fontSize: 18 * s, fontWeight: FontWeight.w600, color: _text),
        ),
        const Spacer(),
        Text(
          'v1.0.0',
          style: TextStyle(fontFamily: MedFonts.mono, fontSize: 13 * s, color: _textMuted),
        ),
      ],
    );
  }
}
