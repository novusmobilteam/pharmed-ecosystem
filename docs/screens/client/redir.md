# SCR-CLI-REDIR — Yönlendirilmiş Order'lar

| Alan | Değer |
|---|---|
| **Ekran kimliği** | `SCR-CLI-REDIR` |
| **Uygulama** | pharmed-client |
| **Menü rotası** | `directed-orders` |
| **Kod** | `features/redirected_orders/` (`RedirectedOrdersNotifier`) |
| **Güvenlik sınıfı** | Class B |
| **Son doğrulama** | `dev` @ 0d93942, 10.12.2026 |

## 1. Amaç
Bu istasyondan başka istasyonlara yönlendirilmiş ve henüz alınmamış order'ları ([`intake-mst.md`](intake-mst.md) SWREQ-CLI-INTAKE-008) listelemek ve gerekirse yönlendirmeyi iptal etmek.

## 2. Kullanıcı ve yetki
Menü: rol → `directed-orders`.

## 3. Girdiler ve parametreler
—

## 4. Akış ve ekran durumları
Liste: hasta, ilaç, hedef istasyon, tarih, durum. Satırda **İptal** (onaylı). Durumlar: yükleniyor · boş · hata · iptal sürüyor.

## 5. Servisler
| Use case | Endpoint | Ne zaman |
|---|---|---|
| `GetRedirectedOrdersUseCase` | `GET /Prescription/referral/sent/pending` | Açılış, iptal sonrası |
| `CancelRedirectedOrderUseCase` | `PUT /Prescription/referral/sent/pending/{id}` | İptal |

## 6. Donanım etkileşimi
Yok.

## 7. Hata ve kenar durumları
İptal hatası: mesaj, liste değişmez.

## 8. Gereksinimler
#### SWREQ-CLI-REDIR-001: Bekleyen yönlendirmeler
- **İfade:** Sistem, bu istasyondan yönlendirilip henüz alınmamış order'ları listelemeli ve kullanıcının bir yönlendirmeyi iptal etmesine izin vermelidir. (İptal edilen order'ın yeniden bu istasyonda alınabilir hale gelmesi backend davranışıdır, doğrulanmalı.)
- **Varyant:** Master · **Kaynak:** #307 · **Parametre:** `feature.intake.redirect` · **Doğrulama:** T

## 9. Doğrulama
| TC | Tür | Doğrular | Verilen → Ne zaman → O zaman |
|---|---|---|---|
| TC-CLI-REDIR-U-001 | U | 001 | İptal başarılı → liste yeniden çekilir |
| TC-CLI-REDIR-I-001 | I | 001 | Alımda yönlendir → burada gör → iptal → alımda yeniden alınabilir |

## 10. Parametrelenebilir özellikler
| Anahtar | Etkisi |
|---|---|
| `feature.intake.redirect` | Menü ve ekranın varlığı |

## 11. Tasarım notları (Claude Design)
Basit tablo; iptal yıkıcı eylem (onay).

## 12. Açık konular
- Manager'daki `directed_orders` özelliğinin rotası yok; client ekranıyla ilişkisi Parti 4'te netleşecek.

## 13. Değişiklik geçmişi
| Tarih | Değişiklik | Issue/PR |
|---|---|---|
| 10.12.2026 | İlk sürüm | #485 |
