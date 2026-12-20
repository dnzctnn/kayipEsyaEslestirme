SET NAMES utf8mb4;
USE kayip_esya_db;

INSERT INTO kullanicilar (ad, soyad, eposta, telefon) VALUES
  ('Ayşe',   'Yılmaz', 'ayse@example.com',   '0500 000 00 01'),
  ('Mehmet', 'Demir',  'mehmet@example.com', '0500 000 00 02'),
  ('Zeynep', 'Kaya',   'zeynep@example.com', '0500 000 00 03'),
  ('Ali',    'Çelik',  'ali@example.com',    '0500 000 00 04'),
  ('Elif',   'Şahin',  'elif@example.com',   '0500 000 00 05'),
  ('Can',    'Arslan', 'can@example.com',    '0500 000 00 06'),
  ('Derya',  'Koç',    'derya@example.com',  '0500 000 00 07'),
  ('Burak',  'Aydın',  'burak@example.com',  '0500 000 00 08'),
  ('Selin',  'Öztürk', 'selin@example.com',  '0500 000 00 09'),
  ('Emre',   'Doğan',  'emre@example.com',   '0500 000 00 10');

INSERT INTO kategoriler (kategori_adi) VALUES
  ('Elektronik'), ('Cüzdan'), ('Anahtar'), ('Çanta'), ('Kimlik / Kart'),
  ('Giyim'), ('Kitap / Defter'), ('Takı / Saat'), ('Gözlük'), ('Şemsiye');

INSERT INTO konumlar (konum_adi) VALUES
  ('Kütüphane'), ('Yemekhane'), ('Spor Salonu'), ('Otobüs Durağı'), ('A Blok'),
  ('Kantin'), ('B Blok'), ('Laboratuvar'), ('Otopark'), ('Konferans Salonu');

INSERT INTO kayip_esyalar
  (kullanici_id, kategori_id, konum_id, esya_adi, renk, aciklama, kayip_tarihi, durum) VALUES
  (1, 1, 1,  'Telefon',          'Siyah',      'Ekranının köşesi çatlak',     '2026-12-01', 'Aranıyor'),
  (2, 2, 2,  'Deri cüzdan',      'Kahverengi', 'İçinde öğrenci kartı var',    '2026-12-03', 'Bulundu'),
  (3, 3, 3,  'Ev anahtarı',      NULL,         'Üç anahtar, mavi anahtarlık', '2026-12-05', 'Aranıyor'),
  (4, 4, 4,  'Sırt çantası',     'Lacivert',   'İçinde defterler var',        '2026-12-08', 'Aranıyor'),
  (5, 6, 5,  'Mont',             'Siyah',      'Kapüşonlu',                   '2026-11-10', 'Bulundu'),
  (6, 7, 1,  'Matematik kitabı', 'Mavi',       'İlk sayfasında isim yazıyor', '2026-11-12', 'Bulundu'),
  (7, 8, 3,  'Kol saati',        'Gümüş',      'Metal kordonlu',              '2026-11-14', 'Bulundu'),
  (8, 9, 1,  'Gözlük',           'Siyah',      'Kahverengi kutusunda',        '2026-11-16', 'Bulundu'),
  (9, 10, 4, 'Şemsiye',          'Kırmızı',    'Katlanabilir',                '2026-11-18', 'Bulundu'),
  (1, 5, 2,  'Öğrenci kartı',    NULL,         'Şeffaf kılıf içinde',         '2026-11-20', 'Bulundu'),
  (2, 1, 8,  'Kulaklık',         'Beyaz',      'Kablosuz, kutusuyla',         '2026-11-22', 'Bulundu'),
  (3, 4, 6,  'Spor çantası',     'Gri',        'İçinde havlu var',            '2026-11-24', 'Bulundu'),
  (4, 3, 9,  'Araba anahtarı',   'Siyah',      'Deri anahtarlıklı',           '2026-11-26', 'Bulundu'),
  (6, 1, 1,  'Tablet',           'Gri',        'Kılıfı yok',                  '2026-12-10', 'Aranıyor');

INSERT INTO bulunan_esyalar
  (kullanici_id, kategori_id, konum_id, esya_adi, renk, aciklama, bulunma_tarihi, durum) VALUES
  (5, 1, 1,   'Cep telefonu',      'Siyah',      'Masanın üzerinde bulundu',  '2026-12-02', 'Beklemede'),
  (3, 2, 2,   'Cüzdan',            'Kahverengi', 'Kasanın yanında bulundu',   '2026-12-03', 'Teslim Edildi'),
  (1, 3, 5,   'Anahtarlık',        'Mavi',       'Koridorda bulundu',         '2026-12-06', 'Beklemede'),
  (2, 4, 4,   'El çantası',        'Kırmızı',    'Bankın üzerinde bulundu',   '2026-12-09', 'Beklemede'),
  (6, 6, 5,   'Siyah mont',        'Siyah',      'Askıda unutulmuş',          '2026-11-11', 'Teslim Edildi'),
  (7, 7, 1,   'Ders kitabı',       'Mavi',       'Rafın yanında bulundu',     '2026-11-13', 'Teslim Edildi'),
  (8, 8, 3,   'Saat',              'Gümüş',      'Soyunma odasında bulundu',  '2026-11-15', 'Teslim Edildi'),
  (9, 9, 1,   'Numaralı gözlük',   'Siyah',      'Masada kutusuyla bulundu',  '2026-11-17', 'Teslim Edildi'),
  (10, 10, 4, 'Şemsiye',           'Kırmızı',    'Bankın altında bulundu',    '2026-11-19', 'Teslim Edildi'),
  (4, 5, 2,   'Öğrenci kartı',     NULL,         'Tepsi alanında bulundu',    '2026-11-21', 'Teslim Edildi'),
  (5, 1, 8,   'Kablosuz kulaklık', 'Beyaz',      'Deney masasında bulundu',   '2026-11-23', 'Teslim Edildi'),
  (10, 4, 6,  'Spor çantası',      'Gri',        'Sandalyede bulundu',        '2026-11-25', 'Teslim Edildi'),
  (8, 3, 9,   'Araba anahtarı',    'Siyah',      'Yerde bulundu',             '2026-11-27', 'Teslim Edildi'),
  (10, 1, 1,  'Tablet',            'Gri',        'Çalışma masasında bulundu', '2026-12-11', 'Beklemede');

INSERT INTO eslesme_talepleri (kayip_id, bulunan_id, aciklama, talep_tarihi, durum) VALUES
  (1, 1,   'Siyah telefon benim olabilir',            '2026-12-02 14:20:00', 'Bekliyor'),
  (1, 14,  'Telefonla aynı gün kaybolmuş olabilir',   '2026-12-12 10:05:00', 'Reddedildi'),
  (3, 3,   'Anahtarlıkta üç anahtar varsa benimdir',  '2026-12-06 16:40:00', 'Bekliyor'),
  (4, 4,   'Çantanın rengini tam hatırlamıyorum',     '2026-12-09 12:15:00', 'Reddedildi'),
  (14, 14, 'Gri tablet, kılıfı yok',                  '2026-12-11 18:30:00', 'Bekliyor'),
  (2, 2,   'İçinde öğrenci kartım var',               '2026-12-03 15:00:00', 'Onaylandı'),
  (5, 5,   'Kapüşonlu siyah mont',                    '2026-11-11 17:10:00', 'Onaylandı'),
  (6, 6,   'İlk sayfada adım yazıyor',                '2026-11-13 11:45:00', 'Onaylandı'),
  (7, 7,   'Metal kordonlu gümüş saat',               '2026-11-15 09:30:00', 'Onaylandı'),
  (8, 8,   'Kahverengi kutulu gözlük',                '2026-11-17 13:20:00', 'Onaylandı'),
  (9, 9,   'Katlanabilir kırmızı şemsiye',            '2026-11-19 10:00:00', 'Onaylandı'),
  (10, 10, 'Kartın üzerinde fotoğrafım var',          '2026-11-21 14:50:00', 'Onaylandı'),
  (11, 11, 'Kablosuz beyaz kulaklık',                 '2026-11-23 16:00:00', 'Onaylandı'),
  (12, 12, 'İçinde havlu olmalı',                     '2026-11-25 12:30:00', 'Onaylandı'),
  (13, 13, 'Deri anahtarlıklı araba anahtarı',        '2026-11-27 08:45:00', 'Onaylandı');

INSERT INTO teslimler (kayip_id, bulunan_id, teslim_tarihi, notlar) VALUES
  (2, 2,   '2026-12-04', 'Kimlik kontrolü yapıldı'),
  (5, 5,   '2026-11-12', 'Cebindeki eşyalar soruldu'),
  (6, 6,   '2026-11-14', 'İçindeki isim doğrulandı'),
  (7, 7,   '2026-11-16', 'Sahibi saati tarif etti'),
  (8, 8,   '2026-11-18', 'Kutusu tarif edildi'),
  (9, 9,   '2026-11-20', NULL),
  (10, 10, '2026-11-22', 'Karttaki fotoğraf kontrol edildi'),
  (11, 11, '2026-11-24', 'Telefonla eşleştirilerek doğrulandı'),
  (12, 12, '2026-11-26', 'İçindekiler soruldu'),
  (13, 13, '2026-11-28', 'Araçta denendi');

INSERT INTO islem_loglari (tablo_adi, islem, kayit_id, aciklama, tarih) VALUES
  ('kayip_esyalar', 'UPDATE', 5,  'Aranıyor -> Bulundu', '2026-11-12 14:00:00'),
  ('kayip_esyalar', 'UPDATE', 6,  'Aranıyor -> Bulundu', '2026-11-14 14:00:00'),
  ('kayip_esyalar', 'UPDATE', 7,  'Aranıyor -> Bulundu', '2026-11-16 14:00:00'),
  ('kayip_esyalar', 'UPDATE', 8,  'Aranıyor -> Bulundu', '2026-11-18 14:00:00'),
  ('kayip_esyalar', 'UPDATE', 9,  'Aranıyor -> Bulundu', '2026-11-20 14:00:00'),
  ('kayip_esyalar', 'UPDATE', 10, 'Aranıyor -> Bulundu', '2026-11-22 14:00:00'),
  ('kayip_esyalar', 'UPDATE', 11, 'Aranıyor -> Bulundu', '2026-11-24 14:00:00'),
  ('kayip_esyalar', 'UPDATE', 12, 'Aranıyor -> Bulundu', '2026-11-26 14:00:00'),
  ('kayip_esyalar', 'UPDATE', 13, 'Aranıyor -> Bulundu', '2026-11-28 14:00:00'),
  ('kayip_esyalar', 'UPDATE', 2,  'Aranıyor -> Bulundu', '2026-12-04 14:00:00');
