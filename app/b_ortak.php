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

// Menüdeki sayfalar: dosya, başlık, ikon, renk, kısa açıklama
function menu_listesi() {
    return [
        "uyeler"          => ["uyeler.php",          "Üyeler",          "👥", "#3b82f6", "Kayıtlı bütün üyeler"],
        "dersler"         => ["dersler.php",         "Dersler",         "📅", "#8b5cf6", "Dersler ve doluluk durumu"],
        "rezervasyonlar"  => ["rezervasyonlar.php",  "Rezervasyonlar",  "📋", "#0ea5e9", "Rezervasyonlar ve iptal"],
        "rezervasyon_yap" => ["rezervasyon_yap.php", "Rezervasyon Yap", "🎟️", "#eab308", "Üyeyi bir derse yazdır"],
        "yeni_uye"        => ["yeni_uye.php",        "Yeni Üye",        "➕", "#22c55e", "Yeni üye ve ilk dersi"],
        "antrenorler"     => ["antrenorler.php",     "Antrenörler",     "🏋️", "#f97316", "Antrenörler ve programları"],
        "programlar"      => ["programlar.php",      "Programlar",      "📖", "#14b8a6", "Programların egzersizleri"],
        "olcum"           => ["olcum_ekle.php",      "Ölçüm Ekle",      "📏", "#6366f1", "Üyelere ölçüm gir"],
    ];
}

function sayfa_ust($baslik, $aktif) {
    $menu = menu_listesi();
    echo "<!DOCTYPE html>\n<html lang=\"tr\">\n<head>\n<meta charset=\"UTF-8\">\n";
    echo "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n";
    echo "<title>" . h($baslik) . " - FitZone</title>\n";
    echo "<link rel=\"stylesheet\" href=\"stil.css\">\n</head>\n<body>\n";

    echo "<aside class=\"menu\">";
    echo "<a href=\"index.php\" class=\"logo\"><span class=\"logo-ikon\">🏋️</span>";
    echo "<span class=\"logo-yazi\">FitZone<small>Spor Salonu</small></span></a>";
    echo "<nav>";
    $sinif = ($aktif === "ana") ? " class=\"aktif\"" : "";
    echo "<a href=\"index.php\"$sinif><span class=\"m-ikon\">🏠</span> Ana Sayfa</a>";
    foreach ($menu as $anahtar => $oge) {
        $sinif = ($anahtar === $aktif) ? " class=\"aktif\"" : "";
        echo "<a href=\"" . $oge[0] . "\"$sinif><span class=\"m-ikon\">" . $oge[2] . "</span> " . $oge[1] . "</a>";
    }
    echo "</nav><div class=\"menu-alt\">MBP 203 · Veri Tabanı</div></aside>\n<main>\n";

    // Ana sayfa dışındaki sayfalarda renkli başlık kutusu
    if (isset($menu[$aktif])) {
        $oge = $menu[$aktif];
        echo "<header class=\"sayfa-baslik\" style=\"--renk: " . $oge[3] . "\">";
        echo "<span class=\"s-ikon\">" . $oge[2] . "</span>";
        echo "<div><h1>" . h($baslik) . "</h1><p>" . h($oge[4]) . "</p></div></header>\n";
    }
}

function sayfa_alt() {
    echo "</main>\n</body>\n</html>\n";
}
