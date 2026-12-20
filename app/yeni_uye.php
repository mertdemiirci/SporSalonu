<?php
require_once __DIR__ . "/b_ortak.php";

$hatalar = [];
$basarili = isset($_GET["ok"]);

try {
    $paketler = prosedur_cagir($baglanti, "CALL sp_paketleri_listele()");
    $dersler  = prosedur_cagir($baglanti, "CALL sp_dersleri_listele()");

    if ($_SERVER["REQUEST_METHOD"] === "POST") {
        $ad      = trim($_POST["ad"] ?? "");
        $soyad   = trim($_POST["soyad"] ?? "");
        $eposta  = trim($_POST["eposta"] ?? "");
        $telefon = trim($_POST["telefon"] ?? "");
        $paket_raw = $_POST["paket_id"] ?? "";
        $paket_id  = ($paket_raw === "") ? null : filter_var($paket_raw, FILTER_VALIDATE_INT);
        $ders_id   = filter_var($_POST["ders_id"] ?? "", FILTER_VALIDATE_INT);

        if ($ad === "" || $soyad === "") { $hatalar[] = "Ad ve soyad gerekli."; }
        if (!filter_var($eposta, FILTER_VALIDATE_EMAIL)) { $hatalar[] = "Geçerli bir e-posta girin."; }
        if ($telefon === "") { $hatalar[] = "Telefon gerekli."; }
        if ($paket_id === false) { $hatalar[] = "Paket seçimi geçersiz."; }
        if ($ders_id === false) { $hatalar[] = "Lütfen ilk dersi seçin."; }

        if (count($hatalar) === 0) {
            // Üye kaydı ve ilk rezervasyon tek transaction: ders doluysa ikisi de geri alınır
            prosedur_cagir(
                $baglanti,
                "CALL sp_uye_kaydet_ve_rezerve_et(?, ?, ?, ?, ?, ?)",
                "ssssii",
                [$ad, $soyad, $eposta, $telefon, $paket_id, $ders_id]
            );
            header("Location: yeni_uye.php?ok=1");
            exit;
        }
    }
} catch (mysqli_sql_exception $e) {
    if ($e->getCode() == 1062) {
        $hatalar[] = "Bu e-posta ya da telefonla kayıtlı bir üye zaten var.";
    } else {
        $hatalar[] = hata_mesaji($e) . " Üye kaydı da yapılmadı.";
    }
}

$paketler = $paketler ?? [];
$dersler  = $dersler ?? [];

function eski($ad) {
    return h($_POST[$ad] ?? "");
}

sayfa_ust("Yeni Üye ve İlk Ders", "yeni_uye");
?>
<?php if ($basarili): ?>
    <div class="mesaj basari">Üye kaydedildi ve ilk dersine yazıldı.</div>
<?php endif; ?>
<?php foreach ($hatalar as $mesaj): ?>
    <div class="mesaj hata"><?= h($mesaj) ?></div>
<?php endforeach; ?>

<form method="post" action="yeni_uye.php">
    <label>Ad
        <input type="text" name="ad" value="<?= eski("ad") ?>" required>
    </label>
    <label>Soyad
        <input type="text" name="soyad" value="<?= eski("soyad") ?>" required>
    </label>
    <label>E-posta
        <input type="email" name="eposta" value="<?= eski("eposta") ?>" required>
    </label>
    <label>Telefon
        <input type="text" name="telefon" value="<?= eski("telefon") ?>" placeholder="05xxxxxxxxx" required>
    </label>
    <label>Üyelik paketi (isteğe bağlı)
        <select name="paket_id">
            <option value="">Paket yok</option>
            <?php foreach ($paketler as $p): ?>
                <option value="<?= (int)$p["paket_id"] ?>" <?= (($_POST["paket_id"] ?? "") == $p["paket_id"]) ? "selected" : "" ?>>
                    <?= h($p["paket_adi"] . " (" . $p["aylik_ucret"] . " TL)") ?>
                </option>
            <?php endforeach; ?>
        </select>
    </label>
    <label>İlk ders
        <select name="ders_id" required>
            <option value="">Seçin</option>
            <?php foreach ($dersler as $d): ?>
                <option value="<?= (int)$d["ders_id"] ?>" <?= (($_POST["ders_id"] ?? "") == $d["ders_id"]) ? "selected" : "" ?>>
                    <?= h($d["ders"] . " - " . date("d.m.Y H:i", strtotime($d["baslangic"])) . " (" . $d["dolu_yer"] . "/" . $d["kontenjan"] . ")") ?>
                </option>
            <?php endforeach; ?>
        </select>
    </label>
    <button type="submit">Kaydet ve derse yaz</button>
</form>
<?php sayfa_alt(); ?>
