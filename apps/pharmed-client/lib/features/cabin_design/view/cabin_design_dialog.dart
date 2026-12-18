// [SWREQ-UI-CABIN-DESIGN-001] [IEC 62304 §5.5]
// Kabin dizaynı ekranı (Claude Design C10/C20) — ana kabukta sayfa olarak açılır.
//   - Üstte geri butonlu sayfa başlığı
//   - Sol kart: istasyon kabinleri ve kameralar
//   - Orta kart: kabin ön görünümü ("Kabini tara"), yer değiştirme bandı
//   - Sağ kart: çekmece / kabin özellikleri, altta "Tasarımı kaydet"
//   - Yeni kabin, kabin düzenleme ve kamera formları orta + sağ alanı kaplar
//
// Sınıf: Class B

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_libserialport/flutter_libserialport.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_client/features/auth/notifier/auth_notifier.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_hardware/pharmed_hardware.dart' show SadpDiscovery;
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../core/enums/serum_tray_size_label.dart';
import '../../../core/providers/operation_recording_providers.dart';
import '../../../widgets/widgets.dart';
import '../notifier/cabin_design_models.dart';
import '../notifier/cabin_design_notifier.dart';
import '../notifier/camera_form_notifier.dart';

part 'basic_settings_panel.dart';
part 'drawer_detail_panel.dart';
part 'serum_layout_panel.dart';
part 'cabin_list_panel.dart';
part 'new_cabin_panel.dart';
part 'cabin_settings_view.dart';
part 'camera_form_panel.dart';
part 'mobile_layout_panel.dart';

class CabinDesignPage extends ConsumerStatefulWidget {
  const CabinDesignPage({super.key, required this.onBack, this.onPersisted});

  /// Geri butonu: açan taraf ana sayfaya döner.
  final VoidCallback onBack;

  /// Backend'e kalıcı bir değişiklik yazıldığında çağrılır (birden fazla kez
  /// gelebilir). Açan taraf, sayfa kapanınca kendi kabin verisini yenilemek
  /// için kullanır.
  final VoidCallback? onPersisted;

  @override
  ConsumerState<CabinDesignPage> createState() => _CabinDesignPageState();
}

class _CabinDesignPageState extends ConsumerState<CabinDesignPage> {
  @override
  void initState() {
    super.initState();
    final notifier = ref.read(cabinDesignNotifierProvider);

    // Yükleme / kabin değiştirme hataları snackbar ile; kaydet/tara/durum
    // hataları panelde satır içi gösterilir (notifier.inlineError).
    void showError(String? message) {
      if (mounted && message != null) MessageUtils.showErrorSnackbar(context, message);
    }

    notifier.setCallbacks(key: CabinDesignNotifier.loadOp, onError: showError);
    notifier.setCallbacks(key: CabinDesignNotifier.switchCabinOp, onError: showError);

    ref.listenManual(cabinDesignNotifierProvider.select((n) => n.persistedVersion), (previous, next) {
      if (next > (previous ?? 0)) widget.onPersisted?.call();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => notifier.init());
  }

  @override
  Widget build(BuildContext context) {
    final authNotif = ref.read(authNotifierProvider.notifier);
    final notifier = ref.watch(cabinDesignNotifierProvider);
    final selection = notifier.selection;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: authNotif.onUserActivity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MedPageHeader(
            title: context.l10n.cabinDesign_dialogTitle,
            subtitle: context.l10n.cabinDesign_pageSubtitle,
            onBack: widget.onBack,
          ),
          const SizedBox(height: 20),
          Expanded(
            child: switch ((notifier.hasStation, notifier.isLoading(CabinDesignNotifier.loadOp))) {
              (_, true) => const _DesignCard(child: Center(child: MedLoadingIndicator())),
              (false, false) => _DesignCard(child: _LoadFailedView(message: notifier.message(CabinDesignNotifier.loadOp))),
              (true, false) => Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 320, child: _DesignCard(child: _StationSidebar(notifier: notifier))),
                  const SizedBox(width: 20),
                  Expanded(
                    child: switch (selection) {
                      NewCabinDraft draft => _DesignCard(child: _NewCabinPanel(draft: draft, notifier: notifier)),
                      EditCabinForm form => _DesignCard(child: _EditCabinPanel(form: form, notifier: notifier)),
                      // Key: başka kameraya/yeni kameraya geçişte form sıfırdan kurulsun.
                      CameraSelection camera => _DesignCard(
                        child: _CameraFormPanel(
                          key: ValueKey('camera-${camera.cameraId ?? 'new'}'),
                          selection: camera,
                          design: notifier,
                        ),
                      ),
                      SelectedCabin() when notifier.isSwitchingCabin || notifier.cabin == null => const _DesignCard(
                        child: Center(child: MedLoadingIndicator()),
                      ),
                      SelectedCabin() => _Body(notifier: notifier),
                      null => const _DesignCard(child: Center(child: MedLoadingIndicator())),
                    },
                  ),
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}

/// C10 kartı: beyaz, 20 px köşe, ince kenarlık.
class _DesignCard extends StatelessWidget {
  const _DesignCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: MedColors.surface, borderRadius: BorderRadius.circular(20)),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: MedColors.border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}

/// İstasyon/kabin hiç yüklenemediyse — eskiden sonsuz spinner'da kalıyordu.
class _LoadFailedView extends StatelessWidget {
  const _LoadFailedView({required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded, size: 18, color: MedColors.red),
          const SizedBox(width: MedSpacing.sm),
          Text(message ?? '—', style: MedTextStyles.bodyMd(color: MedColors.text2)),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.notifier});

  final CabinDesignNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final cabin = notifier.selectedCabin;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _DesignCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.cabinDesign_frontViewTitle(cabin?.name ?? '—'),
                              style: const TextStyle(
                                fontFamily: MedFonts.sans,
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: MedColors.text,
                              ),
                            ),
                            Text(
                              context.l10n.cabinDesign_frontViewHint,
                              style: MedTextStyles.bodySm(color: MedColors.text3),
                            ),
                          ],
                        ),
                      ),
                      // Bağlantı değişikliği varsa yeni bağlantıyı, yoksa çekmece
                      // değişimini (aynı adreste tip değişimi) tarar. Mobil kabinde
                      // kart taraması yok (#408).
                      if (!notifier.isMobile)
                        MedButton(
                          label: notifier.pending.hasConnectionChange
                              ? context.l10n.cabinDesign_basicSettings_rescanButton
                              : context.l10n.cabinDesign_replace_scanButton,
                          prefixIcon: Icon(PhosphorIcons.arrowsClockwise()),
                          onPressed: notifier.canRescan ? notifier.rescanCabin : null,
                          isLoading: notifier.isRescanning,
                          size: MedButtonSize.sm,
                          variant: MedButtonVariant.secondary,
                        ),
                    ],
                  ),
                ),
                if (notifier.isSwapMode)
                  _SwapModeBanner(
                    address: notifier.selectedGroup?.address ?? '—',
                    onCancel: notifier.cancelSwap,
                  ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(40),
                      // [#408] Mobil kabinde çekmece grubu yok; düzen mobil
                      // çekmecelerden çizilir.
                      child: notifier.isMobile
                          ? _MobileCabinDeviceVisual(notifier: notifier)
                          : MasterCabinDeviceVisual(
                              groups: notifier.displayedGroups,
                              selectedSlotId: notifier.selectedSlotId,
                              isMaster: notifier.isMaster,
                              onSlotTap: (g) {
                                final id = g.slot.id;
                                if (id != null) notifier.selectSlot(id);
                              },
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 20),
        SizedBox(
          width: 460,
          child: _DesignCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: CabinSettingsView(notifier: notifier)),
                const Divider(height: 1, thickness: 1, color: MedColors.border2),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 18),
                  child: _BottomBar(notifier: notifier),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Yer değiştirme modunda kabin görselinin üstünde: hedef çekmeceyi seçme talimatı.
class _SwapModeBanner extends StatelessWidget {
  const _SwapModeBanner({required this.address, required this.onCancel});

  final String address;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(22, 14, 22, 0),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(color: MedColors.blueLight, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(PhosphorIcons.arrowsDownUp(), size: 18, color: MedColors.blue),
          const SizedBox(width: MedSpacing.md),
          Expanded(
            child: Text(
              context.l10n.cabinDesign_position_selectTargetBanner(address),
              style: MedTextStyles.bodyMd(color: MedColors.text),
            ),
          ),
          MedButton(
            label: context.l10n.common_cancelButton,
            size: MedButtonSize.sm,
            variant: MedButtonVariant.secondary,
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.notifier});

  final CabinDesignNotifier notifier;

  /// Aynı tipte çekmeceler yer değiştirdiyse tarama bunu doğrulayamaz —
  /// kayıttan önce kullanıcıdan fiziksel takası yaptığına dair açık onay alınır.
  void _onSave(BuildContext context) {
    final sameType = notifier.sameTypeSwapAddresses;
    if (sameType.isEmpty) {
      notifier.save();
      return;
    }
    MessageUtils.showConfirmDialog(
      context: context,
      action: ConfirmAction.custom,
      customTitle: context.l10n.cabinDesign_position_sameTypeConfirmTitle,
      customMessage: context.l10n.cabinDesign_position_sameTypeConfirmMessage(sameType.join(', ')),
      confirmButtonText: context.l10n.cabinDesign_position_sameTypeConfirmButton,
      color: MedColors.amberText,
      iconData: PhosphorIcons.warning(),
      onConfirm: notifier.save,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        MedButton(
          label: context.l10n.cabinDesign_saveDesignButton,
          prefixIcon: Icon(PhosphorIcons.check()),
          isLoading: notifier.isSaving,
          onPressed: notifier.canSave ? () => _onSave(context) : null,
        ),
      ],
    );
  }
}
