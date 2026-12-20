-- phpMyAdmin SQL Dump
-- version 5.1.2
-- https://www.phpmyadmin.net/
--
-- Anamakine: localhost:3306
-- Üretim Zamanı: 20 Ara 2026, 16:55:20
-- Sunucu sürümü: 5.7.24
-- PHP Sürümü: 8.3.1

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Veritabanı: `kayip_esya_db`
--

DELIMITER $$
--
-- Yordamlar
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_aranan_esyalar` ()   BEGIN
  SELECT k.kayip_id, k.esya_adi, k.renk, kt.kategori_adi, kn.konum_adi,
         k.kayip_tarihi, CONCAT(u.ad, ' ', u.soyad) AS sahibi
  FROM kayip_esyalar k
  INNER JOIN kullanicilar u ON u.kullanici_id = k.kullanici_id
  INNER JOIN kategoriler kt ON kt.kategori_id = k.kategori_id
  LEFT JOIN konumlar kn     ON kn.konum_id = k.konum_id
  WHERE k.durum = 'Aranıyor'
  ORDER BY k.kayip_tarihi;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_bekleyen_bulunan_esyalar` ()   BEGIN
  SELECT b.bulunan_id, b.esya_adi, b.renk, kt.kategori_adi, b.bulunma_tarihi
  FROM bulunan_esyalar b
  INNER JOIN kategoriler kt ON kt.kategori_id = b.kategori_id
  WHERE b.durum = 'Beklemede'
  ORDER BY b.bulunma_tarihi DESC;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_bulunan_esya_ara` (IN `p_kelime` VARCHAR(100))   BEGIN
  SELECT bulunan_id, esya_adi, renk, aciklama, bulunma_tarihi, durum
  FROM bulunan_esyalar
  WHERE esya_adi LIKE CONCAT('%', p_kelime, '%')
     OR aciklama LIKE CONCAT('%', p_kelime, '%');
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_bulunan_esya_ekle` (IN `p_kullanici_id` INT, IN `p_kategori_id` INT, IN `p_konum_id` INT, IN `p_esya_adi` VARCHAR(100), IN `p_renk` VARCHAR(30), IN `p_aciklama` TEXT, IN `p_bulunma_tarihi` DATE)   BEGIN
  INSERT INTO bulunan_esyalar
    (kullanici_id, kategori_id, konum_id, esya_adi, renk, aciklama, bulunma_tarihi)
  VALUES
    (p_kullanici_id, p_kategori_id, p_konum_id, p_esya_adi, p_renk, p_aciklama, p_bulunma_tarihi);
  SELECT LAST_INSERT_ID() AS yeni_bulunan_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_cok_kayip_olan_konumlar` ()   BEGIN
  SELECT kn.konum_adi, COUNT(*) AS kayip_sayisi
  FROM konumlar kn
  INNER JOIN kayip_esyalar k ON k.konum_id = kn.konum_id
  GROUP BY kn.konum_id, kn.konum_adi
  HAVING COUNT(*) >= 2
  ORDER BY kayip_sayisi DESC, kn.konum_adi;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_esya_teslim_et` (IN `p_kayip_id` INT, IN `p_bulunan_id` INT, IN `p_notlar` VARCHAR(255))   BEGIN
  INSERT INTO teslimler (kayip_id, bulunan_id, teslim_tarihi, notlar)
  VALUES (p_kayip_id, p_bulunan_id, CURDATE(), p_notlar);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_ilani_olmayan_kullanicilar` ()   BEGIN
  SELECT kullanici_id, ad, soyad, eposta
  FROM kullanicilar
  WHERE kullanici_id NOT IN (SELECT kullanici_id FROM kayip_esyalar);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kategoriler` ()   BEGIN
  SELECT kategori_id, kategori_adi FROM kategoriler ORDER BY kategori_adi;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kategori_kayip_sayilari` ()   BEGIN
  SELECT kt.kategori_adi, COUNT(k.kayip_id) AS kayip_sayisi
  FROM kategoriler kt
  LEFT JOIN kayip_esyalar k ON k.kategori_id = kt.kategori_id
  GROUP BY kt.kategori_id, kt.kategori_adi
  ORDER BY kayip_sayisi DESC, kt.kategori_adi;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kategori_sil` (IN `p_kategori_id` INT, IN `p_yeni_kategori_id` INT)   BEGIN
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
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kayip_esya_ekle` (IN `p_kullanici_id` INT, IN `p_kategori_id` INT, IN `p_konum_id` INT, IN `p_esya_adi` VARCHAR(100), IN `p_renk` VARCHAR(30), IN `p_aciklama` TEXT, IN `p_kayip_tarihi` DATE)   BEGIN
  INSERT INTO kayip_esyalar
    (kullanici_id, kategori_id, konum_id, esya_adi, renk, aciklama, kayip_tarihi)
  VALUES
    (p_kullanici_id, p_kategori_id, p_konum_id, p_esya_adi, p_renk, p_aciklama, p_kayip_tarihi);
  SELECT LAST_INSERT_ID() AS yeni_kayip_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kayip_esya_sil` (IN `p_kayip_id` INT)   BEGIN
  DELETE FROM kayip_esyalar WHERE kayip_id = p_kayip_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kayip_ilan_iptal` (IN `p_kayip_id` INT)   BEGIN
  UPDATE kayip_esyalar
  SET durum = 'İptal'
  WHERE kayip_id = p_kayip_id AND durum = 'Aranıyor';
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_konumlar` ()   BEGIN
  SELECT konum_id, konum_adi FROM konumlar ORDER BY konum_adi;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kullanicilar` ()   BEGIN
  SELECT kullanici_id, CONCAT(ad, ' ', soyad) AS ad_soyad FROM kullanicilar ORDER BY ad, soyad;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_olasi_eslesmeler` ()   BEGIN
  SELECT * FROM olasi_eslesmeler;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_talepler` ()   BEGIN
  SELECT t.kayip_id, t.bulunan_id, k.esya_adi AS kayip_esya, b.esya_adi AS bulunan_esya,
         CONCAT(u.ad, ' ', u.soyad) AS talep_eden, t.aciklama, t.talep_tarihi, t.durum
  FROM eslesme_talepleri t
  INNER JOIN kayip_esyalar k   ON k.kayip_id = t.kayip_id
  INNER JOIN bulunan_esyalar b ON b.bulunan_id = t.bulunan_id
  INNER JOIN kullanicilar u    ON u.kullanici_id = k.kullanici_id
  ORDER BY t.talep_tarihi DESC;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_talep_durum_guncelle` (IN `p_kayip_id` INT, IN `p_bulunan_id` INT, IN `p_durum` VARCHAR(20))   BEGIN
  UPDATE eslesme_talepleri
  SET durum = p_durum
  WHERE kayip_id = p_kayip_id AND bulunan_id = p_bulunan_id AND durum = 'Bekliyor';
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_talep_olustur` (IN `p_kayip_id` INT, IN `p_bulunan_id` INT, IN `p_aciklama` VARCHAR(255))   BEGIN
  INSERT INTO eslesme_talepleri (kayip_id, bulunan_id, aciklama)
  VALUES (p_kayip_id, p_bulunan_id, p_aciklama);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_teslim_edilenler` ()   BEGIN
  SELECT * FROM teslim_edilen_esyalar ORDER BY teslim_tarihi;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `bulunan_esyalar`
--

CREATE TABLE `bulunan_esyalar` (
  `bulunan_id` int(11) NOT NULL,
  `kullanici_id` int(11) NOT NULL,
  `kategori_id` int(11) NOT NULL,
  `konum_id` int(11) DEFAULT NULL,
  `esya_adi` varchar(100) COLLATE utf8mb4_turkish_ci NOT NULL,
  `renk` varchar(30) COLLATE utf8mb4_turkish_ci DEFAULT NULL,
  `aciklama` text COLLATE utf8mb4_turkish_ci,
  `bulunma_tarihi` date NOT NULL,
  `durum` enum('Beklemede','Teslim Edildi') COLLATE utf8mb4_turkish_ci NOT NULL DEFAULT 'Beklemede'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_turkish_ci;

--
-- Tablo döküm verisi `bulunan_esyalar`
--

INSERT INTO `bulunan_esyalar` (`bulunan_id`, `kullanici_id`, `kategori_id`, `konum_id`, `esya_adi`, `renk`, `aciklama`, `bulunma_tarihi`, `durum`) VALUES
(1, 5, 1, 1, 'Cep telefonu', 'Siyah', 'Masanın üzerinde bulundu', '2026-12-02', 'Beklemede'),
(2, 3, 2, 2, 'Cüzdan', 'Kahverengi', 'Kasanın yanında bulundu', '2026-12-03', 'Teslim Edildi'),
(3, 1, 3, 5, 'Anahtarlık', 'Mavi', 'Koridorda bulundu', '2026-12-06', 'Beklemede'),
(4, 2, 4, 4, 'El çantası', 'Kırmızı', 'Bankın üzerinde bulundu', '2026-12-09', 'Beklemede'),
(5, 6, 6, 5, 'Siyah mont', 'Siyah', 'Askıda unutulmuş', '2026-11-11', 'Teslim Edildi'),
(6, 7, 7, 1, 'Ders kitabı', 'Mavi', 'Rafın yanında bulundu', '2026-11-13', 'Teslim Edildi'),
(7, 8, 8, 3, 'Saat', 'Gümüş', 'Soyunma odasında bulundu', '2026-11-15', 'Teslim Edildi'),
(8, 9, 9, 1, 'Numaralı gözlük', 'Siyah', 'Masada kutusuyla bulundu', '2026-11-17', 'Teslim Edildi'),
(9, 10, 10, 4, 'Şemsiye', 'Kırmızı', 'Bankın altında bulundu', '2026-11-19', 'Teslim Edildi'),
(10, 4, 5, 2, 'Öğrenci kartı', NULL, 'Tepsi alanında bulundu', '2026-11-21', 'Teslim Edildi'),
(11, 5, 1, 8, 'Kablosuz kulaklık', 'Beyaz', 'Deney masasında bulundu', '2026-11-23', 'Teslim Edildi'),
(12, 10, 4, 6, 'Spor çantası', 'Gri', 'Sandalyede bulundu', '2026-11-25', 'Teslim Edildi'),
(13, 8, 3, 9, 'Araba anahtarı', 'Siyah', 'Yerde bulundu', '2026-11-27', 'Teslim Edildi'),
(14, 10, 1, 1, 'Tablet', 'Gri', 'Çalışma masasında bulundu', '2026-12-11', 'Beklemede'),
(15, 1, 1, 5, 'Telefon', 'Siyah', 'Bulundu', '2026-12-20', 'Beklemede');

--
-- Tetikleyiciler `bulunan_esyalar`
--
DELIMITER $$
CREATE TRIGGER `bulunan_ekleme_oncesi` BEFORE INSERT ON `bulunan_esyalar` FOR EACH ROW BEGIN
  IF NEW.bulunma_tarihi > CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bulunma tarihi gelecekte olamaz';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `eslesme_talepleri`
--

CREATE TABLE `eslesme_talepleri` (
  `kayip_id` int(11) NOT NULL,
  `bulunan_id` int(11) NOT NULL,
  `aciklama` varchar(255) COLLATE utf8mb4_turkish_ci DEFAULT NULL,
  `talep_tarihi` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `durum` enum('Bekliyor','Onaylandı','Reddedildi') COLLATE utf8mb4_turkish_ci NOT NULL DEFAULT 'Bekliyor'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_turkish_ci;

--
-- Tablo döküm verisi `eslesme_talepleri`
--

INSERT INTO `eslesme_talepleri` (`kayip_id`, `bulunan_id`, `aciklama`, `talep_tarihi`, `durum`) VALUES
(1, 1, 'Siyah telefon benim olabilir', '2026-12-02 11:20:00', 'Bekliyor'),
(1, 14, 'Telefonla aynı gün kaybolmuş olabilir', '2026-12-12 07:05:00', 'Reddedildi'),
(2, 2, 'İçinde öğrenci kartım var', '2026-12-03 12:00:00', 'Onaylandı'),
(3, 3, 'Anahtarlıkta üç anahtar varsa benimdir', '2026-12-06 13:40:00', 'Bekliyor'),
(4, 4, 'Çantanın rengini tam hatırlamıyorum', '2026-12-09 09:15:00', 'Reddedildi'),
(5, 5, 'Kapüşonlu siyah mont', '2026-11-11 14:10:00', 'Onaylandı'),
(6, 6, 'İlk sayfada adım yazıyor', '2026-11-13 08:45:00', 'Onaylandı'),
(7, 7, 'Metal kordonlu gümüş saat', '2026-11-15 06:30:00', 'Onaylandı'),
(8, 8, 'Kahverengi kutulu gözlük', '2026-11-17 10:20:00', 'Onaylandı'),
(9, 9, 'Katlanabilir kırmızı şemsiye', '2026-11-19 07:00:00', 'Onaylandı'),
(10, 10, 'Kartın üzerinde fotoğrafım var', '2026-11-21 11:50:00', 'Onaylandı'),
(11, 11, 'Kablosuz beyaz kulaklık', '2026-11-23 13:00:00', 'Onaylandı'),
(12, 12, 'İçinde havlu olmalı', '2026-11-25 09:30:00', 'Onaylandı'),
(13, 13, 'Deri anahtarlıklı araba anahtarı', '2026-11-27 05:45:00', 'Onaylandı'),
(14, 14, 'Gri tablet, kılıfı yok', '2026-12-11 15:30:00', 'Bekliyor');

--
-- Tetikleyiciler `eslesme_talepleri`
--
DELIMITER $$
CREATE TRIGGER `talep_ekleme_oncesi` BEFORE INSERT ON `eslesme_talepleri` FOR EACH ROW BEGIN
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
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `islem_loglari`
--

CREATE TABLE `islem_loglari` (
  `log_id` int(11) NOT NULL,
  `tablo_adi` varchar(50) COLLATE utf8mb4_turkish_ci NOT NULL,
  `islem` varchar(20) COLLATE utf8mb4_turkish_ci NOT NULL,
  `kayit_id` int(11) NOT NULL,
  `aciklama` varchar(255) COLLATE utf8mb4_turkish_ci DEFAULT NULL,
  `tarih` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_turkish_ci;

--
-- Tablo döküm verisi `islem_loglari`
--

INSERT INTO `islem_loglari` (`log_id`, `tablo_adi`, `islem`, `kayit_id`, `aciklama`, `tarih`) VALUES
(1, 'kayip_esyalar', 'UPDATE', 5, 'Aranıyor -> Bulundu', '2026-11-12 11:00:00'),
(2, 'kayip_esyalar', 'UPDATE', 6, 'Aranıyor -> Bulundu', '2026-11-14 11:00:00'),
(3, 'kayip_esyalar', 'UPDATE', 7, 'Aranıyor -> Bulundu', '2026-11-16 11:00:00'),
(4, 'kayip_esyalar', 'UPDATE', 8, 'Aranıyor -> Bulundu', '2026-11-18 11:00:00'),
(5, 'kayip_esyalar', 'UPDATE', 9, 'Aranıyor -> Bulundu', '2026-11-20 11:00:00'),
(6, 'kayip_esyalar', 'UPDATE', 10, 'Aranıyor -> Bulundu', '2026-11-22 11:00:00'),
(7, 'kayip_esyalar', 'UPDATE', 11, 'Aranıyor -> Bulundu', '2026-11-24 11:00:00'),
(8, 'kayip_esyalar', 'UPDATE', 12, 'Aranıyor -> Bulundu', '2026-11-26 11:00:00'),
(9, 'kayip_esyalar', 'UPDATE', 13, 'Aranıyor -> Bulundu', '2026-11-28 11:00:00'),
(10, 'kayip_esyalar', 'UPDATE', 2, 'Aranıyor -> Bulundu', '2026-12-04 11:00:00');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `kategoriler`
--

CREATE TABLE `kategoriler` (
  `kategori_id` int(11) NOT NULL,
  `kategori_adi` varchar(50) COLLATE utf8mb4_turkish_ci NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_turkish_ci;

--
-- Tablo döküm verisi `kategoriler`
--

INSERT INTO `kategoriler` (`kategori_id`, `kategori_adi`) VALUES
(3, 'Anahtar'),
(2, 'Cüzdan'),
(4, 'Çanta'),
(1, 'Elektronik'),
(6, 'Giyim'),
(9, 'Gözlük'),
(5, 'Kimlik / Kart'),
(7, 'Kitap / Defter'),
(10, 'Şemsiye'),
(8, 'Takı / Saat');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `kayip_esyalar`
--

CREATE TABLE `kayip_esyalar` (
  `kayip_id` int(11) NOT NULL,
  `kullanici_id` int(11) NOT NULL,
  `kategori_id` int(11) NOT NULL,
  `konum_id` int(11) DEFAULT NULL,
  `esya_adi` varchar(100) COLLATE utf8mb4_turkish_ci NOT NULL,
  `renk` varchar(30) COLLATE utf8mb4_turkish_ci DEFAULT NULL,
  `aciklama` text COLLATE utf8mb4_turkish_ci,
  `kayip_tarihi` date NOT NULL,
  `durum` enum('Aranıyor','Bulundu','İptal') COLLATE utf8mb4_turkish_ci NOT NULL DEFAULT 'Aranıyor'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_turkish_ci;

--
-- Tablo döküm verisi `kayip_esyalar`
--

INSERT INTO `kayip_esyalar` (`kayip_id`, `kullanici_id`, `kategori_id`, `konum_id`, `esya_adi`, `renk`, `aciklama`, `kayip_tarihi`, `durum`) VALUES
(1, 1, 1, 1, 'Telefon', 'Siyah', 'Ekranının köşesi çatlak', '2026-12-01', 'Aranıyor'),
(2, 2, 2, 2, 'Deri cüzdan', 'Kahverengi', 'İçinde öğrenci kartı var', '2026-12-03', 'Bulundu'),
(3, 3, 3, 3, 'Ev anahtarı', NULL, 'Üç anahtar, mavi anahtarlık', '2026-12-05', 'Aranıyor'),
(4, 4, 4, 4, 'Sırt çantası', 'Lacivert', 'İçinde defterler var', '2026-12-08', 'Aranıyor'),
(5, 5, 6, 5, 'Mont', 'Siyah', 'Kapüşonlu', '2026-11-10', 'Bulundu'),
(6, 6, 7, 1, 'Matematik kitabı', 'Mavi', 'İlk sayfasında isim yazıyor', '2026-11-12', 'Bulundu'),
(7, 7, 8, 3, 'Kol saati', 'Gümüş', 'Metal kordonlu', '2026-11-14', 'Bulundu'),
(8, 8, 9, 1, 'Gözlük', 'Siyah', 'Kahverengi kutusunda', '2026-11-16', 'Bulundu'),
(9, 9, 10, 4, 'Şemsiye', 'Kırmızı', 'Katlanabilir', '2026-11-18', 'Bulundu'),
(10, 1, 5, 2, 'Öğrenci kartı', NULL, 'Şeffaf kılıf içinde', '2026-11-20', 'Bulundu'),
(11, 2, 1, 8, 'Kulaklık', 'Beyaz', 'Kablosuz, kutusuyla', '2026-11-22', 'Bulundu'),
(12, 3, 4, 6, 'Spor çantası', 'Gri', 'İçinde havlu var', '2026-11-24', 'Bulundu'),
(13, 4, 3, 9, 'Araba anahtarı', 'Siyah', 'Deri anahtarlıklı', '2026-11-26', 'Bulundu'),
(14, 6, 1, 1, 'Tablet', 'Gri', 'Kılıfı yok', '2026-12-10', 'Aranıyor'),
(15, 1, 1, 5, 'Telefon', 'Siyah', 'Bulunuz', '2026-12-20', 'Aranıyor');

--
-- Tetikleyiciler `kayip_esyalar`
--
DELIMITER $$
CREATE TRIGGER `kayip_ekleme_oncesi` BEFORE INSERT ON `kayip_esyalar` FOR EACH ROW BEGIN
  IF NEW.kayip_tarihi > CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Kayıp tarihi gelecekte olamaz';
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `kayip_guncelleme_sonrasi` AFTER UPDATE ON `kayip_esyalar` FOR EACH ROW BEGIN
  IF OLD.durum <> NEW.durum THEN
    INSERT INTO islem_loglari (tablo_adi, islem, kayit_id, aciklama)
    VALUES ('kayip_esyalar', 'UPDATE', NEW.kayip_id, CONCAT(OLD.durum, ' -> ', NEW.durum));
  END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `kayip_silme_sonrasi` AFTER DELETE ON `kayip_esyalar` FOR EACH ROW BEGIN
  INSERT INTO islem_loglari (tablo_adi, islem, kayit_id, aciklama)
  VALUES ('kayip_esyalar', 'DELETE', OLD.kayip_id, CONCAT('Silinen ilan: ', OLD.esya_adi));
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `konumlar`
--

CREATE TABLE `konumlar` (
  `konum_id` int(11) NOT NULL,
  `konum_adi` varchar(100) COLLATE utf8mb4_turkish_ci NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_turkish_ci;

--
-- Tablo döküm verisi `konumlar`
--

INSERT INTO `konumlar` (`konum_id`, `konum_adi`) VALUES
(5, 'A Blok'),
(7, 'B Blok'),
(6, 'Kantin'),
(10, 'Konferans Salonu'),
(1, 'Kütüphane'),
(8, 'Laboratuvar'),
(4, 'Otobüs Durağı'),
(9, 'Otopark'),
(3, 'Spor Salonu'),
(2, 'Yemekhane');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `kullanicilar`
--

CREATE TABLE `kullanicilar` (
  `kullanici_id` int(11) NOT NULL,
  `ad` varchar(50) COLLATE utf8mb4_turkish_ci NOT NULL,
  `soyad` varchar(50) COLLATE utf8mb4_turkish_ci NOT NULL,
  `eposta` varchar(100) COLLATE utf8mb4_turkish_ci NOT NULL,
  `telefon` varchar(20) COLLATE utf8mb4_turkish_ci DEFAULT NULL,
  `kayit_tarihi` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_turkish_ci;

--
-- Tablo döküm verisi `kullanicilar`
--

INSERT INTO `kullanicilar` (`kullanici_id`, `ad`, `soyad`, `eposta`, `telefon`, `kayit_tarihi`) VALUES
(1, 'Ayşe', 'Yılmaz', 'ayse@example.com', '0500 000 00 01', '2026-12-20 16:32:34'),
(2, 'Mehmet', 'Demir', 'mehmet@example.com', '0500 000 00 02', '2026-12-20 16:32:34'),
(3, 'Zeynep', 'Kaya', 'zeynep@example.com', '0500 000 00 03', '2026-12-20 16:32:34'),
(4, 'Ali', 'Çelik', 'ali@example.com', '0500 000 00 04', '2026-12-20 16:32:34'),
(5, 'Elif', 'Şahin', 'elif@example.com', '0500 000 00 05', '2026-12-20 16:32:34'),
(6, 'Can', 'Arslan', 'can@example.com', '0500 000 00 06', '2026-12-20 16:32:34'),
(7, 'Derya', 'Koç', 'derya@example.com', '0500 000 00 07', '2026-12-20 16:32:34'),
(8, 'Burak', 'Aydın', 'burak@example.com', '0500 000 00 08', '2026-12-20 16:32:34'),
(9, 'Selin', 'Öztürk', 'selin@example.com', '0500 000 00 09', '2026-12-20 16:32:34'),
(10, 'Emre', 'Doğan', 'emre@example.com', '0500 000 00 10', '2026-12-20 16:32:34');

--
-- Tetikleyiciler `kullanicilar`
--
DELIMITER $$
CREATE TRIGGER `kullanici_ekleme_oncesi` BEFORE INSERT ON `kullanicilar` FOR EACH ROW BEGIN
  SET NEW.eposta = TRIM(NEW.eposta);
  IF NEW.eposta NOT LIKE '%_@_%._%' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Geçersiz e-posta adresi';
  END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `olasi_eslesmeler`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `olasi_eslesmeler` (
`kayip_id` int(11)
,`bulunan_id` int(11)
,`kayip_esya` varchar(100)
,`bulunan_esya` varchar(100)
,`kategori_adi` varchar(50)
,`kayip_renk` varchar(30)
,`bulunan_renk` varchar(30)
,`kaybolan_yer` varchar(100)
,`bulunan_yer` varchar(100)
,`esya_sahibi` varchar(101)
,`sahip_telefon` varchar(20)
);

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `teslimler`
--

CREATE TABLE `teslimler` (
  `teslim_id` int(11) NOT NULL,
  `kayip_id` int(11) NOT NULL,
  `bulunan_id` int(11) NOT NULL,
  `teslim_tarihi` date NOT NULL,
  `notlar` varchar(255) COLLATE utf8mb4_turkish_ci DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_turkish_ci;

--
-- Tablo döküm verisi `teslimler`
--

INSERT INTO `teslimler` (`teslim_id`, `kayip_id`, `bulunan_id`, `teslim_tarihi`, `notlar`) VALUES
(1, 2, 2, '2026-12-04', 'Kimlik kontrolü yapıldı'),
(2, 5, 5, '2026-11-12', 'Cebindeki eşyalar soruldu'),
(3, 6, 6, '2026-11-14', 'İçindeki isim doğrulandı'),
(4, 7, 7, '2026-11-16', 'Sahibi saati tarif etti'),
(5, 8, 8, '2026-11-18', 'Kutusu tarif edildi'),
(6, 9, 9, '2026-11-20', NULL),
(7, 10, 10, '2026-11-22', 'Karttaki fotoğraf kontrol edildi'),
(8, 11, 11, '2026-11-24', 'Telefonla eşleştirilerek doğrulandı'),
(9, 12, 12, '2026-11-26', 'İçindekiler soruldu'),
(10, 13, 13, '2026-11-28', 'Araçta denendi');

--
-- Tetikleyiciler `teslimler`
--
DELIMITER $$
CREATE TRIGGER `teslim_oncesi` BEFORE INSERT ON `teslimler` FOR EACH ROW BEGIN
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
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `teslim_silme_sonrasi` AFTER DELETE ON `teslimler` FOR EACH ROW BEGIN
  UPDATE kayip_esyalar   SET durum = 'Aranıyor'  WHERE kayip_id   = OLD.kayip_id;
  UPDATE bulunan_esyalar SET durum = 'Beklemede' WHERE bulunan_id = OLD.bulunan_id;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `teslim_sonrasi` AFTER INSERT ON `teslimler` FOR EACH ROW BEGIN
  UPDATE kayip_esyalar   SET durum = 'Bulundu'       WHERE kayip_id   = NEW.kayip_id;
  UPDATE bulunan_esyalar SET durum = 'Teslim Edildi' WHERE bulunan_id = NEW.bulunan_id;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `teslim_edilen_esyalar`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `teslim_edilen_esyalar` (
`teslim_id` int(11)
,`teslim_tarihi` date
,`esya_adi` varchar(100)
,`bulan` varchar(101)
,`sahibi` varchar(101)
);

-- --------------------------------------------------------

--
-- Görünüm yapısı `olasi_eslesmeler`
--
DROP TABLE IF EXISTS `olasi_eslesmeler`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `olasi_eslesmeler`  AS SELECT `k`.`kayip_id` AS `kayip_id`, `b`.`bulunan_id` AS `bulunan_id`, `k`.`esya_adi` AS `kayip_esya`, `b`.`esya_adi` AS `bulunan_esya`, `kt`.`kategori_adi` AS `kategori_adi`, `k`.`renk` AS `kayip_renk`, `b`.`renk` AS `bulunan_renk`, `kk`.`konum_adi` AS `kaybolan_yer`, `bk`.`konum_adi` AS `bulunan_yer`, concat(`u`.`ad`,' ',`u`.`soyad`) AS `esya_sahibi`, `u`.`telefon` AS `sahip_telefon` FROM (((((`kayip_esyalar` `k` join `bulunan_esyalar` `b` on(((`b`.`kategori_id` = `k`.`kategori_id`) and (`b`.`bulunma_tarihi` >= `k`.`kayip_tarihi`) and ((`b`.`renk` = `k`.`renk`) or isnull(`b`.`renk`) or isnull(`k`.`renk`))))) join `kategoriler` `kt` on((`kt`.`kategori_id` = `k`.`kategori_id`))) left join `konumlar` `kk` on((`kk`.`konum_id` = `k`.`konum_id`))) left join `konumlar` `bk` on((`bk`.`konum_id` = `b`.`konum_id`))) join `kullanicilar` `u` on((`u`.`kullanici_id` = `k`.`kullanici_id`))) WHERE ((`k`.`durum` = 'Aranıyor') AND (`b`.`durum` = 'Beklemede'))  ;

-- --------------------------------------------------------

--
-- Görünüm yapısı `teslim_edilen_esyalar`
--
DROP TABLE IF EXISTS `teslim_edilen_esyalar`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `teslim_edilen_esyalar`  AS SELECT `t`.`teslim_id` AS `teslim_id`, `t`.`teslim_tarihi` AS `teslim_tarihi`, `k`.`esya_adi` AS `esya_adi`, concat(`bu`.`ad`,' ',`bu`.`soyad`) AS `bulan`, concat(`ku`.`ad`,' ',`ku`.`soyad`) AS `sahibi` FROM ((((`teslimler` `t` join `kayip_esyalar` `k` on((`k`.`kayip_id` = `t`.`kayip_id`))) join `bulunan_esyalar` `b` on((`b`.`bulunan_id` = `t`.`bulunan_id`))) join `kullanicilar` `ku` on((`ku`.`kullanici_id` = `k`.`kullanici_id`))) join `kullanicilar` `bu` on((`bu`.`kullanici_id` = `b`.`kullanici_id`)))  ;

--
-- Dökümü yapılmış tablolar için indeksler
--

--
-- Tablo için indeksler `bulunan_esyalar`
--
ALTER TABLE `bulunan_esyalar`
  ADD PRIMARY KEY (`bulunan_id`),
  ADD KEY `kullanici_id` (`kullanici_id`),
  ADD KEY `konum_id` (`konum_id`),
  ADD KEY `idx_bulunan_kategori_durum_tarih` (`kategori_id`,`durum`,`bulunma_tarihi`);

--
-- Tablo için indeksler `eslesme_talepleri`
--
ALTER TABLE `eslesme_talepleri`
  ADD PRIMARY KEY (`kayip_id`,`bulunan_id`),
  ADD KEY `bulunan_id` (`bulunan_id`);

--
-- Tablo için indeksler `islem_loglari`
--
ALTER TABLE `islem_loglari`
  ADD PRIMARY KEY (`log_id`);

--
-- Tablo için indeksler `kategoriler`
--
ALTER TABLE `kategoriler`
  ADD PRIMARY KEY (`kategori_id`),
  ADD UNIQUE KEY `kategori_adi` (`kategori_adi`);

--
-- Tablo için indeksler `kayip_esyalar`
--
ALTER TABLE `kayip_esyalar`
  ADD PRIMARY KEY (`kayip_id`),
  ADD KEY `kullanici_id` (`kullanici_id`),
  ADD KEY `kategori_id` (`kategori_id`),
  ADD KEY `konum_id` (`konum_id`),
  ADD KEY `idx_kayip_durum_tarih` (`durum`,`kayip_tarihi`);

--
-- Tablo için indeksler `konumlar`
--
ALTER TABLE `konumlar`
  ADD PRIMARY KEY (`konum_id`),
  ADD UNIQUE KEY `konum_adi` (`konum_adi`);

--
-- Tablo için indeksler `kullanicilar`
--
ALTER TABLE `kullanicilar`
  ADD PRIMARY KEY (`kullanici_id`),
  ADD UNIQUE KEY `eposta` (`eposta`);

--
-- Tablo için indeksler `teslimler`
--
ALTER TABLE `teslimler`
  ADD PRIMARY KEY (`teslim_id`),
  ADD UNIQUE KEY `kayip_id` (`kayip_id`),
  ADD UNIQUE KEY `bulunan_id` (`bulunan_id`);

--
-- Dökümü yapılmış tablolar için AUTO_INCREMENT değeri
--

--
-- Tablo için AUTO_INCREMENT değeri `bulunan_esyalar`
--
ALTER TABLE `bulunan_esyalar`
  MODIFY `bulunan_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- Tablo için AUTO_INCREMENT değeri `islem_loglari`
--
ALTER TABLE `islem_loglari`
  MODIFY `log_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- Tablo için AUTO_INCREMENT değeri `kategoriler`
--
ALTER TABLE `kategoriler`
  MODIFY `kategori_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- Tablo için AUTO_INCREMENT değeri `kayip_esyalar`
--
ALTER TABLE `kayip_esyalar`
  MODIFY `kayip_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- Tablo için AUTO_INCREMENT değeri `konumlar`
--
ALTER TABLE `konumlar`
  MODIFY `konum_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- Tablo için AUTO_INCREMENT değeri `kullanicilar`
--
ALTER TABLE `kullanicilar`
  MODIFY `kullanici_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- Tablo için AUTO_INCREMENT değeri `teslimler`
--
ALTER TABLE `teslimler`
  MODIFY `teslim_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- Dökümü yapılmış tablolar için kısıtlamalar
--

--
-- Tablo kısıtlamaları `bulunan_esyalar`
--
ALTER TABLE `bulunan_esyalar`
  ADD CONSTRAINT `bulunan_esyalar_ibfk_1` FOREIGN KEY (`kullanici_id`) REFERENCES `kullanicilar` (`kullanici_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `bulunan_esyalar_ibfk_2` FOREIGN KEY (`kategori_id`) REFERENCES `kategoriler` (`kategori_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `bulunan_esyalar_ibfk_3` FOREIGN KEY (`konum_id`) REFERENCES `konumlar` (`konum_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Tablo kısıtlamaları `eslesme_talepleri`
--
ALTER TABLE `eslesme_talepleri`
  ADD CONSTRAINT `eslesme_talepleri_ibfk_1` FOREIGN KEY (`kayip_id`) REFERENCES `kayip_esyalar` (`kayip_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `eslesme_talepleri_ibfk_2` FOREIGN KEY (`bulunan_id`) REFERENCES `bulunan_esyalar` (`bulunan_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Tablo kısıtlamaları `kayip_esyalar`
--
ALTER TABLE `kayip_esyalar`
  ADD CONSTRAINT `kayip_esyalar_ibfk_1` FOREIGN KEY (`kullanici_id`) REFERENCES `kullanicilar` (`kullanici_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `kayip_esyalar_ibfk_2` FOREIGN KEY (`kategori_id`) REFERENCES `kategoriler` (`kategori_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `kayip_esyalar_ibfk_3` FOREIGN KEY (`konum_id`) REFERENCES `konumlar` (`konum_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Tablo kısıtlamaları `teslimler`
--
ALTER TABLE `teslimler`
  ADD CONSTRAINT `teslimler_ibfk_1` FOREIGN KEY (`kayip_id`) REFERENCES `kayip_esyalar` (`kayip_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `teslimler_ibfk_2` FOREIGN KEY (`bulunan_id`) REFERENCES `bulunan_esyalar` (`bulunan_id`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
