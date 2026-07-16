# CRM - Rota Planı

**FormName:** `CrmRotaPlan`  
**Son güncelleme:** 16.07.2026

## Bu ekran ne işe yarar?

Günlük saha rotasının durak, personel, GPS, mesafe, zaman planı ve görev otomasyonu ile planlanması.

## Ne zaman kullanılır?

- Çok duraklı ziyaret planı oluştururken
- Onaya gönderip yönetici onayından sonra görev üretimi ve km hesabı
- Rotayı telefonda Google Maps ile açmak veya uygulama içi haritada görmek

---

## Hızlı akış (önerilen)

1. Başlık + plan tarihi + **atanan personel** (≥1)
2. Durak ekle (cari / potansiyel / bölgeden)
3. Başlangıç GPS dolu olsun → **Şube GPS sırala**
4. (İsteğe bağlı) **Yol km hesapla**
5. **Taslak kaydet** → **Zaman planı önizle** → onayla
6. **Onaya gönder** → durum `ONAY_BEKLIYOR` (+ onay maili)
7. **Admin:** Liste → `ONAY_BEKLIYOR` → rotayı aç → durum **ONAYLI** → **Kaydet** → görevler (parametreye göre)

---

## Üst bölüm — genel bilgiler

| Alan | Açıklama |
|------|----------|
| Başlık | Rota adı (zorunlu; ör. "İzmir batı ziyaretleri") |
| Açıklama | Ek notlar |
| Plan tarihi | Rotanın geçerli olduğu gün |
| Durum | `TASLAK` → `ONAY_BEKLIYOR` → `ONAYLI` (iptal: `IPTAL`) |
| Rota ön tanım | Parametrelerdeki şube başlangıç/bitiş GPS şablonunu yükler |

## GPS başlangıç / bitiş

| Alan | Açıklama |
|------|----------|
| Başlangıç X/Y | Otomatik sıralama ve Google Maps linkinin referansı — genelde şube |
| Bitiş X/Y | Dönüş noktası; koridor uyarı hesabında kullanılır |
| Haritadan | GPS’i harita üzerinden işaretler |
| Uyarı eşik km | Rota ekseninden sapma eşiği (varsayılan **80** km) |
| Parametreler / Rota GPS | Şube merkez koordinatlarını kalıcı tanımlar (`CrmParamRotaGps`) |

**Önemli:** **Şube GPS sırala**, başlangıç GPS’ten **en yakın komşu** ile durakları sıralar (kuş uçuşu). Yol mesafesi değildir; yol km için **Yol km hesapla** kullanın.

---

## Durak grid

| Sütun | Açıklama |
|-------|----------|
| Sıra | Ziyaret sırası (manuel veya otomatik) |
| Ünvan | Cari veya potansiyel adı |
| İl / İlçe / Adres | Snapshot adres |
| GPS | Durak koordinatı (Netsis cari, CRM lokasyon veya potansiyel) |
| Bacak km | Önceki noktadan bu durağa mesafe |
| Plan saatleri | Zaman planı onayından sonra dolar |

### Durak araç çubuğu

| Buton | Açıklama |
|-------|----------|
| Durak: Netsis cari | Netsis cari seçerek durak ekler |
| Durak: Potansiyel | Potansiyel müşteri seçer (`NETSIS_CARI_KOD` varsa cari olarak eklenir) |
| Bölgeden seç | İl/ilçe + GPS filtresi ile toplu durak |
| Durak sil | Seçili durağı kaldırır (bağlı görev varsa iptal eder) |
| Yukarı / Aşağı | Manuel sıra |
| Uyarıları yenile | Koridor uyarılarını yeniden hesaplar |
| **Şube GPS sırala** | Başlangıç GPS’e göre otomatik sıralama (başlangıç GPS zorunlu) |
| Görevleri oluştur | Ana formda: önce zaman planı onayı gerekir |

---

## Personel ve mesafe

| Alan / Buton | Açıklama |
|--------------|----------|
| Atanan personel | Rotaya dahil saha personeli (**≥1** kayıt ve onay için zorunlu) |
| Yol km hesapla | Google Directions ile yol km |
| GPS eksik modu | GPS yoksa: 0 km + uyarı **veya** toplamdan hariç |
| Toplam km | Rotanın toplam yol kilometresi |

---

## Zaman planı

| Alan | Açıklama |
|------|----------|
| Ziyaret dk | Durak başına varsayılan süre (varsayılan 45) |
| Mesai baş/bitiş | Varsayılan 09:00–18:00 |
| Hız (km/s) | Yol süresi tahmini (varsayılan 50) |
| Zaman planı önizle | Slotları gösterir; rota önce kayıtlı olmalı |

**CrmRotaZamanPlan (önizleme):**

- Zorunlu değil; satış onaya göndermeden önce, admin onaydan önce kontrol için önerilir.
- Modalda **Görevleri oluştur** = zaman planını onaylar ve görevleri doğrudan üretir.
- Zaman planı onaylanmamışsa, ana formdan görev oluştururken saatler parametrelerden hesaplanır.
- Sıralama / durak değişince zaman planının yeniden onaylanması gerekir.

---

## Onay iş akışı

### Roller

| Rol | Sorumluluk |
|-----|------------|
| **Satış / rota hazırlayan** | Rotayı hazırlar, personel atar, **Onaya gönder** |
| **Admin** (`Admin = 1`) | `ONAY_BEKLIYOR` rotayı inceler, durum **ONAYLI** + **Kaydet**, görev otomasyonunu tetikler |
| **Atanan personel** | Görevler oluştuktan sonra görev listesinde görür |

**Not:** Rota onayı **yalnızca Admin grubu** ile yapılır. Kullanıcı kartındaki **üst yönetici** (`UST_YONETICI_ID`) takvim filtresi içindir; rota onayında kullanılmaz.

### Adım adım

1. **Satış:** Rota + duraklar (≥1) + personel → (önerilir) zaman planı → **Onaya gönder** → `ONAY_BEKLIYOR`
2. **Admin:** Mail veya listeden (`ONAY_BEKLIYOR` filtresi — admin açılışta varsayılan) → inceler → **ONAYLI** + **Kaydet**
3. **Görevler:** Parametreye göre (aşağı)
4. **Satış:** `ONAY_BEKLIYOR` / `ONAYLI` / `IPTAL` rotalarda düzenleyemez

### Kim görev oluşturur?

- Satış, onay beklerken görev oluşturmaz.
- Parametre **`ROTA_ONAYDA_GOREV_OTO`:**
  - `0` Kapalı → Admin **Görevleri oluştur** manuel
  - `1` Onayda sor (**varsayılan**) → ONAYLI kayıt sonrası diyalog
  - `2` Her zaman otomatik → ONAYLI kayıtta otomatik

Görev konusu örneği: `Rota: {başlık} - Durak {sıra}: {ünvan}`  
Atanan personel durak sırasına göre dağıtılır.

### Onay maili

| Konu | `Rota onay bekliyor: {Başlık}` |
|------|--------------------------------|
| Tetikleyici | Yalnızca **Onaya gönder** |
| Alıcı | 1) `PARAMETRE.ROTA_ONAY_EPOSTA` 2) yoksa Admin kullanıcıların `EPOSTA` |
| Gövde | Başlık, rota no, plan tarihi, personel, durak sayısı, km, ilk 10 durak |

CRM mail kapalıysa veya alıcı yoksa gönderim log’a `ATLANDI` yazılır.

### Parametreler (özet)

| Parametre | Açıklama |
|-----------|---------|
| `ROTA_ONAY_EPOSTA` | Onaya gönderilince mail alıcıları |
| `ROTA_ONAYDA_GOREV_OTO` | `0` / `1` (varsayılan) / `2` |
| Rota GPS şablonları | `CrmParamRotaGps` / Parametreler |

### Teknik not (UI)

Admin **ONAYLI** + **Kaydet** sonrası görev oluşturma kayıt tamamlandıktan **sonra** çalışır; ekran kilitlenmez. Önce “Kaydedildi”, ardından (parametre “sor” ise) görev diyaloğu gelir.

---

## Butonlar (yetkiye göre)

| Buton | Satış | Admin |
|-------|-------|-------|
| Taslak kaydet / Kaydet | Taslak kaydet (`TASLAK` / `IPTAL`) | Tüm durumlar |
| Onaya gönder | Evet (Admin’de gizli) | — |
| Görevleri oluştur | ONAYLI + yetki | Evet |
| Rotayı haritada / Google Maps | Evet | Evet |

---

## Harita ve telefona paylaşım

| Buton | Açıklama |
|-------|----------|
| **Rotayı haritada** | Uygulama içi harita: lacivert durak işaretleri, mavi rota çizgisi |
| **Google Maps** | Sıralı duraklarla navigasyon (başlangıç GPS zorunlu). Waypoint limiti ~10; çok durakta ilk bölüm açılır |
| Takvime ICS | **Şu an arayüzde gizli** (kod mevcut; plan saatleri + zaman planı onayı gerekir). Takvim için CRM Takvim ekranını kullanın |

Android Auto: telefonda Google Maps açıldığında navigasyon Auto’ya aktarılabilir.

---

## İş kuralları

- Başlık ve ≥1 personel kayıt için zorunlu; onaya göndermek için ≥1 durak.
- `ONAY_BEKLIYOR` / `ONAYLI` / `IPTAL`: satış düzenleyemez; yalnızca admin durum değiştirir.
- Liste silme: bağlı görevler iptal edilir, rota silinir.
- Rota durumu `IPTAL`: bağlı görevler iptal edilir (silinmez).
- Aynı cari/potansiyel mükerrer eklenebilir — uyarı verilir.
- GPS’siz durak eklenebilir; koridor kontrolü yapılamaz, uyarı gösterilir.
- Koridor uyarısı: durak, başlangıç–bitiş ekseninden eşik km’den fazla saparsa.
- Maksimum durak sayısı için kodda sabit limit yoktur.

---

## Sık sorulan sorular

**S:** Otomatik sıralama çalışmıyor?  
**C:** Başlangıç GPS (X/Y) boş olabilir. Parametreler / Rota GPS’ten şube konumunu tanımlayıp ön tanımı seçin.

**S:** Duraklar merkeze uzaklığa göre sıralanmıyor?  
**C:** Sıralama şube başlangıç GPS’ten en yakın komşu mantığıyladır; “merkeze km” sütunu yoktur.

**S:** Google Maps tüm durakları göstermiyor?  
**C:** Google URL waypoint limiti ~10’dur; çok durakta ilk bölüm açılır.

**S:** ICS / takvim butonu yok?  
**C:** Takvime ICS bilerek gizlenmiştir. Plan saatleri için zaman planı + CRM Takvim kullanılabilir.

**S:** Onay yetkisi üst yöneticide mi?  
**C:** Hayır. Rota onayı yalnızca **Admin** grubundadır.

**S:** ONAYLI kaydettim, görev yok?  
**C:** `ROTA_ONAYDA_GOREV_OTO` değerine bakın (`0` = manuel **Görevleri oluştur**). Zaman planı modalından da görev üretilebilir.

---

## İlgili ekranlar

- CrmRotaListesi, CrmRotaKmRapor, CrmParamRotaGps, CrmCariGpsListe, CrmGorevListesi, CrmTakvim, Parametreler (CRM Mail / Genel)
