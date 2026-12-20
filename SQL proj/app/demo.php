<?php
// Yalnızca arayüzü veritabanı olmadan denemek için. DEMO = false olunca kullanılmaz,
// teslimden önce bu dosyayı silebilirsiniz (ayarlar.php'de DEMO false olmalı).
function demo_cagir(string $islem, array $d): array
{
    $_SESSION['demo'] = $_SESSION['demo'] ?? [
        'esya' => [['no' => 1, 'eşya' => 'Deneme eşyası A', 'durum' => 'Kayıp'],
                   ['no' => 2, 'eşya' => 'Deneme eşyası B', 'durum' => 'Bulundu']],
        'eslesme' => [['no' => 1, 'kayıp' => 'Deneme eşyası A', 'bulunan' => 'Deneme eşyası B']],
        'bekleyen' => [], 'arsiv' => [],
    ];
    $v = &$_SESSION['demo'];
    $tasi = function (string $nereden, ?string $nereye) use (&$v, $d) {
        foreach ($v[$nereden] as $i => $satir) {
            if ((string) $satir['no'] === $d['id']) {
                array_splice($v[$nereden], $i, 1);
                if ($nereye !== null) {
                    $v[$nereye][] = $satir;
                }
                return [];
            }
        }
        throw new IslemHatasi('Kayıt bulunamadı.');
    };
    switch ($islem) {
        case 'ozet':        return [['eşya' => count($v['esya']), 'eşleşme' => count($v['eslesme']), 'teslim_edilen' => count($v['arsiv'])]];
        case 'kategoriler': return [['id' => 1, 'ad' => 'Deneme kategorisi']];
        case 'esyalar':     return $v['esya'];
        case 'eslesmeler':  return $v['eslesme'];
        case 'bekleyenler': return $v['bekleyen'];
        case 'arsiv':       return $v['arsiv'];
        case 'kayip_ekle':
        case 'bulunan_ekle':
            $v['esya'][] = ['no' => count($v['esya']) + 1, 'eşya' => $d['ad'], 'durum' => $islem === 'kayip_ekle' ? 'Kayıp' : 'Bulundu'];
            return [];
        case 'eslesme_onayla': return $tasi('eslesme', 'bekleyen');
        case 'eslesme_reddet': return $tasi('eslesme', null);
        case 'teslim_et':      return $tasi('bekleyen', 'arsiv');
    }
    return [];
}
