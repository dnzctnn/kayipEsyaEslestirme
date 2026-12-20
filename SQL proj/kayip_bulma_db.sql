-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Anamakine: 127.0.0.1
-- Üretim Zamanı: 19 Ara 2026, 18:11:01
-- Sunucu sürümü: 10.11.19-MariaDB
-- PHP Sürümü: 8.5.13

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Veritabanı: `kayip_bulma_db`
--

DELIMITER $$
--
-- Yordamlar
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_acik_kayitlar` ()   BEGIN
    SELECT id, tur, baslik, konum_id, olusturma_tarihi
    FROM kayitlar
    WHERE durum = 'acik' AND tur = 'kayip';
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_arsiv_listele` ()   BEGIN
    SELECT arsiv_id, kayit_id, tur, baslik, arsiv_nedeni, teslim_alan_ad, arsiv_tarihi
    FROM kayit_arsiv
    ORDER BY arsiv_tarihi DESC;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_eslesme_ekle` (IN `p_kayip_id` INT, IN `p_bulunan_id` INT, IN `p_gorevli_id` INT, IN `p_skor` TINYINT UNSIGNED)   BEGIN
    INSERT INTO eslesmeler (kayip_kayit_id, bulunan_kayit_id, eslestiren_id, guven_skoru, durum)
    VALUES (p_kayip_id, p_bulunan_id, p_gorevli_id, p_skor, 'aday');
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kategori_raporu` ()   BEGIN
    SELECT kat.ad AS kategori, COUNT(k.id) AS adet
    FROM kategoriler kat
    LEFT JOIN kayitlar k ON k.kategori_id = kat.id
    GROUP BY kat.id, kat.ad
    HAVING COUNT(k.id) >= 1;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kayit_ara` (IN `p_bolge_kodu` VARCHAR(20), IN `p_tur` ENUM('kayip','bulundu'))   BEGIN
    SELECT k.id, k.tur, k.baslik, k.durum, kn.bolge_kodu, kn.ad AS konum, kat.ad AS kategori, u.ad_soyad
    FROM kayitlar k
    INNER JOIN konumlar kn ON kn.id = k.konum_id
    INNER JOIN kategoriler kat ON kat.id = k.kategori_id
    LEFT JOIN kullanicilar u ON u.id = k.kullanici_id
    WHERE kn.bolge_kodu = p_bolge_kodu AND k.tur = p_tur;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kayit_ekle` (IN `p_kullanici_id` INT, IN `p_kategori_id` INT, IN `p_konum_id` INT, IN `p_tur` ENUM('kayip','bulundu'), IN `p_baslik` VARCHAR(120), IN `p_aciklama` TEXT, IN `p_iletisim_notu` VARCHAR(120))   BEGIN
    INSERT INTO kayitlar (kullanici_id, kategori_id, konum_id, tur, baslik, aciklama, iletisim_notu)
    VALUES (p_kullanici_id, p_kategori_id, p_konum_id, p_tur, p_baslik, p_aciklama, p_iletisim_notu);
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kayit_guncelle` (IN `p_id` INT, IN `p_baslik` VARCHAR(120), IN `p_konum_id` INT, IN `p_aciklama` TEXT)   BEGIN
    UPDATE kayitlar
    SET baslik = p_baslik, konum_id = p_konum_id, aciklama = p_aciklama
    WHERE id = p_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kayit_sil` (IN `p_id` INT)   BEGIN
    DELETE FROM kayitlar WHERE id = p_id;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_kayit_teslim_et` (IN `p_kayit_id` INT, IN `p_teslim_alan` VARCHAR(100), IN `p_gorevli_id` INT, IN `p_not` VARCHAR(255))   BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        INSERT INTO teslim_kayitlari (kayit_id, teslim_alan_ad, teslim_eden_id, not_metni)
        VALUES (p_kayit_id, p_teslim_alan, p_gorevli_id, p_not);
        UPDATE kayitlar SET durum = 'teslim_edildi' WHERE id = p_kayit_id;
    COMMIT;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_yuksek_eslesmeler` ()   BEGIN
    SELECT e.id, k1.baslik AS kayip_esya, k2.baslik AS bulunan_esya, e.guven_skoru
    FROM eslesmeler e
    INNER JOIN kayitlar k1 ON k1.id = e.kayip_kayit_id
    INNER JOIN kayitlar k2 ON k2.id = e.bulunan_kayit_id
    WHERE e.guven_skoru > (SELECT AVG(guven_skoru) FROM eslesmeler);
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `eslesmeler`
--

CREATE TABLE `eslesmeler` (
  `id` int(11) NOT NULL,
  `kayip_kayit_id` int(11) NOT NULL,
  `bulunan_kayit_id` int(11) NOT NULL,
  `eslestiren_id` int(11) DEFAULT NULL,
  `guven_skoru` tinyint(3) UNSIGNED NOT NULL DEFAULT 50,
  `durum` enum('aday','onaylandi','reddedildi') NOT NULL DEFAULT 'aday',
  `olusturma_tarihi` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `eslesmeler`
--

INSERT INTO `eslesmeler` (`id`, `kayip_kayit_id`, `bulunan_kayit_id`, `eslestiren_id`, `guven_skoru`, `durum`, `olusturma_tarihi`) VALUES
(1, 1, 2, 3, 92, 'onaylandi', '2026-12-19 17:10:27'),
(2, 4, 7, 6, 45, 'aday', '2026-12-19 17:10:27'),
(3, 8, 3, 3, 60, 'aday', '2026-12-19 17:10:27');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `kategoriler`
--

CREATE TABLE `kategoriler` (
  `id` int(11) NOT NULL,
  `ad` varchar(80) NOT NULL,
  `aciklama` varchar(200) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `kategoriler`
--

INSERT INTO `kategoriler` (`id`, `ad`, `aciklama`) VALUES
(1, 'Çanta', 'Sırt ve el çantaları'),
(2, 'Anahtar', 'Kartlı/mekanik anahtarlıklar'),
(3, 'Elektronik', 'Kulaklık, şarj cihazı, tablet'),
(4, 'Cüzdan', 'Cüzdan ve kartlıklar'),
(5, 'Kimlik/Kart', 'Öğrenci kartı, biniş kartı'),
(6, 'Giyim', 'Mont, şapka, atkı'),
(7, 'Aksesuar', 'Gözlük, saat'),
(8, 'Evrak', 'Pasaport, dosya, not');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `kayitlar`
--

CREATE TABLE `kayitlar` (
  `id` int(11) NOT NULL,
  `kullanici_id` int(11) DEFAULT NULL,
  `kategori_id` int(11) NOT NULL,
  `konum_id` int(11) NOT NULL,
  `tur` enum('kayip','bulundu') NOT NULL,
  `baslik` varchar(120) NOT NULL,
  `aciklama` text DEFAULT NULL,
  `iletisim_notu` varchar(120) DEFAULT NULL,
  `durum` enum('acik','eslesti','teslim_edildi') NOT NULL DEFAULT 'acik',
  `olusturma_tarihi` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `kayitlar`
--

INSERT INTO `kayitlar` (`id`, `kullanici_id`, `kategori_id`, `konum_id`, `tur`, `baslik`, `aciklama`, `iletisim_notu`, `durum`, `olusturma_tarihi`) VALUES
(1, 1, 1, 3, 'kayip', 'Siyah sırt çantası', 'İçinde defter var', 'Dahili 104', 'acik', '2026-12-19 17:10:27'),
(2, 2, 1, 3, 'bulundu', 'Siyah sırt çantası', 'Kütüphane masasında', NULL, 'eslesti', '2026-12-19 17:10:27'),
(3, 3, 3, 1, 'bulundu', 'Kablosuz kulaklık', 'Beyaz kutu', 'Banko 2', 'acik', '2026-12-19 17:10:27'),
(4, 4, 4, 2, 'kayip', 'Kahverengi cüzdan', 'Deri', NULL, 'acik', '2026-12-19 17:10:27'),
(5, 5, 5, 4, 'bulundu', 'Öğrenci kartı', 'Turnike yanında', NULL, 'acik', '2026-12-19 17:10:27'),
(6, 6, 6, 5, 'kayip', 'Gri mont', 'L beden', NULL, 'acik', '2026-12-19 17:10:27'),
(7, 7, 7, 1, 'bulundu', 'Güneş gözlüğü', 'Siyah çerçeve', NULL, 'acik', '2026-12-19 17:10:27'),
(8, 8, 3, 6, 'kayip', 'Powerbank', '10000 mAh', NULL, 'acik', '2026-12-19 17:10:27'),
(9, 9, 8, 3, 'kayip', 'Ders dosyası', 'Mavi kapak', NULL, 'acik', '2026-12-19 17:10:27'),
(10, 10, 2, 4, 'bulundu', 'Anahtarlık', '3 anahtar', NULL, 'teslim_edildi', '2026-12-19 17:10:27');

--
-- Tetikleyiciler `kayitlar`
--
DELIMITER $$
CREATE TRIGGER `trg_kayitlar_after_delete` AFTER DELETE ON `kayitlar` FOR EACH ROW BEGIN
    INSERT INTO kayit_log (kayit_id, islem, zamanlama, eski_durum, yeni_durum, ozet)
    VALUES (OLD.id, 'DELETE', 'AFTER', OLD.durum, NULL, CONCAT('Silindi: ', OLD.baslik));
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_kayitlar_after_insert` AFTER INSERT ON `kayitlar` FOR EACH ROW BEGIN
    INSERT INTO kayit_log (kayit_id, islem, zamanlama, eski_durum, yeni_durum, ozet)
    VALUES (NEW.id, 'INSERT', 'AFTER', NULL, NEW.durum, CONCAT('Eklendi: ', NEW.baslik));
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_kayitlar_after_update` AFTER UPDATE ON `kayitlar` FOR EACH ROW BEGIN
    DECLARE v_alan VARCHAR(100) DEFAULT NULL;

    INSERT INTO kayit_log (kayit_id, islem, zamanlama, eski_durum, yeni_durum, ozet)
    VALUES (NEW.id, 'UPDATE', 'AFTER', OLD.durum, NEW.durum, CONCAT('Guncellendi: ', NEW.baslik));

    IF OLD.durum <> 'teslim_edildi' AND NEW.durum = 'teslim_edildi' THEN
        SELECT teslim_alan_ad INTO v_alan FROM teslim_kayitlari WHERE kayit_id = NEW.id LIMIT 1;
        INSERT INTO kayit_arsiv (kayit_id, kategori_id, konum_id, tur, baslik, arsiv_nedeni, teslim_alan_ad)
        VALUES (NEW.id, NEW.kategori_id, NEW.konum_id, NEW.tur, NEW.baslik, 'teslim_edildi', v_alan);
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_kayitlar_before_delete` BEFORE DELETE ON `kayitlar` FOR EACH ROW BEGIN
    DECLARE v_alan VARCHAR(100) DEFAULT NULL;
    SELECT teslim_alan_ad INTO v_alan FROM teslim_kayitlari WHERE kayit_id = OLD.id LIMIT 1;

    INSERT INTO kayit_arsiv (kayit_id, kategori_id, konum_id, tur, baslik, arsiv_nedeni, teslim_alan_ad)
    VALUES (OLD.id, OLD.kategori_id, OLD.konum_id, OLD.tur, OLD.baslik, 'silindi', v_alan);
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_kayitlar_before_insert` BEFORE INSERT ON `kayitlar` FOR EACH ROW BEGIN
    SET NEW.baslik = TRIM(NEW.baslik);
    IF CHAR_LENGTH(NEW.baslik) < 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Baslik en az 3 karakter olmalidir.';
    END IF;
    IF NEW.durum IS NULL THEN
        SET NEW.durum = 'acik';
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `trg_kayitlar_before_update` BEFORE UPDATE ON `kayitlar` FOR EACH ROW BEGIN
    DECLARE v_teslim_var INT DEFAULT 0;

    IF CHAR_LENGTH(TRIM(NEW.baslik)) < 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Baslik en az 3 karakter olmalidir.';
    END IF;

    IF OLD.durum = 'teslim_edildi' AND NEW.durum <> 'teslim_edildi' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Teslim edilmis kayit yeniden acilamaz.';
    END IF;

    IF NEW.durum = 'teslim_edildi' THEN
        SELECT COUNT(*) INTO v_teslim_var FROM teslim_kayitlari WHERE kayit_id = NEW.id;
        IF v_teslim_var = 0 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Teslim kaydi olmadan teslim_edildi yapilamaz.';
        END IF;
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `kayit_arsiv`
--

CREATE TABLE `kayit_arsiv` (
  `arsiv_id` int(11) NOT NULL,
  `kayit_id` int(11) NOT NULL,
  `kategori_id` int(11) NOT NULL,
  `konum_id` int(11) NOT NULL,
  `tur` enum('kayip','bulundu') NOT NULL,
  `baslik` varchar(120) NOT NULL,
  `arsiv_nedeni` enum('teslim_edildi','silindi') NOT NULL,
  `teslim_alan_ad` varchar(100) DEFAULT NULL,
  `arsiv_tarihi` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `kayit_arsiv`
--

INSERT INTO `kayit_arsiv` (`arsiv_id`, `kayit_id`, `kategori_id`, `konum_id`, `tur`, `baslik`, `arsiv_nedeni`, `teslim_alan_ad`, `arsiv_tarihi`) VALUES
(1, 10, 2, 4, 'bulundu', 'Anahtarlık', 'teslim_edildi', 'Can Aydın', '2026-12-19 17:10:27');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `kayit_log`
--

CREATE TABLE `kayit_log` (
  `log_id` int(11) NOT NULL,
  `kayit_id` int(11) NOT NULL,
  `islem` enum('INSERT','UPDATE','DELETE') NOT NULL,
  `zamanlama` enum('BEFORE','AFTER') NOT NULL,
  `eski_durum` varchar(20) DEFAULT NULL,
  `yeni_durum` varchar(20) DEFAULT NULL,
  `ozet` varchar(255) NOT NULL,
  `olusturulma` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `kayit_log`
--

INSERT INTO `kayit_log` (`log_id`, `kayit_id`, `islem`, `zamanlama`, `eski_durum`, `yeni_durum`, `ozet`, `olusturulma`) VALUES
(1, 10, 'UPDATE', 'AFTER', 'acik', 'teslim_edildi', 'Seed: teslim ve arşiv kaydı oluşturuldu', '2026-12-19 17:10:27');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `konumlar`
--

CREATE TABLE `konumlar` (
  `id` int(11) NOT NULL,
  `bolge_kodu` varchar(20) NOT NULL,
  `ad` varchar(120) NOT NULL,
  `alan_tipi` enum('kampus','havalimani') NOT NULL DEFAULT 'kampus'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `konumlar`
--

INSERT INTO `konumlar` (`id`, `bolge_kodu`, `ad`, `alan_tipi`) VALUES
(1, 'TERM-A-SEC', 'Terminal A Güvenlik Kontrolü', 'havalimani'),
(2, 'TERM-B-GATE', 'Terminal B Kapı 14 Bekleme', 'havalimani'),
(3, 'LIB-01', 'Merkez Kütüphane 1. Kat', 'kampus'),
(4, 'CAF-MAIN', 'Öğrenci Yemekhanesi', 'kampus'),
(5, 'ENG-B2', 'Mühendislik Binası B2', 'kampus'),
(6, 'SHUT-STOP', 'Kampüs Ring Durağı', 'kampus');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `kullanicilar`
--

CREATE TABLE `kullanicilar` (
  `id` int(11) NOT NULL,
  `ad_soyad` varchar(100) NOT NULL,
  `eposta` varchar(120) NOT NULL,
  `telefon` varchar(30) NOT NULL,
  `rol` enum('kullanici','gorevli') NOT NULL DEFAULT 'kullanici',
  `olusturma_tarihi` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `kullanicilar`
--

INSERT INTO `kullanicilar` (`id`, `ad_soyad`, `eposta`, `telefon`, `rol`, `olusturma_tarihi`) VALUES
(1, 'Efe Özdemir', 'efe@kampus.edu.tr', '555-101-0001', 'kullanici', '2026-12-19 17:10:27'),
(2, 'Deniz Berkay', 'deniz@kampus.edu.tr', '555-101-0002', 'kullanici', '2026-12-19 17:10:27'),
(3, 'Ada Mısırlı', 'ada@kampus.edu.tr', '555-101-0003', 'gorevli', '2026-12-19 17:10:27'),
(4, 'Kerem Kaya', 'kerem@kampus.edu.tr', '555-101-0004', 'kullanici', '2026-12-19 17:10:27'),
(5, 'Zeynep Arslan', 'zeynep@kampus.edu.tr', '555-101-0005', 'kullanici', '2026-12-19 17:10:27'),
(6, 'Mert Demir', 'mert@kampus.edu.tr', '555-101-0006', 'gorevli', '2026-12-19 17:10:27'),
(7, 'Selin Yılmaz', 'selin@kampus.edu.tr', '555-101-0007', 'kullanici', '2026-12-19 17:10:27'),
(8, 'Burak Şahin', 'burak@kampus.edu.tr', '555-101-0008', 'kullanici', '2026-12-19 17:10:27'),
(9, 'Elif Koç', 'elif@kampus.edu.tr', '555-101-0009', 'kullanici', '2026-12-19 17:10:27'),
(10, 'Can Aydın', 'can@kampus.edu.tr', '555-101-0010', 'kullanici', '2026-12-19 17:10:27');

-- --------------------------------------------------------

--
-- Tablo için tablo yapısı `teslim_kayitlari`
--

CREATE TABLE `teslim_kayitlari` (
  `id` int(11) NOT NULL,
  `kayit_id` int(11) NOT NULL,
  `teslim_alan_ad` varchar(100) NOT NULL,
  `teslim_eden_id` int(11) DEFAULT NULL,
  `not_metni` varchar(255) DEFAULT NULL,
  `teslim_tarihi` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Tablo döküm verisi `teslim_kayitlari`
--

INSERT INTO `teslim_kayitlari` (`id`, `kayit_id`, `teslim_alan_ad`, `teslim_eden_id`, `not_metni`, `teslim_tarihi`) VALUES
(1, 10, 'Can Aydın', 3, 'Kimlik kontrolü ile teslim edildi', '2026-12-19 17:10:27');

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `v_arsiv_ozeti`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `v_arsiv_ozeti` (
`arsiv_nedeni` enum('teslim_edildi','silindi')
,`adet` bigint(21)
);

-- --------------------------------------------------------

--
-- Görünüm yapısı durumu `v_eslesme_panosu`
-- (Asıl görünüm için aşağıya bakın)
--
CREATE TABLE `v_eslesme_panosu` (
`eslesme_id` int(11)
,`kayip` varchar(120)
,`bulunan` varchar(120)
,`guven_skoru` tinyint(3) unsigned
,`durum` enum('aday','onaylandi','reddedildi')
);

--
-- Dökümü yapılmış tablolar için indeksler
--

--
-- Tablo için indeksler `eslesmeler`
--
ALTER TABLE `eslesmeler`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_eslesme_cift` (`kayip_kayit_id`,`bulunan_kayit_id`),
  ADD KEY `fk_eslesme_bulunan` (`bulunan_kayit_id`),
  ADD KEY `fk_eslesme_gorevli` (`eslestiren_id`);

--
-- Tablo için indeksler `kategoriler`
--
ALTER TABLE `kategoriler`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `ad` (`ad`);

--
-- Tablo için indeksler `kayitlar`
--
ALTER TABLE `kayitlar`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_kayit_kullanici` (`kullanici_id`),
  ADD KEY `fk_kayit_kategori` (`kategori_id`),
  ADD KEY `idx_kayitlar_durum_tur` (`durum`,`tur`),
  ADD KEY `idx_kayitlar_konum_tur` (`konum_id`,`tur`);

--
-- Tablo için indeksler `kayit_arsiv`
--
ALTER TABLE `kayit_arsiv`
  ADD PRIMARY KEY (`arsiv_id`);

--
-- Tablo için indeksler `kayit_log`
--
ALTER TABLE `kayit_log`
  ADD PRIMARY KEY (`log_id`);

--
-- Tablo için indeksler `konumlar`
--
ALTER TABLE `konumlar`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `bolge_kodu` (`bolge_kodu`);

--
-- Tablo için indeksler `kullanicilar`
--
ALTER TABLE `kullanicilar`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `eposta` (`eposta`);

--
-- Tablo için indeksler `teslim_kayitlari`
--
ALTER TABLE `teslim_kayitlari`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `kayit_id` (`kayit_id`),
  ADD KEY `fk_teslim_gorevli` (`teslim_eden_id`);

--
-- Dökümü yapılmış tablolar için AUTO_INCREMENT değeri
--

--
-- Tablo için AUTO_INCREMENT değeri `eslesmeler`
--
ALTER TABLE `eslesmeler`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Tablo için AUTO_INCREMENT değeri `kategoriler`
--
ALTER TABLE `kategoriler`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- Tablo için AUTO_INCREMENT değeri `kayitlar`
--
ALTER TABLE `kayitlar`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- Tablo için AUTO_INCREMENT değeri `kayit_arsiv`
--
ALTER TABLE `kayit_arsiv`
  MODIFY `arsiv_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Tablo için AUTO_INCREMENT değeri `kayit_log`
--
ALTER TABLE `kayit_log`
  MODIFY `log_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Tablo için AUTO_INCREMENT değeri `konumlar`
--
ALTER TABLE `konumlar`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- Tablo için AUTO_INCREMENT değeri `kullanicilar`
--
ALTER TABLE `kullanicilar`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- Tablo için AUTO_INCREMENT değeri `teslim_kayitlari`
--
ALTER TABLE `teslim_kayitlari`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_arsiv_ozeti`
--
DROP TABLE IF EXISTS `v_arsiv_ozeti`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_arsiv_ozeti`  AS SELECT `kayit_arsiv`.`arsiv_nedeni` AS `arsiv_nedeni`, count(0) AS `adet` FROM `kayit_arsiv` GROUP BY `kayit_arsiv`.`arsiv_nedeni` ;

-- --------------------------------------------------------

--
-- Görünüm yapısı `v_eslesme_panosu`
--
DROP TABLE IF EXISTS `v_eslesme_panosu`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_eslesme_panosu`  AS SELECT `e`.`id` AS `eslesme_id`, `k1`.`baslik` AS `kayip`, `k2`.`baslik` AS `bulunan`, `e`.`guven_skoru` AS `guven_skoru`, `e`.`durum` AS `durum` FROM ((`eslesmeler` `e` join `kayitlar` `k1` on(`k1`.`id` = `e`.`kayip_kayit_id`)) join `kayitlar` `k2` on(`k2`.`id` = `e`.`bulunan_kayit_id`)) ;

--
-- Dökümü yapılmış tablolar için kısıtlamalar
--

--
-- Tablo kısıtlamaları `eslesmeler`
--
ALTER TABLE `eslesmeler`
  ADD CONSTRAINT `fk_eslesme_bulunan` FOREIGN KEY (`bulunan_kayit_id`) REFERENCES `kayitlar` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_eslesme_gorevli` FOREIGN KEY (`eslestiren_id`) REFERENCES `kullanicilar` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_eslesme_kayip` FOREIGN KEY (`kayip_kayit_id`) REFERENCES `kayitlar` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Tablo kısıtlamaları `kayitlar`
--
ALTER TABLE `kayitlar`
  ADD CONSTRAINT `fk_kayit_kategori` FOREIGN KEY (`kategori_id`) REFERENCES `kategoriler` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_kayit_konum` FOREIGN KEY (`konum_id`) REFERENCES `konumlar` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_kayit_kullanici` FOREIGN KEY (`kullanici_id`) REFERENCES `kullanicilar` (`id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Tablo kısıtlamaları `teslim_kayitlari`
--
ALTER TABLE `teslim_kayitlari`
  ADD CONSTRAINT `fk_teslim_gorevli` FOREIGN KEY (`teslim_eden_id`) REFERENCES `kullanicilar` (`id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_teslim_kayit` FOREIGN KEY (`kayit_id`) REFERENCES `kayitlar` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
