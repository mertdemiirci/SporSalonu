<?php
require_once __DIR__ . "/b_ortak.php";

$hata = "";
$satirlar = [];
try {
    $satirlar = prosedur_cagir($baglanti, "CALL sp_uyeleri_listele()");
} catch (mysqli_sql_exception $e) {
    $hata = hata_mesaji($e);
}

sayfa_ust("Üyeler", "uyeler");
?>
<?php if ($hata !== ""): ?>
    <div class="mesaj hata"><?= h($hata) ?></div>
<?php elseif (count($satirlar) === 0): ?>
    <p class="bos">Henüz üye kaydı yok.</p>
<?php else: ?>
    <table>
        <tr><th>Üye</th><th>E-posta</th><th>Telefon</th><th>Paket</th><th>Durum</th></tr>
        <?php foreach ($satirlar as $s): ?>
            <tr>
                <td><?= h($s["ad"] . " " . $s["soyad"]) ?></td>
                <td><?= h($s["eposta"]) ?></td>
                <td><?= h($s["telefon"]) ?></td>
                <?php if ($s["paket_adi"] === null): ?>
                    <td class="bos">Paket yok</td>
                <?php else: ?>
                    <td><?= h($s["paket_adi"]) ?></td>
                <?php endif; ?>
                <td>
                    <?php if ($s["durum"] === "aktif"): ?>
                        <span class="rozet aktif-rozet">Aktif</span>
                    <?php else: ?>
                        <span class="rozet pasif-rozet">Pasif</span>
                    <?php endif; ?>
                </td>
            </tr>
        <?php endforeach; ?>
    </table>
<?php endif; ?>
<?php sayfa_alt(); ?>
