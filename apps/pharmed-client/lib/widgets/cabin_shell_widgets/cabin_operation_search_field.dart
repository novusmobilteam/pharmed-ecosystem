import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// Kabin ve hasta panellerinin arama alanı — Claude Design hap biçimi
/// (52 px, 26 px yarıçap, solda büyüteç).
class CabinOperationSearchField extends StatelessWidget {
  const CabinOperationSearchField({super.key, required this.onChanged, this.hintText, this.autofocus = true});

  final ValueChanged<String> onChanged;
  final String? hintText;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(fontFamily: MedFonts.sans, fontSize: 16, color: MedColors.text);
    return Container(
      height: 52,
      padding: const EdgeInsets.only(left: 16, right: 12),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: MedColors.border, width: 1.5),
      ),
      child: Row(
        spacing: 12,
        children: [
          Icon(PhosphorIcons.magnifyingGlass(), color: MedColors.text3, size: 20),
          Expanded(
            child: TextFormField(
              autofocus: autofocus,
              style: textStyle,
              decoration: InputDecoration(
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                border: InputBorder.none,
                hintText: hintText ?? context.l10n.refill_hint_searchMedicine,
                hintStyle: textStyle.copyWith(color: MedColors.text4),
              ),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
