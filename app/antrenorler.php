<?php
require_once __DIR__ . "/b_ortak.php";

$hata = "";
$satirlar = [];
try {
    $satirlar = prosedur_cagir($baglanti, "CALL sp_antrenorleri_listele()");
} catch (mysqli_sql_exception $e) {
    $hata = hata_mesaji($e);
}

sayfa_ust("Antrenörler", "antrenorler");
?>
<?php if ($hata !== ""): ?>
    <div class="mesaj hata"><?= h($hata) ?></div>
<?php elseif (count($satirlar) === 0): ?>
    <p class="bos">Henüz antrenör kaydı yok.</p>
<?php else: ?>
    <table>
        <tr><th>Antrenör</th><th>Uzmanlık</th><th>Durum</th><th>Program</th><th>Hedef</th></tr>
        <?php foreach ($satirlar as $s): ?>
            <tr>
                <td><?= h($s["antrenor"]) ?></td>
                <td><?= h($s["uzmanlik_alani"]) ?></td>
                <td>
                    <?php if ($s["aktif"]): ?>
                        <span class="rozet aktif-rozet">Aktif</span>
                    <?php else: ?>
                        <span class="rozet pasif-rozet">Pasif</span>
                    <?php endif; ?>
                </td>
                <?php if ($s["program_adi"] === null): ?>
                    <td colspan="2" class="bos">Henüz programı yok</td>
                <?php else: ?>
                    <td><?= h($s["program_adi"]) ?></td>
                    <td><?= h($s["hedef"]) ?></td>
                <?php endif; ?>
            </tr>
        <?php endforeach; ?>
    </table>
<?php endif; ?>
<?php sayfa_alt(); ?>