<?php
require __DIR__ . '/ortak.php';
$hata = gonderimi_isle(['eslesme_onayla', 'eslesme_reddet']);
ust('Eşleşmeler', $hata);
tablo_ciz(listele('eslesmeler'), 'Bekleyen eşleşme yok.', ['eslesme_onayla' => 'Onayla', 'eslesme_reddet' => 'Reddet']);
alt();
