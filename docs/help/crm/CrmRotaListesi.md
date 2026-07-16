# CRM - Tanımlı Rota Planlamaları

**FormName:** `CrmRotaListesi`  
**Son güncelleme:** 16.07.2026

## Bu ekran ne işe yarar?

Oluşturulmuş rota planlarını listeler; plan detayına geçiş sağlar.

## Ne zaman kullanılır?

- Geçmiş veya aktif rotaları görmek
- Onay bekleyen rotaları görmek (**Admin** açılışta varsayılan filtre: `ONAY_BEKLIYOR`)
- Yeni rota açmak veya mevcut kartı düzenlemek

## Filtreler

| Alan | Açıklama |
|------|----------|
| Durum | `(Tümü)`, `TASLAK`, `ONAY_BEKLIYOR`, `ONAYLI`, `IPTAL` |
| Tarih / diğer | Listeleme filtreleri (Listele) |

**Satış kullanıcısı:** Yalnızca **atanan personel** olduğu rotaları görür.

## Butonlar

| Buton | Açıklama |
|-------|----------|
| Listele | Filtreye göre yeniler |
| Yeni rota | Boş `CrmRotaPlan` açar |
| Kaydı aç | Seçili rotayı açar (çift tık aynı) |
| Sil | Bağlı görevleri iptal eder, rotayı siler |
| Kapat | Ekranı kapatır |

## Grid kolonları

| Sütun | Açıklama |
|-------|----------|
| Başlık | Rota adı |
| Durum | `TASLAK` / `ONAY_BEKLIYOR` / `ONAYLI` / `IPTAL` |
| Plan tarihi | Ziyaret günü |
| Durak / Toplam km | Özet bilgiler |

## İş kuralları

- Admin onay kuyruğu için durum filtresini `ONAY_BEKLIYOR` bırakın.
- Onay mailindeki yönlendirme: **CRM → Tanımlı Rota Planlamaları → Durum: ONAY_BEKLIYOR**.

## İlgili ekranlar

- CrmRotaPlan, CrmRotaKmRapor
