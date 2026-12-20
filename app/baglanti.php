<?php
$sunucu = "localhost";
$port   = 3306;
$vt_adi = "kayip_esya_db";

$kullanici = "kayip_esya_kullanici";
$sifre     = "Odev1234!";

try {
    $db = new PDO("mysql:host=$sunucu;port=$port;dbname=$vt_adi;charset=utf8mb4", $kullanici, $sifre);
    $db->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $db->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
} catch (PDOException $e) {
    die("Veri tabanına bağlanılamadı: " . $e->getMessage());
}

function yaz($metin)
{
    return htmlspecialchars($metin ?? "", ENT_QUOTES, "UTF-8");
}

function hataMesaji($e)
{
    if (isset($e->errorInfo[1]) && $e->errorInfo[1] == 1644) {
        return $e->errorInfo[2];
    }
    if (isset($e->errorInfo[1]) && $e->errorInfo[1] == 1062) {
        return "Bu kayıt zaten var.";
    }
    return "İşlem yapılamadı. Bilgileri kontrol edin.";
}
