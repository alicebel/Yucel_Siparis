# CRM - Günlük Özet Dashboard

**FormName:** `CrmGunlukOzet`

## Bu ekran ne işe yarar?

Günün CRM sonuçlarını tek bakışta gösterir: aktivite/görev adetleri, tamamlanma yüzdeleri, Netsis'e dönen satışlar, rota ziyaretleri ve personel bazlı özet. Chart.js ile durum ve personel grafikleri.

## Ne zaman kullanılır?

- Gün sonu müdür özeti
- Saha ekibinin günlük tamamlanma takibi
- 18:00 otomatik maildeki dashboard linkinden sonra

## KPI kartları

| Kart | Anlamı |
|------|--------|
| Aktivite | Bugün açılan / kapanan (TASK hariç) |
| Görev | Bugün açılan / tamamlanan |
| Plan günü | Plan tarihi bugün olan açık / geciken |
| Tamamlanma % | Tamamlanan / (tamamlanan+açık) |
| Netsis sipariş | Tekliften Netsis siparişe dönen |
| Rota ziyaret | Onaylı rota durak görevlerinin tamamlanma oranı |

## Personel grid

Görev toplam/tamam/açık/geciken, bugün kapatan sayısı, rota ziyaret tamamlanma %.

## 18:00 özet mail

Parametreler:

| Alan | Açıklama |
|------|----------|
| `CRM_OZET_MAIL_AKTIF` | Otomatik gönderim açık/kapalı |
| `CRM_OZET_MAIL_SAAT` | Varsayılan `18:00` |
| `CRM_OZET_MAIL_ALICILAR` | Virgül/noktalı virgül e-posta listesi |
| `CRM_APP_BASE_URL` | Maildeki uygulama linki |
| `CRM_OZET_SON_GONDERIM_TARIH` | Aynı gün ikinci gönderimi engeller |

SMTP ayarları mevcut CRM mail parametreleridir. Sunucu dakikada bir kontrol eder; saat geçtiyse ve bugün gönderilmediyse mail atar.

## İlgili ekranlar

- CrmPersonelPerformansRapor, CrmAktiviteRapor, Parametreler
