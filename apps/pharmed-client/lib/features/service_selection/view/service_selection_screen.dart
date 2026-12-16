// [SWREQ-CORE-AUTH-002] [IEC 62304 §5.5]
// Servis seçimi (Claude Design C06/C18): istasyon birden fazla servise hizmet
// verdiğinde (login sonrası ya da dashboard'dan "servis değiştir") zorunlu.
// Karta dokunmak yalnızca vurgular; seçim alttaki onay butonuyla kesinleşir
// (seçim yokken pasif). `ActiveServiceGate` `requiresSelection == true` olduğu
// her an bu ekranı gösterir.
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../notifier/active_service_notifier.dart';
import 'gate_shell.dart';

class ServiceSelectionScreen extends ConsumerStatefulWidget {
  const ServiceSelectionScreen({super.key});

  @override
  ConsumerState<ServiceSelectionScreen> createState() => _ServiceSelectionScreenState();
}

class _ServiceSelectionScreenState extends ConsumerState<ServiceSelectionScreen> {
  HospitalService? _pendingSelection;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activeService = ref.watch(activeServiceNotifierProvider);
    final station = activeService.station;
    final services = activeService.availableServices;
    final pending = _pendingSelection;

    Widget body;
    if (activeService.isLoadingServices) {
      body = GateStatusView(busy: true, title: l10n.stationAccess_checkingTitle, message: station?.name);
    } else if (services.isEmpty) {
      body = GateStatusView(
        icon: PhosphorIcons.cloudSlash(),
        tone: MedTone.warning,
        title: l10n.serviceSelection_loadErrorMessage,
      );
    } else {
      body = Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 28,
              children: [
                Column(
                  spacing: 8,
                  children: [
                    Text(
                      l10n.serviceSelection_question,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: MedFonts.title,
                        fontSize: 36,
                        fontWeight: FontWeight.w600,
                        color: MedColors.text,
                      ),
                    ),
                    if (station?.name case final name? when name.isNotEmpty)
                      Text(
                        l10n.serviceSelection_description(name),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 18, color: MedColors.text2),
                      ),
                  ],
                ),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 720 ? 2 : 1;
                    final width = (constraints.maxWidth - 18 * (columns - 1)) / columns;
                    return Wrap(
                      spacing: 18,
                      runSpacing: 18,
                      children: [
                        for (final service in services)
                          SizedBox(
                            width: width,
                            child: _ServiceCard(
                              service: service,
                              isPrimary: station?.service?.id != null && station!.service!.id == service.id,
                              isSelected: pending?.id == service.id,
                              onTap: () => setState(() => _pendingSelection = service),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.serviceSelection_changeLaterHint,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text3),
                      ),
                    ),
                    const SizedBox(width: 16),
                    MedButton(
                      label: pending == null
                          ? l10n.serviceSelection_continue
                          : l10n.serviceSelection_continueWith(pending.name ?? ''),
                      size: MedButtonSize.lg,
                      suffixIcon: Icon(PhosphorIcons.arrowRight()),
                      onPressed: pending == null
                          ? null
                          : () => ref.read(activeServiceNotifierProvider).selectService(pending),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    return GateShell(stationName: station?.name, child: body);
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.isPrimary, required this.isSelected, required this.onTap});

  final HospitalService service;

  /// İstasyonun kendi servisi mi, yoksa istasyondan hizmet alan başka bir servis mi.
  final bool isPrimary;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: isSelected ? MedColors.blueLight : MedColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: isSelected ? MedColors.blue : MedColors.border, width: isSelected ? 2.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 120),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            child: Row(
              spacing: 18,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: isSelected ? MedColors.surface : (isPrimary ? MedColors.blueLight : MedColors.surface3),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    isPrimary ? PhosphorIcons.hospital() : PhosphorIcons.buildings(),
                    size: 28,
                    color: isSelected || isPrimary ? MedColors.blueText : MedColors.text2,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        service.name ?? '—',
                        style: const TextStyle(
                          fontFamily: MedFonts.title,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: MedColors.text,
                        ),
                      ),
                      Text(
                        isPrimary ? l10n.serviceSelection_primaryService : l10n.serviceSelection_servedService,
                        style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 15, color: MedColors.text3),
                      ),
                    ],
                  ),
                ),
                if (isSelected) Icon(PhosphorIconsFill.checkCircle, size: 30, color: MedColors.blue),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
