<?php
require "baglanti.php";

$mesaj = "";
$hata  = "";

if (isset($_POST["talep_olustur"])) {
    $kayip_id   = $_POST["kayip_id"];
    $bulunan_id = $_POST["bulunan_id"];
    $aciklama   = trim($_POST["aciklama"]);
    if ($aciklama == "") {
        $aciklama = null;
    }

    if ($kayip_id == "" || $bulunan_id == "") {
        $hata = "Lütfen kayıp ilanını ve bulunan eşyayı seçin.";
    } else {
        try {
            $sorgu = $db->prepare("CALL sp_talep_olustur(?, ?, ?)");
            $sorgu->execute([$kayip_id, $bulunan_id, $aciklama]);
            $mesaj = "Eşleşme talebi oluşturuldu.";
        } catch (PDOException $e) {
            $hata = hataMesaji($e);
        }
    }
}

if (isset($_POST["onayla"]) || isset($_POST["reddet"])) {
    $yeni_durum = "Onaylandı";
    if (isset($_POST["reddet"])) {
        $yeni_durum = "Reddedildi";
    }
    try {
        $sorgu = $db->prepare("CALL sp_talep_durum_guncelle(?, ?, ?)");
        $sorgu->execute([$_POST["kayip_id"], $_POST["bulunan_id"], $yeni_durum]);
        $mesaj = "Talep durumu güncellendi: " . $yeni_durum;
    } catch (PDOException $e) {
        $hata = hataMesaji($e);
    }
}

$sorgu = $db->prepare("CALL sp_aranan_esyalar()");
$sorgu->execute();
$arananlar = $sorgu->fetchAll();
$sorgu->closeCursor();

$sorgu = $db->prepare("CALL sp_bekleyen_bulunan_esyalar()");
$sorgu->execute();
$bekleyenler = $sorgu->fetchAll();
$sorgu->closeCursor();

$sorgu = $db->prepare("CALL sp_talepler()");
$sorgu->execute();
$talepler = $sorgu->fetchAll();
$sorgu->closeCursor();
?>
<!DOCTYPE html>
<html lang="tr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Eşleşme Talepleri</title>
    <link rel="stylesheet" href="stil.css">
</head>
<body>
<?php include "menu.php"; ?>

<main>
    <h2>Eşleşme talebi oluştur</h2>
    <p class="aciklama">Eşyasını kaybeden kişi, bulunan bir eşyanın kendisine ait olabileceğini bildirir. Bir ilan birden fazla eşya için, bir eşya da birden fazla ilan için talep alabilir.</p>

    <?php if ($mesaj != "") { ?>
        <p class="basarili"><?php echo yaz($mesaj); ?></p>
    <?php } ?>
    <?php if ($hata != "") { ?>
        <p class="hata"><?php echo yaz($hata); ?></p>
    <?php } ?>

    <form method="post" class="form">
        <label>Kayıp ilanı *</label>
        <select name="kayip_id" required>
            <option value="">Seçin</option>
            <?php foreach ($arananlar as $k) { ?>
                <option value="<?php echo yaz($k["kayip_id"]); ?>">
                    <?php echo yaz($k["esya_adi"] . " (" . $k["kategori_adi"] . ") - " . $k["sahibi"]); ?>
                </option>
            <?php } ?>
        </select>

        <label>Bulunan eşya *</label>
        <select name="bulunan_id" required>
            <option value="">Seçin</option>
            <?php foreach ($bekleyenler as $b) { ?>
                <option value="<?php echo yaz($b["bulunan_id"]); ?>">
                    <?php echo yaz($b["esya_adi"] . " (" . $b["kategori_adi"] . ") - " . date("d.m.Y", strtotime($b["bulunma_tarihi"]))); ?>
                </option>
            <?php } ?>
        </select>

        <label>Açıklama</label>
        <input type="text" name="aciklama" maxlength="255" placeholder="Eşyanın size ait olduğunu gösteren bilgi">

        <button type="submit" name="talep_olustur">Talep oluştur</button>
    </form>

    <h2>Bütün talepler</h2>

    <?php if (count($talepler) == 0) { ?>
        <p class="bos">Henüz talep yok.</p>
    <?php } else { ?>
        <table>
            <tr>
                <th>Kayıp eşya</th>
                <th>Bulunan eşya</th>
                <th>Talep eden</th>
                <th>Açıklama</th>
                <th>Tarih</th>
                <th>Durum</th>
                <th>İşlem</th>
            </tr>
            <?php foreach ($talepler as $satir) { ?>
                <tr>
                    <td><?php echo yaz($satir["kayip_esya"]); ?></td>
                    <td><?php echo yaz($satir["bulunan_esya"]); ?></td>
                    <td><?php echo yaz($satir["talep_eden"]); ?></td>
                    <td><?php echo yaz($satir["aciklama"] ?? "-"); ?></td>
                    <td><?php echo date("d.m.Y H:i", strtotime($satir["talep_tarihi"])); ?></td>
                    <td><?php echo yaz($satir["durum"]); ?></td>
                    <td>
                        <?php if ($satir["durum"] == "Bekliyor") { ?>
                            <form method="post">
                                <input type="hidden" name="kayip_id" value="<?php echo yaz($satir["kayip_id"]); ?>">
                                <input type="hidden" name="bulunan_id" value="<?php echo yaz($satir["bulunan_id"]); ?>">
                                <button type="submit" name="onayla">Onayla</button>
                                <button type="submit" name="reddet" class="ikincil">Reddet</button>
                            </form>
                        <?php } else { ?>
                            -
                        <?php } ?>
                    </td>
                </tr>
            <?php } ?>
        </table>
    <?php } ?>
</main>
</body>
</html>
