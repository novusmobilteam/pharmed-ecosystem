---
name: medicine-unit-mode
description: >
  Medicine (Drug/MedicalConsumable) içeren her ekranda birim hesaplama,
  gösterim ve validasyon kuralları için çalışır. İlaç atama, dolum, sayım,
  reçete, alım, boşaltma, iade, fire/imha ekranlarında mutlaka okunmalıdır.
---

# Medicine Birim Modu — Kural Rehberi

> Kasım 2026 modeli (#301). Eski "sayım/boşaltma/iade/fire'de serbest ml girilir"
> anlatımı ve Eylül 2026'daki "backend'e her şey adet gider" kararı GEÇERSİZDİR.

## 1. Genel Bakış

```
Medicine
├── MedicalConsumable          → Her zaman ADET, stok tam sayı, dönüşüm yok
└── Drug
    ├── isMeasureUnit = false  → Her zaman ADET, stok tam sayı, dönüşüm yok
    └── isMeasureUnit = true   → PARÇALI ALINABİLEN İLAÇ (şurup vb.)
```

Aşağıdaki kuralların hepsi yalnızca `Drug.isMeasureUnit = true` için geçerlidir.
Diğer iki durumda tüm ekranlar düz adet çalışır.

---

## 2. Model — Şurup Örneği

| Alan | Örnek | Anlamı |
|---|---|---|
| `dose` + `doseUnit` | 100 ml | 1 adet (1 şişe) = 100 ml |
| `doseMeasureUnit` + `unitMeasure` | 20 ml | Order edilebilecek en küçük miktar; order'lar bunun katı (20, 40, 60…) |

- Kural: `doseMeasureUnit <= dose`. Tam kat olması ŞART DEĞİL (100 / 30 geçerli).
- **Stok ve atama eşikleri (min/max/kritik) backend'de ml olarak tutulur.**
- **Aynı anda en fazla BİR açık şişe olur.** Alım her zaman önce açık şişeden yapılır.
- Stoktan türetilen değerler (adet cinsinden):
  - tam şişe = `floor(stok)` → 3,6 → 3
  - açık şişe = `stok − tam şişe` → 0,6 (= 60 ml)
  - fiziksel şişe = tam şişe + (açık şişe varsa 1) → 4
- **Gözden çıkarılan (boşaltma, imha, sayımda eksik) ilk şişe her zaman açık şişedir.**
  Böylece bu işlemlerden sonra kabinde kalan stok tam şişe katıdır.

### Akış örneği
| Olay | Stok |
|---|---|
| 5 adet dolum | 500 ml |
| 40 ml alım (2 × 20 ml) | 460 ml |
| 20 ml alım | 440 ml |
| 80 ml alım | 360 ml |
| 3 şişe boşaltma (60 + 100 + 100) | 100 ml |

---

## 3. Ekran Bazında Kurallar

| Ekran | Kullanıcı girer | Stoğa / backend'e etkisi |
|---|---|---|
| İlaç Atama (min/max/kritik) | Adet (N) | `N × dose` ml olarak gider ve saklanır |
| İlaç Dolum / Dolum Listesi | Adet (N) | `+ N × dose` ml |
| Reçete Oluşturma | Ölçü birimi adedi (`dosePiece`, stepper 1'er) | `dosePiece × doseMeasureUnit` ml (2 → 40) |
| Reçete Görüntüleme | — | `N Adet × doseMeasureUnit` |
| İlaç Alım | — (reçeteden) | `− dosePiece × doseMeasureUnit` ml, karekod okutulmaz |
| İlaç Boşaltma / Kabin İmha | Şişe adedi (N) | Açık şişe dahil; açık şişe varsa onay mesajı |
| İlaç Sayım (ve dolumdaki sayım) | Şişe adedi (N) | Açık şişe kuralı (§5) |
| Fire / İmha (alınmış ilaç) | — (otomatik) | Order miktarı: `dosePiece × doseMeasureUnit` ml |
| İade | — | YASAK (`canRefundable` = false) |

---

## 4. Gösterim

| Yer | Format | Örnek |
|---|---|---|
| Stok | `X ml (Y Adet)` — `Medicine.stockLabel` / `MedicineAssignment.totalQuantityLabel` | `360 ml (3.6 Adet)` |
| Atama eşikleri | `N Adet × dose` — `MedicineAssignment.quantityLabel` | `5 Adet × 100 ml` |
| Giriş alanı birimi | `Adet × dose` — `Medicine.pieceUnitLabel` | `Adet × 100 ml` |
| Reçete dozu | `Medicine.prescriptionDoseText` | `2 Adet × 20 ml` |
| Rapor/stok listesi (mapper'dan geçmeyen ham ml) | `Medicine.backendQuantityLabel` | `360 ml (3.6 Adet)` |
| Hareket / fiş (alınan, verilen miktar) | `Medicine.dispensedQuantityLabel` | `40 ml` |

---

## 5. Boşaltma / İmha ve Sayım Formülleri

Hepsi `MedicineDoseConfig` (pharmed_core `medicine.dart`) üzerindedir ve ADET ile çalışır.
Ölçü birimsiz ilaçta stok tam sayı olduğundan açık şişe oluşmaz, formüller düz adete iner.

```dart
// Boşaltma/imha: N şişe çıkarılınca stoktan düşen (açık şişe her zaman dahil)
medicine.removedQuantityOf(3.6, 4) // 3.6 → kalan 0
medicine.removedQuantityOf(3.6, 3) // 2.6 → kalan 1  (60 + 100 + 100 ml)
medicine.removedQuantityOf(4.0, 2) // 2   → kalan 2

// Sayım: kullanıcı fiziksel şişe sayar, açık şişedeki miktarı sayamaz
medicine.censusResultOf(3.6, 4) // 3.6 (değişmez)
medicine.censusResultOf(3.6, 3) // 3   (açık şişe düşülür)
medicine.censusResultOf(3.6, 5) // 4.6 (fazladan 1 tam şişe bulundu)
```

- Sayım alanı fiziksel şişe sayısıyla başlar (3,6 → 4).
- Boşaltma/imhada en fazla fiziksel şişe sayısı kadar çıkarılabilir.
- Açık şişe dahil edilecekse yürütme ekranı kaydetmeden önce onay ister
  (`CabinOperationTarget.removedOpenBottleAmount` > 0).

---

## 6. Uygulama — Çevrim Nerede Yapılır

Domain ve ekranlar ADET ile çalışır (stok kesirli olabilir). ml ↔ adet çevrimi
yalnızca sınırda yapılır:

- **Okurken (mapper):** `MedicineAssignmentMapper`, `CabinStockMapper`,
  `RefillListDetailMapper` → `Medicine.fromBackendQuantity` (460 → 4,6).
  Reçete dozu (`PrescriptionItemMapper`, `PrescriptionTemplateItemMapper`,
  `CabinTargetedRxItemMapper`, `RedirectedIntakeOrderMapper`,
  `TreatmentDetailMapper`) → `Medicine.prescriptionUnitsOf` (40 ml → 2).
  Backend reçete, alım ve fire/imha dozlarını aynı birimde (ml) karşılaştırır.
- **Yazarken:** mapper `toDto` ve param üretimi → `Medicine.toBackendQuantity`
  (4,6 → 460). Kabin işlemlerinde `CabinOperationTarget.backendCubicCount`,
  `backendCubicSecondary`, `backendStepCount(i)`, `backendStepSecondary(i)`
  sayım/boşaltma kuralını uygulayıp ml döner; `CabinOperationParamsMapper` ve
  `DestructionParamsMapper` bunları kullanır.
- Kayan nokta artığı 6 ondalığa yuvarlanarak temizlenir.

Eylül 2026 kararıyla adet olarak kaydedilmiş eski ölçü birimli stok/atama kayıtları
silinecek; migrasyon yapılmaz.

---

## 7. Yeni Ekran Kontrol Listesi

1. `isMeasureUnit` kontrolü var mı? Sarf ve ölçü birimsiz ilaç düz adet mi?
2. Backend'den gelen miktar bir mapper'dan geçip adete çevriliyor mu?
3. Backend'e giden miktar `toBackendQuantity` / target backend getter'larıyla mı çevriliyor?
4. Kullanıcı girişi tam adet (şişe) mi?
5. Boşaltma/imha/sayımda açık şişe kuralı uygulanıyor mu, boşaltmada onay var mı?
6. Stok `X ml (Y Adet)`, eşikler `N Adet × dose` formatında mı?

## 8. Sık Yapılan Hatalar

❌ Ölçü birimli ilaçta backend'e adet göndermek — backend ml tutar
❌ Mapper'dan geçmiş değeri ikinci kez çevirmek (çift çevrim)
❌ Boşaltma/sayımda serbest ml girişi açmak — kullanıcı şişe adedi girer
❌ Boşaltmada açık şişeyi dahil etmemek (3,6'dan 3 şişe = 2,6; 3 değil)
❌ Sayımda 3 şişe girilince 2,6 bırakmak — doğrusu 3 (açık şişe düşülür)
❌ Reçete `dosePiece`'ini domain'de ml tutmak — domain'de ölçü birimi adedidir, ml'ye yalnızca mapper çevirir
❌ Ölçü birimli ilacın alımında karekod istemek
❌ `MedicalConsumable` için herhangi bir dönüşüm yapmak
