// widgets/cabin_shell_widgets/execution/cabin_drawer_stage_overlay.dart
//
// [SWREQ-CLI-CABINEXEC-002] [IEC 62304 §5.5]
// Çekmece Opened değilken (ya da durdurma bekleniyorken) içeriğin üstüne
// dialog görünümlü bir durum kartı çizer. Navigator KULLANMAZ — stage
// değiştikçe kart içeriği anında güncellenir; gerçek dialog'lar (hata, QR,
// şahit) Navigator'da olduğu için doğal olarak üstte açılır.
//
// Alttaki içerik her zaman ağaçta kalır (girişler kaybolmaz), sadece
// erişilemez. Mesajlar çekmecenin fiziksel durumuna aittir — hangi ekranda
// olunduğundan bağımsız (masterDrawer_* key'leri). Dolum/sayım/boşaltmanın
// yanında alım ve iade de kendi gövdelerini bununla sarar.
//
// KÜBİK KAPAK (awaitLidClose ile açılan gözler — şu an alım):
//   • WaitingForLidClose → "Kapağı kapatın" (kullanıcı eylemi).
//   • LidClosed          → kart GÖSTERİLMEZ: kayıt/QR anı; form zaten
//                          isSaving ile kilitli, QR dialog'u Navigator'da.
//   • LidFailed          → nedene özgü mesaj + eylem butonları (callback
//                          verilmişse). Callback verilmeyen ekranlarda eski
//                          genel hata kartı gösterilir.
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/hardware/hardware.dart';
import '../../core/hardware/cabin/master_drawer/master_drawer_failure_extension.dart';

class CabinDrawerStageOverlay extends StatelessWidget {
  const CabinDrawerStageOverlay({
    super.key,
    required this.stage,
    required this.child,
    this.isStopping = false,
    this.isLastJob = false,
    this.onRetryLid,
    this.onSkipLid,
    this.onAcknowledgeLidClosed,
    this.isSerumTray = false,
  });

  final MasterDrawerStage stage;
  final Widget child;

  /// Durdurma onaylandı, kapanış bekleniyor — her stage'in önüne geçer.
  final bool isStopping;

  /// Idle/Closed ara anında "açılıyor" yerine "tamamlanıyor" göstermek için.
  final bool isLastJob;

  // ── Kübik kapak hatası (LidFailed) eylemleri ──
  // Verilmezse ilgili buton çizilmez; üçü de yoksa eski genel hata kartı.
  final VoidCallback? onRetryLid;
  final VoidCallback? onSkipLid;
  final VoidCallback? onAcknowledgeLidClosed;

  /// Alt birim kübik kapak değil, kilitli serum avadanlığı — kapak
  /// metinleri yerine avadanlık metinleri gösterilir.
  final bool isSerumTray;

  static const _fade = Duration(milliseconds: 180);

  bool get _isVisible => isStopping || (stage is! MasterDrawerOpened && stage is! MasterDrawerLidClosed);

  @override
  Widget build(BuildContext context) {
    final info = _isVisible
        ? _StageInfo.of(
            context,
            stage,
            isStopping: isStopping,
            isLastJob: isLastJob,
            onRetryLid: onRetryLid,
            onSkipLid: onSkipLid,
            onAcknowledgeLidClosed: onAcknowledgeLidClosed,
            isSerumTray: isSerumTray,
          )
        : null;

    return Stack(
      children: [
        child,
        // Perde ve kart kısa bir geçişle gelir/gider — çekmeceler arasındaki
        // çok kısa Closed → Idle → Opening anlarında titreme olmasın.
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !_isVisible,
            child: AnimatedOpacity(
              opacity: _isVisible ? 1 : 0,
              duration: _fade,
              // M08: katman gövdeyi kaplar; başlık görünür kalır.
              child: ModalBarrier(dismissible: false, color: MedColors.surface.withValues(alpha: 0.96)),
            ),
          ),
        ),
        if (info != null)
          Center(
            child: AnimatedSwitcher(
              duration: _fade,
              child: _StageCard(key: ValueKey(info.key), info: info),
            ),
          ),
      ],
    );
  }
}

// ── Kart ──────────────────────────────────────────────────────────────

enum _StageKind {
  /// Sistem çalışıyor — kullanıcı bekler (dönen gösterge).
  working,

  /// Kullanıcıdan fiziksel bir eylem bekleniyor (çek / kapat).
  action,

  /// Donanım hatası.
  error,
}

class _StageAction {
  const _StageAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;
}

class _StageInfo {
  const _StageInfo({
    required this.kind,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.hint,
    this.actions = const [],
  });

  final _StageKind kind;
  final IconData icon;
  final String title;
  final String subtitle;

  /// Alt metnin altında vurgulu ek bilgi (örn. sensör geri gelirse devam eder).
  final String? hint;

  final List<_StageAction> actions;

  /// AnimatedSwitcher anahtarı — aynı başlıklı farklı kapak hataları da
  /// geçiş animasyonu alsın.
  String get key => '$title|$subtitle';

  static _StageInfo of(
    BuildContext context,
    MasterDrawerStage stage, {
    required bool isStopping,
    required bool isLastJob,
    VoidCallback? onRetryLid,
    VoidCallback? onSkipLid,
    VoidCallback? onAcknowledgeLidClosed,
    bool isSerumTray = false,
  }) {
    final l10n = context.l10n;

    if (isStopping) {
      return _StageInfo(
        kind: _StageKind.action,
        icon: PhosphorIcons.lock(),
        title: l10n.masterDrawer_stop_waitingCloseTitle,
        subtitle: l10n.masterDrawer_stop_waitingCloseSubtitle,
      );
    }

    // Çekmeceler arası geçiş ya da kuyruk bitişi — son işin çekmecesi
    // KAPANDIYSA "açılıyor" yanlış olur. Idle'da (kuyruk başı, kamera
    // hazırlanırken) çekmece henüz açılmadı — tek job'lu kuyrukta da son iş
    // olduğu için isLastJob'a bakılırsa yanlışlıkla "tamamlanıyor" gösterilir.
    if (stage is MasterDrawerIdle || stage is MasterDrawerClosed) {
      return isLastJob && stage is MasterDrawerClosed
          ? _StageInfo(
              kind: _StageKind.working,
              icon: PhosphorIcons.checkCircle(),
              title: l10n.masterDrawer_status_completingTitle,
              subtitle: l10n.masterDrawer_status_completingSubtitle,
            )
          : _StageInfo(
              kind: _StageKind.working,
              icon: PhosphorIcons.hourglass(),
              title: l10n.masterDrawer_status_openingTitle,
              subtitle: l10n.masterDrawer_status_openingSubtitle,
            );
    }

    return switch (stage) {
      MasterDrawerOpening(step: MasterDrawerOpeningStep.lockOpening) => _StageInfo(
        kind: _StageKind.working,
        icon: PhosphorIcons.lockOpen(),
        title: l10n.masterDrawer_status_lockOpeningTitle,
        subtitle: l10n.masterDrawer_status_lockOpeningSubtitle,
      ),
      MasterDrawerOpening() => _StageInfo(
        kind: _StageKind.working,
        icon: PhosphorIcons.hourglass(),
        title: l10n.masterDrawer_status_devicePreparingTitle,
        subtitle: l10n.masterDrawer_status_devicePreparingSubtitle,
      ),
      MasterDrawerWaitingForPull() => _StageInfo(
        kind: _StageKind.action,
        icon: PhosphorIcons.handGrabbing(),
        title: l10n.masterDrawer_status_waitingPullTitle,
        subtitle: l10n.masterDrawer_status_waitingPullSubtitle,
      ),
      MasterDrawerOpeningLid() when isSerumTray => _StageInfo(
        kind: _StageKind.working,
        icon: PhosphorIcons.lockOpen(),
        title: l10n.masterDrawer_tray_openingTitle,
        subtitle: l10n.masterDrawer_tray_openingSubtitle,
      ),
      MasterDrawerOpeningLid() => _StageInfo(
        kind: _StageKind.working,
        icon: PhosphorIcons.package(),
        title: l10n.masterDrawer_status_openingLidTitle,
        subtitle: l10n.masterDrawer_status_openingLidSubtitle,
      ),
      MasterDrawerWaitingForLidClose() when isSerumTray => _StageInfo(
        kind: _StageKind.action,
        icon: PhosphorIcons.lock(),
        title: l10n.masterDrawer_tray_waitingCloseTitle,
        subtitle: l10n.masterDrawer_tray_waitingCloseSubtitle,
      ),
      MasterDrawerWaitingForLidClose() => _StageInfo(
        kind: _StageKind.action,
        icon: PhosphorIcons.lock(),
        title: l10n.masterDrawer_lid_waitingCloseTitle,
        subtitle: l10n.masterDrawer_lid_waitingCloseSubtitle,
      ),
      MasterDrawerWaitingForClose() => _StageInfo(
        kind: _StageKind.action,
        icon: PhosphorIcons.lock(),
        title: l10n.masterDrawer_status_waitingCloseTitle,
        subtitle: l10n.masterDrawer_status_waitingCloseSubtitle,
      ),
      MasterDrawerLidFailed(:final failure, :final detail)
          when onRetryLid != null || onSkipLid != null || onAcknowledgeLidClosed != null =>
        _lidFailedInfo(
          context,
          failure,
          detail,
          onRetryLid: onRetryLid,
          onSkipLid: onSkipLid,
          onAcknowledgeLidClosed: onAcknowledgeLidClosed,
        ),
      MasterDrawerFailed() || MasterDrawerLidFailed() => _StageInfo(
        kind: _StageKind.error,
        icon: PhosphorIcons.warningCircle(),
        title: l10n.masterDrawer_status_failedTitle,
        subtitle: l10n.masterDrawer_status_failedSubtitle,
      ),
      _ => _StageInfo(
        kind: _StageKind.working,
        icon: PhosphorIcons.hourglass(),
        title: l10n.masterDrawer_status_openingTitle,
        subtitle: l10n.masterDrawer_status_openingSubtitle,
      ),
    };
  }

  /// Neden → görünüm + buton seti:
  ///   lidDrawerNotOpen           → action (amber) · Tekrar Dene
  ///   lidNotOpened               → action (amber) · Bu Gözü Atla + Tekrar Dene
  ///   lidOpenFailed (ve diğer)   → error (kırmızı) · Bu Gözü Atla + Tekrar Dene
  ///   lidSensorLost              → error (kırmızı) · Kapağı Kapattım
  ///   trayBusy                   → action (amber) · Tekrar Dene (önce diğer avadanlık itilir)
  ///   traySensorLost             → lidSensorLost ile aynı
  ///     (Tekrar Dene YOK: açma komutunu yeniden göndermek anlamsız; izleme
  ///     sürdüğü için bağlantı gelirse akış kendiliğinden devam eder.)
  static _StageInfo _lidFailedInfo(
    BuildContext context,
    MasterDrawerFailure failure,
    String? detail, {
    VoidCallback? onRetryLid,
    VoidCallback? onSkipLid,
    VoidCallback? onAcknowledgeLidClosed,
  }) {
    final l10n = context.l10n;
    final retry = onRetryLid == null
        ? null
        : _StageAction(label: l10n.masterDrawer_lid_retryButton, onPressed: onRetryLid);
    final skip = onSkipLid == null ? null : _StageAction(label: l10n.masterDrawer_lid_skipButton, onPressed: onSkipLid);
    final acknowledge = onAcknowledgeLidClosed == null
        ? null
        : _StageAction(label: l10n.masterDrawer_lid_acknowledgeClosedButton, onPressed: onAcknowledgeLidClosed);

    final message = failure.message(context, detail: detail);

    return switch (failure) {
      MasterDrawerFailure.lidDrawerNotOpen || MasterDrawerFailure.trayBusy => _StageInfo(
        kind: _StageKind.action,
        icon: PhosphorIcons.arrowsOutLineVertical(),
        title: l10n.masterDrawer_status_failedTitle,
        subtitle: message,
        actions: [?retry],
      ),
      MasterDrawerFailure.lidNotOpened => _StageInfo(
        kind: _StageKind.action,
        icon: PhosphorIcons.handGrabbing(),
        title: l10n.masterDrawer_status_failedTitle,
        subtitle: message,
        actions: [?skip, ?retry],
      ),
      MasterDrawerFailure.lidSensorLost || MasterDrawerFailure.traySensorLost => _StageInfo(
        kind: _StageKind.error,
        icon: PhosphorIcons.wifiSlash(),
        title: l10n.masterDrawer_status_failedTitle,
        subtitle: message,
        hint: l10n.masterDrawer_lid_sensorLostHint,
        actions: [?acknowledge],
      ),
      _ => _StageInfo(
        kind: _StageKind.error,
        icon: PhosphorIcons.warningCircle(),
        title: l10n.masterDrawer_status_failedTitle,
        subtitle: message,
        actions: [?skip, ?retry],
      ),
    };
  }
}

/// M08 durum katmanı içeriği: üst satır (BEKLEME/EYLEM/HATA), daire
/// içinde gösterge/ikon, başlık, açıklama ve varsa eylem butonları.
class _StageCard extends StatelessWidget {
  const _StageCard({super.key, required this.info});

  final _StageInfo info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (Color accent, Color tint, Color text, String eyebrow) = switch (info.kind) {
      _StageKind.working => (MedColors.blue, MedColors.blueLight, MedColors.blue, l10n.cabinExecution_stageWaiting),
      _StageKind.action => (MedColors.amber, MedColors.amberLight, MedColors.amberText, l10n.cabinExecution_stageAction),
      _StageKind.error => (MedColors.red, MedColors.redLight, MedColors.red, l10n.cabinExecution_stageError),
    };

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Padding(
        padding: MedSpacing.insetXl,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              eyebrow,
              style: TextStyle(fontFamily: MedFonts.mono, fontSize: 12, letterSpacing: 1.5, color: text),
            ),
            const SizedBox(height: 14),
            _StageBadge(
              accent: accent,
              tint: tint,
              pulse: info.kind == _StageKind.action,
              // Sadece sistem çalışırken dönen gösterge — eylem beklenen
              // adımlarda "bekle" mesajı verip yanıltırdı.
              child: info.kind == _StageKind.working
                  ? SizedBox.square(
                      dimension: 46,
                      child: CircularProgressIndicator(
                        strokeWidth: 5,
                        color: accent,
                        backgroundColor: accent.withValues(alpha: 0.18),
                      ),
                    )
                  : Icon(info.icon, size: 40, color: text),
            ),
            const SizedBox(height: 18),
            Text(
              info.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: MedFonts.title,
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: MedColors.text,
              ),
            ),
            if (info.subtitle.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                info.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text2),
              ),
            ],
            if (info.hint case final hint?) ...[
              const SizedBox(height: 8),
              Text(hint, textAlign: TextAlign.center, style: MedTextStyles.bodySm(color: MedColors.blue)),
            ],
            if (info.actions.isNotEmpty) ...[
              const SizedBox(height: 22),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: MedSpacing.lg,
                children: [
                  for (final (i, action) in info.actions.indexed)
                    MedButton(
                      label: action.label,
                      size: MedButtonSize.lg,
                      // Son eylem birincil (yeniden dene), öncekiler ikincil.
                      variant: i == info.actions.length - 1 ? MedButtonVariant.primary : MedButtonVariant.secondary,
                      onPressed: action.onPressed,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Açık zeminli daire; eylem durumunda nabız halkası atar.
class _StageBadge extends StatefulWidget {
  const _StageBadge({required this.accent, required this.tint, required this.pulse, required this.child});

  final Color accent;
  final Color tint;
  final bool pulse;
  final Widget child;

  @override
  State<_StageBadge> createState() => _StageBadgeState();
}

class _StageBadgeState extends State<_StageBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  static const double _size = 96;

  @override
  void initState() {
    super.initState();
    if (widget.pulse) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant _StageBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulse && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.pulse && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _size + 32,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.pulse)
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                return Container(
                  width: _size + 32 * t,
                  height: _size + 32 * t,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: widget.accent.withValues(alpha: 0.5 * (1 - t)), width: 2),
                  ),
                );
              },
            ),
          Container(
            width: _size,
            height: _size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: widget.tint,
              shape: BoxShape.circle,
              border: Border.all(color: widget.accent.withValues(alpha: 0.25)),
            ),
            child: widget.child,
          ),
        ],
      ),
    );
  }
}
