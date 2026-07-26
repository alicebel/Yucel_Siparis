# CRM - İş/Görev Planı

**FormName:** `CrmIsPlan`  
**Son güncelleme:** 26.07.2026

## Bu ekran ne işe yarar?

Rota planlamanın haritasız benzeridir. Seçilen cari hesaplar ve/veya potansiyel
müşteriler için bir pazarlama personeline, seçilen **aktivite tipinde** (Telefon,
Ziyaret, Toplantı vb.) görevler planlar. Plan onaylandığında her müşteri için
`TASK` tipi aktivite + görev üretilir ve personelin **takviminde** otomatik görünür.

## Ne zaman kullanılır?

- Bir müşteri temsilcisine toplu görev (arama, ziyaret vb.) dağıtmak
- Görevde sorulacak soru setini (kontrol listesi) belirlemek
- Personelin gerçek iş yüküne göre gün/saat planı çıkarmak

## Plan alanları

| Alan | Açıklama |
|------|----------|
| Başlık | Plan adı (zorunlu) |
| Plan tarihi | Aramaların başlayacağı gün (hafta sonuna denk gelirse ilk iş gününe kayar) |
| Personel | Görevlerin atanacağı **tek** personel (zorunlu) |
| Aktivite tipi | Oluşturulacak görevin tipi (Telefon, Ziyaret, Toplantı vb.). Konu etiketini ve seçilebilir soru setlerini belirler |
| Soru seti | Seçilen aktivite tipine **bağlı** soru setlerinden biri; görev kartında kontrol listesi olarak açılır |
| Arama süresi (dk) | Bir aramanın öngörülen süresi; kapasite hesabının temelidir |
| Mesai (baş/bit) | İş günü saatleri, örn. `09:00` - `18:00` |
| Mola (baş/bit) | Boş bırakılacak aralık, örn. `12:30` - `13:30` (opsiyonel) |

## Zaman hesabı (kapasite)

**Zaman hesapla** butonu her satıra planlanan başlangıç/bitiş yazar. Hesap:

- Personelin **mevcut açık görevleri** dolu zaman sayılır (çakışma olmaz).
- **Hafta sonları** (Cumartesi/Pazar) atlanır.
- **Mola aralığı** boş bırakılır.
- Mesaiye sığmayan aramalar **sonraki iş gününe** taşar.

Böylece bir temsilcinin bir mesaide kaç müşteri arayabileceği gerçekçi hesaplanır.

## Akış

1. Başlık, personel, **aktivite tipi**, soru seti, süre ve mesai/mola bilgilerini girin.
   (Aktivite tipi seçildiğinde soru seti listesi o tipe bağlı setlerle güncellenir.)
2. **Cari ekle** / **Potansiyel ekle** ile toplu müşteri seçin (çoklu işaretleme).
3. **Zaman hesapla** ile önizlemeyi kontrol edin, **Kaydet**.
4. **Onaya gönder** → durum `ONAY_BEKLIYOR`.
5. Admin **Onayla** → durum `ONAYLI`; onayla sonrası görev üretimi sorulur.
6. **Görevleri oluştur**: her satır için `{Aktivite tipi} - {firma}` konulu
   görev üretilir, personelin görev listesi ve takviminde görünür.

## Bildirim maili

Görevler üretildiğinde personele görev başına ayrı mail **gönderilmez**;
"N adet görev oluşturuldu ve size atandı" içerikli **tek özet mail** gönderilir
(kara liste / blok riskine karşı). Aynı gün aynı plan için tekrar mail atılmaz.

## Yetki / durum kuralları

- `TASLAK`: oluşturan düzenleyebilir.
- `ONAY_BEKLIYOR` / `ONAYLI`: yalnızca admin düzenleyebilir.
- **Onayla** ve **Görevleri oluştur** yalnızca admin'de görünür.

## İlgili ekranlar

- `CrmIsPlanListe` - kayıtlı planların listesi
- `CrmYeniGorev` - üretilen görev kartı (soru seti plandan gelir)
- `CrmTakvim` - atanan görevlerin takvim görünümü
