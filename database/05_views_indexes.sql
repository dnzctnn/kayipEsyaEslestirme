SET NAMES utf8mb4;
USE kayip_esya_db;

CREATE VIEW olasi_eslesmeler AS
SELECT
  k.kayip_id,
  b.bulunan_id,
  k.esya_adi   AS kayip_esya,
  b.esya_adi   AS bulunan_esya,
  kt.kategori_adi,
  k.renk       AS kayip_renk,
  b.renk       AS bulunan_renk,
  kk.konum_adi AS kaybolan_yer,
  bk.konum_adi AS bulunan_yer,
  CONCAT(u.ad, ' ', u.soyad) AS esya_sahibi,
  u.telefon    AS sahip_telefon
FROM kayip_esyalar k
JOIN bulunan_esyalar b ON b.kategori_id = k.kategori_id
                      AND b.bulunma_tarihi >= k.kayip_tarihi
                      AND (b.renk = k.renk OR b.renk IS NULL OR k.renk IS NULL)
JOIN kategoriler kt  ON kt.kategori_id = k.kategori_id
LEFT JOIN konumlar kk ON kk.konum_id = k.konum_id
LEFT JOIN konumlar bk ON bk.konum_id = b.konum_id
JOIN kullanicilar u  ON u.kullanici_id = k.kullanici_id
WHERE k.durum = 'Aranıyor' AND b.durum = 'Beklemede';

CREATE VIEW teslim_edilen_esyalar AS
SELECT
  t.teslim_id,
  t.teslim_tarihi,
  k.esya_adi,
  CONCAT(bu.ad, ' ', bu.soyad) AS bulan,
  CONCAT(ku.ad, ' ', ku.soyad) AS sahibi
FROM teslimler t
JOIN kayip_esyalar k   ON k.kayip_id = t.kayip_id
JOIN bulunan_esyalar b ON b.bulunan_id = t.bulunan_id
JOIN kullanicilar ku   ON ku.kullanici_id = k.kullanici_id
JOIN kullanicilar bu   ON bu.kullanici_id = b.kullanici_id;

CREATE INDEX idx_kayip_durum_tarih ON kayip_esyalar (durum, kayip_tarihi);
CREATE INDEX idx_bulunan_kategori_durum_tarih ON bulunan_esyalar (kategori_id, durum, bulunma_tarihi);
