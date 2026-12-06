// [SWREQ-CORE-006] Sahte donanımda mobil çekmecenin "kapatılması".
//
// Mobil işlemlerde (dolum, alım, sayım, boşaltma) işlem çekmecenin
// kapanmasıyla biter: kapanınca kabin RFID ile taranır ve değerlendirilir
// (#420). Bilgisayar test sürümünde (HARDWARE=mock) kapatacak gerçek bir
// çekmece olmadığı için mock servis ~60 sn sonra kendiliğinden kapanıyordu.
// Dialogdaki "Çekmeceyi Kapat (Test)" butonu bu fonksiyonu çağırır ve mock
// servise kapanış bildirilir — akış gerçekteki gibi Closed → tarama ilerler.
//
// Gerçek donanımda (HARDWARE=real) hiçbir şey yapmaz; kapanış her zaman
// sensörden gelir.
//
// Sınıf: Class B

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmed_ui/pharmed_ui.dart';

import '../../../providers/providers.dart';
import '../../hardware_mode.dart';

void closeMockMobileDrawer(Ref ref) {
  if (!HardwareConfig.isMock) return;
  MedLogger.info(
    unit: LogUnit.cabin,
    swreq: 'SWREQ-CORE-006',
    message: 'Sahte donanım: mobil çekmece kapatıldı',
  );
  ref.read(cabinOperationServiceProvider).triggerManualClose();
}
