# Yücel Sipariş & CRM — Proje Özeti 2026

**Tarih:** 16.07.2026  
**Uygulama:** `Siparis` (Delphi / UniGUI)  
**Veritabanı:** SQL Server (`ASYA_ENTEGRE`)  
**CRM şema hedefi:** `CRM_SCHEMA_TARGET_VERSION = 43`

Bu belge, ürünün ne yaptığını, hangi parçaların nerede yaşadığını ve 2026 yol haritasını tek yerden okumak için yazılmıştır. Ekran eğitimi için `docs/help/crm/` kaynak; canlıda `help/html/crm/` kullanılır.

---

## 1. Ürün nedir?

Yücel Sipariş, Netsis ile entegre çalışan **web sipariş** uygulamasına ek olarak, saha ve satış süreçlerini kapsayan bir **CRM modülü** içerir:

| Alan | Özet |
|------|------|
| Sipariş | Teklif / sipariş başlık-satır, stok, cari risk, yükleme talebi, PDF |
| CRM | Aktivite, görev, potansiyel, teklif bağlantısı, rota planı, takvim, raporlar |
| Yönetim | Kullanıcı / grup, parametreler, CRM mail, GPS şablonları, yardım |

Tek exe: `Siparis.dpr` → VCL UniGUI sunucusu (ISAPI’ye çevrilebilir).

---

## 2. Teknoloji yığını

| Katman | Teknoloji |
|--------|-----------|
| UI | UniGUI (Ext JS tabanlı), formlar `.pas` / `.dfm` |
| Backend | Delphi, UniDAC / SQL Server |
| Harita / km | Google Maps / Directions (yapılandırılmış API anahtarı) |
| Grafik | Chart.js (`files/js/chart.umd.min.js`, CDN yedekli loader) |
| Mail | SMTP (SSL / sync), `CRM_MAIL_LOG` |
| Şema | Uygulama açılışında `CrmSchemaU` migrasyonları + `SQL/CRM/*.sql` yedek senaryolar |
| Yardım | Markdown → `tools/help-build.ps1` → `help/html/crm/` |

---

## 3. CRM yetenek haritası

### Operasyon

- **Aktivite** — CALL / MEETING / EMAIL / TASK / NOTE / OTHER; cari veya potansiyel
- **Görev** — atama, öncelik, bitiş, tamamla; atama maili
- **Potansiyel müşteri** — liste / kart; rota durağı kaynağı
- **Teklif** — CRM teklif listesi ve Netsis sipariş bağlantısı
- **Rota planı** — durak (cari/potansiyel/bölge), GPS sıralama, yol km, zaman planı, onay kuyruğu, görev üretimi, harita / Google Maps
- **Takvim** — görev/aktivite; personel filtresi (Admin = tümü, üst yönetici = kendisi + bağlılar)
- **İptal** — sipariş/teklif silmede neden + cascade; aktivite `IPTAL`; `CRM_IPTAL_LOG`

### Yönetici / rapor

- **Günlük özet** — KPI kartları, plasiyer tablosu, 3 grafik (görev durumu, rota ziyaret, plasiyer %)
- **Günlük özet mail** — HTML tablo + dashboard linki (test: ay başı–bugün; 18:00: sadece bugün)
- **Personel performans**, aktivite / kontrol raporları, rota km raporu
- **Üst yönetici** — `Kullanici.UST_YONETICI_ID` (takvim hiyerarşisi; rota onayı hâlâ **Admin**)

### Parametre / entegrasyon

- CRM mail açık-kapalı, SMTP, özet alıcıları, `CRM_APP_BASE_URL`
- Rota: `ROTA_ONAY_EPOSTA`, `ROTA_ONAYDA_GOREV_OTO`, şube GPS
- Soru seti, bağlantı durumları, Netsis cari şablon

---

## 4. Kritik iş akışları (özet)

### Rota

1. Satış: taslak + durak + personel → (önerilir) zaman planı → **Onaya gönder** → `ONAY_BEKLIYOR` + mail  
2. Admin: liste filtresi → **ONAYLI** + Kaydet → görev (parametre: kapalı / sor / otomatik)  
3. Detay: [CrmRotaPlan.md](help/crm/CrmRotaPlan.md), [CrmRotaListesi.md](help/crm/CrmRotaListesi.md)

### Sipariş / teklif iptali → CRM

- Silme SweetAlert callback ile senkron; `CrmSiparisBaslikSil`  
- Bağlı CRM kayıtları cascade; neden aktiviteye yazılır; `CRM_IPTAL_LOG` (şema v42)

### Günlük özet mail

- Parametrelerde alıcı + aktif bayrak; gönderim logu  
- Grafik eki yok (karar: HTML tablo + uygulamaya link)

---

## 5. Veri modeli (CRM — yüksek seviye)

Migrasyon geçmişi: `dbo.CRM_SCHEMA_GECMIS`. Önemli tablolar:

| Tablo / kolon | Rol |
|---------------|-----|
| `CRM_AKTIVITE`, `CRM_GOREV` | Temel CRM |
| `CRM_POTANSIYEL_*` | Potansiyel |
| `CRM_TEKLIF_*` | Teklif |
| `CRM_ROTA_PLAN`, `CRM_ROTA_PLAN_DURAK`, personel/atama | Rota |
| `CRM_IPTAL_LOG` | İptal denetim (v42) |
| `Kullanici.UST_YONETICI_ID` | Hiyerarşi (v43) |
| `PARAMETRE` CRM_* / ROTA_* kolonları | Davranış anahtarları |
| `CRM_MAIL_LOG` | Mail izi |

SQL senaryoları: `SQL/CRM/` (manuel / yedek). Canlıda birincil yol: uygulama açılış migrasyonu.

---

## 6. Depo düzeni (nerede ne var?)

| Yol | İçerik |
|-----|--------|
| `*.pas` / `*.dfm` | Ekranlar ve birimler (`Crm*`, `Siparis*`, `Parametre*`) |
| `CrmSchemaU.pas` | CRM şema sürüm motoru |
| `SQL/CRM/` | Migrasyon SQL referansları |
| `docs/help/crm/` | Kullanıcı yardım kaynağı (Markdown) |
| `help/html/crm/` | Uygulama içi HTML yardım |
| `docs/planning/` | Checkpoint, mobil charter |
| `files/js/chart.umd.min.js` | Yerel Chart.js (deploy’da exe yanında `files/`) |
| `tools/help-build.ps1` | Yardım HTML üretimi |

---

## 7. Operasyon / deploy notları

1. Yeni sürüm sonrası: exe + `files/js/chart.umd.min.js` + güncel `help/html/crm/`  
2. İlk açılışta şema otomatik **v43**’e yükselir (yetkili DB hesabı gerekir)  
3. Google Maps / Directions anahtarı ve SMTP parametreleri şubeye göre  
4. CRM özet maili için `CRM_APP_BASE_URL` ve alıcı listesi  
5. Yardım değişince: `docs/help/crm/*.md` → `help-build.ps1` → HTML’i publish  

---

## 8. 2026 yol haritası (öncelik sırası)

| Öncelik | Kapsam | Durum (16.07.2026) |
|---------|--------|---------------------|
| **P1** | Günlük özet grafikleri, HTML mail, harita renkleri, buton 8px | Tamamlandı |
| **P2** | İptal nedeni + cascade + `CRM_IPTAL_LOG` | Tamamlandı |
| **P3** | Üst yönetici, takvim personel, grafikler/mail cilası | Kodlandı (kısa test önerilir) |
| **P4** | Rota kullanıcı dokümanı; bu proje özeti | Tamamlandı |
| **P5** | Mobil: REST API + Flutter (+ ileride sesli YZ) | Plan — [CRM_Mobil_YZ_Charter.md](planning/CRM_Mobil_YZ_Charter.md) |

Çalışma kontrol noktası: [CHECKPOINT_2026_07_15.md](planning/CHECKPOINT_2026_07_15.md).

---

## 9. Bilinçli ürün kararları

| Konu | Karar |
|------|-------|
| Yönetici özet maili | HTML tablo + link; gömülü grafik yok |
| Rota onayı | Yalnızca **Admin** grubu (üst yönetici değil) |
| Takvime ICS (rota) | Arayüzde **gizli** |
| Chart.js | Önce yerel dosya; loader CDN yedekli |
| Şema | Uygulama migrasyonu; `SQL/CRM` referans |

---

## 10. İlgili dokümanlar

- Yardım indeksi: `docs/help/crm/` (ekran başına bir `.md`)  
- Harici mirror süreci: [EXTERNAL_MIRROR.md](help/EXTERNAL_MIRROR.md)  
- Deploy yardım: [DEPLOY.md](help/DEPLOY.md)  
- Mobil / YZ charter: [CRM_Mobil_YZ_Charter.md](planning/CRM_Mobil_YZ_Charter.md)

---

*Bu özet ürün durumu için canlı dokümandır. Anlamlı sürüm veya mimari değişiklikten sonra tarih ve tablolar güncellenmelidir.*
