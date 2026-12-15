part of 'cabin_temperature_screen.dart';

class CabinTemperatureFormView extends StatelessWidget {
  const CabinTemperatureFormView({super.key, required this.formKey});

  final GlobalKey<FormState> formKey;

  @override
  Widget build(BuildContext context) {
    // Seçili kabin değişince tüm form alt ağacı yeniden kurulur,
    // böylece initialValue'lar yeni CabinTemperature'dan okunur.
    final cabinId = context.select<CabinTemperatureNotifier, int?>((n) => n.selectedCabin?.id);

    final cabinName = context.select<CabinTemperatureNotifier, String?>((n) => n.selectedCabin?.name);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MedColors.border),
        boxShadow: MedShadows.sm,
      ),
      child: Form(
        key: formKey,
        child: Column(
          key: ValueKey('cabin_temp_form_$cabinId'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(
              context.l10n.cabinTemperature_limitsTitle(cabinName ?? '-'),
              style: const TextStyle(
                fontFamily: MedFonts.title,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: MedColors.text,
              ),
            ),
            Text(
              context.l10n.cabinTemperature_limitsHint,
              style: const TextStyle(fontFamily: MedFonts.sans, fontSize: 12.5, color: MedColors.text3),
            ),
            _LimitGroup(
              title: context.l10n.cabinTemperature_groupInsideTemp,
              children: const [_InsideBottomTempField(), _InsideTopTempField()],
            ),
            _LimitGroup(
              title: context.l10n.cabinTemperature_groupOutsideTemp,
              children: const [_OutsideBottomTempField(), _OutsideTopTempField()],
            ),
            _LimitGroup(
              title: context.l10n.cabinTemperature_groupHumidity,
              children: const [_BottomHumidityField(), _TopHumidityField()],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [_SubmitButton(formKey: formKey)],
            ),
          ],
        ),
      ),
    );
  }
}

/// Alt/üst limit çifti — G22'deki limit kartı.
class _LimitGroup extends StatelessWidget {
  const _LimitGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MedColors.surface2,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: MedColors.border2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              fontFamily: MedFonts.sans,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
              color: MedColors.text3,
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [for (final c in children) Expanded(child: c)],
          ),
        ],
      ),
    );
  }
}

class _InsideBottomTempField extends StatelessWidget {
  const _InsideBottomTempField();

  @override
  Widget build(BuildContext context) {
    return Consumer<CabinTemperatureNotifier>(
      builder: (context, notifier, _) {
        return MedTextInputField(
          key: key,
          label: context.l10n.cabinTemperature_insideBottomLabel,
          initialValue: notifier.temperature.bottomTemperatureInside?.toCustomString(),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (value) => context.read<CabinTemperatureNotifier>().updateInsideBottomTemp(value),
        );
      },
    );
  }
}

class _InsideTopTempField extends StatelessWidget {
  const _InsideTopTempField();

  @override
  Widget build(BuildContext context) {
    return Consumer<CabinTemperatureNotifier>(
      builder: (context, notifier, _) {
        return MedTextInputField(
          key: key,
          label: context.l10n.cabinTemperature_insideTopLabel,
          initialValue: notifier.temperature.topTemperatureInside?.toCustomString(),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (value) => context.read<CabinTemperatureNotifier>().updateInsideTopTemp(value),
        );
      },
    );
  }
}

class _OutsideBottomTempField extends StatelessWidget {
  const _OutsideBottomTempField();

  @override
  Widget build(BuildContext context) {
    return Consumer<CabinTemperatureNotifier>(
      builder: (context, notifier, _) {
        return MedTextInputField(
          key: key,
          label: context.l10n.cabinTemperature_outsideBottomLabel,
          initialValue: notifier.temperature.bottomTemperatureOutside?.toCustomString(),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (value) => context.read<CabinTemperatureNotifier>().updateOutsideBottomTemp(value),
        );
      },
    );
  }
}

class _OutsideTopTempField extends StatelessWidget {
  const _OutsideTopTempField();

  @override
  Widget build(BuildContext context) {
    return Consumer<CabinTemperatureNotifier>(
      builder: (context, notifier, _) {
        return MedTextInputField(
          key: key,
          label: context.l10n.cabinTemperature_outsideTopLabel,
          initialValue: notifier.temperature.topTemperatureOutside?.toCustomString(),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (value) => context.read<CabinTemperatureNotifier>().updateOutsideTopTemp(value),
        );
      },
    );
  }
}

class _BottomHumidityField extends StatelessWidget {
  const _BottomHumidityField();

  @override
  Widget build(BuildContext context) {
    return Consumer<CabinTemperatureNotifier>(
      builder: (context, notifier, _) {
        return MedTextInputField(
          key: key,
          label: context.l10n.cabinTemperature_humidityBottomLabel,
          initialValue: notifier.temperature.bottomLimitHumidity.toCustomString(),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (value) => context.read<CabinTemperatureNotifier>().updateBottomHumidity(value),
        );
      },
    );
  }
}

class _TopHumidityField extends StatelessWidget {
  const _TopHumidityField();

  @override
  Widget build(BuildContext context) {
    return Consumer<CabinTemperatureNotifier>(
      builder: (context, notifier, _) {
        return MedTextInputField(
          key: key,
          label: context.l10n.cabinTemperature_humidityTopLabel,
          initialValue: notifier.temperature.topLimitHumidity.toCustomString(),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (value) => context.read<CabinTemperatureNotifier>().updateTopHumidity(value),
        );
      },
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.formKey});

  final GlobalKey<FormState> formKey;

  @override
  Widget build(BuildContext context) {
    return Consumer<CabinTemperatureNotifier>(
      builder: (context, notifier, _) {
        return MedButton(
          label: context.l10n.common_saveButton,
          size: MedButtonSize.sm,
          onPressed: () {
            if (!(formKey.currentState?.validate() ?? true)) return;
            // Alt limit üst limiti aşamaz — sunucuya geçersiz aralık gönderilmez.
            final t = notifier.temperature;
            bool bad(num? lo, num? hi) => lo != null && hi != null && lo > hi;
            if (bad(t.bottomTemperatureInside, t.topTemperatureInside) ||
                bad(t.bottomTemperatureOutside, t.topTemperatureOutside) ||
                bad(t.bottomLimitHumidity, t.topLimitHumidity)) {
              MessageUtils.showErrorSnackbar(context, context.l10n.cabinTemperature_rangeError);
              return;
            }
            notifier.submit(
              onFailed: (msg) => MessageUtils.showErrorSnackbar(context, msg),
              onSuccess: () => MessageUtils.showSuccessSnackbar(context, context.l10n.common_defaultSuccessMessage),
            );
          },
          isLoading: notifier.isLoading(notifier.submitOp),
        );
      },
    );
  }
}
