# Kayıp Eşya Bulma Sistemi

MBP 203 Veri Tabanı · Dönem Sonu Projesi · İzmir Ekonomi Üniversitesi

Kaybolan ve bulunan eşyaların kaydedildiği, birbiriyle eşleştirildiği ve sahibine teslim edildiği bir MySQL veri tabanı uygulaması. Arayüz PHP ile yazılmıştır ve veri tabanına yalnızca stored procedure çağırarak erişir.

## İçindekiler

1. [Ekip üyeleri ve seçilen senaryo](#1-ekip-üyeleri-ve-seçilen-senaryo)
2. [Senaryonun kısa tanımı](#2-senaryonun-kısa-tanımı)
3. [ER diyagramı](#3-er-diyagramı)
4. [Normalizasyon](#4-normalizasyon)
5. [Tablolar ve ilişkiler](#5-tablolar-ve-ilişkiler)
6. [Stored procedure'ler](#6-stored-procedureler)
7. [Trigger'lar](#7-triggerlar)
8. [View'lar](#8-viewlar)
9. [Index'ler](#9-indexler)
10. [Veri tabanı kullanıcısı ve yetkiler](#10-veri-tabanı-kullanıcısı-ve-yetkiler)
11. [Kurulum](#11-kurulum)
12. [Arayüz](#12-arayüz)
13. [Ekran görüntüleri](#13-ekran-görüntüleri)
14. [Yapay zekâ kullanımı](#14-yapay-zekâ-kullanımı)
15. [Klasör yapısı](#15-klasör-yapısı)

---

## 1. Ekip üyeleri ve seçilen senaryo

| Ad Soyad | Öğrenci numarası |
|---|---|
| Melih Babur | 20222425005 |
| Efe Özdemir | 20242425067 |
| Deniz Berkay Çetin | 20242425070 |

**Seçilen senaryo:** Kayıp Eşya Bulma Sistemi

## 2. Senaryonun kısa tanımı

Kampüste bir eşyasını kaybeden kişi sisteme kayıp ilanı verir. Bir eşya bulan kişi de bulduğu eşyayı sisteme bildirir.

- Sistem aynı kategoride olan, kayıp tarihinden sonra bulunmuş ve rengi uyan eşyaları **olası eşleşme** olarak listeler.
- İlan sahibi, bulunan bir eşyanın kendisine ait olabileceğini düşünürse **eşleşme talebi** oluşturur. Bir ilan birden fazla eşya için, bir eşya da birden fazla ilan için talep alabilir.
- Eşya sahibine verildiğinde **teslim kaydı** oluşturulur ve iki kaydın durumu trigger ile otomatik olarak güncellenir.

| Kayıt | Durumlar |
|---|---|
| Kayıp ilanı | `Aranıyor` → `Bulundu` ya da `İptal` |
| Bulunan eşya | `Beklemede` → `Teslim Edildi` |
| Eşleşme talebi | `Bekliyor` → `Onaylandı` ya da `Reddedildi` |

Kayıp ilanlarındaki durum değişiklikleri ve silmeler `islem_loglari` tablosuna yazılır.

## 3. ER diyagramı

Diyagram app.diagrams.net (draw.io) ile hazırlanmıştır. Kaynak dosya: [`docs/er-diyagrami.drawio`](docs/er-diyagrami.drawio)

![ER diyagramı](docs/er-diyagrami.png)

| İlişki | Tür | Açıklama |
|---|---|---|
| kullanicilar – kayip_esyalar | 1:N | Bir kullanıcı birden fazla kayıp ilanı verebilir |
| kullanicilar – bulunan_esyalar | 1:N | Bir kullanıcı birden fazla eşya bulabilir |
| kategoriler – kayip_esyalar / bulunan_esyalar | 1:N | Bir kategoride birden fazla eşya olabilir |
| konumlar – kayip_esyalar / bulunan_esyalar | 1:N | Bir konumda birden fazla eşya kaybolabilir ya da bulunabilir |
| kayip_esyalar – bulunan_esyalar | **M:N** | Ara tablo `eslesme_talepleri`: bir ilan birden fazla eşya için, bir eşya birden fazla ilan için talep alabilir |
| kayip_esyalar – teslimler | 1:1 | Bir ilan en fazla bir kez teslim edilir (`kayip_id` UNIQUE) |
| bulunan_esyalar – teslimler | 1:1 | Bir eşya en fazla bir kez teslim edilir (`bulunan_id` UNIQUE) |

`islem_loglari` tablosunun yabancı anahtarı yoktur, çünkü silinen ilanların kaydı da burada saklanır. Kayıtları trigger'lar ekler.

## 4. Normalizasyon

Normalizasyon adımları kayıp ilanları üzerinden gösterilmiştir.

### Başlangıç (normalize edilmemiş)

İlk tasarımda bütün bilgiler tek bir tabloda tutulsaydı, bir kişinin kaybettiği eşyalar tek bir hücrede yazılırdı:

| eposta | ad_soyad | telefon | esyalar | kategori | konum | tarih |
|---|---|---|---|---|---|---|
| ayse@example.com | Ayşe Yılmaz | 0500 000 00 01 | Telefon, Öğrenci kartı | Elektronik, Kimlik / Kart | Kütüphane, Yemekhane | 01.12.2026, 20.11.2026 |

**Sorunlar:** Bir hücrede birden fazla değer var. Ad ve soyad aynı sütunda. Tek bir eşyayı aramak ya da silmek zor.

### 1NF (birinci normal form)

Her hücrede tek bir değer olmalı ve tekrar eden gruplar olmamalı. Her eşya ayrı satıra yazılır, ad ve soyad ayrılır. Birincil anahtar **(eposta, esya_no)** olur.

| eposta | esya_no | ad | soyad | telefon | esya_adi | kategori_adi | konum_adi | kayip_tarihi |
|---|---|---|---|---|---|---|---|---|
| ayse@example.com | 1 | Ayşe | Yılmaz | 0500 000 00 01 | Telefon | Elektronik | Kütüphane | 2026-12-01 |
| ayse@example.com | 2 | Ayşe | Yılmaz | 0500 000 00 01 | Öğrenci kartı | Kimlik / Kart | Yemekhane | 2026-11-20 |

**Kalan sorun:** `ad`, `soyad` ve `telefon` anahtarın tamamına değil, yalnızca `eposta` sütununa bağlı (kısmi bağımlılık). Ayşe'nin telefonu değişirse bütün satırları güncellemek gerekir.

### 2NF (ikinci normal form)

Kısmi bağımlılıklar ayrı tabloya taşınır. Kişi bilgileri `kullanicilar` tablosuna alınır ve her kullanıcıya `kullanici_id` verilir. Her ilana da kendi anahtarı olan `kayip_id` verilir.

**kullanicilar**

| kullanici_id (PK) | ad | soyad | eposta | telefon |
|---|---|---|---|---|
| 1 | Ayşe | Yılmaz | ayse@example.com | 0500 000 00 01 |

**kayip_esyalar**

| kayip_id (PK) | kullanici_id (FK) | esya_adi | kategori_id | kategori_adi | konum_id | konum_adi | kayip_tarihi |
|---|---|---|---|---|---|---|---|
| 1 | 1 | Telefon | 1 | Elektronik | 1 | Kütüphane | 2026-12-01 |
| 10 | 1 | Öğrenci kartı | 5 | Kimlik / Kart | 2 | Yemekhane | 2026-11-20 |

**Kalan sorun:** `kategori_adi`, `kayip_id` sütununa doğrudan değil, `kategori_id` üzerinden bağlı (geçişli bağımlılık). Aynı durum `konum_adi` için de geçerli. Bir kategorinin adı değişirse birçok satırı güncellemek gerekir.

### 3NF (üçüncü normal form)

Geçişli bağımlılıklar ayrı tablolara taşınır. Kategori ve konum adları kendi tablolarına alınır, `kayip_esyalar` tablosunda yalnızca yabancı anahtarlar kalır.

**kategoriler**

| kategori_id (PK) | kategori_adi |
|---|---|
| 1 | Elektronik |
| 5 | Kimlik / Kart |

**konumlar**

| konum_id (PK) | konum_adi |
|---|---|
| 1 | Kütüphane |
| 2 | Yemekhane |

**kayip_esyalar**

| kayip_id (PK) | kullanici_id (FK) | kategori_id (FK) | konum_id (FK) | esya_adi | kayip_tarihi |
|---|---|---|---|---|---|
| 1 | 1 | 1 | 1 | Telefon | 2026-12-01 |
| 10 | 1 | 5 | 2 | Öğrenci kartı | 2026-11-20 |

Artık her anahtar olmayan sütun yalnızca kendi tablosunun birincil anahtarına bağlıdır. `bulunan_esyalar` tablosu da aynı yöntemle ayrılmıştır. Kayıp ve bulunan eşyalar arasındaki çoka çok ilişki `eslesme_talepleri` ara tablosuyla, teslim bilgileri ise `teslimler` tablosuyla tutulur. Böylece veri tabanının tamamı 3NF düzeyindedir.

## 5. Tablolar ve ilişkiler

Toplam **8 tablo** vardır. Dosya: [`database/01_schema.sql`](database/01_schema.sql)

| Tablo | Açıklama | Örnek kayıt |
|---|---|---|
| `kullanicilar` | Sistemi kullanan kişiler | 10 |
| `kategoriler` | Eşya kategorileri | 10 |
| `konumlar` | Kampüsteki yerler | 10 |
| `kayip_esyalar` | Kayıp ilanları | 14 |
| `bulunan_esyalar` | Bulunan eşya bildirimleri | 14 |
| `eslesme_talepleri` | Kayıp ilanı ile bulunan eşya arasındaki talepler (M:N ara tablo) | 15 |
| `teslimler` | Sahibine teslim edilen eşyalar | 10 |
| `islem_loglari` | Trigger'ların tuttuğu işlem kayıtları | 10 |

### Yabancı anahtar kuralları

| İlişki | ON DELETE | Neden |
|---|---|---|
| Kayıp eşya → kullanıcı | CASCADE | Kullanıcı silinince ilanları da silinir |
| Bulunan eşya → kullanıcı | RESTRICT | Eşya bildiren kullanıcı silinemez |
| Kayıp / bulunan eşya → kategori | RESTRICT | Kullanılan kategori doğrudan silinemez |
| Kayıp / bulunan eşya → konum | SET NULL | Konum silinse de eşya kaydı kalır |
| Eşleşme talebi → kayıp / bulunan eşya | CASCADE | İlan ya da eşya silinince ona ait talepler de silinir |
| Teslim → kayıp / bulunan eşya | RESTRICT | Teslim edilmiş eşyanın kaydı silinemez |

Bütün yabancı anahtarlarda `ON UPDATE CASCADE` kullanılmıştır.

### Kısıtlamalar

- **PRIMARY KEY:** Her tabloda vardır. `eslesme_talepleri` tablosunda bileşik anahtar `(kayip_id, bulunan_id)` kullanılır; böylece aynı talep iki kez oluşturulamaz.
- **NOT NULL:** Zorunlu alanlar (ad, soyad, e-posta, eşya adı, tarihler, durumlar)
- **UNIQUE:** `kullanicilar.eposta`, `kategoriler.kategori_adi`, `konumlar.konum_adi`, `teslimler.kayip_id`, `teslimler.bulunan_id`
- **DEFAULT:** Tarih sütunlarında `CURRENT_TIMESTAMP`; durum sütunlarında `'Aranıyor'`, `'Beklemede'` ve `'Bekliyor'`

## 6. Stored procedure'ler

Toplam **20 procedure** vardır: 11 parametresiz, 9 parametreli. Dosya: [`database/03_procedures.sql`](database/03_procedures.sql)

### Parametresiz

| Procedure | Açıklama | İçerdiği yapı |
|---|---|---|
| `sp_aranan_esyalar()` | Durumu `Aranıyor` olan ilanları kategori, konum ve sahibiyle listeler. | INNER JOIN, LEFT JOIN |
| `sp_olasi_eslesmeler()` | `olasi_eslesmeler` view'ındaki kayıp–bulunan çiftlerini listeler. | View sorgusu |
| `sp_kategori_kayip_sayilari()` | Her kategoride kaç eşyanın kaybolduğunu sayar. | LEFT JOIN, COUNT, GROUP BY |
| `sp_cok_kayip_olan_konumlar()` | En az 2 eşyanın kaybolduğu konumları listeler. | COUNT, GROUP BY, HAVING |
| `sp_teslim_edilenler()` | Teslim edilen eşyaları bulan ve sahibiyle listeler. | View sorgusu |
| `sp_ilani_olmayan_kullanicilar()` | Hiç kayıp ilanı vermemiş kullanıcıları listeler. | Alt sorgu (NOT IN) |
| `sp_kullanicilar()` | Kullanıcıların numarasını ve ad soyadını listeler. | SELECT |
| `sp_kategoriler()` | Kategorileri listeler. | SELECT |
| `sp_konumlar()` | Konumları listeler. | SELECT |
| `sp_bekleyen_bulunan_esyalar()` | Henüz teslim edilmemiş bulunan eşyaları kategorisiyle listeler. | INNER JOIN |
| `sp_talepler()` | Bütün eşleşme taleplerini ilan, eşya ve talep edenle listeler. | INNER JOIN |

### Parametreli

| Procedure | Parametreler | Açıklama | İçerdiği yapı |
|---|---|---|---|
| `sp_bulunan_esya_ara` | `p_kelime` | Eşya adında ya da açıklamasında kelimeyi arar. | LIKE |
| `sp_kayip_esya_ekle` | `p_kullanici_id`, `p_kategori_id`, `p_konum_id`, `p_esya_adi`, `p_renk`, `p_aciklama`, `p_kayip_tarihi` | Yeni kayıp ilanı ekler ve ilan numarasını döndürür. | INSERT |
| `sp_bulunan_esya_ekle` | `p_kullanici_id`, `p_kategori_id`, `p_konum_id`, `p_esya_adi`, `p_renk`, `p_aciklama`, `p_bulunma_tarihi` | Yeni bulunan eşya ekler ve kayıt numarasını döndürür. | INSERT |
| `sp_kayip_ilan_iptal` | `p_kayip_id` | Aranan bir ilanın durumunu `İptal` yapar. | UPDATE |
| `sp_kayip_esya_sil` | `p_kayip_id` | Kayıp ilanını siler. | DELETE |
| `sp_kategori_sil` | `p_kategori_id`, `p_yeni_kategori_id` | Kategorideki eşyaları yeni kategoriye taşır, sonra eski kategoriyi siler; hata olursa her şeyi geri alır. | START TRANSACTION, COMMIT, ROLLBACK |
| `sp_esya_teslim_et` | `p_kayip_id`, `p_bulunan_id`, `p_notlar` | Bugünün tarihiyle teslim kaydı oluşturur. | INSERT |
| `sp_talep_olustur` | `p_kayip_id`, `p_bulunan_id`, `p_aciklama` | Yeni eşleşme talebi oluşturur. | INSERT |
| `sp_talep_durum_guncelle` | `p_kayip_id`, `p_bulunan_id`, `p_durum` | Bekleyen bir talebi onaylar ya da reddeder. | UPDATE |

Çağrı örnekleri: [`docs/ornek_sorgular.sql`](docs/ornek_sorgular.sql)

## 7. Trigger'lar

Toplam **9 trigger** vardır. Dosya: [`database/04_triggers.sql`](database/04_triggers.sql)

| Trigger | Tablo | Zaman / Olay | Görev |
|---|---|---|---|
| `kullanici_ekleme_oncesi` | `kullanicilar` | BEFORE INSERT | E-postanın baştaki ve sondaki boşluklarını siler, biçimini doğrular |
| `kayip_ekleme_oncesi` | `kayip_esyalar` | BEFORE INSERT | Gelecek tarihli kayıp ilanını engeller |
| `bulunan_ekleme_oncesi` | `bulunan_esyalar` | BEFORE INSERT | Gelecek tarihli bulunan eşyayı engeller |
| `teslim_oncesi` | `teslimler` | BEFORE INSERT | Kategori, durum ve tarih uyumunu denetler |
| `talep_ekleme_oncesi` | `eslesme_talepleri` | BEFORE INSERT | İki eşyanın aynı kategoride ve hâlâ açık olduğunu denetler |
| `teslim_sonrasi` | `teslimler` | AFTER INSERT | Kayıp ilanını `Bulundu`, bulunan eşyayı `Teslim Edildi` yapar |
| `teslim_silme_sonrasi` | `teslimler` | AFTER DELETE | Teslim silinince iki kaydın durumunu geri alır |
| `kayip_guncelleme_sonrasi` | `kayip_esyalar` | AFTER UPDATE | Durum değişikliğini `islem_loglari` tablosuna yazar |
| `kayip_silme_sonrasi` | `kayip_esyalar` | AFTER DELETE | Silinen ilanı `islem_loglari` tablosuna yazar |

Trigger'lardaki hata mesajları `SIGNAL SQLSTATE '45000'` ile gönderilir ve arayüzde kullanıcıya gösterilir.

Örnek veriler (`02_data.sql`) trigger'lardan önce yüklendiği için, teslim edilmiş eşyaların durumları ve log kayıtları örnek veride elle girilmiştir.

## 8. View'lar

Dosya: [`database/05_views_indexes.sql`](database/05_views_indexes.sql)

| View | Açıklama |
|---|---|
| `olasi_eslesmeler` | Aynı kategoride olan, kayıp tarihinden sonra bulunmuş, rengi uyan (ya da rengi girilmemiş) ve hâlâ açık olan kayıp–bulunan eşya çiftleri |
| `teslim_edilen_esyalar` | Teslim edilen eşyalar, teslim tarihi, bulan kişi ve eşya sahibi |

## 9. Index'ler

- **`idx_kayip_durum_tarih` (`durum`, `kayip_tarihi`)**: `sp_aranan_esyalar` ilanları duruma göre süzüp kayıp tarihine göre sıralar. Süzülen sütun önce, sıralanan sütun sonra gelir.
- **`idx_bulunan_kategori_durum_tarih` (`kategori_id`, `durum`, `bulunma_tarihi`)**: `olasi_eslesmeler` view'ı aynı kategorideki, beklemede olan ve kayıptan sonra bulunmuş eşyaları arar. Eşitlikle aranan sütunlar önce, aralıkla aranan tarih en sonda yer alır.

## 10. Veri tabanı kullanıcısı ve yetkiler

Dosya: [`database/06_users.sql`](database/06_users.sql)

`kayip_esya_kullanici`@`localhost` arayüzün kullandığı sınırlı yetkili kullanıcıdır:

- `olasi_eslesmeler` ve `teslim_edilen_esyalar` view'larını okuyabilir (`SELECT`).
- Arayüzün kullandığı 14 procedure'ü çalıştırabilir (`EXECUTE`).
- Tablolara doğrudan erişemez; kategori silme ve ilan silme procedure'lerini çalıştıramaz.

Dosyadaki parola (`Odev1234!`) yalnızca ödev ortamı içindir.

## 11. Kurulum

**Gerekenler:** MAMP (Windows) ve phpMyAdmin

1. MAMP'ı açın ve **Start Servers** ile Apache ve MySQL'i başlatın.
2. phpMyAdmin'i açın (MAMP başlangıç sayfası → **Tools → phpMyAdmin**).
3. **İçe Aktar** bölümünden `database` klasöründeki dosyaları **sırasıyla** çalıştırın:

   | Sıra | Dosya | İçerik |
   |---|---|---|
   | 1 | `01_schema.sql` | Veri tabanı ve tablolar |
   | 2 | `02_data.sql` | Örnek veriler |
   | 3 | `03_procedures.sql` | Stored procedure'ler |
   | 4 | `04_triggers.sql` | Trigger'lar |
   | 5 | `05_views_indexes.sql` | View'lar ve index'ler |
   | 6 | `06_users.sql` | Kullanıcı ve yetkiler |

   `01_schema.sql`, `kayip_esya_db` veri tabanını kendisi oluşturur. Bu veri tabanı daha önce oluşturulduysa önce silinmelidir.

4. `app` klasörünü `C:\MAMP\htdocs` içine kopyalayın.
5. Tarayıcıda `http://localhost/app/` adresini açın.

**Bağlantı ayarı:** `app/baglanti.php` dosyasındaki `$port` değeri MAMP'ın MySQL portudur (Windows'ta `3306`). MAMP ayarlarında farklı bir port seçildiyse bu değer de değiştirilmelidir.

**Yedekten kurulum:** `database/backup.sql` veri tabanının tam yedeğidir. Yedek veri tabanı kullanıcısını içermez; yedekten kurulduktan sonra `06_users.sql` ayrıca çalıştırılmalıdır.

## 12. Arayüz

PHP + PDO ile yazılmış web arayüzüdür. Arayüz veri tabanına doğrudan SQL göndermez; bütün işlemler `CALL` ile stored procedure çağırarak yapılır ve bağlantı sınırlı yetkili `kayip_esya_kullanici` ile kurulur.

| Sayfa | Ne yapar | Çağırdığı procedure'ler |
|---|---|---|
| `index.php` | Olası eşleşmeleri ve aranan eşyaları listeler; eşyayı teslim eder, ilanı iptal eder | `sp_olasi_eslesmeler`, `sp_aranan_esyalar`, `sp_esya_teslim_et`, `sp_kayip_ilan_iptal` |
| `kayip_ekle.php` | Kayıp ilanı ekler | `sp_kayip_esya_ekle`, `sp_kullanicilar`, `sp_kategoriler`, `sp_konumlar` |
| `bulunan_ekle.php` | Bulunan eşya ekler | `sp_bulunan_esya_ekle`, `sp_kullanicilar`, `sp_kategoriler`, `sp_konumlar` |
| `bulunanlar.php` | Bulunan eşyalarda kelimeyle arama yapar | `sp_bulunan_esya_ara` |
| `talepler.php` | Eşleşme talebi oluşturur, talepleri listeler, onaylar ya da reddeder | `sp_talep_olustur`, `sp_talepler`, `sp_talep_durum_guncelle`, `sp_aranan_esyalar`, `sp_bekleyen_bulunan_esyalar` |

Arayüz toplam **14 procedure** kullanır. Parametreli ekleme işlemleri `sp_kayip_esya_ekle`, `sp_bulunan_esya_ekle`, `sp_esya_teslim_et` ve `sp_talep_olustur`; parametreli güncelleme işlemleri ise `sp_kayip_ilan_iptal` ve `sp_talep_durum_guncelle` procedure'leridir.

Trigger'ların gönderdiği hata mesajları (örneğin *"Kayıp tarihi gelecekte olamaz"*) ekranda kullanıcıya gösterilir.

| Dosya | Görevi |
|---|---|
| `baglanti.php` | Veri tabanı bağlantısı ve ortak fonksiyonlar |
| `menu.php` | Bütün sayfalardaki üst menü |
| `stil.css` | Sayfa tasarımı |

## 13. Ekran görüntüleri

Ekran görüntüleri [`docs/ekran-goruntuleri`](docs/ekran-goruntuleri) klasöründedir.

| Ana sayfa | Kayıp ilanı ekleme |
|---|---|
| ![Ana sayfa](docs/ekran-goruntuleri/ana-sayfa.png) | ![Kayıp ilanı ekleme](docs/ekran-goruntuleri/kayip-ekle.png) |

| Bulunan eşya ekleme | Arama |
|---|---|
| ![Bulunan eşya ekleme](docs/ekran-goruntuleri/bulunan-ekle.png) | ![Arama](docs/ekran-goruntuleri/arama.png) |

| Eşleşme talepleri (form) | Eşleşme talepleri (liste) |
|---|---|
| ![Eşleşme talepleri form](docs/ekran-goruntuleri/esya-talep1.png) | ![Eşleşme talepleri liste](docs/ekran-goruntuleri/esya-talep2.png) |

## 14. Yapay zekâ kullanımı

| Arayüz | PHP sayfaları ve CSS tasarımı |

## 15. Klasör yapısı

```
kayip-esya/
├── README.md
├── docs/
│   ├── er-diyagrami.drawio
│   ├── er-diyagrami.png
│   ├── ornek_sorgular.sql
│   └── ekran-goruntuleri/
├── database/
│   ├── 01_schema.sql
│   ├── 02_data.sql
│   ├── 03_procedures.sql
│   ├── 04_triggers.sql
│   ├── 05_views_indexes.sql
│   ├── 06_users.sql
│   └── backup.sql
└── app/
    ├── index.php
    ├── kayip_ekle.php
    ├── bulunan_ekle.php
    ├── bulunanlar.php
    ├── talepler.php
    ├── baglanti.php
    ├── menu.php
    └── stil.css
```
