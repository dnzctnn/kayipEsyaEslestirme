SET NAMES utf8mb4;
USE kayip_esya_db;

DELIMITER //

CREATE PROCEDURE sp_aranan_esyalar()
BEGIN
  SELECT k.kayip_id, k.esya_adi, k.renk, kt.kategori_adi, kn.konum_adi,
         k.kayip_tarihi, CONCAT(u.ad, ' ', u.soyad) AS sahibi
  FROM kayip_esyalar k
  INNER JOIN kullanicilar u ON u.kullanici_id = k.kullanici_id
  INNER JOIN kategoriler kt ON kt.kategori_id = k.kategori_id
  LEFT JOIN konumlar kn     ON kn.konum_id = k.konum_id
  WHERE k.durum = 'Aranıyor'
  ORDER BY k.kayip_tarihi;
END//

CREATE PROCEDURE sp_olasi_eslesmeler()
BEGIN
  SELECT * FROM olasi_eslesmeler;
END//

CREATE PROCEDURE sp_kategori_kayip_sayilari()
BEGIN
  SELECT kt.kategori_adi, COUNT(k.kayip_id) AS kayip_sayisi
  FROM kategoriler kt
  LEFT JOIN kayip_esyalar k ON k.kategori_id = kt.kategori_id
  GROUP BY kt.kategori_id, kt.kategori_adi
  ORDER BY kayip_sayisi DESC, kt.kategori_adi;
END//

CREATE PROCEDURE sp_cok_kayip_olan_konumlar()
BEGIN
  SELECT kn.konum_adi, COUNT(*) AS kayip_sayisi
  FROM konumlar kn
  INNER JOIN kayip_esyalar k ON k.konum_id = kn.konum_id
  GROUP BY kn.konum_id, kn.konum_adi
  HAVING COUNT(*) >= 2
  ORDER BY kayip_sayisi DESC, kn.konum_adi;
END//

CREATE PROCEDURE sp_teslim_edilenler()
BEGIN
  SELECT * FROM teslim_edilen_esyalar ORDER BY teslim_tarihi;
END//

CREATE PROCEDURE sp_ilani_olmayan_kullanicilar()
BEGIN
  SELECT kullanici_id, ad, soyad, eposta
  FROM kullanicilar
  WHERE kullanici_id NOT IN (SELECT kullanici_id FROM kayip_esyalar);
END//

CREATE PROCEDURE sp_bulunan_esya_ara(IN p_kelime VARCHAR(100))
BEGIN
  SELECT bulunan_id, esya_adi, renk, aciklama, bulunma_tarihi, durum
  FROM bulunan_esyalar
  WHERE esya_adi LIKE CONCAT('%', p_kelime, '%')
     OR aciklama LIKE CONCAT('%', p_kelime, '%');
END//

CREATE PROCEDURE sp_kayip_esya_ekle(
  IN p_kullanici_id INT,
  IN p_kategori_id  INT,
  IN p_konum_id     INT,
  IN p_esya_adi     VARCHAR(100),
  IN p_renk         VARCHAR(30),
  IN p_aciklama     TEXT,
  IN p_kayip_tarihi DATE
)
BEGIN
  INSERT INTO kayip_esyalar
    (kullanici_id, kategori_id, konum_id, esya_adi, renk, aciklama, kayip_tarihi)
  VALUES
    (p_kullanici_id, p_kategori_id, p_konum_id, p_esya_adi, p_renk, p_aciklama, p_kayip_tarihi);
  SELECT LAST_INSERT_ID() AS yeni_kayip_id;
END//

CREATE PROCEDURE sp_kullanicilar()
BEGIN
  SELECT kullanici_id, CONCAT(ad, ' ', soyad) AS ad_soyad FROM kullanicilar ORDER BY ad, soyad;
END//

CREATE PROCEDURE sp_kategoriler()
BEGIN
  SELECT kategori_id, kategori_adi FROM kategoriler ORDER BY kategori_adi;
END//

CREATE PROCEDURE sp_konumlar()
BEGIN
  SELECT konum_id, konum_adi FROM konumlar ORDER BY konum_adi;
END//

CREATE PROCEDURE sp_bulunan_esya_ekle(
  IN p_kullanici_id   INT,
  IN p_kategori_id    INT,
  IN p_konum_id       INT,
  IN p_esya_adi       VARCHAR(100),
  IN p_renk           VARCHAR(30),
  IN p_aciklama       TEXT,
  IN p_bulunma_tarihi DATE
)
BEGIN
  INSERT INTO bulunan_esyalar
    (kullanici_id, kategori_id, konum_id, esya_adi, renk, aciklama, bulunma_tarihi)
  VALUES
    (p_kullanici_id, p_kategori_id, p_konum_id, p_esya_adi, p_renk, p_aciklama, p_bulunma_tarihi);
  SELECT LAST_INSERT_ID() AS yeni_bulunan_id;
END//

CREATE PROCEDURE sp_kayip_ilan_iptal(IN p_kayip_id INT)
BEGIN
  UPDATE kayip_esyalar
  SET durum = 'İptal'
  WHERE kayip_id = p_kayip_id AND durum = 'Aranıyor';
END//

CREATE PROCEDURE sp_kayip_esya_sil(IN p_kayip_id INT)
BEGIN
  DELETE FROM kayip_esyalar WHERE kayip_id = p_kayip_id;
END//

CREATE PROCEDURE sp_kategori_sil(IN p_kategori_id INT, IN p_yeni_kategori_id INT)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  UPDATE kayip_esyalar   SET kategori_id = p_yeni_kategori_id WHERE kategori_id = p_kategori_id;
  UPDATE bulunan_esyalar SET kategori_id = p_yeni_kategori_id WHERE kategori_id = p_kategori_id;
  DELETE FROM kategoriler WHERE kategori_id = p_kategori_id;
  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Silinecek kategori bulunamadı';
  END IF;
  COMMIT;
END//

CREATE PROCEDURE sp_esya_teslim_et(
  IN p_kayip_id   INT,
  IN p_bulunan_id INT,
  IN p_notlar     VARCHAR(255)
)
BEGIN
  INSERT INTO teslimler (kayip_id, bulunan_id, teslim_tarihi, notlar)
  VALUES (p_kayip_id, p_bulunan_id, CURDATE(), p_notlar);
END//

CREATE PROCEDURE sp_bekleyen_bulunan_esyalar()
BEGIN
  SELECT b.bulunan_id, b.esya_adi, b.renk, kt.kategori_adi, b.bulunma_tarihi
  FROM bulunan_esyalar b
  INNER JOIN kategoriler kt ON kt.kategori_id = b.kategori_id
  WHERE b.durum = 'Beklemede'
  ORDER BY b.bulunma_tarihi DESC;
END//

CREATE PROCEDURE sp_talepler()
BEGIN
  SELECT t.kayip_id, t.bulunan_id, k.esya_adi AS kayip_esya, b.esya_adi AS bulunan_esya,
         CONCAT(u.ad, ' ', u.soyad) AS talep_eden, t.aciklama, t.talep_tarihi, t.durum
  FROM eslesme_talepleri t
  INNER JOIN kayip_esyalar k   ON k.kayip_id = t.kayip_id
  INNER JOIN bulunan_esyalar b ON b.bulunan_id = t.bulunan_id
  INNER JOIN kullanicilar u    ON u.kullanici_id = k.kullanici_id
  ORDER BY t.talep_tarihi DESC;
END//

CREATE PROCEDURE sp_talep_olustur(
  IN p_kayip_id   INT,
  IN p_bulunan_id INT,
  IN p_aciklama   VARCHAR(255)
)
BEGIN
  INSERT INTO eslesme_talepleri (kayip_id, bulunan_id, aciklama)
  VALUES (p_kayip_id, p_bulunan_id, p_aciklama);
END//

CREATE PROCEDURE sp_talep_durum_guncelle(
  IN p_kayip_id   INT,
  IN p_bulunan_id INT,
  IN p_durum      VARCHAR(20)
)
BEGIN
  UPDATE eslesme_talepleri
  SET durum = p_durum
  WHERE kayip_id = p_kayip_id AND bulunan_id = p_bulunan_id AND durum = 'Bekliyor';
END//

DELIMITER ;
