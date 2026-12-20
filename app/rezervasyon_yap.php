<?php
require_once __DIR__ . "/b_ortak.php";

$hatalar = [];
$basarili = isset($_GET["ok"]);

try {
    $uyeler  = prosedur_cagir($baglanti, "CALL sp_uyeleri_listele()");
    $dersler = prosedur_cagir($baglanti, "CALL sp_dersleri_listele()");

    if ($_SERVER["REQUEST_METHOD"] === "POST") {
        $uye_id  = filter_var($_POST["uye_id"] ?? "", FILTER_VALIDATE_INT);
        $ders_id = filter_var($_POST["ders_id"] ?? "", FILTER_VALIDATE_INT);

        if ($uye_id === false)  { $hatalar[] = "Lütfen bir üye seçin."; }
        if ($ders_id === false) { $hatalar[] = "Lütfen bir ders seçin."; }

        if (count($hatalar) === 0) {
            // Kontenjan doluysa trigger hata verir ve kayıt eklenmez
            prosedur_cagir($baglanti, "CALL sp_rezervasyon_ekle(?, ?)", "ii", [$uye_id, $ders_id]);
            header("Location: rezervasyon_yap.php?ok=1");
            exit;
        }
    }
} catch (mysqli_sql_exception $e) {
    if ($e->getCode() == 1062) {
        $hatalar[] = "Bu üye bu derse zaten kayıtlı.";
    } else {
        $hatalar[] = hata_mesaji($e);
    }
}

$uyeler  = $uyeler ?? [];
$dersler = $dersler ?? [];

sayfa_ust("Rezervasyon Yap", "rezervasyon_yap");
?>
<?php if ($basarili): ?>
    <div class="mesaj basari">Rezervasyon yapıldı.</div>
<?php endif; ?>
<?php foreach ($hatalar as $mesaj): ?>
    <div class="mesaj hata"><?= h($mesaj) ?></div>
<?php endforeach; ?>

<form method="post" action="rezervasyon_yap.php">
    <label>Üye
        <select name="uye_id" required>
            <option value="">Seçin</option>
            <?php foreach ($uyeler as $u): ?>
                <option value="<?= (int)$u["uye_id"] ?>" <?= (($_POST["uye_id"] ?? "") == $u["uye_id"]) ? "selected" : "" ?>>
                    <?= h($u["ad"] . " " . $u["soyad"]) ?>
                </option>
            <?php endforeach; ?>
        </select>
    </label>
    <label>Ders
        <select name="ders_id" required>
            <option value="">Seçin</option>
            <?php foreach ($dersler as $d): ?>
                <option value="<?= (int)$d["ders_id"] ?>" <?= (($_POST["ders_id"] ?? "") == $d["ders_id"]) ? "selected" : "" ?>>
                    <?= h($d["ders"] . " - " . date("d.m.Y H:i", strtotime($d["baslangic"])) . " (" . $d["dolu_yer"] . "/" . $d["kontenjan"] . ")") ?>
                </option>
            <?php endforeach; ?>
        </select>
    </label>
    <button type="submit">Rezervasyon yap</button>
</form>
<?php sayfa_alt(); ?>
