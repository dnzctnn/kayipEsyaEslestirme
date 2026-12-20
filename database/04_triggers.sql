SET NAMES utf8mb4;
USE kayip_esya_db;

DELIMITER //

CREATE TRIGGER kullanici_ekleme_oncesi
BEFORE INSERT ON kullanicilar
FOR EACH ROW
BEGIN
  SET NEW.eposta = TRIM(NEW.eposta);
  IF NEW.eposta NOT LIKE '%_@_%._%' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Geçersiz e-posta adresi';
  END IF;
END//

CREATE TRIGGER kayip_ekleme_oncesi
BEFORE INSERT ON kayip_esyalar
FOR EACH ROW
BEGIN
  IF NEW.kayip_tarihi > CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kayıp tarihi gelecekte olamaz';
  END IF;
END//

CREATE TRIGGER bulunan_ekleme_oncesi
BEFORE INSERT ON bulunan_esyalar
FOR EACH ROW
BEGIN
  IF NEW.bulunma_tarihi > CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bulunma tarihi gelecekte olamaz';
  END IF;
END//

CREATE TRIGGER teslim_oncesi
BEFORE INSERT ON teslimler
FOR EACH ROW
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM kayip_esyalar k
    JOIN bulunan_esyalar b ON b.kategori_id = k.kategori_id
    WHERE k.kayip_id = NEW.kayip_id
      AND b.bulunan_id = NEW.bulunan_id
      AND k.durum = 'Aranıyor'
      AND b.durum = 'Beklemede'
      AND b.bulunma_tarihi >= k.kayip_tarihi
      AND NEW.teslim_tarihi >= b.bulunma_tarihi
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bu iki kayıt teslim için uygun değil';
  END IF;
END//

CREATE TRIGGER teslim_sonrasi
AFTER INSERT ON teslimler
FOR EACH ROW
BEGIN
  UPDATE kayip_esyalar   SET durum = 'Bulundu'       WHERE kayip_id   = NEW.kayip_id;
  UPDATE bulunan_esyalar SET durum = 'Teslim Edildi' WHERE bulunan_id = NEW.bulunan_id;
END//

CREATE TRIGGER teslim_silme_sonrasi
AFTER DELETE ON teslimler
FOR EACH ROW
BEGIN
  UPDATE kayip_esyalar   SET durum = 'Aranıyor'  WHERE kayip_id   = OLD.kayip_id;
  UPDATE bulunan_esyalar SET durum = 'Beklemede' WHERE bulunan_id = OLD.bulunan_id;
END//

CREATE TRIGGER kayip_guncelleme_sonrasi
AFTER UPDATE ON kayip_esyalar
FOR EACH ROW
BEGIN
  IF OLD.durum <> NEW.durum THEN
    INSERT INTO islem_loglari (tablo_adi, islem, kayit_id, aciklama)
    VALUES ('kayip_esyalar', 'UPDATE', NEW.kayip_id, CONCAT(OLD.durum, ' -> ', NEW.durum));
  END IF;
END//

CREATE TRIGGER kayip_silme_sonrasi
AFTER DELETE ON kayip_esyalar
FOR EACH ROW
BEGIN
  INSERT INTO islem_loglari (tablo_adi, islem, kayit_id, aciklama)
  VALUES ('kayip_esyalar', 'DELETE', OLD.kayip_id, CONCAT('Silinen ilan: ', OLD.esya_adi));
END//

CREATE TRIGGER talep_ekleme_oncesi
BEFORE INSERT ON eslesme_talepleri
FOR EACH ROW
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM kayip_esyalar k
    JOIN bulunan_esyalar b ON b.kategori_id = k.kategori_id
    WHERE k.kayip_id = NEW.kayip_id
      AND b.bulunan_id = NEW.bulunan_id
      AND k.durum = 'Aranıyor'
      AND b.durum = 'Beklemede'
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Talep için iki eşya aynı kategoride ve açık olmalı';
  END IF;
END//

DELIMITER ;
