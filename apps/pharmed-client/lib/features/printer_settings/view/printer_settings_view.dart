// pharmed-client/lib/features/printer_settings/view/printer_settings_view.dart
//
// [SWREQ-PRN-050] [SWREQ-PRN-080]
// Ayarlar › Yazıcı (Claude Design C03). Saha kullanıcısı üç adımda bitirir:
// yazıcıyı seç → test fişi → kaydet. Solda bağlantı türü ve bağlı yazıcılar
// (seçilebilir kutular), sağda test fişi önizlemesi ve sonuç. Test fişi
// formdaki (henüz kaydedilmemiş) ayarla basılır.
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import 'package:pharmed_client/core/hardware/printer/printer.dart';

import '../../dashboard/presentation/notifier/dashboard_notifier.dart';
import '../../settings/view/settings_section_widgets.dart';
import '../notifier/printer_settings_notifier.dart';
import '../notifier/printer_settings_state.dart';

class PrinterSettingsView extends ConsumerWidget {
  const PrinterSettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(printerSettingsNotifierProvider);
    final notifier = ref.read(printerSettingsNotifierProvider.notifier);
    final mockDirectory = notifier.mockOutputDirectory;
    final l10n = context.l10n;

    final isSaved = state.saved != null && !state.isDirty;
    final testOk = state.feedback?.kind == PrinterSettingsFeedbackKind.testSucceeded;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsSectionHeader(
          title: l10n.printer_settings_title,
          description: l10n.settingsPage_printerDescription,
          trailing: state.isLoading
              ? null
              : SettingsStatusPill(
                  label: isSaved ? l10n.settingsPage_saved : l10n.settingsPage_notSaved,
                  tone: isSaved ? MedTone.success : MedTone.warning,
                ),
        ),
        const SizedBox(height: 18),
        _Stepper(
          step1Done: state.target != null,
          step2Done: testOk || isSaved,
          step3Done: isSaved,
        ),
        const SizedBox(height: 18),
        Expanded(
          child: state.isLoading
              ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
              : SingleChildScrollView(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 24,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 12,
                          children: [
                            if (mockDirectory != null)
                              SettingsNotice(
                                tone: MedTone.info,
                                title: l10n.printer_settings_mockNotice(mockDirectory),
                              ),
                            _ConnectionForm(state: state, notifier: notifier),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 300,
                        child: _PreviewColumn(state: state),
                      ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 16),
        _Footer(state: state, notifier: notifier, testOk: testOk),
      ],
    );
  }
}

// ── Adımlar ──────────────────────────────────────────────────────────────────

class _Stepper extends StatelessWidget {
  const _Stepper({required this.step1Done, required this.step2Done, required this.step3Done});

  final bool step1Done;
  final bool step2Done;
  final bool step3Done;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final done = [step1Done, step2Done, step3Done];
    final current = done.indexOf(false); // -1 → hepsi tamam
    final labels = [l10n.settingsPage_stepSelect, l10n.settingsPage_stepTest, l10n.settingsPage_stepSave];

    return Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0)
            Container(
              width: 60,
              height: 2,
              margin: const EdgeInsets.symmetric(horizontal: 14),
              color: done[i - 1] ? MedColors.green : MedColors.border,
            ),
          _StepDot(index: i + 1, label: labels[i], done: done[i], current: i == current),
        ],
      ],
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.index, required this.label, required this.done, required this.current});

  final int index;
  final String label;
  final bool done;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = done
        ? (MedColors.green, Colors.white)
        : current
        ? (MedColors.blue, Colors.white)
        : (MedColors.surface3, MedColors.text3);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
          child: done
              ? Icon(PhosphorIcons.check(PhosphorIconsStyle.bold), size: 18, color: fg)
              : Text(
                  '$index',
                  style: TextStyle(fontFamily: MedFonts.mono, fontSize: 14, fontWeight: FontWeight.w600, color: fg),
                ),
        ),
        Text(
          label,
          style: TextStyle(
            fontFamily: MedFonts.sans,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: done || current ? MedColors.text : MedColors.text3,
          ),
        ),
      ],
    );
  }
}

// ── Sol: bağlantı formu ──────────────────────────────────────────────────────

class _ConnectionForm extends StatelessWidget {
  const _ConnectionForm({required this.state, required this.notifier});

  final PrinterSettingsState state;
  final PrinterSettingsNotifier notifier;

  static const _types = [
    PrinterConnectionType.usb,
    PrinterConnectionType.serial,
    PrinterConnectionType.windowsSpooler,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = state.connectionType;
    final targets = state.targets;

    final (listLabel, emptyWarning) = switch (type) {
      PrinterConnectionType.usb => (l10n.settingsPage_usbPrinters, l10n.printer_settings_noUsbPrintersWarning),
      PrinterConnectionType.serial => (l10n.settingsPage_serialPorts, l10n.printer_settings_noPortsWarning),
      PrinterConnectionType.windowsSpooler => (
        l10n.settingsPage_windowsPrinters,
        l10n.printer_settings_noPrintersWarning,
      ),
    };

    String title(String t) => switch (type) {
      PrinterConnectionType.usb => l10n.printer_settings_usbDeviceLabel(UsbPrinterDevice.describe(t)),
      _ => t,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        SettingsGroupLabel(l10n.printer_settings_connectionLabel),
        Wrap(
          spacing: 14,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MedSegmentedButton(
              selectedIndex: _types.indexOf(type),
              labels: [
                l10n.printer_settings_connectionUsb,
                l10n.settingsPage_connectionCom,
                l10n.printer_settings_connectionSpooler,
              ],
              onChanged: state.isBusy ? (_) {} : (i) => notifier.setConnectionType(_types[i]),
            ),
            if (type == PrinterConnectionType.serial)
              Text(
                l10n.settingsPage_comHint,
                style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 14, color: MedColors.text3),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SettingsGroupLabel(
          '$listLabel · ${targets.length}',
          trailing: IconButton(
            tooltip: l10n.printer_settings_refreshTooltip,
            onPressed: state.isBusy ? null : notifier.refreshTargets,
            icon: Icon(PhosphorIcons.arrowClockwise(), size: 20, color: MedColors.blue),
          ),
        ),
        if (targets.isEmpty)
          SettingsNotice(tone: MedTone.warning, title: emptyWarning)
        else
          for (final t in targets)
            SettingsChoiceTile(
              title: title(t),
              subtitle: type == PrinterConnectionType.usb ? 'USB · ${t.replaceAll('&', ' ').replaceAll('_', ' ')}' : null,
              selected: state.target == t,
              trailing: state.target == t
                  ? SettingsStatusPill(label: l10n.settingsPage_selected, tone: MedTone.success)
                  : null,
              onTap: state.isBusy ? null : () => notifier.setTarget(t),
            ),
        if (type == PrinterConnectionType.serial) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: MedColors.surface2,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: MedColors.border2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Text(
                  l10n.settingsPage_advanced,
                  style: const TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: MedColors.text2,
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: MedDropdownInputField<int>(
                    key: ValueKey('baud|${state.baudRate}'),
                    label: l10n.printer_settings_baudLabel,
                    options: PrinterSettingsState.baudRates,
                    initialValue: state.baudRate,
                    enabled: !state.isBusy,
                    labelBuilder: (v) => v?.toString(),
                    onChanged: (v) {
                      if (v != null) notifier.setBaudRate(v);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
        if (state.saved == null) ...[
          const SizedBox(height: 4),
          SettingsNotice(tone: MedTone.warning, title: l10n.printer_settings_notConfiguredNotice),
        ],
      ],
    );
  }
}

// ── Sağ: önizleme + sonuç ────────────────────────────────────────────────────

class _PreviewColumn extends ConsumerWidget {
  const _PreviewColumn({required this.state});

  final PrinterSettingsState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final station = ref.watch(dashboardNotifierProvider.select((n) => n.station?.name));
    final t = state.target;
    final connection = t == null
        ? '—'
        : switch (state.connectionType) {
            PrinterConnectionType.usb => 'USB · ${UsbPrinterDevice.describe(t)}',
            PrinterConnectionType.serial => '$t · ${state.baudRate}',
            PrinterConnectionType.windowsSpooler => t,
          };

    const mono = TextStyle(fontFamily: MedFonts.mono, fontSize: 12, height: 1.6, color: MedColors.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        SettingsGroupLabel(l10n.settingsPage_receiptPreview),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: MedColors.border),
            boxShadow: MedShadows.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'PHARMED · ${l10n.printer_testReceipt_title.toUpperCase()}',
                textAlign: TextAlign.center,
                style: mono.copyWith(fontWeight: FontWeight.w700),
              ),
              if (station != null) Text(station, textAlign: TextAlign.center, style: mono),
              Text(DateFormat('dd.MM.yyyy HH:mm').format(DateTime.now()), textAlign: TextAlign.center, style: mono),
              Text('-' * 26, textAlign: TextAlign.center, style: mono.copyWith(color: MedColors.text3)),
              Text('${l10n.printer_settings_connectionLabel}: $connection', style: mono),
              Text('${l10n.printer_testReceipt_charsetLabel} ĞÜŞİÖÇ', style: mono),
              const SizedBox(height: 10),
              const _BarcodeStripes(),
            ],
          ),
        ),
        if (state.feedback case final f?)
          SettingsNotice(
            tone: f.isError ? MedTone.error : MedTone.success,
            title: switch (f.kind) {
              PrinterSettingsFeedbackKind.saved => l10n.printer_settings_savedMessage,
              PrinterSettingsFeedbackKind.removed => l10n.printer_settings_removedMessage,
              PrinterSettingsFeedbackKind.testSucceeded => l10n.printer_settings_testSuccessMessage,
              PrinterSettingsFeedbackKind.testFailed => (f.failure ?? PrinterFailureReason.unexpected).message(context),
            },
            detail: f.kind == PrinterSettingsFeedbackKind.testSucceeded ? l10n.settingsPage_testOkHint : null,
          ),
      ],
    );
  }
}

class _BarcodeStripes extends StatelessWidget {
  const _BarcodeStripes();

  @override
  Widget build(BuildContext context) {
    const pattern = [2, 2, 1, 3, 2, 1, 1, 2, 3, 1, 2, 2, 1, 1, 3, 2, 1, 2, 2, 1, 3, 1, 1, 2, 2, 3, 1, 2];
    return SizedBox(
      height: 34,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < pattern.length; i++)
            Container(width: pattern[i].toDouble(), color: i.isEven ? const Color(0xFF222222) : Colors.white),
        ],
      ),
    );
  }
}

// ── Alt eylemler ─────────────────────────────────────────────────────────────

class _Footer extends StatelessWidget {
  const _Footer({required this.state, required this.notifier, required this.testOk});

  final PrinterSettingsState state;
  final PrinterSettingsNotifier notifier;
  final bool testOk;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasDraft = state.draft != null;
    return Row(
      spacing: 12,
      children: [
        MedButton(
          label: testOk ? l10n.settingsPage_testAgain : l10n.printer_settings_testButton,
          variant: MedButtonVariant.secondary,
          prefixIcon: Icon(PhosphorIcons.printer()),
          isLoading: state.isPrinting,
          onPressed: hasDraft && !state.isBusy ? notifier.printTest : null,
        ),
        if (state.saved != null)
          MedButton(
            label: l10n.printer_settings_removeButton,
            variant: MedButtonVariant.ghost,
            prefixIcon: Icon(PhosphorIcons.trash()),
            onPressed: state.isBusy ? null : notifier.remove,
          ),
        const Spacer(),
        MedButton(
          label: testOk ? l10n.settingsPage_saveAfterTest : l10n.printer_settings_saveButton,
          size: MedButtonSize.lg,
          prefixIcon: Icon(PhosphorIcons.check()),
          isLoading: state.isSaving,
          onPressed: state.isDirty && !state.isBusy ? notifier.save : null,
        ),
      ],
    );
  }
}
