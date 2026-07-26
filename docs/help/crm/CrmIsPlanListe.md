# CRM - İş/Görev Planları

**FormName:** `CrmIsPlanListe`  
**Son güncelleme:** 26.07.2026

## Bu ekran ne işe yarar?

Oluşturulmuş iş/görev (telefon araması) planlarını listeler; plan detayına geçiş sağlar.

## Ne zaman kullanılır?

- Geçmiş veya aktif iş planlarını görmek
- Onay bekleyen planları görmek (**Admin** açılışta varsayılan filtre: `ONAY_BEKLIYOR`)
- Yeni plan açmak veya mevcut kartı düzenlemek

## Filtreler

| Alan | Açıklama |
|------|----------|
| Başlık filtre | Başlıkta arama |
| Durum | `(Tümü)`, `TASLAK`, `ONAY_BEKLIYOR`, `ONAYLI`, `IPTAL` |

**Satış kullanıcısı:** Yalnızca **atanan** veya **oluşturan** olduğu planları görür.

## Butonlar

| Buton | Açıklama |
|-------|----------|
| Listele | Filtreye göre yeniler |
| Yeni iş planı | Boş `CrmIsPlan` açar |
| Kaydı aç | Seçili planı açar (çift tık aynı) |
| Sil | Bağlı görevleri iptal eder, planı siler |
| Kapat | Ekranı kapatır |

## Grid kolonları

| Sütun | Açıklama |
|-------|----------|
| Başlık | Plan adı |
| Durum | `TASLAK` / `ONAY_BEKLIYOR` / `ONAYLI` / `IPTAL` |
| Plan tarihi | Aramaların başlangıç günü |
| Atanan | Görevlerin atandığı personel |
| Müşteri / Görev | Plandaki müşteri sayısı ve üretilmiş görev sayısı |
| Süre (dk) | Arama başına planlanan süre |

## İlgili ekranlar

- `CrmIsPlan` - plan kartı
