part of 'cabin_design_dialog.dart';

/// Sağ panel: kamera kurulumu ve tanımı. Her açılışta (kamera/yeni) kendi
/// CameraFormNotifier'ını kurar ve kapanınca bırakır. [SWREQ-CAM-060]
///
/// Yeni kamerada akış yukarıdan aşağı: (1) kamerayı seç → (2) şifre →
/// (3) kayıt ayarları → Kur ve Kaydet. Teknisyen SADP ya da kamera web
/// arayüzü kullanmaz.
class _CameraFormPanel extends ConsumerStatefulWidget {
  const _CameraFormPanel({super.key, required this.selection, required this.design});

  final CameraSelection selection;
  final CabinDesignNotifier design;

  @override
  ConsumerState<_CameraFormPanel> createState() => _CameraFormPanelState();
}

class _CameraFormPanelState extends ConsumerState<_CameraFormPanel> {
  late final CameraFormNotifier _form;
  final _targetIpController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final id = widget.selection.cameraId;
    final cameras = widget.design.cameras;
    _form = CameraFormNotifier(
      devices: ref.read(cameraDeviceRepositoryProvider),
      secrets: ref.read(cameraSecretStoreProvider),
      tester: ref.read(cameraTesterProvider),
      setup: ref.read(cameraSetupServiceProvider),
      existing: id == null ? null : cameras.firstWhereOrNull((c) => c.id == id),
      initialCabinId: widget.selection.initialCabinId,
      otherCameras: cameras.where((c) => c.id != id).toList(),
    );
    _form.addListener(_syncControllers);
    // Yeni kamerada form açılır açılmaz ağ taranır.
    if (_form.setupActive) _form.discover();
  }

  /// Notifier'ın önerdiği IP (kamera seçilince) alana yansısın.
  void _syncControllers() {
    if (_targetIpController.text != _form.targetIp) {
      _targetIpController.value = TextEditingValue(
        text: _form.targetIp,
        selection: TextSelection.collapsed(offset: _form.targetIp.length),
      );
    }
  }

  @override
  void dispose() {
    _form.removeListener(_syncControllers);
    _form.dispose();
    _targetIpController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final saved = await _form.save();
    if (saved != null) await widget.design.onCameraSaved(saved);
  }

  Future<void> _delete() async {
    final confirmed = await _ConfirmDeleteCameraDialog.show(context, _form.name);
    if (confirmed != true) return;
    if (await _form.delete()) await widget.design.onCameraDeleted();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _form,
      builder: (context, _) {
        final f = _form;
        final l10n = context.l10n;
        return Container(
          color: MedColors.surface,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              vertical: MedSpacing.insetXl.top * 2,
              horizontal: MedSpacing.insetXl.left * 6,
            ),
            child: Column(
              spacing: 12.0,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        f.isEditing ? l10n.cabinDesign_camera_editTitle : l10n.cabinDesign_camera_newTitle,
                        style: MedTextStyles.titleMd(),
                      ),
                    ),
                    IconButton(
                      onPressed: f.isBusy ? null : widget.design.closeCameraForm,
                      icon: Icon(PhosphorIcons.x()),
                    ),
                  ],
                ),

                // ── 1. Kamera ──────────────────────────────────────────
                _SectionTitle(index: 1, title: l10n.cabinDesign_cameraSetup_cameraSection),
                if (f.setupActive) ..._cameraPicker(f) else _ConnectionSummary(form: f),

                // ── 2. Şifre ───────────────────────────────────────────
                if (f.setupActive && f.mode != CameraSetupMode.unknown && !f.selectedUnreachable) ...[
                  const SizedBox(height: MedSpacing.sm),
                  _SectionTitle(index: 2, title: l10n.cabinDesign_cameraSetup_credentialsSection),
                  ..._credentials(f),
                ],

                // ── 3. Kayıt ayarları ──────────────────────────────────
                const SizedBox(height: MedSpacing.sm),
                _SectionTitle(index: f.setupActive ? 3 : 2, title: l10n.cabinDesign_cameraSetup_recordingSection),
                MedTextInputField(
                  label: l10n.cabinDesign_camera_nameLabel,
                  initialValue: f.name,
                  onChanged: f.setName,
                ),
                _FieldLabel(l10n.cabinDesign_camera_cabinsLabel),
                Wrap(
                  spacing: 6.0,
                  runSpacing: 6.0,
                  children: [
                    for (final cabin in widget.design.stationCabins)
                      if (cabin.id != null)
                        _CabinPickBox(
                          cabin: cabin,
                          isSelected: f.cabinIds.contains(cabin.id),
                          owner: f.ownerOfCabin(cabin.id!),
                          onTap: () => f.toggleCabin(cabin.id!),
                        ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.cabinDesign_camera_enabledLabel, style: MedTextStyles.bodyMd(color: MedColors.text)),
                          Text(l10n.cabinDesign_camera_enabledHint, style: MedTextStyles.bodySm(color: MedColors.text3)),
                        ],
                      ),
                    ),
                    MedToggle(value: f.enabled, onChanged: f.isBusy ? null : f.setEnabled),
                  ],
                ),
                _AdvancedSettings(form: f),

                // ── İlerleme / hata / butonlar ─────────────────────────
                if (f.showSteps) _SetupProgress(form: f),
                if (f.saveError != null) _Message(text: f.saveError!, tone: _MessageTone.error),
                const SizedBox(height: MedSpacing.sm),
                Row(
                  children: [
                    if (f.isEditing && !f.setupActive)
                      MedButton(
                        label: l10n.cabinDesign_camera_deleteButton,
                        variant: MedButtonVariant.ghost,
                        isLoading: f.isDeleting,
                        onPressed: f.isBusy ? null : _delete,
                      ),
                    if (f.isEditing && f.setupActive)
                      MedButton(
                        label: l10n.cabinDesign_cameraSetup_cancelReconfigureButton,
                        variant: MedButtonVariant.ghost,
                        onPressed: f.isBusy ? null : f.cancelReconfigure,
                      ),
                    const Spacer(),
                    MedButton(
                      label: f.setupActive ? l10n.cabinDesign_cameraSetup_setupButton : l10n.common_saveButton,
                      isLoading: f.isSaving,
                      onPressed: f.canSave ? _save : null,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── 1. Kamera seçimi ─────────────────────────────────────────────────────

  List<Widget> _cameraPicker(CameraFormNotifier f) {
    final l10n = context.l10n;
    final cameras = f.discovered;
    return [
      Row(
        children: [
          Expanded(child: _FieldLabel(l10n.cabinDesign_cameraSetup_discoveredTitle)),
          if (f.isDiscovering)
            const MedLoadingIndicator(size: 16)
          else
            IconButton(
              tooltip: l10n.cabinDesign_cameraSetup_refreshTooltip,
              onPressed: f.isBusy ? null : f.discover,
              icon: const Icon(Icons.refresh_rounded, size: 20),
            ),
        ],
      ),
      if (f.isDiscovering && cameras.isEmpty)
        _Message(text: l10n.cabinDesign_cameraSetup_searching, tone: _MessageTone.info)
      else if (f.discoverError != null)
        _Message(text: f.discoverError!, tone: _MessageTone.warning)
      else if (f.hasSearched && cameras.isEmpty)
        const _EmptyDiscovery(),
      for (final cam in cameras)
        _DiscoveredCameraTile(
          camera: cam,
          isSelected: !f.manualEntry && f.selectedCamera?.macAddress == cam.macAddress,
          definedAs: f.definedAs(cam),
          editingThis: f.existing != null && f.definedAs(cam)?.id == f.existing!.id,
          onTap: f.isBusy ? null : () => f.selectCamera(cam),
        ),
      if (f.selectedUnreachable)
        _Message(
          text: l10n.cabinDesign_cameraSetup_differentSubnetError(f.selectedCamera!.ipAddress),
          tone: _MessageTone.error,
        ),
      if (f.selectedHasDuplicateIp && !f.selectedUnreachable)
        _Message(text: l10n.cabinDesign_cameraSetup_duplicateIpWarning, tone: _MessageTone.warning),

      // Elle giriş (çoklu yayın engelliyse ya da kamera başka ağdaysa).
      if (!f.manualEntry)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: f.isBusy ? null : () => f.setManualEntry(true),
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: Text(l10n.cabinDesign_cameraSetup_manualEntryButton),
          ),
        )
      else ...[
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: MedSpacing.sm,
          children: [
            Expanded(
              child: MedTextInputField(
                label: l10n.cabinDesign_camera_hostLabel,
                initialValue: f.host,
                onChanged: f.setManualHost,
                onFieldSubmitted: (_) => f.checkManualHost(),
              ),
            ),
            MedButton(
              label: l10n.cabinDesign_cameraSetup_checkButton,
              variant: MedButtonVariant.secondary,
              isLoading: f.isChecking,
              onPressed: f.host.isEmpty || f.isBusy ? null : f.checkManualHost,
            ),
          ],
        ),
        if (f.checkError != null) _Message(text: f.checkError!, tone: _MessageTone.error),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: f.isBusy ? null : () => f.setManualEntry(false),
            child: Text(l10n.cabinDesign_cameraSetup_backToListButton),
          ),
        ),
      ],
      if (f.mode == CameraSetupMode.unknown && !f.isDiscovering && (cameras.isNotEmpty || f.manualEntry))
        Text(l10n.cabinDesign_cameraSetup_selectCameraHint, style: MedTextStyles.bodySm(color: MedColors.text3)),
    ];
  }

  // ── 2. Kimlik bilgileri ──────────────────────────────────────────────────

  List<Widget> _credentials(CameraFormNotifier f) {
    final l10n = context.l10n;
    return [
      switch (f.mode) {
        CameraSetupMode.newCamera => _Message(text: l10n.cabinDesign_cameraSetup_newCameraInfo, tone: _MessageTone.info),
        CameraSetupMode.existingCamera => _Message(
          text: l10n.cabinDesign_cameraSetup_existingCameraInfo,
          tone: _MessageTone.info,
        ),
        _ => _Message(text: l10n.cabinDesign_cameraSetup_manualCameraInfo, tone: _MessageTone.info),
      },
      if (f.mode == CameraSetupMode.newCamera) ...[
        Row(
          spacing: MedSpacing.sm,
          children: [
            Expanded(
              child: MedTextInputField(
                key: const ValueKey('cam-new-password'),
                label: l10n.cabinDesign_cameraSetup_adminPasswordLabel,
                onChanged: f.setNewPassword,
                obscureText: true,
              ),
            ),
            Expanded(
              child: MedTextInputField(
                key: const ValueKey('cam-new-password-confirm'),
                label: l10n.cabinDesign_cameraSetup_adminPasswordConfirmLabel,
                onChanged: f.setNewPasswordConfirm,
                obscureText: true,
              ),
            ),
          ],
        ),
        Wrap(
          spacing: MedSpacing.lg,
          runSpacing: 4,
          children: [
            _Rule(ok: f.pwLengthOk, text: l10n.cabinDesign_cameraSetup_ruleLength),
            _Rule(ok: f.pwVarietyOk, text: l10n.cabinDesign_cameraSetup_ruleVariety),
            _Rule(ok: f.pwCharactersOk, text: l10n.cabinDesign_cameraSetup_ruleCharacters),
            _Rule(ok: f.pwNoUsernameOk, text: l10n.cabinDesign_cameraSetup_ruleNoUsername),
            _Rule(ok: f.pwMatchOk, text: l10n.cabinDesign_cameraSetup_ruleMatch),
          ],
        ),
      ] else
        Row(
          spacing: MedSpacing.sm,
          children: [
            Expanded(
              child: MedTextInputField(
                key: ValueKey('cam-account-user-${f.mode.name}'),
                label: f.mode == CameraSetupMode.manual
                    ? l10n.cabinDesign_camera_usernameLabel
                    : l10n.cabinDesign_cameraSetup_adminUsernameLabel,
                initialValue: f.accountUsername,
                onChanged: f.setAccountUsername,
              ),
            ),
            Expanded(
              child: MedTextInputField(
                key: ValueKey('cam-account-password-${f.mode.name}'),
                label: l10n.cabinDesign_camera_passwordLabel,
                onChanged: f.setAccountPassword,
                obscureText: true,
              ),
            ),
          ],
        ),

      // IP değişikliği: yönetici hesabı gerektirir (elle kurulumda yok).
      if (f.mode != CameraSetupMode.manual) ...[
        const SizedBox(height: MedSpacing.xs),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.cabinDesign_cameraSetup_changeIpLabel, style: MedTextStyles.bodyMd(color: MedColors.text)),
                  Text(l10n.cabinDesign_cameraSetup_changeIpHint, style: MedTextStyles.bodySm(color: MedColors.text3)),
                ],
              ),
            ),
            MedToggle(value: f.changeIp, onChanged: f.isBusy ? null : f.setChangeIp),
          ],
        ),
        if (f.host == CameraFormNotifier.factoryDefaultIp && !f.changeIp)
          _Message(
            text: l10n.cabinDesign_cameraSetup_defaultIpWarning(CameraFormNotifier.factoryDefaultIp),
            tone: _MessageTone.warning,
          ),
        if (f.changeIp)
          Row(
            spacing: MedSpacing.sm,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: _ReadOnlyValue(label: l10n.cabinDesign_cameraSetup_currentIpLabel, value: f.host),
              ),
              const Icon(Icons.arrow_forward_rounded, size: 18, color: MedColors.text3),
              Expanded(
                child: MedTextInputField(
                  label: l10n.cabinDesign_cameraSetup_newIpLabel,
                  controller: _targetIpController,
                  onChanged: f.setTargetIp,
                ),
              ),
            ],
          ),
      ],
    ];
  }
}

// ── Parçalar ────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.index, required this.title});
  final int index;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    spacing: MedSpacing.md,
    children: [
      Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: const BoxDecoration(color: MedColors.blueLight, shape: BoxShape.circle),
        child: Text('$index', style: MedTextStyles.bodySm(color: MedColors.blue, weight: FontWeight.w700)),
      ),
      Text(title, style: MedTextStyles.titleSm()),
    ],
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: MedTextStyles.bodySm(color: MedColors.text2, weight: FontWeight.w600),
  );
}

class _ReadOnlyValue extends StatelessWidget {
  const _ReadOnlyValue({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      _FieldLabel(label),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: MedColors.surface2,
          border: Border.all(color: MedColors.border),
          borderRadius: MedRadius.mdAll,
        ),
        child: Text(value, style: MedTextStyles.monoMd(color: MedColors.text2)),
      ),
    ],
  );
}

enum _MessageTone { info, warning, error }

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.tone});
  final String text;
  final _MessageTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (tone) {
      _MessageTone.info => (MedColors.blueLight, MedColors.blue, Icons.info_outline_rounded),
      _MessageTone.warning => (MedColors.amberLight, MedColors.amber, Icons.warning_amber_rounded),
      _MessageTone.error => (MedColors.redLight, MedColors.red, Icons.error_outline_rounded),
    };
    return Container(
      padding: MedSpacing.insetMd,
      decoration: BoxDecoration(color: bg, borderRadius: MedRadius.mdAll),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: MedSpacing.sm,
        children: [
          Icon(icon, size: 16, color: fg),
          Expanded(child: Text(text, style: MedTextStyles.bodySm(color: MedColors.text))),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule({required this.ok, required this.text});
  final bool ok;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [
      Icon(
        ok ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
        size: 14,
        color: ok ? MedColors.green : MedColors.text4,
      ),
      Text(text, style: MedTextStyles.bodySm(color: ok ? MedColors.text2 : MedColors.text3)),
    ],
  );
}

class _EmptyDiscovery extends StatelessWidget {
  const _EmptyDiscovery();

  @override
  Widget build(BuildContext context) => Container(
    padding: MedSpacing.insetLg,
    decoration: BoxDecoration(
      border: Border.all(color: MedColors.border),
      borderRadius: MedRadius.mdAll,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(context.l10n.cabinDesign_cameraSetup_emptyTitle, style: MedTextStyles.bodyMd(weight: FontWeight.w600)),
        Text(context.l10n.cabinDesign_cameraSetup_emptyHint, style: MedTextStyles.bodySm(color: MedColors.text3)),
      ],
    ),
  );
}

/// Ağda bulunan kamera kartı: model, IP, MAC ve durum rozeti.
class _DiscoveredCameraTile extends StatelessWidget {
  const _DiscoveredCameraTile({
    required this.camera,
    required this.isSelected,
    required this.definedAs,
    required this.editingThis,
    required this.onTap,
  });

  final DiscoveredCamera camera;
  final bool isSelected;
  final CameraDevice? definedAs;

  /// Bu kart, düzenlenmekte olan kameranın kendisi.
  final bool editingThis;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, style) = switch (camera) {
      _ when !camera.reachable => (l10n.cabinDesign_cameraSetup_statusOtherNetwork, MedChipStyle.danger),
      _ when definedAs != null && !editingThis => (
        l10n.cabinDesign_cameraSetup_statusDefinedAs(definedAs!.name),
        MedChipStyle.neutral,
      ),
      _ when !camera.activated => (l10n.cabinDesign_cameraSetup_statusNew, MedChipStyle.info),
      _ => (l10n.cabinDesign_cameraSetup_statusReady, MedChipStyle.success),
    };
    return InkWell(
      onTap: onTap,
      borderRadius: MedRadius.mdAll,
      child: Container(
        padding: MedSpacing.insetMd,
        decoration: BoxDecoration(
          color: isSelected ? MedColors.blueLight : null,
          borderRadius: MedRadius.mdAll,
        ),
        foregroundDecoration: BoxDecoration(borderRadius: MedRadius.mdAll, border: Border.all(color: isSelected ? MedColors.blue : MedColors.border, width: isSelected ? 2 : 1)),
        child: Row(
          spacing: MedSpacing.md,
          children: [
            Icon(Icons.videocam_outlined, size: 22, color: isSelected ? MedColors.blue : MedColors.text3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(camera.model ?? 'Hikvision', style: MedTextStyles.bodyMd(weight: FontWeight.w600)),
                  Text(
                    [camera.ipAddress, ?SadpDiscovery.normalizeMac(camera.macAddress)].join('  ·  '),
                    style: MedTextStyles.monoSm(color: MedColors.text3),
                  ),
                ],
              ),
            ),
            MedChip(label: label, style: style, shape: MedChipShape.pill, size: MedChipSize.sm, mono: false),
          ],
        ),
      ),
    );
  }
}

/// Düzenlemede bağlantı özeti; bağlantı ancak "Yeniden Kur" ile değişir.
class _ConnectionSummary extends StatelessWidget {
  const _ConnectionSummary({required this.form});
  final CameraFormNotifier form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final e = form.existing!;
    return Container(
      padding: MedSpacing.insetLg,
      decoration: BoxDecoration(border: Border.all(color: MedColors.border), borderRadius: MedRadius.mdAll),
      child: Row(
        spacing: MedSpacing.md,
        children: [
          const Icon(Icons.videocam_outlined, size: 22, color: MedColors.text3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(e.host, style: MedTextStyles.monoMd()),
                Text(
                  l10n.cabinDesign_cameraSetup_connectionSummary(e.username),
                  style: MedTextStyles.bodySm(color: MedColors.text3),
                ),
                Text(l10n.cabinDesign_cameraSetup_reconfigureHint, style: MedTextStyles.bodySm(color: MedColors.text4)),
              ],
            ),
          ),
          MedButton(
            label: l10n.cabinDesign_cameraSetup_reconfigureButton,
            variant: MedButtonVariant.secondary,
            onPressed: form.isBusy ? null : form.startReconfigure,
          ),
        ],
      ),
    );
  }
}

/// RTSP portu ve akış seçimi — sahada nadiren değişir, varsayılan kapalı.
class _AdvancedSettings extends StatefulWidget {
  const _AdvancedSettings({required this.form});
  final CameraFormNotifier form;

  @override
  State<_AdvancedSettings> createState() => _AdvancedSettingsState();
}

class _AdvancedSettingsState extends State<_AdvancedSettings> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final f = widget.form;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _open = !_open),
            icon: Icon(_open ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, size: 18),
            label: Text(l10n.cabinDesign_cameraSetup_advancedTitle),
          ),
        ),
        if (_open) ...[
          SizedBox(
            width: 160,
            child: MedTextInputField(
              label: l10n.cabinDesign_camera_portLabel,
              initialValue: '${f.port}',
              onChanged: f.setPort,
              keyboardType: TextInputType.number,
            ),
          ),
          _FieldLabel(l10n.cabinDesign_camera_streamLabel),
          Row(
            spacing: 6.0,
            children: [
              for (final s in CameraStream.values)
                _OptionBox(
                  label: switch (s) {
                    CameraStream.main => l10n.cabinDesign_camera_streamMain,
                    CameraStream.sub => l10n.cabinDesign_camera_streamSub,
                  },
                  isSelected: f.stream == s,
                  onTap: () => f.setStream(s),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Kur ve Kaydet adımları: tamamlanan, süren, hata veren.
class _SetupProgress extends StatelessWidget {
  const _SetupProgress({required this.form});
  final CameraFormNotifier form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String label(CameraSetupStep s) => switch (s) {
      CameraSetupStep.check => l10n.cabinDesign_cameraSetup_stepCheck,
      CameraSetupStep.activate => l10n.cabinDesign_cameraSetup_stepActivate,
      CameraSetupStep.account => l10n.cabinDesign_cameraSetup_stepAccount,
      CameraSetupStep.changeIp => l10n.cabinDesign_cameraSetup_stepChangeIp,
      CameraSetupStep.verify => l10n.cabinDesign_cameraSetup_stepVerify,
      CameraSetupStep.save => l10n.cabinDesign_cameraSetup_stepSave,
    };
    return Container(
      padding: MedSpacing.insetLg,
      decoration: BoxDecoration(color: MedColors.surface2, borderRadius: MedRadius.mdAll),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          for (final entry in form.steps.entries)
            if (entry.value != CameraSetupStepStatus.skipped)
              Row(
                spacing: MedSpacing.sm,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: switch (entry.value) {
                      CameraSetupStepStatus.running => const MedLoadingIndicator(size: 14),
                      CameraSetupStepStatus.done => const Icon(Icons.check_circle_rounded, size: 16, color: MedColors.green),
                      CameraSetupStepStatus.failed => const Icon(Icons.cancel_rounded, size: 16, color: MedColors.red),
                      _ => const Icon(Icons.radio_button_unchecked_rounded, size: 16, color: MedColors.text4),
                    },
                  ),
                  Text(
                    label(entry.key),
                    style: MedTextStyles.bodySm(
                      color: entry.value == CameraSetupStepStatus.pending ? MedColors.text3 : MedColors.text,
                      weight: entry.value == CameraSetupStepStatus.running ? FontWeight.w600 : null,
                    ),
                  ),
                ],
              ),
        ],
      ),
    );
  }
}

class _OptionBox extends StatelessWidget {
  const _OptionBox({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? MedColors.blueLight : null,
          borderRadius: MedRadius.mdAll,
        ),
        foregroundDecoration: BoxDecoration(borderRadius: MedRadius.mdAll, border: Border.all(color: isSelected ? MedColors.blue : MedColors.border, width: isSelected ? 2 : 1)),
        child: Text(label, style: MedTextStyles.bodyMd()),
      ),
    );
  }
}

/// Kabin seçimi. Başka kameraya atanmış kabin pasif görünür ve kime ait olduğunu söyler.
class _CabinPickBox extends StatelessWidget {
  const _CabinPickBox({required this.cabin, required this.isSelected, required this.owner, required this.onTap});

  final Cabin cabin;
  final bool isSelected;
  final CameraDevice? owner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final taken = owner != null;
    return GestureDetector(
      onTap: taken ? null : onTap,
      child: Container(
        width: 150,
        padding: MedSpacing.insetMd,
        decoration: BoxDecoration(
          color: taken ? MedColors.surface3 : (isSelected ? MedColors.blueLight : null),
          borderRadius: MedRadius.mdAll,
        ),
        foregroundDecoration: BoxDecoration(borderRadius: MedRadius.mdAll, border: Border.all(color: isSelected ? MedColors.blue : MedColors.border, width: isSelected ? 2 : 1)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              cabin.name ?? '—',
              style: MedTextStyles.bodyMd(color: taken ? MedColors.text4 : MedColors.text),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              taken ? context.l10n.cabinDesign_camera_cabinAssignedTo(owner!.name) : (cabin.type?.label ?? ''),
              style: MedTextStyles.bodySm(color: MedColors.text4),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmDeleteCameraDialog extends StatelessWidget {
  const _ConfirmDeleteCameraDialog({required this.name});
  final String name;

  static Future<bool?> show(BuildContext context, String name) => showDialog<bool>(
    context: context,
    builder: (_) => _ConfirmDeleteCameraDialog(name: name),
  );

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: MedRadius.lgAll),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: MedSpacing.insetXl * 1.5,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: MedSpacing.md,
            children: [
              Text(context.l10n.cabinDesign_camera_deleteConfirmTitle, style: MedTextStyles.titleMd()),
              Text(
                context.l10n.cabinDesign_camera_deleteConfirmMessage(name),
                style: MedTextStyles.bodyMd(color: MedColors.text2),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(context.l10n.common_cancelButton),
                  ),
                  const SizedBox(width: MedSpacing.sm),
                  MedButton(
                    label: context.l10n.cabinDesign_camera_deleteButton,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
