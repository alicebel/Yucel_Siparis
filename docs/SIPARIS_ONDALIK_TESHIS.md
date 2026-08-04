# Sipariş Ondalık / Netsis Kuruş Farkı — Teşhis Raporu

Tarih: 2026-08-02  
Yedek: `D:\Cursor_Workspace\Musteriler\Fibrosan_Yucel\Yucel_Siparis_backup_20260802_2348`

## Özet

Asya’da satır `NetToplam` önce hesaplanıp 2 haneye yazılıyor; `NetBirimFiyat` sonradan `Round(NetToplam/Miktar, 2)` oluyor. Netsis’e giden BF bu 2 haneli fiyat; Netsis satır tutarını `Round(BF × Miktar, 2)` yeniden üretiyor. Bu iki tutar **çoğu siparişte eşit değil** — fark kuruştan onlarca TL’ye kadar çıkabiliyor.

## Ölçüm (ASYA_ENTEGRE / YUCEL, canlı)

### Asya içi: `NetToplam` vs `Round(NetBirimFiyat × Miktar, 2)`

| Metrik | Değer |
|--------|-------|
| Fiş sayısı | 17.691 |
| Fark > 0,01 TL olan fiş | 602 (%3,4) |
| Toplam mutlak satır farkı | 1.107,49 TL |
| Max fiş farkı | 70,39 TL |

Dağılım: çoğunluk farksız; 139 fiş &lt;10 kuruş; 266 fiş &lt;1 TL; 199 fiş &lt;10 TL; **15 fiş ≥10 TL**.

### Örnek fişler (senaryo seti)

| Senaryo | FisNo | Netsis | Asya Matrah | Netsis BRUT | Fark |
|---------|-------|--------|-------------|-------------|------|
| Tek satır, yüksek miktar | T20260000006295 | M20260000004306 | 774.188,80 | 774.160,00 | **+28,80** |
| Çok satır | T20260000006811 | M20260000004674 | 340.163,60 | 340.152,17 | **+11,43** |
| Çok satır (işaret ters) | T20260000006983 | M20260000004799 | 952.618,15 | 952.627,47 | **-9,32** |
| İndirim/Yuvarlama (`IskYuzde_3`) | T20260000006813 | M20260000004898 | 90.833,33 | 90.833,33 | 0,00 |
| İndirim/Yuvarlama | T20260000006093 | M20260000004173 | 60.650,00 | 60.651,63 | **-1,63** |

Klasik satır örneği (`T20260000006295`):

- Miktar 8.000, NetToplam 774.188,80 → NBF `Round(774188.80/8000,2)=96,77`
- Netsis: `96,77 × 8000 = 774.160,00` → **28,80 TL sapma** (aynı fark KDV’ye de yansıyor: Asya 154.837,76 vs Netsis 154.832,00)

### Dip toplam / “sub-score” (İndirim-Yuvarlama)

1. Grid summary satır `cNetToplam` / `cKdvTutar` toplar → başlık `KdvMatrah` / `Kdv` / `GenelToplam`.
2. Kaydet / Uygula sonrası `HV_KDV_DUZELTME_TOPLAM_SIPARIS` başlık KDV’yi ezer:  
   `Cast((Sum(NetToplam)*Kdv)/100 as Decimal(18,2))` (oran grubuna göre).
3. `btnUygula` dipteki TL indirimi tüm satırlara `IskYuzde_3` olarak basar; KDV çarpanı `UniLabel3` (yüzde toplamı) / satır sayısından üretilir — aynı KDV oranında çalışır, karışık oranlarda kırılgan.

Bu yüzden kullanıcı “alt skor / dip kayıt karıştı” hissini çoğu zaman **summary → HV overwrite** ve **İndirim/Yuvarlama → satır yeniden hesap** sırasından alır; git’te son commit’lerde formül değişmemiş.

## Kök neden zinciri

```
Brut/Isk (ara 5 hane) → NetToplam (2 hane)
  → NetBirimFiyat = Round(Net/Miktar, 2)
  → Netsis BF/NF = NetBirimFiyat, iskonto=0
  → Netsis tutar = BF × Miktar  ≠  Asya NetToplam
```

## Önerilen kural (veriye dayalı)

**Netsis-hizalı yuvarlama:**

1. Ara net tutarı hesapla (brüt − iskonto).
2. `NetBirimFiyat = Round(Net / Miktar, 2)`.
3. `NetToplam = Round(NetBirimFiyat × Miktar, 2)` — Netsis ile aynı.
4. `KdvTutar = Round(NetToplam × Kdv% / 100, 2)`.

Birim fiyat UI’da daha fazla hane gösterebilir; **Netsis’e giden ve dip toplamı etkileyen TL net birim / tutar 2 hanede kilitlenir.**

## Uygulama notu

- **Uygulandı (2026-08-02):** `SiparisDMU.pas` → `qFisDetayCalcFields` içinde Netsis-hizalı kural.
- Eski fişler otomatik migrate edilmez; satır Edit/Post veya İndirim/Yuvarlama yeniden uygulanınca düzelir.
- Netsis export (`STra_BF`/`NF` = `NetBirimFiyat`) aynı kaldı; artık Asya `NetToplam` ile `BF×Miktar` örtüşür.
- Geri dönüş: yukarıdaki backup klasörü.

### Düzeltme sonrası beklenen (ör. T20260000006295 mantığı)

| Alan | Eski | Yeni (Netsis ile) |
|------|------|-------------------|
| NetBirimFiyat | 96,77 | 96,77 |
| NetToplam | 774.188,80 | **774.160,00** |
| Netsis BRUT | 774.160,00 | 774.160,00 |
