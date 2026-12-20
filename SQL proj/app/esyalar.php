<?php
require __DIR__ . '/ortak.php';
ust('Eşyalar');
if (ISLEMLER['esyalar']['alanlar']) {
    echo '<form method="get" class="filtre">';
    alanlari_ciz('esyalar', $_GET);
    echo '<button>Filtrele</button></form>';
}
tablo_ciz(listele('esyalar', $_GET), 'Bu filtreye uyan eşya yok.');
alt();
