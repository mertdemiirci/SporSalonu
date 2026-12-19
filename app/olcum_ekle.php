<?php
require_once __DIR__ . "/b_ortak.php";

$hatalar = [];
$basarili = isset($_GET["ok"]);

// Formdaki sayıyı okur: virgülü noktaya çevirir, boşsa null döndürür.
function sayi_oku($ad) {
    $deger = trim($_POST[$ad] ?? "");
    if ($deger === "") {
        return null;
    }
    $deger = str_replace(",", ".", $deger);
    return is_numeric($deger) ? (float)$deger : false;
}

try {
    $uyeler      = prosedur_cagir($baglanti, "CALL sp_uyeleri_listele()");
    $antrenorler = prosedur_cagir($baglanti, "CALL sp_aktif_antrenorler()");

    if ($_SERVER["REQUEST_METHOD"] === "POST") {
        $uye_id = filter_var($_POST["uye_id"] ?? "", FILTER_VALIDATE_INT);
        $antrenor_raw = $_POST["antrenor_id"] ?? "";
        $antrenor_id = ($antrenor_raw === "") ? null : filter_var($antrenor_raw, FILTER_VALIDATE_INT);
        $tarih = trim($_POST["olcum_tarihi"] ?? "");
        $kilo = sayi_oku("kilo");
        $boy  = sayi_oku("boy_cm");
        $yag  = sayi_oku("yag_orani");
        $bel  = sayi_oku("bel_cevresi");

        if ($uye_id === false) { $hatalar[] = "Lütfen bir üye seçin."; }
        if ($antrenor_id === false) { $hatalar[] = "Antrenör seçimi geçersiz."; }
        $t = explode("-", $tarih);
        if (count($t) !== 3 || !checkdate((int)$t[1], (int)$t[2], (int)$t[0])) {
            $hatalar[] = "Geçerli bir ölçüm tarihi seçin.";
        }
        if ($kilo === null || $kilo === false) { $hatalar[] = "Kilo gerekli ve sayı olmalı."; }
        if ($boy === null || $boy === false)   { $hatalar[] = "Boy gerekli ve sayı olmalı."; }
        if ($yag === false) { $hatalar[] = "Yağ oranı sayı olmalı."; }
        if ($bel === false) { $hatalar[] = "Bel çevresi sayı olmalı."; }

        if (count($hatalar) === 0) {
            prosedur_cagir(
                $baglanti,
                "CALL sp_olcum_ekle(?, ?, ?, ?, ?, ?, ?)",
                "iisdddd",
                [$uye_id, $antrenor_id, $tarih, $kilo, $boy, $yag, $bel]
            );
            header("Location: olcum_ekle.php?ok=1");
            exit;
        }
    }

} catch (mysqli_sql_exception $e) {
    $hatalar[] = hata_mesaji($e);
}

// Açılır listeler ve son ölçümler, hata olsa bile sayfada görünsün
$uyeler      = $uyeler ?? [];
$antrenorler = $antrenorler ?? [];
$son = [];
try {
    $son = prosedur_cagir($baglanti, "CALL sp_son_olcumler_listele()");
} catch (mysqli_sql_exception $e) {
    $hatalar[] = hata_mesaji($e);
}

// Hata sonrası formu eski değerlerle doldurmak için
function eski($ad) {
    return h($_POST[$ad] ?? "");
}

sayfa_ust("Ölçüm Ekle", "olcum");
?>
<?php if ($basarili): ?>
    <div class="mesaj basari">Ölçüm kaydedildi.</div>
<?php endif; ?>
<?php foreach ($hatalar as $mesaj): ?>
    <div class="mesaj hata"><?= h($mesaj) ?></div>
<?php endforeach; ?>

<form method="post" action="olcum_ekle.php">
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
    <label>Ölçümü yapan antrenör (isteğe bağlı)
        <select name="antrenor_id">
            <option value="">Belirtilmedi</option>
            <?php foreach ($antrenorler as $a): ?>
                <option value="<?= (int)$a["antrenor_id"] ?>" <?= (($_POST["antrenor_id"] ?? "") == $a["antrenor_id"]) ? "selected" : "" ?>>
                    <?= h($a["antrenor"]) ?>
                </option>
            <?php endforeach; ?>
        </select>
    </label>
    <label>Ölçüm tarihi
        <input type="date" name="olcum_tarihi" value="<?= eski("olcum_tarihi") ?>" required>
    </label>
    <label>Kilo (kg)
        <input type="text" name="kilo" value="<?= eski("kilo") ?>" placeholder="örn. 72,5" required>
    </label>
    <label>Boy (cm)
        <input type="text" name="boy_cm" value="<?= eski("boy_cm") ?>" placeholder="örn. 175" required>
    </label>
    <label>Yağ oranı (%) (isteğe bağlı)
        <input type="text" name="yag_orani" value="<?= eski("yag_orani") ?>">
    </label>
    <label>Bel çevresi (cm) (isteğe bağlı)
        <input type="text" name="bel_cevresi" value="<?= eski("bel_cevresi") ?>">
    </label>
    <button type="submit">Ölçümü kaydet</button>
</form>

<h2>Her üyenin son ölçümü</h2>
<?php if (count($son) === 0): ?>
    <p class="bos">Henüz ölçüm kaydı yok.</p>
<?php else: ?>
    <table>
        <tr><th>Üye</th><th>Tarih</th><th>Kilo</th><th>Boy</th><th>VKİ</th><th>Yağ %</th><th>Antrenör</th></tr>
        <?php foreach ($son as $o): ?>
            <tr>
                <td><?= h($o["uye"]) ?></td>
                <td><?= h($o["olcum_tarihi"]) ?></td>
                <td><?= h($o["kilo"]) ?></td>
                <td><?= h($o["boy_cm"]) ?></td>
                <td><?= h($o["vki"]) ?></td>
                <td><?= $o["yag_orani"] === null ? "-" : h($o["yag_orani"]) ?></td>
                <td><?= $o["olcen_antrenor"] === null ? "-" : h($o["olcen_antrenor"]) ?></td>
            </tr>
        <?php endforeach; ?>
    </table>
<?php endif; ?>
<?php sayfa_alt(); ?>