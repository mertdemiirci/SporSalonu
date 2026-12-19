<?php
// B bölümü sayfalarının ortak yardımcıları: bağlantı, kaçış, procedure çağırma, sayfa üstü ve altı.
require_once __DIR__ . "/baglanti.php";

// Ekrana yazılacak metni güvenli hâle getirir.
function h($metin) {
    return htmlspecialchars((string)$metin, ENT_QUOTES, "UTF-8");
}

// Bir procedure'ü CALL ile çağırır ve sonuç satırlarını dizi olarak döndürür.
// $tipler: bind_param tipleri ("i", "s", "d"), $degerler: parametre değerleri.
function prosedur_cagir($baglanti, $cagri, $tipler = "", $degerler = []) {
    $stmt = $baglanti->prepare($cagri);
    if ($tipler !== "") {
        $stmt->bind_param($tipler, ...$degerler);
    }
    $stmt->execute();

    $satirlar = [];
    $sonuc = $stmt->get_result();
    if ($sonuc) {
        $satirlar = $sonuc->fetch_all(MYSQLI_ASSOC);
        $sonuc->free();
    }
    while ($stmt->more_results()) {
        $stmt->next_result();
    }
    $stmt->close();
    return $satirlar;
}

// Procedure veya trigger'ın verdiği uyarıyı (1644) olduğu gibi, diğer hataları genel mesajla gösterir.
function hata_mesaji($hata) {
    if ($hata->getCode() == 1644) {
        return $hata->getMessage();
    }
    return "Beklenmeyen bir veri tabanı hatası oluştu.";
}

function sayfa_ust($baslik, $aktif) {
    $menu = [
        "antrenorler" => ["antrenorler.php", "Antrenörler"],
        "programlar"  => ["programlar.php",  "Programlar"],
        "olcum"       => ["olcum_ekle.php",  "Ölçüm Ekle"],
    ];
    echo "<!DOCTYPE html>\n<html lang=\"tr\">\n<head>\n<meta charset=\"UTF-8\">\n";
    echo "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n";
    echo "<title>" . h($baslik) . " - Spor Salonu</title>\n";
    echo "<link rel=\"stylesheet\" href=\"b_stil.css\">\n</head>\n<body>\n";
    echo "<header><strong>Spor Salonu</strong><nav>";
    foreach ($menu as $anahtar => $oge) {
        $sinif = ($anahtar === $aktif) ? " class=\"aktif\"" : "";
        echo "<a href=\"" . $oge[0] . "\"$sinif>" . $oge[1] . "</a>";
    }
    echo "</nav></header>\n<main>\n<h1>" . h($baslik) . "</h1>\n";
}

function sayfa_alt() {
    echo "</main>\n</body>\n</html>\n";
}