<?php
// Projenize göre değiştireceğiniz TEK dosya budur.

// true: örnek ekranlar, veritabanı gerekmez. Procedure'leriniz hazır olunca false yapın.
const DEMO = true;

// 06_users.sql dosyasında oluşturduğunuz sınırlı yetkili kullanıcıyı yazın (root değil).
// MAMP'te MySQL portu genelde 8889 (Mac) veya 3306'dır (Windows).
const DB_HOST = '127.0.0.1';
const DB_PORT = 3306;
const DB_AD   = '';
const DB_KULLANICI = '';
const DB_SIFRE = '';

/*
 * Her ekran işlemi için:
 *   proc    -> sizin yazdığınız procedure'ün adı
 *   alanlar -> procedure'e gönderilecek değerler, procedure'ün parametre SIRASIYLA.
 *              [etiket, tür, zorunlu mu, (secim türünde) seçenekleri getiren işlem]
 *              türler: text, textarea, date, secim
 *
 * Alan ekleyip çıkarabilirsiniz; formlar buradan kendiliğinden oluşur.
 * Liste sayfaları da procedure hangi sütunları döndürürse onları gösterir.
 * Kural: satırında buton olan listelerde İLK sütun kaydın numarası (id) olmalı.
 * Seçenek getiren işlemlerde ilk sütun id, ikinci sütun görünen ad olmalı.
 */
const ISLEMLER = [
    // Listeler
    'ozet'        => ['proc' => '', 'alanlar' => []],   // tek satır, her sütun bir sayı kartı
    'kategoriler' => ['proc' => '', 'alanlar' => []],
    'esyalar'     => ['proc' => '', 'alanlar' => [
        'kategori' => ['Kategori', 'secim', false, 'kategoriler'],
    ]],
    'eslesmeler'  => ['proc' => '', 'alanlar' => []],
    'bekleyenler' => ['proc' => '', 'alanlar' => []],   // onaylanmış, teslim edilmemiş
    'arsiv'       => ['proc' => '', 'alanlar' => []],

    // Kayıt işlemleri
    'kayip_ekle' => ['proc' => '', 'alanlar' => [
        'ad'       => ['Eşyanın adı', 'text', true],
        'kategori' => ['Kategori', 'secim', true, 'kategoriler'],
        'tarih'    => ['Kaybolduğu tarih', 'date', true],
        'aciklama' => ['Açıklama', 'textarea', false],
    ]],
    'bulunan_ekle' => ['proc' => '', 'alanlar' => [
        'ad'       => ['Eşyanın adı', 'text', true],
        'kategori' => ['Kategori', 'secim', true, 'kategoriler'],
        'tarih'    => ['Bulunduğu tarih', 'date', true],
        'aciklama' => ['Açıklama', 'textarea', false],
    ]],

    // Satır butonları: procedure'e yalnızca satırın numarası gider
    'eslesme_onayla'  => ['proc' => '', 'alanlar' => ['id' => ['Kayıt no', 'text', true]]],
    'eslesme_reddet'  => ['proc' => '', 'alanlar' => ['id' => ['Kayıt no', 'text', true]]],
    'teslim_et'       => ['proc' => '', 'alanlar' => ['id' => ['Kayıt no', 'text', true]]],
];
