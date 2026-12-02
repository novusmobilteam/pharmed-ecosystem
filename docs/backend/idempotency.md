# Idempotency-Key sözleşmesi (#348)

Kabin işlemlerinde stok değiştiren istekler (alım, dolum, sayım, boşaltma, iade, fire/imha, stok tutarsızlığı çözümü, eksik/fazla stok bildirimi) `Idempotency-Key` başlığı taşır. Amaç: sunucu işlemi yapıp yanıtı geç kalırsa, kullanıcının tekrar denemesi stoğu ikinci kez değiştirmesin.

## İstemci ne gönderir

| Başlık | Değer |
| --- | --- |
| `Idempotency-Key` | 32 hex. Aynı işlem akışında, aynı uca, aynı gövdeyle giden istek **aynı** anahtarı taşır. |
| `X-Flow-Id` | İşlem akışı kimliği (varsa). |
| `X-Request-Id` | Her HTTP denemesine özgü kimlik. |

- Anahtar = SHA-256(akış kimliği, yöntem, yol, gövde) ilk 32 hex. Akış yoksa rastgele.
- Aynı anahtarlı istek hâlâ yoldaysa istemci ikinci kez göndermez (çift dokunma).
- İşaretli uçlar: `packages/pharmed_data/lib/src/features/*/datasource/*` içinde `idempotent: true`.

## Sunucudan beklenen

1. `Idempotency-Key` başlığı olan POST/PUT isteklerinde anahtar, kullanıcı ve uç ile birlikte en az **24 saat** saklanır.
2. Aynı anahtar + aynı kullanıcı + aynı uç ile gelen ikinci istek işlemi **tekrar yapmaz**; ilk isteğin durum kodu ve gövdesini (`operationId` dahil) aynen döner.
3. İlk istek hâlâ işleniyorsa ikinci istek `409 Conflict` döner (istemci bekleyip tekrar dener).
4. Aynı anahtar farklı gövdeyle gelirse `422` döner (istemci hatası; loglanır).
5. Başlık yoksa davranış bugünkü gibi kalır (geriye uyumlu).
6. Anahtar BackendLog'a yazılır; `X-Request-Id` ve `X-Flow-Id` de yazılırsa istemci logu ile sunucu logu birebir eşleşir.

## Açık konular

- **Durum sorgusu:** Zaman aşımından sonra "işlem tamamlandı mı?" sorusu için `GET /api/Idempotency/{key}` (ya da işlem kaydında anahtar alanı) gerekir. Gelene kadar istemci zaman aşımında `net.mutation_outcome_unknown` WARN yazar; kullanıcı aynı akışta tekrar denerse aynı anahtar gider.
