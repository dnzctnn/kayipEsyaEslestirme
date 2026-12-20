SET NAMES utf8mb4;
USE kayip_esya_db;

CALL sp_aranan_esyalar();
CALL sp_olasi_eslesmeler();
CALL sp_bulunan_esya_ara('telefon');
CALL sp_kategori_kayip_sayilari();
CALL sp_teslim_edilenler();
CALL sp_cok_kayip_olan_konumlar();
CALL sp_ilani_olmayan_kullanicilar();
CALL sp_bekleyen_bulunan_esyalar();
CALL sp_talepler();

CALL sp_talep_olustur(14, 1, 'Örnek talep');
CALL sp_talep_durum_guncelle(1, 1, 'Onaylandı');
CALL sp_kayip_esya_ekle(5, 1, 3, 'Powerbank', 'Beyaz', 'Spor salonunda kaybettim', CURDATE());
CALL sp_kayip_ilan_iptal(4);
CALL sp_esya_teslim_et(14, 14, 'Seri numarası kontrol edildi');
CALL sp_kategori_sil(10, 6);
