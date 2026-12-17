<?php
// Ortak veri tabanı bağlantısı. Arayüzdeki bütün sayfalar bu dosyayı kullanır.
// Kullanımı: require_once "baglanti.php";

$sunucu     = "localhost";
$kullanici  = "root";        // MAMP varsayılanı. 06_users.sql hazır olunca değişecek.
$sifre      = "root";        // MAMP varsayılanı
$veritabani = "spor_salonu";

// Veri tabanı hataları yakalanabilir hata (exception) olarak gelsin
mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

try {
    $baglanti = new mysqli($sunucu, $kullanici, $sifre, $veritabani);
    $baglanti->set_charset("utf8mb4");   // Türkçe karakterler için
} catch (mysqli_sql_exception $hata) {
    die("Veri tabanına bağlanılamadı. MAMP açık mı, spor_salonu veri tabanı var mı?");
}
