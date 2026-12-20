<?php
require "baglanti.php";

$mesaj = "";
$hata  = "";

if (isset($_POST["kaydet"])) {
    $kullanici_id = $_POST["kullanici_id"];
    $kategori_id  = $_POST["kategori_id"];
    $konum_id     = $_POST["konum_id"];
    $esya_adi     = trim($_POST["esya_adi"]);
    $renk         = trim($_POST["renk"]);
    $aciklama     = trim($_POST["aciklama"]);
    $tarih        = $_POST["tarih"];

    if ($konum_id == "") { $konum_id = null; }
    if ($renk == "")     { $renk = null; }
    if ($aciklama == "") { $aciklama = null; }

    if ($esya_adi == "" || $kullanici_id == "" || $kategori_id == "" || $tarih == "") {
        $hata = "Lütfen zorunlu alanları doldurun.";
    } else {
        try {
            $sorgu = $db->prepare("CALL sp_bulunan_esya_ekle(?, ?, ?, ?, ?, ?, ?)");
            $sorgu->execute([$kullanici_id, $kategori_id, $konum_id, $esya_adi, $renk, $aciklama, $tarih]);
            $sonuc = $sorgu->fetch();
            $sorgu->closeCursor();
            $mesaj = "Bulunan eşya kaydedildi. Kayıt numarası: " . $sonuc["yeni_bulunan_id"];
        } catch (PDOException $e) {
            $hata = hataMesaji($e);
        }
    }
}

$sorgu = $db->prepare("CALL sp_kullanicilar()");
$sorgu->execute();
$kullanicilar = $sorgu->fetchAll();
$sorgu->closeCursor();

$sorgu = $db->prepare("CALL sp_kategoriler()");
$sorgu->execute();
$kategoriler = $sorgu->fetchAll();
$sorgu->closeCursor();

$sorgu = $db->prepare("CALL sp_konumlar()");
$sorgu->execute();
$konumlar = $sorgu->fetchAll();
$sorgu->closeCursor();
?>
<!DOCTYPE html>
<html lang="tr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Bulunan Eşya Bildir</title>
    <link rel="stylesheet" href="stil.css">
</head>
<body>
<?php include "menu.php"; ?>

<main>
    <h2>Bulunan eşya bildir</h2>

    <?php if ($mesaj != "") { ?>
        <p class="basarili"><?php echo yaz($mesaj); ?></p>
    <?php } ?>
    <?php if ($hata != "") { ?>
        <p class="hata"><?php echo yaz($hata); ?></p>
    <?php } ?>

    <form method="post" class="form">
        <label>Eşya adı *</label>
        <input type="text" name="esya_adi" maxlength="100" required>

        <label>Bulan kişi *</label>
        <select name="kullanici_id" required>
            <option value="">Seçin</option>
            <?php foreach ($kullanicilar as $k) { ?>
                <option value="<?php echo yaz($k["kullanici_id"]); ?>"><?php echo yaz($k["ad_soyad"]); ?></option>
            <?php } ?>
        </select>

        <label>Kategori *</label>
        <select name="kategori_id" required>
            <option value="">Seçin</option>
            <?php foreach ($kategoriler as $k) { ?>
                <option value="<?php echo yaz($k["kategori_id"]); ?>"><?php echo yaz($k["kategori_adi"]); ?></option>
            <?php } ?>
        </select>

        <label>Bulunduğu yer</label>
        <select name="konum_id">
            <option value="">Bilinmiyor</option>
            <?php foreach ($konumlar as $k) { ?>
                <option value="<?php echo yaz($k["konum_id"]); ?>"><?php echo yaz($k["konum_adi"]); ?></option>
            <?php } ?>
        </select>

        <label>Renk</label>
        <input type="text" name="renk" maxlength="30">

        <label>Bulunma tarihi *</label>
        <input type="date" name="tarih" value="<?php echo date("Y-m-d"); ?>" required>

        <label>Açıklama</label>
        <textarea name="aciklama" rows="3"></textarea>

        <button type="submit" name="kaydet">Kaydet</button>
    </form>
</main>
</body>
</html>
