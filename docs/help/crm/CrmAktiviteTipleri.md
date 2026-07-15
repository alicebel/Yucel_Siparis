# Aktivite tipleri — genişletme notu

**Durum:** Satış ekibinden tip listesi bekleniyor.

## Mevcut tipler (seed)

| Kod | Açıklama |
|-----|----------|
| CALL | Arama |
| MEETING | Toplantı |
| EMAIL | E-posta |
| NOTE | Not |
| OTHER | Diğer |
| TASK | Görev (sistem — kullanıcı seçmez) |

## Yeni tip ekleme (admin)

1. CRM menüsü → **Kontrol Listesi Tanımları** yakınındaki parametre ekranları → **Aktivite Tip** (`CrmParamAktiviteTip`)
2. Yeni satır: **Kod** (büyük harf, boşluksuz), **Açıklama**, **Sıra**, **Aktif**
3. İsteğe bağlı: üst tip, ilgili soru seti ataması

## Toplu ekleme (liste gelince)

Satış ekibinden alınacak liste örneği:

```
ZIYARET | Saha ziyareti
DEMO | Ürün demosu
TEKLIF_TAKIP | Teklif takip araması
```

Bu liste geldiğinde `CrmSchemaU` migration veya admin ekranından eklenebilir.

**FormName:** `CrmParamAktiviteTip`
