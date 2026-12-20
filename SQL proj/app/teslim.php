<?php
require __DIR__ . '/ortak.php';
$hata = gonderimi_isle(['teslim_et']);
ust('Teslim ve arşiv', $hata);
echo '<h2>Teslim bekleyenler</h2>';
tablo_ciz(listele('bekleyenler'), 'Teslim bekleyen eşya yok.', ['teslim_et' => 'Teslim et']);
echo '<h2>Arşiv</h2>';
tablo_ciz(listele('arsiv'), 'Arşivde kayıt yok.');
alt();
