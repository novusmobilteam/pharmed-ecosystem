part of 'settings_view.dart';

class DebugSettingsView extends ConsumerStatefulWidget {
  const DebugSettingsView({super.key});

  @override
  ConsumerState<DebugSettingsView> createState() => _DebugSettingsViewState();
}

class _DebugSettingsViewState extends ConsumerState<DebugSettingsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(settingsNotifierProvider).cabins.isEmpty) {
        ref.read(settingsNotifierProvider.notifier).loadCabins();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Sekme debug'a özel değil: dev/prod build'lerde de görünür ve çalışır
    // (ör. sahadaki cihazdan log almak için).
    final state = ref.watch(settingsNotifierProvider);
    final notifier = ref.read(settingsNotifierProvider.notifier);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: MedColors.amberLight, borderRadius: MedRadius.mdAll),
                child: Icon(PhosphorIcons.bug(), color: MedColors.amberText, size: 26),
              ),
              const SizedBox(width: MedSpacing.lg),
              Expanded(
                child: Text(context.l10n.settingsView_debugNav, style: MedTextStyles.titleMd(color: MedColors.text)),
              ),
            ],
          ),
          const SizedBox(height: MedSpacing.lg),
          Text(
            'Geliştirme ve saha tanılaması için araçlar. Buradaki ayarlar kabin işlemlerini etkilemez.',
            style: MedTextStyles.bodyMd(color: MedColors.text2).copyWith(height: 1.5),
          ),
          const SizedBox(height: MedSpacing.xl),

          _SettingsCard(
            children: [
              // ── Kabin seçimi ────────────────────────────────
              _SettingRow(
                label: 'Aktif Kabin',
                description: 'Seçilen kabin dashboard\'da gösterilir — cache değişmez',
                trailing: _CabinSelector(
                  cabins: state.cabins,
                  isLoading: state.isLoadingCabins,
                  error: state.cabinsError,
                  selected: state.debugCabin,
                  onSelected: (cabin) => notifier.setDebugCabin(cabin),
                  onRetry: () => notifier.loadCabins(),
                ),
              ),

              // ── Test cihazı (yalnızca bilgisayar test sürümü) ──
              if (DevDeviceIdentity.isAvailable)
                const _SettingRow(
                  label: 'Test cihazı',
                  description: 'Bu bilgisayarda başka bir kabin olarak çalışmak için cihaz değiştir',
                  trailing: DevDeviceIdentityButton(),
                ),

              // ── Donanım testleri ────────────────────────────
              _SettingRow(
                label: 'Parmak izi okuyucu',
                description: 'Okuyucuyu aç, okuma yap; kalite, canlılık skoru ve süreyi gör',
                trailing: MedButton(
                  label: 'Test ekranını aç',
                  size: MedButtonSize.sm,
                  variant: MedButtonVariant.secondary,
                  prefixIcon: Icon(PhosphorIcons.fingerprint()),
                  onPressed: () => FingerprintTestScreen.show(context),
                ),
              ),

              // ── Uygulama logları ────────────────────────────
              // Sahadaki cihazda yarıda kalan işlemlerin sebebi bu dosyalardan
              // bulunur (istek/yanıt, kural redleri, hatalar).
              _SettingRow(
                label: 'Uygulama logları',
                description: appLogDirectoryPath(),
                trailing: MedButton(
                  label: 'Klasörü aç',
                  size: MedButtonSize.sm,
                  variant: MedButtonVariant.secondary,
                  prefixIcon: Icon(PhosphorIcons.folderOpen()),
                  onPressed: () => revealInFileManager(appLogDirectoryPath()),
                ),
              ),

              // ── Placeholder'lar ─────────────────────────────
              _SettingRow(
                label: 'Mock veri modu',
                description: 'API istekleri yerine mock data kullanır',
                disabled: true,
                trailing: _ToggleSwitch(value: false, onChanged: null),
              ),
              _SettingRow(
                label: 'Log seviyesi',
                description: 'Konsol çıktı detayı',
                disabled: true,
                isLast: true,
                trailing: _SegmentedControl<String>(
                  value: 'Info',
                  options: const [('Info', 'Info'), ('Debug', 'Debug'), ('Verbose', 'Verbose')],
                  onChanged: null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// _CabinSelector — state'ten okur, kendi içinde fetch yapmaz
// ─────────────────────────────────────────────────────────────────

class _CabinSelector extends StatelessWidget {
  const _CabinSelector({
    required this.cabins,
    required this.isLoading,
    required this.selected,
    required this.onSelected,
    required this.onRetry,
    this.error,
  });

  final List<Cabin> cabins;
  final bool isLoading;
  final String? error;
  final Cabin? selected;
  final ValueChanged<Cabin?> onSelected;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: MedColors.blue));
    }

    if (error != null) {
      return GestureDetector(
        onTap: onRetry,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.refresh, size: 14, color: MedColors.red),
            const SizedBox(width: 4),
            Text(
              'Yenile',
              style: MedTextStyles.bodySm(color: MedColors.red),
            ),
          ],
        ),
      );
    }

    if (cabins.isEmpty) {
      return Text(
        'Kabin bulunamadı',
        style: MedTextStyles.bodySm(color: MedColors.text3),
      );
    }

    return _CabinDropdown(cabins: cabins, selected: selected, onSelected: onSelected);
  }
}

// ─────────────────────────────────────────────────────────────────
// _CabinDropdown
// ─────────────────────────────────────────────────────────────────

class _CabinDropdown extends StatelessWidget {
  const _CabinDropdown({required this.cabins, required this.selected, required this.onSelected});

  final List<Cabin> cabins;
  final Cabin? selected;
  final ValueChanged<Cabin?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: MedColors.surface2,
        border: Border.all(color: MedColors.border),
        borderRadius: MedRadius.smAll,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Cabin?>(
          value: selected,
          isDense: true,
          hint: Text(
            'Kabin seç...',
            style: TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text3),
          ),
          style: TextStyle(fontFamily: MedFonts.sans, fontSize: 12, color: MedColors.text),
          items: [
            DropdownMenuItem<Cabin?>(
              value: null,
              child: Text(
                'Cache\'deki kabin',
                style: TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 12,
                  color: MedColors.text3,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            ...cabins.map((cabin) {
              final typeLabel = cabin.type == CabinType.mobile ? 'Mobil' : 'Master';
              return DropdownMenuItem<Cabin?>(
                value: cabin,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(cabin.name ?? '—'),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: cabin.type == CabinType.mobile ? MedColors.amberLight : MedColors.blueLight,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        typeLabel,
                        style: TextStyle(
                          fontFamily: MedFonts.mono,
                          fontSize: 9,
                          color: cabin.type == CabinType.mobile ? MedColors.amber : MedColors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          onChanged: onSelected,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
// Yardımcı widget'lar
// ─────────────────────────────────────────────────────────────────

/// Diğer ayar sekmelerindeki form kartıyla aynı görünüm (bkz. PrinterSettingsView).
class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: MedSpacing.xl),
      decoration: BoxDecoration(
        color: MedColors.surface2,
        border: Border.all(color: MedColors.border),
        borderRadius: MedRadius.mdAll,
      ),
      child: Column(children: children),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.label,
    required this.description,
    required this.trailing,
    this.disabled = false,
    this.isLast = false,
  });

  final String label;
  final String description;
  final Widget trailing;
  final bool disabled;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: disabled ? 0.4 : 1.0,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: MedSpacing.lg),
        decoration: BoxDecoration(
          border: isLast ? null : Border(bottom: BorderSide(color: MedColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: MedTextStyles.bodyMd(color: MedColors.text).copyWith(fontWeight: FontWeight.w500)),
                  const SizedBox(height: MedSpacing.xs),
                  Text(description, style: MedTextStyles.bodySm(color: MedColors.text3)),
                ],
              ),
            ),
            const SizedBox(width: MedSpacing.xl),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _SegmentedControl<T> extends StatelessWidget {
  const _SegmentedControl({required this.value, required this.options, required this.onChanged});

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: MedColors.surface2,
        border: Border.all(color: MedColors.border),
        borderRadius: MedRadius.smAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.map((opt) {
          final isActive = opt.$1 == value;
          return GestureDetector(
            onTap: onChanged != null ? () => onChanged!(opt.$1) : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: isActive ? MedColors.surface : Colors.transparent,
                border: Border.all(color: isActive ? MedColors.border : Colors.transparent),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                opt.$2,
                style: TextStyle(
                  fontFamily: MedFonts.sans,
                  fontSize: 12,
                  fontWeight: isActive ? FontWeight.w500 : FontWeight.w400,
                  color: isActive ? MedColors.blue : MedColors.text2,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ToggleSwitch extends StatelessWidget {
  const _ToggleSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onChanged != null ? () => onChanged!(!value) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 36,
        height: 20,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? MedColors.blue : MedColors.border,
          borderRadius: BorderRadius.circular(10),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 16,
            height: 16,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}
