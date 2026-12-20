SET NAMES utf8mb4;

CREATE DATABASE kayip_esya_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_turkish_ci;

USE kayip_esya_db;

CREATE TABLE kullanicilar (
  kullanici_id  INT AUTO_INCREMENT PRIMARY KEY,
  ad            VARCHAR(50)  NOT NULL,
  soyad         VARCHAR(50)  NOT NULL,
  eposta        VARCHAR(100) NOT NULL UNIQUE,
  telefon       VARCHAR(20),
  kayit_tarihi  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE kategoriler (
  kategori_id   INT AUTO_INCREMENT PRIMARY KEY,
  kategori_adi  VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE konumlar (
  konum_id   INT AUTO_INCREMENT PRIMARY KEY,
  konum_adi  VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE kayip_esyalar (
  kayip_id       INT AUTO_INCREMENT PRIMARY KEY,
  kullanici_id   INT NOT NULL,
  kategori_id    INT NOT NULL,
  konum_id       INT,
  esya_adi       VARCHAR(100) NOT NULL,
  renk           VARCHAR(30),
  aciklama       TEXT,
  kayip_tarihi   DATE NOT NULL,
  durum          ENUM('Aranıyor', 'Bulundu', 'İptal') NOT NULL DEFAULT 'Aranıyor',
  FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (kategori_id)  REFERENCES kategoriler(kategori_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (konum_id)     REFERENCES konumlar(konum_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE bulunan_esyalar (
  bulunan_id      INT AUTO_INCREMENT PRIMARY KEY,
  kullanici_id    INT NOT NULL,
  kategori_id     INT NOT NULL,
  konum_id        INT,
  esya_adi        VARCHAR(100) NOT NULL,
  renk            VARCHAR(30),
  aciklama        TEXT,
  bulunma_tarihi  DATE NOT NULL,
  durum           ENUM('Beklemede', 'Teslim Edildi') NOT NULL DEFAULT 'Beklemede',
  FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (kategori_id)  REFERENCES kategoriler(kategori_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (konum_id)     REFERENCES konumlar(konum_id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE eslesme_talepleri (
  kayip_id      INT NOT NULL,
  bulunan_id    INT NOT NULL,
  aciklama      VARCHAR(255),
  talep_tarihi  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  durum         ENUM('Bekliyor', 'Onaylandı', 'Reddedildi') NOT NULL DEFAULT 'Bekliyor',
  PRIMARY KEY (kayip_id, bulunan_id),
  FOREIGN KEY (kayip_id)   REFERENCES kayip_esyalar(kayip_id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (bulunan_id) REFERENCES bulunan_esyalar(bulunan_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE teslimler (
  teslim_id      INT AUTO_INCREMENT PRIMARY KEY,
  kayip_id       INT NOT NULL UNIQUE,
  bulunan_id     INT NOT NULL UNIQUE,
  teslim_tarihi  DATE NOT NULL,
  notlar         VARCHAR(255),
  FOREIGN KEY (kayip_id)   REFERENCES kayip_esyalar(kayip_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (bulunan_id) REFERENCES bulunan_esyalar(bulunan_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE islem_loglari (
  log_id     INT AUTO_INCREMENT PRIMARY KEY,
  tablo_adi  VARCHAR(50)  NOT NULL,
  islem      VARCHAR(20)  NOT NULL,
  kayit_id   INT          NOT NULL,
  aciklama   VARCHAR(255),
  tarih      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
