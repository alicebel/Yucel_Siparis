# Yücel CRM — Çalışma Kontrol Noktası
**Tarih:** 16.07.2026  
**Durum:** P1–P4 tamam (P3 kısa test önerilir); sırada P5 mobil

---

## Onaylanan kararlar

| Konu | Karar |
|------|-------|
| Mail formatı (Madde 8) | **A** — HTML tablo + dashboard linki (grafik eki yok) |
| Hiyerarşi (Madde 6) | Sadece `UST_YONETICI_ID` |
| Buton köşe (Madde 12) | `border-radius: 8px` |
| Öncelik sırası | P1 → P2 → P3 → P4 → Mobil |

---

## Tamamlanan işler

### P1 — Günlük özet / mail / harita / buton
- Yerel Chart.js, HTML özet mail, harita renkleri, 8px buton

### P2 — İptal cascade + log (onaylı)
- Şema **v42**: `CRM_IPTAL_LOG`
- Silme ShowModal callback + `CrmSiparisBaslikSil`
- Aktivite: `DURUM=IPTAL`, neden `IPTAL_NEDEN` + açıklama

### P3 — Yönetici / takvim / cila (kodlandı)
- Şema **v43**: `Kullanici.UST_YONETICI_ID` + kullanıcı kartı
- Takvim personel combo (Admin / üst yönetici / gizli)
- Rota: Takvime ICS gizli
- **Cila (16.07):**
  1. Personel Performans → `CrmChartJsLoaderScript` (yerel loader)
  2. Günlük Özet → 3. grafik: **Rota ziyaret** doughnut
  3. Mail: konu tarih aralığı (test MTD), geciken satır vurgusu, netleştirilmiş dashboard linki

---

## P3 test listesi

1. **Personel Performans** — görev/teklif grafikleri (CDN olmadan) yükleniyor mu?
2. **Günlük Özet → Grafikler** — 3 grafik: görev durumu, rota ziyaret, plasiyer %
3. **Test günlük özet mail** — konuda ay başı–bugün aralığı; gecikenler kırmızı; link metni anlaşılır mı?
4. **18:00 özet** — sadece bugün (konu tek tarih)

**Deploy notu:** `files/js/chart.umd.min.js` exe yanında; şema uygulama açılışında v43’e yükselir.

---

## Sıradaki

### P4 — Dokümantasyon
- [x] Rota kullanıcı dokümanı (`CrmRotaPlan.md`, `CrmRotaListesi.md` + HTML rebuild) — 16.07
- [x] `docs/PROJE_OZETI_2026.md` — 16.07

### P5 — Mobil
- `docs/planning/CRM_Mobil_YZ_Charter.md`
- Flutter + REST

---

## 12 maddelik test planı — özet durum

| Madde | Durum |
|-------|--------|
| 1–3 İptal / log | P2 OK |
| 4 Günlük mail | Cila kodlandı, test |
| 5–6 Takvim / hiyerarşi | P3 OK (test) |
| 7 Rota dokümanı | P4 |
| 8 Yönetici rapor mail | Cila kodlandı, test |
| 9 Grafikler (+3.) | Cila kodlandı, test |
| 10–12 Harita / özet / buton | P1 OK |
| Mobil | P5 |
