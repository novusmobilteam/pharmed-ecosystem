import 'package:flutter/material.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../cabin/master_drawer/master_drawer_failure_extension.dart';
import '../hardware.dart';
import '../cabin/mobile_drawer/mobile_drawer_failure_extension.dart';
import '../rfid/rfid_failure_extension.dart';

extension CabinOperationFailureX on CabinOperationFailure {
  /// Kullanıcıya gösterilen hata metni. Süren (ya da az önce biten) bir kabin
  /// işlemi varsa sonuna kısa hata referansı eklenir (#343): destek ekibi log
  /// panelinde bu referansla işlemin bütün kayıtlarını bulur. Kullanıcının
  /// kendi düzelteceği doğrulama uyarılarına eklenmez.
  String message(BuildContext context) {
    final text = switch (this) {
      CabinDrawerFailure(:final failure, :final detail) => failure.message(context, detail: detail),
      CabinRfidFailure(:final failure, :final detail) => failure.message(context, detail: detail),
      CabinMasterDrawerFailure(:final failure, :final detail) => failure.message(context, detail: detail),
      CabinApiFailure(:final message) => message,
      CabinValidationFailure(:final reason) => reason.message(context),
    };
    final flowId = MedLogger.recentFlowId;
    if (flowId == null || this is CabinValidationFailure) return text;
    return '$text\n${context.l10n.core_errorReferenceLabel(MedLogger.shortRef(flowId))}';
  }
}
