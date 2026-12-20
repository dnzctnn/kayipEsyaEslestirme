<?php
require "baglanti.php";

$kelime = "";
if (isset($_GET["kelime"])) {
    $kelime = trim($_GET["kelime"]);
}

$sorgu = $db->prepare("CALL sp_bulunan_esya_ara(?)");
$sorgu->execute([$kelime]);
$bulunanlar = $sorgu->fetchAll();
$sorgu->closeCursor();
?>
<!DOCTYPE html>
<html lang="tr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Bulunan Eşyalarda Ara</title>
    <link rel="stylesheet" href="stil.css">
</head>
<body>
<?php include "menu.php"; ?>

<main>
    <h2>Bulunan eşyalarda ara</h2>

    <form method="get" class="arama">
        <input type="text" name="kelime" value="<?php echo yaz($kelime); ?>" placeholder="Örnek: telefon" maxlength="100">
        <button type="submit">Ara</button>
    </form>

    <?php if (count($bulunanlar) == 0) { ?>
        <p class="bos">Aramaya uyan eşya bulunamadı.</p>
    <?php } else { ?>
        <p class="aciklama"><?php echo count($bulunanlar); ?> kayıt bulundu.</p>
        <table>
            <tr>
                <th>No</th>
                <th>Eşya</th>
                <th>Renk</th>
                <th>Açıklama</th>
                <th>Bulunma tarihi</th>
                <th>Durum</th>
            </tr>
            <?php foreach ($bulunanlar as $satir) { ?>
                <tr>
                    <td><?php echo yaz($satir["bulunan_id"]); ?></td>
                    <td><?php echo yaz($satir["esya_adi"]); ?></td>
                    <td><?php echo yaz($satir["renk"] ?? "-"); ?></td>
                    <td><?php echo yaz($satir["aciklama"] ?? "-"); ?></td>
                    <td><?php echo date("d.m.Y", strtotime($satir["bulunma_tarihi"])); ?></td>
                    <td><?php echo yaz($satir["durum"]); ?></td>
                </tr>
            <?php } ?>
        </table>
    <?php } ?>
</main>
</body>
</html>
