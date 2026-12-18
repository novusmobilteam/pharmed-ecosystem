// [SWREQ-UI-CAB-004]
// Kabin işlemleri sağ panelinin temel iskeleti.
//
// Tüm işlem modları (assign, fill, count, fault) bu widget'ı
// temel alır. Header sabit, içerik [child] parametresiyle değişir.
//
// KULLANIM:
//   OperationPanelBase(
//     mode: CabinOperationMode.fill,
//     child: FillOperationContent(...),
//   )
//
// BAĞIMLILIK:
//   - pharmed_ui: MedColors, MedFonts, MedTextStyles, MedRadius
//   - pharmed_client: CabinOperationMode
//
// Sınıf: Class B

import 'package:flutter/material.dart';
import 'package:pharmed_core/pharmed_core.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

/// Sağ panel iskeleti — header sabit, [child] moda göre değişir.
///
/// Header içeriği:
///   - Sol: moda göre renklenen LED nokta + başlık
///   - Sağ: mod kısa adı badge
///
/// [child] padding almaz — iç widget kendi padding'ini yönetir.
class OperationPanelBase extends StatelessWidget {
  const OperationPanelBase({super.key, required this.mode, required this.child});

  final CabinOperationMode mode;
  final Widget child;

  // Claude Design B01/B02: başlık şeridi yok — beyaz kart, içerik kendi
  // başlığını taşır.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: MedColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MedColors.border),
        boxShadow: const [BoxShadow(color: Color(0x0F1E325A), blurRadius: 3, offset: Offset(0, 1))],
      ),
      child: child,
    );
  }
}
