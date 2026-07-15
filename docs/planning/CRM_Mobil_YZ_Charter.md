# Yücel CRM — Mobil ve YZ Destekli Ürün Yol Haritası

**Sürüm:** Taslak 1.0 · Temmuz 2026  
**Durum:** Stratejik backlog (Faz 3)

---

## 1. Amaç

Saha personelinin CRM verisini telefondan girmesi, rota navigasyonu ve ileride sesli (YZ) veri girişi ile tam bir mobil CRM deneyimi sunmak.

---

## 2. Faz 2 → Faz 3 geçişi

| Faz | Kapsam | Durum |
|-----|--------|-------|
| Faz 2 | Web CRM: Google Maps / Waze link, ICS takvim export | Uygulandı |
| Faz 3a | REST API katmanı (auth, aktivite, görev, rota) | Planlandı |
| Faz 3b | Flutter mobil uygulama (Android öncelik, iOS aynı kod tabanı) | Planlandı |
| Faz 3c | Sesli YZ veri girişi (STT + alan eşleme) | Planlandı |

---

## 3. REST API ihtiyaç listesi (öneri)

### Kimlik doğrulama
- `POST /api/auth/login` — kullanıcı + şifre → JWT
- `GET /api/auth/me` — profil, şube, yetkiler

### Aktivite / Görev
- `GET/POST/PUT /api/aktivite`
- `GET/POST/PUT /api/gorev`
- `GET /api/cari`, `GET /api/potansiyel` — arama

### Rota
- `GET /api/rota/plan/{id}` — duraklar, GPS, plan saatleri
- `GET /api/rota/benim` — bugünkü onaylı rotalar

### Bildirim
- Push token kaydı (FCM / APNs)
- Görev atama bildirimi

### Teknik
- Mevcut UniGUI + SQL Server üzerine **ayrı HTTP servis** (Horse, DMVC, veya .NET minimal API)
- OpenAPI/Swagger dokümantasyonu

---

## 4. Flutter mobil uygulama

### Platform
- **Android:** öncelikli (saha ekibi)
- **iOS:** Flutter ile mümkün; App Store, push, konum izinleri ayrı iş paketi

### MVP ekranlar
1. Giriş
2. Bugünküm (görev + rota listesi)
3. Aktivite hızlı kayıt (cari, konu, not)
4. Görev detay + tamamla
5. Rota haritası (Google Maps / url_launcher)
6. Takvim sync (ICS veya API)

### Offline (v2)
- SQLite cache, senkron kuyruğu

---

## 5. YZ destekli sesli giriş

### Senaryo
Kullanıcı konuşur: *"Bugün ABC Ltd'yi aradım, fiyat görüştük, yarın tekrar arayacağım"*  
Sistem alanları doldurur: cari, tip=CALL, konu, açıklama, takip tarihi.

### Bileşenler
| Bileşen | Seçenek |
|---------|---------|
| STT | Whisper API, Azure Speech, Google Speech |
| Alan eşleme | LLM (JSON schema: konu, açıklama, tip, cari_adı) |
| Onay UX | Kullanıcıya özet göster → düzelt → kaydet |

### Modlar
- **Serbest konuşma:** tek paragraf → çoklu alan çıkarımı
- **Sihirbaz:** "Konu nedir?" → "Cari hangisi?" adım adım

### Bağımlılıklar
- Mobil uygulama veya web mikrofon
- Türkçe prompt ve NER kalitesi
- KVKK: ses kaydı saklama politikası

---

## 6. Android Auto

- Doğrudan web CRM'den Auto entegrasyonu yok
- **Google Maps navigasyon** (Faz 2) Auto'ya köprü sağlar
- Tam Auto deneyimi için native Android + Android Auto Media/Navigation SDK gerekir (uzun vadeli)

---

## 7. Önerilen sıra

1. REST API + auth (4–6 hafta)
2. Flutter MVP: liste + aktivite + rota link (6–8 hafta)
3. Push bildirim (2 hafta)
4. Sesli giriş POC (2–3 hafta)
5. iOS mağaza + TestFlight (paralel)

---

## 8. İlgili dosyalar

- [CrmRotaPlan.md](../help/crm/CrmRotaPlan.md) — rota eğitim dokümantasyonu
- [CRM_Kullanici_Egitimi.pdf](../training/CRM_Kullanici_Egitimi.pdf) — genel kullanıcı eğitimi
