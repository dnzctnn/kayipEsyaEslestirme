<?php
// Veritabanı bağlantısı ve bütün sayfaların kullandığı yardımcı fonksiyonlar.
require __DIR__ . '/ayarlar.php';
session_start();

if (DEMO) {
    require __DIR__ . '/demo.php';
}

class IslemHatasi extends Exception {}

// Ekrana yazılan her değer buradan geçer (HTML/JS enjeksiyonunu önler).
function e($deger): string
{
    return htmlspecialchars((string) $deger, ENT_QUOTES, 'UTF-8');
}

function baglanti(): PDO
{
    static $pdo = null;
    if ($pdo === null) {
        $pdo = new PDO(
            'mysql:host=' . DB_HOST . ';port=' . DB_PORT . ';dbname=' . DB_AD . ';charset=utf8mb4',
            DB_KULLANICI,
            DB_SIFRE,
            [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]
        );
    }
    return $pdo;
}

// Arayüzün veritabanına ulaştığı tek yer: yalnızca CALL gönderir.
function cagir(string $islem, array $girdi = []): array
{
    $tanim = ISLEMLER[$islem];
    $degerler = [];
    foreach ($tanim['alanlar'] as $ad => $alan) {
        $deger = trim((string) ($girdi[$ad] ?? ''));
        if ($deger === '' && $alan[2]) {
            throw new IslemHatasi($alan[0] . ' boş bırakılamaz.');
        }
        $degerler[$ad] = $deger === '' ? null : $deger;
    }

    if (DEMO) {
        return demo_cagir($islem, $degerler);
    }
    if (!preg_match('/^\w+$/', $tanim['proc'])) {
        throw new IslemHatasi("ayarlar.php içinde '$islem' için procedure adı yazılmamış.");
    }

    $isaretler = implode(', ', array_fill(0, count($degerler), '?'));
    try {
        $sorgu = baglanti()->prepare("CALL {$tanim['proc']}($isaretler)");
        $sorgu->execute(array_values($degerler));
        $satirlar = $sorgu->columnCount() > 0 ? $sorgu->fetchAll() : [];
        while ($sorgu->nextRowset()) {
            // CALL'dan sonra kalan sonuçlar okunmazsa sıradaki çağrı hata verir.
        }
        return $satirlar;
    } catch (PDOException $hata) {
        // 45000: trigger veya procedure içinde SIGNAL ile verilen mesaj
        if ($hata->getCode() === '45000') {
            throw new IslemHatasi($hata->errorInfo[2]);
        }
        throw new IslemHatasi('Veritabanı hatası: ' . $hata->getMessage());
    }
}

// Listeleme: hata olursa sayfayı bozmadan mesaj gösterir.
function listele(string $islem, array $girdi = []): array
{
    try {
        return cagir($islem, $girdi);
    } catch (IslemHatasi $hata) {
        echo '<p class="mesaj hata">' . e($hata->getMessage()) . '</p>';
        return [];
    }
}

// Form gönderildiyse işlemi yapar, sonra sayfayı yeniler (F5 ile çift kayıt olmasın).
function gonderimi_isle(array $izinliler): ?string
{
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        return null;
    }
    $islem = $_POST['islem'] ?? '';
    if (!in_array($islem, $izinliler, true)
        || !hash_equals($_SESSION['anahtar'] ?? '', (string) ($_POST['anahtar'] ?? ''))) {
        return 'Geçersiz istek. Sayfayı yenileyip tekrar deneyin.';
    }
    try {
        cagir($islem, $_POST);
    } catch (IslemHatasi $hata) {
        return $hata->getMessage();
    }
    $_SESSION['bilgi'] = 'İşlem tamamlandı.';
    header('Location: ' . basename($_SERVER['SCRIPT_NAME']));
    exit;
}

function gizli_alanlar(string $islem): string
{
    $_SESSION['anahtar'] = $_SESSION['anahtar'] ?? bin2hex(random_bytes(16));
    return '<input type="hidden" name="islem" value="' . e($islem) . '">'
        . '<input type="hidden" name="anahtar" value="' . e($_SESSION['anahtar']) . '">';
}

function alanlari_ciz(string $islem, array $degerler): void
{
    foreach (ISLEMLER[$islem]['alanlar'] as $ad => $alan) {
        [$etiket, $tur, $zorunlu] = $alan;
        $deger = $degerler[$ad] ?? '';
        $ortak = 'id="' . e($ad) . '" name="' . e($ad) . '"' . ($zorunlu ? ' required' : '');
        echo '<div class="alan"><label for="' . e($ad) . '">' . e($etiket) . '</label>';
        if ($tur === 'secim') {
            echo "<select $ortak><option value=\"\">" . ($zorunlu ? 'Seçin' : 'Hepsi') . '</option>';
            foreach (listele($alan[3]) as $satir) {
                [$id, $gorunen] = array_values($satir);
                $secili = (string) $id === (string) $deger ? ' selected' : '';
                echo '<option value="' . e($id) . "\"$secili>" . e($gorunen) . '</option>';
            }
            echo '</select>';
        } elseif ($tur === 'textarea') {
            echo "<textarea $ortak rows=\"4\">" . e($deger) . '</textarea>';
        } else {
            echo '<input type="' . e($tur) . "\" $ortak value=\"" . e($deger) . '">';
        }
        echo '</div>';
    }
}

// Sütun başlıkları procedure'ün döndürdüğü sütun adlarından gelir.
function tablo_ciz(array $satirlar, string $bosMesaj, array $butonlar = []): void
{
    if (!$satirlar) {
        echo '<p class="bos">' . e($bosMesaj) . '</p>';
        return;
    }
    echo '<div class="tablo"><table><thead><tr>';
    foreach (array_keys($satirlar[0]) as $sutun) {
        echo '<th>' . e(str_replace('_', ' ', $sutun)) . '</th>';
    }
    echo ($butonlar ? '<th>İşlem</th>' : '') . '</tr></thead><tbody>';
    foreach ($satirlar as $satir) {
        echo '<tr>';
        foreach ($satir as $deger) {
            echo '<td>' . e($deger ?? '-') . '</td>';
        }
        if ($butonlar) {
            echo '<td class="islemler">';
            foreach ($butonlar as $islem => $yazi) {
                echo '<form method="post">' . gizli_alanlar($islem)
                    . '<input type="hidden" name="id" value="' . e(reset($satir)) . '">'
                    . '<button class="' . e($islem) . '">' . e($yazi) . '</button></form>';
            }
            echo '</td>';
        }
        echo '</tr>';
    }
    echo '</tbody></table></div>';
}

function ust(string $baslik, ?string $hata = null): void
{
    $sayfalar = [
        'index.php' => 'Ana sayfa', 'kayip.php' => 'Kayıp bildir', 'bulunan.php' => 'Bulunan ekle',
        'esyalar.php' => 'Eşyalar', 'eslesmeler.php' => 'Eşleşmeler', 'teslim.php' => 'Teslim ve arşiv',
    ];
    $simdiki = basename($_SERVER['SCRIPT_NAME']);
    echo '<!DOCTYPE html><html lang="tr"><head><meta charset="utf-8">'
        . '<meta name="viewport" content="width=device-width, initial-scale=1">'
        . '<title>' . e($baslik) . ' | Kampüs Kayıp Eşya</title><link rel="stylesheet" href="stil.css"></head><body>'
        . '<header><strong>Kampüs Kayıp Eşya</strong><nav>';
    foreach ($sayfalar as $dosya => $ad) {
        echo '<a href="' . $dosya . '"' . ($dosya === $simdiki ? ' aria-current="page"' : '') . '>' . e($ad) . '</a>';
    }
    echo '</nav></header><main>';
    if (DEMO) {
        echo '<p class="mesaj demo">Demo modu: veriler uydurma, veritabanına bağlı değil.</p>';
    }
    echo '<h1>' . e($baslik) . '</h1>';
    if ($hata !== null) {
        echo '<p class="mesaj hata" role="alert">' . e($hata) . '</p>';
    }
    if (isset($_SESSION['bilgi'])) {
        echo '<p class="mesaj bilgi" role="status">' . e($_SESSION['bilgi']) . '</p>';
        unset($_SESSION['bilgi']);
    }
}

function alt(): void
{
    echo '</main></body></html>';
}

// Kayıp ve bulunan sayfaları aynı form düzenini kullanır.
function form_sayfasi(string $baslik, string $islem, string $buton): void
{
    $hata = gonderimi_isle([$islem]);
    ust($baslik, $hata);
    echo '<form method="post" class="kutu">' . gizli_alanlar($islem);
    alanlari_ciz($islem, $_POST);
    echo '<button>' . e($buton) . '</button></form>';
    alt();
}
