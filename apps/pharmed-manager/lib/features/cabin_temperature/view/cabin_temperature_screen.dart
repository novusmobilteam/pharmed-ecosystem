import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../../../core/core.dart';
import '../notifier/cabin_temperature_notifier.dart';

part 'cabin_temperature_form_view.dart';

class CabinTemperatureScreen extends StatefulWidget {
  const CabinTemperatureScreen({super.key, required this.menu});

  final MenuItem menu;

  @override
  State<CabinTemperatureScreen> createState() => _CabinTemperatureScreenState();
}

class _CabinTemperatureScreenState extends State<CabinTemperatureScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CabinTemperatureNotifier(
        getStationsUseCase: context.read(),
        getCabinTemperatureUseCase: context.read(),
        getCabinsByStationUseCase: context.read(),
        createCabinTemperatureUseCase: context.read(),
      )..getStations(),
      child: Consumer<CabinTemperatureNotifier>(
        builder: (context, notifier, _) {
          return MedResponsiveLayout(
            mobile: MedMobileLayout(),
            tablet: MedTabletLayout(),
            desktop: MedDesktopLayout(
              menu: widget.menu,
              showAddButton: true,
              // G22: üstte istasyon, kabin kartları; altta seçili kabinin limit formu.
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 16,
                  children: [
                    SizedBox(
                      width: 360,
                      child: MedDropdownInputField<Station>(
                        label: context.l10n.report_stationsCategoryTitle,
                        options: notifier.stations,
                        initialValue: notifier.selectedStation,
                        labelBuilder: (s) => s?.name,
                        onChanged: notifier.selectStation,
                      ),
                    ),
                    if (notifier.selectedStation != null)
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final cabin in notifier.cabins)
                            _CabinCard(
                              cabin: cabin,
                              selected: cabin.id != null && cabin.id == notifier.selectedCabin?.id,
                              onTap: () => notifier.selectCabin(cabin),
                            ),
                        ],
                      ),
                    if (notifier.selectedCabin != null)
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: CabinTemperatureFormView(formKey: formKey),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CabinCard extends StatelessWidget {
  const _CabinCard({required this.cabin, required this.selected, required this.onTap});

  final Cabin cabin;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? MedColors.blueLight : MedColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: selected ? MedColors.blue : MedColors.border, width: selected ? 1.5 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: 200,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            spacing: 10,
            children: [
              Icon(PhosphorIcons.thermometerSimple(), size: 18, color: selected ? MedColors.blueText : MedColors.text3),
              Expanded(
                child: Text(
                  cabin.name ?? '-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: MedFonts.sans,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? MedColors.blueText : MedColors.text,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
