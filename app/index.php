<?php
require "baglanti.php";

$mesaj = "";
$hata  = "";

if (isset($_POST["teslim"])) {
    $notlar = trim($_POST["notlar"]);
    if ($notlar == "") {
        $notlar = null;
    }
    try {
        $sorgu = $db->prepare("CALL sp_esya_teslim_et(?, ?, ?)");
        $sorgu->execute([$_POST["kayip_id"], $_POST["bulunan_id"], $notlar]);
        $mesaj = "Eşya sahibine teslim edildi.";
    } catch (PDOException $e) {
        $hata = hataMesaji($e);
    }
}

if (isset($_POST["iptal"])) {
    try {
        $sorgu = $db->prepare("CALL sp_kayip_ilan_iptal(?)");
        $sorgu->execute([$_POST["kayip_id"]]);
        $mesaj = "İlan iptal edildi.";
    } catch (PDOException $e) {
        $hata = hataMesaji($e);
    }
}

$sorgu = $db->prepare("CALL sp_olasi_eslesmeler()");
$sorgu->execute();
$eslesmeler = $sorgu->fetchAll();
$sorgu->closeCursor();

$sorgu = $db->prepare("CALL sp_aranan_esyalar()");
$sorgu->execute();
$arananlar = $sorgu->fetchAll();
$sorgu->closeCursor();
?>
<!DOCTYPE html>
<html lang="tr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Kayıp Eşya Bulma Sistemi</title>
    <link rel="stylesheet" href="stil.css">
</head>
<body>
<?php include "menu.php"; ?>

<main>
    <?php if ($mesaj != "") { ?>
        <p class="basarili"><?php echo yaz($mesaj); ?></p>
    <?php } ?>
    <?php if ($hata != "") { ?>
        <p class="hata"><?php echo yaz($hata); ?></p>
    <?php } ?>

    <h2>Olası eşleşmeler</h2>
    <p class="aciklama">Aynı kategoride, kayıptan sonra bulunmuş ve rengi uyan eşyalar.</p>

    <?php if (count($eslesmeler) == 0) { ?>
        <p class="bos">Şu an eşleşen eşya yok.</p>
    <?php } else { ?>
        <table>
            <tr>
                <th>Kayıp eşya</th>
                <th>Bulunan eşya</th>
                <th>Kategori</th>
                <th>Bulunduğu yer</th>
                <th>Eşya sahibi</th>
                <th>Teslim</th>
            </tr>
            <?php foreach ($eslesmeler as $satir) { ?>
                <tr>
                    <td><?php echo yaz($satir["kayip_esya"]); ?> (<?php echo yaz($satir["kayip_renk"] ?? "renk yok"); ?>)</td>
                    <td><?php echo yaz($satir["bulunan_esya"]); ?> (<?php echo yaz($satir["bulunan_renk"] ?? "renk yok"); ?>)</td>
                    <td><?php echo yaz($satir["kategori_adi"]); ?></td>
                    <td><?php echo yaz($satir["bulunan_yer"] ?? "Bilinmiyor"); ?></td>
                    <td><?php echo yaz($satir["esya_sahibi"]); ?><br><small><?php echo yaz($satir["sahip_telefon"]); ?></small></td>
                    <td>
                        <form method="post" onsubmit="return confirm('Eşya sahibine teslim edildi mi?');">
                            <input type="hidden" name="kayip_id" value="<?php echo yaz($satir["kayip_id"]); ?>">
                            <input type="hidden" name="bulunan_id" value="<?php echo yaz($satir["bulunan_id"]); ?>">
                            <input type="text" name="notlar" placeholder="Not (isteğe bağlı)" maxlength="255">
                            <button type="submit" name="teslim">Teslim et</button>
                        </form>
                    </td>
                </tr>
            <?php } ?>
        </table>
    <?php } ?>

    <h2>Aranan eşyalar</h2>

    <?php if (count($arananlar) == 0) { ?>
        <p class="bos">Aranan eşya yok.</p>
    <?php } else { ?>
        <table>
            <tr>
                <th>No</th>
                <th>Eşya</th>
                <th>Renk</th>
                <th>Kategori</th>
                <th>Kaybolduğu yer</th>
                <th>Kayıp tarihi</th>
                <th>Sahibi</th>
                <th>İşlem</th>
            </tr>
            <?php foreach ($arananlar as $satir) { ?>
                <tr>
                    <td><?php echo yaz($satir["kayip_id"]); ?></td>
                    <td><?php echo yaz($satir["esya_adi"]); ?></td>
                    <td><?php echo yaz($satir["renk"] ?? "-"); ?></td>
                    <td><?php echo yaz($satir["kategori_adi"]); ?></td>
                    <td><?php echo yaz($satir["konum_adi"] ?? "Bilinmiyor"); ?></td>
                    <td><?php echo date("d.m.Y", strtotime($satir["kayip_tarihi"])); ?></td>
                    <td><?php echo yaz($satir["sahibi"]); ?></td>
                    <td>
                        <form method="post" onsubmit="return confirm('Bu ilan iptal edilsin mi?');">
                            <input type="hidden" name="kayip_id" value="<?php echo yaz($satir["kayip_id"]); ?>">
                            <button type="submit" name="iptal" class="ikincil">İptal et</button>
                        </form>
                    </td>
                </tr>
            <?php } ?>
        </table>
    <?php } ?>
</main>
</body>
</html>
