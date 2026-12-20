<?php
require __DIR__ . '/ortak.php';
ust('Ana sayfa');
echo '<div class="kartlar">';
foreach (listele('ozet')[0] ?? [] as $ad => $sayi) {
    echo '<div class="kart"><b>' . e($sayi) . '</b><span>' . e(str_replace('_', ' ', $ad)) . '</span></div>';
}
echo '</div><p class="baglantilar"><a href="kayip.php">Eşyamı kaybettim</a><a href="bulunan.php">Eşya buldum</a></p>';
alt();
