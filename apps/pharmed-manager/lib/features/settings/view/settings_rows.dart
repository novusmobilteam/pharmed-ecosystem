part of 'settings_view.dart';

// [SWREQ-MGR-SETTINGS-001]
// G03: her parametre ayrı satır ve ayrı kaydedilir. Satırda ne işe yaradığı
// ve hangi ekranı etkilediği yazar; değişen satır vurgulanır ("12 → 8") ve
// yalnızca o satırın Kaydet düğmesi çıkar.

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(fontFamily: MedFonts.title, fontSize: 20, fontWeight: FontWeight.w600, color: MedColors.text),
        ),
        const SizedBox(height: 2),
        Text(
          context.l10n.settingsMgr_sectionHint,
          style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 13, color: MedColors.text3),
        ),
        const SizedBox(height: 10),
        ...rows,
      ],
    );
  }
}

/// Parametre satırı: [açıklama | kontrol | durum].
class _ParamRow extends StatelessWidget {
  const _ParamRow({
    required this.label,
    required this.description,
    required this.affects,
    required this.control,
    this.paramKey,
    this.notConnected = false,
    this.previousValue,
  });

  final String label;
  final String description;
  final String affects;
  final Widget control;

  /// null → sunucu parametresi değil (ör. dil: anında uygulanır).
  final String? paramKey;
  final bool notConnected;

  /// Taslakta kayıtlı değer ("12 → 8" için); null → gösterilmez.
  final String? previousValue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<SettingsNotifier>();
    final key = paramKey;
    final dirty = key != null && settings.isDraft(key);
    final saving = key != null && settings.isSaving(key);
    final error = key == null ? null : settings.rowError(key);

    Widget status;
    if (key == null) {
      status = const SizedBox.shrink();
    } else if (dirty) {
      status = Row(
        mainAxisAlignment: MainAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          MedIconButton(
            icon: PhosphorIcons.arrowCounterClockwise(),
            tooltip: l10n.settingsMgr_revert,
            size: MedButtonSize.sm,
            onPressed: saving ? null : () => settings.revert(key),
          ),
          const SizedBox(width: 4),
          MedButton(
            label: l10n.common_saveButton,
            size: MedButtonSize.sm,
            isLoading: saving,
            prefixIcon: Icon(PhosphorIcons.floppyDisk(), size: 14, color: Colors.white),
            onPressed: saving ? null : () => settings.saveParameter(key),
          ),
        ],
      );
    } else {
      status = Row(
        mainAxisAlignment: MainAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(PhosphorIcons.checkCircle(), size: 14, color: MedColors.greenText),
          const SizedBox(width: 6),
          Text(
            l10n.settingsMgr_saved,
            style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12.5, color: MedColors.greenText),
          ),
        ],
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: dirty ? MedColors.blueLight : null,
        borderRadius: BorderRadius.circular(8),
        border: dirty ? null : const Border(bottom: BorderSide(color: MedColors.border2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12.5, height: 1.45, color: MedColors.text3),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      notConnected ? PhosphorIcons.linkBreak() : PhosphorIcons.arrowSquareOut(),
                      size: 12,
                      color: notConnected ? MedColors.text4 : MedColors.blueText,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        notConnected ? l10n.settingsMgr_notConnected : affects,
                        style: TextStyle(
                          fontFamily: MedFonts.sans,
                          fontSize: 12,
                          color: notConnected ? MedColors.text4 : MedColors.blueText,
                        ),
                      ),
                    ),
                  ],
                ),
                if (error != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    error,
                    style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.redText),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 170,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (dirty && previousValue != null) ...[
                  Text(
                    '$previousValue →',
                    style: const TextStyle(fontFamily: MedFonts.mono, fontSize: 12.5, color: MedColors.text3),
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(child: control),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(width: 150, child: Align(alignment: Alignment.centerRight, child: status)),
        ],
      ),
    );
  }
}

/// Tam sayı parametresi (saat / dakika) — 80 px sayı kutusu.
class _IntParamRow extends StatefulWidget {
  const _IntParamRow({
    required this.paramKey,
    required this.label,
    required this.description,
    required this.affects,
    this.max = 999,
  });

  final String paramKey;
  final String label;
  final String description;
  final String affects;
  final int max;

  @override
  State<_IntParamRow> createState() => _IntParamRowState();
}

class _IntParamRowState extends State<_IntParamRow> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    final value = settings.getValue(widget.paramKey);
    // Dış değişiklik (geri al, ilk yükleme) kutuya yansısın.
    if (_controller.text != value) {
      _controller.value = TextEditingValue(text: value, selection: TextSelection.collapsed(offset: value.length));
    }
    return _ParamRow(
      paramKey: widget.paramKey,
      label: widget.label,
      description: widget.description,
      affects: widget.affects,
      previousValue: settings.savedValue(widget.paramKey),
      control: SizedBox(
        width: 80,
        child: MedTextInputField(
          controller: _controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
          onChanged: (v) {
            final n = int.tryParse(v ?? '');
            if (n != null && n > 0 && n <= widget.max) settings.setInt(widget.paramKey, n);
          },
          onFieldSubmitted: (_) {
            if (settings.isDraft(widget.paramKey)) settings.saveParameter(widget.paramKey);
          },
        ),
      ),
    );
  }
}

/// Açık/kapalı parametre.
class _BoolParamRow extends StatelessWidget {
  const _BoolParamRow({required this.paramKey, required this.label, required this.description, required this.affects});

  final String paramKey;
  final String label;
  final String description;
  final String affects;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    return _ParamRow(
      paramKey: paramKey,
      label: label,
      description: description,
      affects: affects,
      control: Align(
        alignment: Alignment.centerLeft,
        child: MedToggle(value: settings.getBool(paramKey), onChanged: (v) => settings.setBool(paramKey, v)),
      ),
    );
  }
}

class _GeneralSection extends StatelessWidget {
  const _GeneralSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _SettingsSection(
      title: l10n.settingsView_generalNav,
      rows: [
        _BoolParamRow(
          paramKey: SystemParameterKeys.manageCard,
          label: l10n.settingsGeneral_badgeCardPasswordLabel,
          description: l10n.settingsMgr_managerCardDesc,
          affects: l10n.settingsMgr_managerCardAffects,
        ),
      ],
    );
  }
}

class _PrescriptionSection extends StatelessWidget {
  const _PrescriptionSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _SettingsSection(
      title: l10n.settingsView_prescriptionNav,
      rows: [
        _IntParamRow(
          paramKey: SystemParameterKeys.collectOrderTime,
          label: l10n.settingsGeneral_collectOrderTimeLabel,
          description: l10n.settingsMgr_collectOrderTimeDesc,
          affects: l10n.settingsMgr_collectOrderTimeAffects,
          max: 48,
        ),
        _IntParamRow(
          paramKey: SystemParameterKeys.wasteDestructionTime,
          label: l10n.settingsGeneral_wasteDestructionTimeLabel,
          description: l10n.settingsMgr_wasteTimeDesc,
          affects: l10n.settingsMgr_wasteTimeAffects,
          max: 48,
        ),
        _BoolParamRow(
          paramKey: SystemParameterKeys.wasteOrderMayItFall,
          label: l10n.medicine_checkboxWastageOrderRenewed,
          description: l10n.settingsMgr_wasteOrderDesc,
          affects: l10n.settingsMgr_wasteOrderAffects,
        ),
        // Sunucuda karşılığı yok; önceki açılır kutu hiçbir şey kaydetmiyordu.
        _ParamRow(
          label: l10n.settingsPrescription_accessDurationLabel,
          description: l10n.settingsMgr_accessDurationDesc,
          affects: '',
          notConnected: true,
          control: const Text('—', style: TextStyle(fontFamily: MedFonts.mono, fontSize: 13, color: MedColors.text4)),
        ),
      ],
    );
  }
}

class _CabinSection extends StatelessWidget {
  const _CabinSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _SettingsSection(
      title: l10n.settingsView_cabinNav,
      rows: [
        _BoolParamRow(
          paramKey: SystemParameterKeys.miadDate,
          label: l10n.settingsMgr_perCellMiadLabel,
          description: l10n.settingsMgr_perCellMiadDesc,
          affects: l10n.settingsMgr_perCellMiadAffects,
        ),
      ],
    );
  }
}

class _AppearanceSection extends StatelessWidget {
  const _AppearanceSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<SettingsNotifier>();
    return _SettingsSection(
      title: l10n.settingsView_appearanceNav,
      rows: [
        _ParamRow(
          label: l10n.settingsMgr_languageLabel,
          description: l10n.settingsMgr_languageDesc,
          affects: l10n.settingsMgr_languageAffects,
          control: MedSegmentedButton(
            labels: [for (final lang in AppLanguage.values) lang.code.toUpperCase()],
            selectedIndex: AppLanguage.values.indexOf(settings.language),
            onChanged: (i) => settings.setLanguage(AppLanguage.values[i]),
          ),
        ),
      ],
    );
  }
}
