# CRM - Rota Planı

**FormName:** `CrmRotaPlan`

## Bu ekran ne işe yarar?

Günlük saha rotasının durak, personel, GPS, mesafe, zaman planı ve görev otomasyonu ile planlanması.

## Ne zaman kullanılır?

- Çok duraklı ziyaret planı oluştururken
- Onay sonrası görev üretimi ve km hesabı
- Rotayı telefonda Google Maps / Waze ile açmak veya takvime aktarmak için

---

## Üst bölüm — genel bilgiler

| Alan | Açıklama |
|------|----------|
| Başlık | Rota adı (ör. "İzmir batı ziyaretleri") |
| Açıklama | Ek notlar |
| Plan tarihi | Rotanın geçerli olduğu gün |
| Durum | TASLAK → ONAY_BEKLIYOR → ONAYLI (iptal: IPTAL) |
| Şube GPS şablonu | Parametrelerdeki şube başlangıç/bitiş koordinatlarını yükler |

## GPS başlangıç / bitiş

| Alan | Açıklama |
|------|----------|
| Başlangıç X/Y (enlem/boylam) | Otomatik sıralama ve mesafe hesabının referans noktası — genelde şube |
| Bitiş X/Y | Dönüş noktası; koridor uyarısı hesabında kullanılır |
| Haritadan seç | GPS koordinatını harita üzerinden işaretler |
| Parametreler > Rota GPS | Şube merkez koordinatlarını kalıcı tanımlar |

**Önemli:** "Şube GPS sırala" butonu, başlangıç GPS'ten **en yakın komşu** algoritması ile durakları sıralar (kuş uçuşu mesafe). Yol mesafesi değildir.

---

## Durak grid

| Sütun | Açıklama |
|-------|----------|
| Sıra | Ziyaret sırası (manuel veya otomatik) |
| Ünvan | Cari veya potansiyel adı |
| İl / İlçe / Adres | Snapshot adres |
| GPS | Durak koordinatı (Netsis cari, CRM lokasyon veya potansiyel GPS) |
| Bacak km | Önceki noktadan bu durağa mesafe |
| Plan saatleri | Zaman planı onayından sonra dolar |

### Durak araç çubuğu

| Buton | Açıklama |
|-------|----------|
| Cari ekle | Netsis cari seçerek durak ekler |
| Potansiyel ekle | Potansiyel müşteri seçer |
| Bölgeden ekle | İl/ilçe filtresi ile toplu durak |
| Durak sil | Seçili durağı kaldırır |
| Yukarı / Aşağı | Manuel sıra değiştirir |
| **Şube GPS sırala** | Başlangıç GPS'e göre otomatik sıralama |
| Görevleri oluştur | Zaman planı onaylandıktan sonra CRM görevleri üretir |

---

## Personel ve mesafe

| Alan / Buton | Açıklama |
|--------------|----------|
| Atanan personel | Rotaya dahil saha personeli (çoklu) |
| Mesafe hesapla | Google Directions ile yol km günceller |
| GPS eksik modu | GPS olmayan durak: 0 km veya toplamdan hariç |
| Toplam km | Rotanın toplam yol kilometresi |

---

## Zaman planı

| Alan | Açıklama |
|------|----------|
| Ziyaret dk | Durak başına varsayılan süre |
| Mesai baş/bitiş | Çalışma saatleri |
| Hız (km/s) | Yol süresi tahmini |
| Zaman planı önizle | Takvim görünümünde slotları gösterir; onay → görev saatleri yazılır |

**Akış (satış):** Duraklar → GPS sırala → Mesafe hesapla → (isteğe bağlı) Zaman planı önizle → **Taslak kaydet** veya **Onaya gönder**

**Akış (admin onay):** Rotayı incele → (isteğe bağlı) Zaman planı kontrol → **ONAYLI** + Kaydet → görev oluşturma (parametreye göre)

---

## Onay iş akışı (doğrulandı — 2026-06)

### Roller

| Rol | Sorumluluk |
|-----|------------|
| **Satış / rota hazırlayan** (ör. COZYAMAN) | Rotayı hazırlar, personel atar, isteğe bağlı zaman planı önizler, **Onaya gönder** |
| **Admin** | Onay bekleyen rotayı inceler, **ONAYLI** yapar, görev oluşturmayı tetikler |
| **Atanan personel** | Görevler oluşturulduktan sonra CRM görev listesinde görür |

### Adım adım

1. **Satış:** Rota + duraklar + personel → (önerilir) **Zaman planı** önizle → **Onaya gönder** → durum `ONAY_BEKLIYOR`
2. **Admin:** Mail veya listeden (`ONAY_BEKLIYOR` filtresi) rotayı açar → inceler → (isteğe bağlı) **Zaman planı** kontrol → durum **ONAYLI** + **Kaydet**
3. **Görevler:** Parametreye göre admin onayında sorulur / otomatik oluşur / manuel kalır (aşağıya bakın)
4. **Satış:** Onay beklerken rota düzenlenemez; görevler oluştuktan sonra atanan personel görev listesinde görür

### Kim görev oluşturur?

- **Satış kullanıcısı onay beklerken görev oluşturmaz.**
- Görevler **admin onayı** sırasında veya sonrasında oluşur:
  - Parametre **“Onayda sor”** → Kayıt sonrası admin’e “Görev oluşturulsun mu?” sorusu
  - Parametre **“Her zaman otomatik”** → Onayda tüm duraklar için otomatik görev
  - Parametre **“Kapalı”** → Admin veya yetkili **Görevleri oluştur** butonunu manuel kullanır

### CrmRotaZamanPlan kim kullanır?

- **Zorunlu değil;** önizleme aracıdır.
- **Satış:** Onaya göndermeden önce slotları kontrol etmek için (önerilir).
- **Admin:** Onaylamadan önce aynı ekranı açıp kontrol edebilir.
- Zaman planı onaylanmamışsa görev oluşturulurken saatler parametrelerden otomatik hesaplanır.

### Parametreler

| Parametre | Açıklama |
|-----------|----------|
| `ROTA_ONAY_EPOSTA` | Onaya gönderildiğinde admin’e mail gider |
| `ROTA_ONAYDA_GOREV_OTO` | `0` Kapalı / `1` Onayda sor (varsayılan) / `2` Her zaman otomatik |

### Teknik not (UI donması)

Admin **ONAYLI** + **Kaydet** sonrası görev oluşturma işlemi kayıt tamamlandıktan **sonra** arka planda çalışır; ekran kilitlenmez. Önce “Kaydedildi”, ardından (parametre “sor” ise) görev onay diyaloğu gelir.

---

## Butonlar (yetkiye göre)

| Buton | Satış | Admin |
|-------|-------|-------|
| Taslak kaydet | Evet | Evet |
| Onaya gönder | Evet | — |
| Kaydet (durum değişimi) | Sadece TASLAK / IPTAL | Tüm durumlar |
| Görevleri oluştur | ONAYLI rotada (yetkiye bağlı) | Evet |

---

## Telefona paylaşım (footer)

| Buton | Açıklama |
|-------|----------|
| Rotayı haritada | Uygulama içi harita önizleme |
| **Google Maps** | Sıralı duraklarla navigasyon linki (Android Auto, telefon) |
| **Takvime ICS** | Plan saatlerini `.ics` dosyası olarak indirir (Android/iOS takvim) |

Android Auto: Web'den Google Maps açıldığında telefon navigasyonu Auto'ya aktarılabilir.

---

## İş kuralları

- `ONAY_BEKLIYOR` ve `ONAYLI` rotada satış kullanıcısı düzenleyemez; sadece admin durum değiştirir.
- ONAYLI rotada düzenleme kısıtlanabilir (duruma göre butonlar kilitlenir).
- Rota iptalinde bağlı görevler silinmez; IPTAL durumuna çekilir.
- Aynı cari/potansiyel mükerrer eklenebilir — uyarı verilir.
- Koridor uyarısı: durak, başlangıç-bitiş ekseninden belirli km'den fazla saparsa uyarı gösterilir.

---

## Sık sorulan sorular

**S:** Otomatik sıralama çalışmıyor?  
**C:** Başlangıç GPS (X/Y) boş olabilir. Parametreler > Rota GPS'ten şube konumunu tanımlayın.

**S:** Duraklar merkeze uzaklığa göre sıralanmıyor?  
**C:** Sıralama **şube başlangıç GPS** noktasından en yakın komşu mantığıyla yapılır; "merkeze km" sütunu ayrı gösterilmez.

**S:** Google Maps tüm durakları göstermiyor?  
**C:** Google URL waypoint limiti (~10) vardır; çok durakta ilk bölüm açılır.

**S:** ICS dosyası boş?  
**C:** Önce zaman planını önizleyip onaylayın; plan saatleri dolmadan ICS üretilemez.

---

## İlgili ekranlar

- CrmRotaListesi, CrmRotaKmRapor, CrmParamRotaGps, CrmTakvim
