<?php
require_once __DIR__ . "/b_ortak.php";

$hata = "";
$basarili = isset($_GET["ok"]);

try {
    // İptal düğmesine basıldıysa rezervasyonu sil (trigger arşive yazar)
    if ($_SERVER["REQUEST_METHOD"] === "POST") {
        $rezervasyon_id = filter_var($_POST["rezervasyon_id"] ?? "", FILTER_VALIDATE_INT);
        if ($rezervasyon_id === false) {
            $hata = "Geçersiz rezervasyon.";
        } else {
            prosedur_cagir($baglanti, "CALL sp_rezervasyon_iptal(?)", "i", [$rezervasyon_id]);
            header("Location: rezervasyonlar.php?ok=1");
            exit;
        }
    }
} catch (mysqli_sql_exception $e) {
    $hata = hata_mesaji($e);
}

$satirlar = [];
try {
    $satirlar = prosedur_cagir($baglanti, "CALL sp_rezervasyonlari_listele()");
} catch (mysqli_sql_exception $e) {
    $hata = hata_mesaji($e);
}

sayfa_ust("Rezervasyonlar", "rezervasyonlar");
?>
<?php if ($basarili): ?>
    <div class="mesaj basari">Rezervasyon iptal edildi ve arşive kaydedildi.</div>
<?php endif; ?>
<?php if ($hata !== ""): ?>
    <div class="mesaj hata"><?= h($hata) ?></div>
<?php endif; ?>

<?php if (count($satirlar) === 0): ?>
    <p class="bos">Henüz rezervasyon yok.</p>
<?php else: ?>
    <table>
        <tr><th>No</th><th>Üye</th><th>Ders</th><th>Tarih</th><th>Salon</th><th>Katılım</th><th></th></tr>
        <?php foreach ($satirlar as $s): ?>
            <tr>
                <td><?= (int)$s["rezervasyon_id"] ?></td>
                <td><?= h($s["uye"]) ?></td>
                <td><?= h($s["ders"]) ?></td>
                <td><?= h(date("d.m.Y H:i", strtotime($s["baslangic"]))) ?></td>
                <td><?= h($s["salon"]) ?></td>
                <td><?= h($s["katilim"]) ?></td>
                <td>
                    <form method="post" action="rezervasyonlar.php" style="display:inline; padding:0; background:none;"
                          onsubmit="return confirm('Bu rezervasyon iptal edilsin mi?');">
                        <input type="hidden" name="rezervasyon_id" value="<?= (int)$s["rezervasyon_id"] ?>">
                        <button type="submit" style="padding:6px 12px; font-size:13px; grid-column:auto;">İptal</button>
                    </form>
                </td>
            </tr>
        <?php endforeach; ?>
    </table>
<?php endif; ?>
<?php sayfa_alt(); ?>
