# SWREQ — Eski önek → yeni modül eşlemesi

- **Durum:** Taslak (#485). Yeniden etiketleme PR'ında kesinleşir.
- **Kaynak:** `apps/` ve `packages/` altındaki `.dart` dosyaları (üretilmiş dosyalar hariç), `dev` @ 59fccbd.
- **Özet:** 210 önek, 556 farklı kimlik → 61 modül.
- Standart: [`swreq-standardi.md`](swreq-standardi.md)

## Nasıl kullanılır

Eşleme **önek düzeyindedir**: bir eski önekin tüm kimlikleri aynı yeni modüle gider. Numaralar korunmaz. Yeniden etiketleme sırasında her eski kimlik, ekran dokümanında tanımlanan yeni gereksinime bağlanır:

1. Eski kimliğin anıldığı kod satırına bakılır: hangi davranışı uyguluyor?
2. O davranışın ekran dokümanındaki `SWREQ-<APP>-<MOD>-<NNN>` karşılığı bulunur. Karşılığı yoksa önce dokümana gereksinim olarak eklenir.
3. Etiket değiştirilir, ilgili gereksinimin "Eski kimlik" alanı temizlenir.

Bir eski kimlik birden fazla davranışı karşılıyorsa (ör. `SWREQ-CORE-001` gibi genel etiketler), kod satırları farklı gereksinimlere dağıtılır. "Dosya bazında karar" yazan satırlar bu türdendir.

**Bileşen etiketleri** (`UI-ATOM-*`, `UI-CHIP-*`, `UI-MOL-*`, `UI-INPUT-*` …) bir gereksinim değil, tasarım sistemi bileşeni kimliğidir. Bunlar `CMN-UI` altında *bileşen gereksinimi* olarak toplanır (ör. "Dokunma hedefi en az 44 px olmalıdır"). Bileşenin kendisi Widgetbook'ta belgelenir.

## Tablo

| Eski önek | Kimlik sayısı | Geçtiği yer | Yeni modül |
|---|---|---|---|
| `SWREQ-AUTH-MTX` | 1 | core | `CMN-AUTH` |
| `SWREQ-CABIN-OP` | 2 | client, core, hardware | `CLI-CABOP` |
| `SWREQ-CABIN-RFID` | 1 | core | `CMN-RFID` |
| `SWREQ-CABIN-UC` | 2 | client, core | `CMN-CABIN` |
| `SWREQ-CAM` | 36 | client, core, data, hardware | `CLI-CAM` |
| `SWREQ-CLI-AUTH-PWD` | 1 | client | `CLI-AUTH` |
| `SWREQ-CLI-CABIN-DESIGN` | 1 | client, core | `CLI-CABDES` |
| `SWREQ-CLI-CABIN-OP` | 8 | client, core | `CLI-CABOP` |
| `SWREQ-CLI-CABIN-SERUM-COMPARTMENT` | 2 | client | `CMN-CABIN` |
| `SWREQ-CLI-CABIN-SERUM-OPEN` | 1 | client | `CLI-CABOP` |
| `SWREQ-CLI-CABINEXEC` | 2 | client | `CLI-CABOP` |
| `SWREQ-CLI-CABINSTOCK` | 1 | client | `CLI-STOCK` |
| `SWREQ-CLI-CENSUS` | 8 | client | `CLI-CENSUS` |
| `SWREQ-CLI-DASH-CABINSTATUS` | 1 | client | `CLI-DASH` |
| `SWREQ-CLI-DRAWER-EXEC-MIXIN` | 1 | client | `CLI-CABOP` |
| `SWREQ-CLI-DRAWER-QUEUE-MIXIN` | 1 | client | `CLI-CABOP` |
| `SWREQ-CLI-EXCESS` | 3 | client, core | `CLI-EXCESS` |
| `SWREQ-CLI-INTAKE` | 8 | client | `CLI-INTAKE` |
| `SWREQ-CLI-INTAKE-ITEM` | 1 | core | `CLI-INTAKE` |
| `SWREQ-CLI-INTAKE-OVERDUE` | 2 | client | `CLI-INTAKE` |
| `SWREQ-CLI-MCENSUS` | 2 | client | `CLI-CENSUS` |
| `SWREQ-CLI-MDESTRUCTION` | 2 | client | `CLI-DESTR` |
| `SWREQ-CLI-MINTAKE` | 6 | client | `CLI-INTAKE` |
| `SWREQ-CLI-MINTAKE-REDIRECT` | 1 | client, core | `CLI-INTAKE` |
| `SWREQ-CLI-MREFILL` | 2 | client | `CLI-REFILL` |
| `SWREQ-CLI-MREFUND-EXEC` | 1 | client | `CLI-REFUND` |
| `SWREQ-CLI-MREFUND-QR` | 1 | client | `CLI-REFUND` |
| `SWREQ-CLI-MUNLOAD` | 3 | client | `CLI-UNLOAD` |
| `SWREQ-CLI-MWASTE` | 2 | client | `CLI-WASTE` |
| `SWREQ-CLI-PATIENT` | 3 | client | `CLI-PATIENT` |
| `SWREQ-CLI-REFILL` | 9 | client | `CLI-REFILL` |
| `SWREQ-CLI-RFID` | 5 | hardware, hw-test | `HWT-RFID / CMN-RFID` |
| `SWREQ-CLI-RFID-SCAN` | 6 | client, core | `CMN-RFID` |
| `SWREQ-CLI-RFLIST` | 1 | client | `CLI-RFLIST` |
| `SWREQ-CLI-STATIONSCOPE` | 1 | client | `CLI-CABOP` |
| `SWREQ-CLI-UI-DIALOG` | 1 | ui | `CMN-UI` |
| `SWREQ-CLI-UNLOAD` | 7 | client | `CLI-UNLOAD` |
| `SWREQ-CLI-WITNESS` | 1 | client | `CMN-WITNESS` |
| `SWREQ-CORE` | 7 | client, core, data, manager, ui, utils | (dosya bazında karar) |
| `SWREQ-CORE-ASSIGNMENT-UC` | 6 | core | `CLI-ASSIGN` |
| `SWREQ-CORE-AUTH` | 4 | client, core | `CMN-AUTH` |
| `SWREQ-CORE-BRANCH-UC` | 4 | core | `MGR-STATION` |
| `SWREQ-CORE-CABIN` | 2 | core | `CMN-CABIN` |
| `SWREQ-CORE-CABIN-CUBIC` | 1 | core | `CMN-CABIN` |
| `SWREQ-CORE-CABIN-ITEM` | 1 | core | `CMN-CABIN` |
| `SWREQ-CORE-CABIN-SERUM` | 3 | core | `CMN-CABIN` |
| `SWREQ-CORE-CABIN-UC` | 5 | core | `CMN-CABIN` |
| `SWREQ-CORE-CABIN-VISUAL` | 1 | core | `CMN-CABIN` |
| `SWREQ-CORE-CABINOP` | 8 | core | `CLI-CABOP` |
| `SWREQ-CORE-CAM` | 1 | core | `CLI-CAM` |
| `SWREQ-CORE-DASH` | 1 | core | `CLI-DASH` |
| `SWREQ-CORE-DESTRUCTION` | 1 | core | `CLI-DESTR` |
| `SWREQ-CORE-DISPOSAL` | 1 | core | `CLI-WASTE` |
| `SWREQ-CORE-DOSAGE-UC` | 4 | core | `MGR-MED` |
| `SWREQ-CORE-DRAWERQUEUE` | 1 | core | `CLI-CABOP` |
| `SWREQ-CORE-DRUGCLASS-UC` | 4 | core | `MGR-MED` |
| `SWREQ-CORE-DRUGTYPE-UC` | 3 | core | `MGR-MED` |
| `SWREQ-CORE-EX` | 1 | client, core | `CMN-ERR` |
| `SWREQ-CORE-FIRM-UC` | 4 | core | `MGR-FIRM` |
| `SWREQ-CORE-GS1` | 1 | core | `CMN-SCAN` |
| `SWREQ-CORE-ID` | 1 | client, utils | `CMN-DEVID` |
| `SWREQ-CORE-INTAKE-UC` | 1 | core | `CLI-INTAKE` |
| `SWREQ-CORE-LOG` | 7 | client, core, manager, ui | `CMN-LOG` |
| `SWREQ-CORE-MATERIALTYPE-UC` | 4 | core | `MGR-MED` |
| `SWREQ-CORE-MED-RX` | 1 | core, data, manager | `MGR-RX` |
| `SWREQ-CORE-MED-UNIT` | 1 | client, core, data | `CMN-MEDUNIT` |
| `SWREQ-CORE-MEDICINE-DTO` | 2 | core | `MGR-MED` |
| `SWREQ-CORE-MEDICINE-ENT` | 1 | core | `MGR-MED` |
| `SWREQ-CORE-MEDICINE-UC` | 8 | core | `MGR-MED` |
| `SWREQ-CORE-MREFUND` | 2 | core | `CLI-REFUND` |
| `SWREQ-CORE-REFUND` | 1 | core | `CLI-REFUND` |
| `SWREQ-CORE-ROLE-UC` | 4 | core | `MGR-ROLE` |
| `SWREQ-CORE-SERVICE-UC` | 8 | core | `MGR-STATION` |
| `SWREQ-CORE-STATION-UC` | 6 | core | `MGR-STATION` |
| `SWREQ-CORE-STOCK-UC` | 3 | core | `CLI-STOCK` |
| `SWREQ-CORE-UNIT-UC` | 4 | core | `MGR-MED` |
| `SWREQ-CORE-USER` | 2 | core | `MGR-USER` |
| `SWREQ-CORE-USER-UC` | 7 | core | `MGR-USER` |
| `SWREQ-CORE-WAREHOUSE-UC` | 4 | core | `MGR-STATION` |
| `SWREQ-CORE-WITNESS` | 1 | core | `CMN-WITNESS` |
| `SWREQ-DATA-ASSIGNMENT` | 2 | client, data | `CLI-ASSIGN` |
| `SWREQ-DATA-AUTH` | 6 | client, data, hbys-sim, hw-test, manager | `CMN-AUTH` |
| `SWREQ-DATA-AUTH-MOCK` | 1 | data | `CMN-AUTH` |
| `SWREQ-DATA-BRANCH` | 2 | data | `MGR-STATION` |
| `SWREQ-DATA-CABIN` | 3 | data | `CMN-CABIN` |
| `SWREQ-DATA-CABIN-SERUM` | 1 | data | `CMN-CABIN` |
| `SWREQ-DATA-CABINSTOCK` | 2 | data | `CLI-STOCK` |
| `SWREQ-DATA-CABINTEMP` | 1 | data | `MGR-TEMP` |
| `SWREQ-DATA-CACHE` | 1 | client, data | `CMN-STORE` |
| `SWREQ-DATA-CAM` | 2 | core, data | `CLI-CAM` |
| `SWREQ-DATA-CENSUS` | 1 | data | `CLI-CENSUS` |
| `SWREQ-DATA-DASH` | 2 | data, manager | `MGR-DASH` |
| `SWREQ-DATA-DASHBOARD` | 1 | data | `CLI-DASH` |
| `SWREQ-DATA-DEMOCLINICAL` | 1 | hbys-sim | `SIM-*` |
| `SWREQ-DATA-DEMOPATIENT` | 1 | hbys-sim | `SIM-*` |
| `SWREQ-DATA-DIRECTED` | 1 | manager | `MGR-REDIR` |
| `SWREQ-DATA-DOSAGE` | 2 | data | `MGR-MED` |
| `SWREQ-DATA-DRUGCLASS` | 2 | data | `MGR-MED` |
| `SWREQ-DATA-DRUGTYPE` | 2 | data | `MGR-MED` |
| `SWREQ-DATA-FAULT` | 1 | data | `CLI-FAULT` |
| `SWREQ-DATA-FILLINGLIST` | 1 | data | `MGR-RFLIST` |
| `SWREQ-DATA-FIRM` | 2 | data | `MGR-FIRM` |
| `SWREQ-DATA-FP` | 3 | data | `CLI-FP` |
| `SWREQ-DATA-HOSPITALIZATION` | 1 | hbys-sim | `SIM-* / MGR-HOSP` |
| `SWREQ-DATA-HOSPITALIZATON` | 1 | data | `MGR-HOSP` |
| `SWREQ-DATA-INCONSISTENCY` | 2 | core, data | `MGR-INCONS` |
| `SWREQ-DATA-INGREDIENT` | 2 | data | `MGR-MED` |
| `SWREQ-DATA-INTAKE` | 2 | client, core, data | `CLI-INTAKE` |
| `SWREQ-DATA-KIT` | 2 | data | `MGR-KIT` |
| `SWREQ-DATA-KITCONTENT` | 1 | data | `MGR-KIT` |
| `SWREQ-DATA-MATERIALTYPE` | 2 | data | `MGR-MED` |
| `SWREQ-DATA-MEDICINE` | 3 | data | `MGR-MED` |
| `SWREQ-DATA-OVERDUE-TEMPLATE` | 1 | data | `CLI-INTAKE` |
| `SWREQ-DATA-PATIENT` | 1 | data, hbys-sim | `CLI-PATIENT` |
| `SWREQ-DATA-PREFERENCE` | 1 | data | `MGR-MAIL` |
| `SWREQ-DATA-PRESCRIPTION` | 1 | data | `MGR-RX` |
| `SWREQ-DATA-PRESCRIPTIONTEMPLATE` | 1 | data | `MGR-RX` |
| `SWREQ-DATA-REFUND` | 1 | data | `CLI-REFUND` |
| `SWREQ-DATA-REPORT` | 1 | client, data | `MGR-RPT` |
| `SWREQ-DATA-ROLE` | 2 | data | `MGR-ROLE` |
| `SWREQ-DATA-ROLE-MAP` | 1 | data | `MGR-ROLE` |
| `SWREQ-DATA-ROLEAUTHORIZATION` | 1 | data | `MGR-AUTHZ` |
| `SWREQ-DATA-SERVICE` | 2 | data | `MGR-STATION` |
| `SWREQ-DATA-SETTINGS` | 1 | data | `MGR-SETTINGS` |
| `SWREQ-DATA-STATION` | 2 | data | `MGR-STATION` |
| `SWREQ-DATA-STOCK` | 1 | data | `MGR-STSTOCK` |
| `SWREQ-DATA-STORE` | 2 | client, data, manager | `CMN-STORE` |
| `SWREQ-DATA-UNIT` | 2 | data | `MGR-MED` |
| `SWREQ-DATA-UNLOAD` | 1 | data | `CLI-UNLOAD` |
| `SWREQ-DATA-USER` | 2 | data | `MGR-USER` |
| `SWREQ-DATA-USER-MAP` | 1 | data | `MGR-USER` |
| `SWREQ-DATA-USERAUTHORIZATION` | 1 | data | `MGR-AUTHZ` |
| `SWREQ-DATA-WAREHOUSE` | 2 | data | `MGR-STATION` |
| `SWREQ-DATA-WARNING` | 2 | data | `MGR-WARN` |
| `SWREQ-DATA-WASTE` | 1 | data | `CLI-WASTE` |
| `SWREQ-DS` | 1 | ui | `CMN-UI` |
| `SWREQ-FP` | 30 | client, core, data, hardware | `CLI-FP` |
| `SWREQ-HW` | 1 | core, hardware | `CMN-HW` |
| `SWREQ-HW-DIAG` | 1 | hardware | `CMN-HW` |
| `SWREQ-HW-SENSOR` | 3 | client, core, hardware | `CMN-SENSOR` |
| `SWREQ-HW-SER` | 4 | hardware | `CMN-HW` |
| `SWREQ-HW-TRAY` | 4 | client, core | `CMN-TRAY` |
| `SWREQ-MGR-AUTHZ` | 1 | manager | `MGR-AUTHZ` |
| `SWREQ-MGR-CAM` | 1 | manager | `MGR-CAM` |
| `SWREQ-MGR-DASH` | 7 | manager, ui | `MGR-DASH` |
| `SWREQ-MGR-MEDICINE` | 1 | manager | `MGR-MED` |
| `SWREQ-MGR-REFILLLIST` | 3 | manager | `MGR-RFLIST` |
| `SWREQ-MGR-REPORT-REFUND` | 1 | core, manager | `MGR-RPT` |
| `SWREQ-MGR-RX` | 6 | core, manager | `MGR-RX` |
| `SWREQ-MGR-RX-FORM` | 2 | manager | `MGR-RX` |
| `SWREQ-MGR-STATIONSTOCK` | 2 | manager | `MGR-STSTOCK` |
| `SWREQ-MGR-TABLE-INFINITE` | 1 | manager | `CMN-UI` |
| `SWREQ-MGR-USER` | 1 | manager | `MGR-USER` |
| `SWREQ-NET` | 5 | client, data, manager, ui | `CMN-NET` |
| `SWREQ-PRN` | 23 | client, core, hardware | `CLI-PRN` |
| `SWREQ-REFUND-UC` | 1 | core | `CLI-REFUND` |
| `SWREQ-RFID` | 3 | client, core | `CMN-RFID` |
| `SWREQ-RFID-ASSIGN` | 1 | core | `CMN-RFID` |
| `SWREQ-RFID-IFC` | 1 | core | `CMN-RFID` |
| `SWREQ-SCAN` | 3 | core | `CMN-SCAN` |
| `SWREQ-SETUP` | 1 | core | `CLI-SETUP` |
| `SWREQ-SETUP-DATA` | 2 | core, data | `CLI-SETUP` |
| `SWREQ-SETUP-RESTORE` | 5 | client, core, data | `CLI-SETUP` |
| `SWREQ-SETUP-UC` | 2 | client, core | `CLI-SETUP` |
| `SWREQ-SETUP-UI` | 13 | client, core | `CLI-SETUP` |
| `SWREQ-UI` | 4 | ui | `CMN-UI` |
| `SWREQ-UI-ATOM` | 7 | ui | `CMN-UI` |
| `SWREQ-UI-ATOM-BTN` | 3 | ui | `CMN-UI` |
| `SWREQ-UI-ATOM-CHK` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-ATOM-ROW` | 1 | manager, ui | `CMN-UI` |
| `SWREQ-UI-ATOM-SEL` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-AUTH` | 2 | client, manager | `CLI-AUTH / MGR-AUTH` |
| `SWREQ-UI-CAB` | 6 | client, ui | `CLI-CABOP` |
| `SWREQ-UI-CABIN-DESIGN` | 1 | client | `CLI-CABDES` |
| `SWREQ-UI-CABIN-SELECTION` | 1 | client | `CLI-CABOP` |
| `SWREQ-UI-CABINEXEC` | 1 | client | `CLI-CABOP` |
| `SWREQ-UI-CABINOVERVIEW` | 2 | client, ui | `CLI-CABOP` |
| `SWREQ-UI-CARD-RX` | 2 | client | `CLI-RX` |
| `SWREQ-UI-CHIP` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-CHIP-DOSE` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-CHIP-FILTER` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-CHIP-INFO` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-CHIP-RDC` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-CHIP-RX` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-CHIP-TIME` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-DASH` | 1 | core | `CLI-DASH` |
| `SWREQ-UI-DASH-ALERT` | 2 | client | `CLI-DASH` |
| `SWREQ-UI-DASH-QR` | 1 | client | `CLI-QR` |
| `SWREQ-UI-INPUT-DEC` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-INPUT-NUMPAD` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-INPUT-TEXT` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-MEDOVERVIEW` | 1 | client | `CLI-CABOP` |
| `SWREQ-UI-MIXIN` | 3 | client, manager | `CMN-NET` |
| `SWREQ-UI-MOL` | 2 | ui | `CMN-UI` |
| `SWREQ-UI-MOL-IP` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-MOL-SCARD` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-NAV` | 2 | client | `CLI-NAV` |
| `SWREQ-UI-ORG-KB` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-PRIV` | 1 | utils | `CMN-LOG` |
| `SWREQ-UI-QRSCAN` | 1 | ui | `CMN-SCAN` |
| `SWREQ-UI-RETRYBTN` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-RX-DETAIL-CARD` | 1 | client | `CLI-RX` |
| `SWREQ-UI-RX-DRUG-PANEL` | 1 | client | `CLI-RX` |
| `SWREQ-UI-RX-MOVEMENT-BLOCK` | 1 | client | `CLI-RX` |
| `SWREQ-UI-SELECTIONDIALOG` | 1 | ui | `CMN-UI` |
| `SWREQ-UI-SETTINGS` | 1 | client | `CLI-SETTINGS` |
| `SWREQ-UI-SHARED-CARD` | 1 | client | `CMN-UI` |
| `SWREQ-UI-STATIONSCOPE` | 1 | client | `CLI-CABOP` |
| `SWREQ-UI-TOP` | 1 | client | `CLI-DASH` |
| `SWREQ-UI-VALUECARD` | 1 | ui | `CMN-UI` |