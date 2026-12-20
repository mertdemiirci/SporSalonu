<?php
require_once __DIR__ . "/b_ortak.php";

$hata = "";
$satirlar = [];
try {
    $satirlar = prosedur_cagir($baglanti, "CALL sp_dersleri_listele()");
} catch (mysqli_sql_exception $e) {
    $hata = hata_mesaji($e);
}

sayfa_ust("Dersler", "dersler");
?>
<?php if ($hata !== ""): ?>
    <div class="mesaj hata"><?= h($hata) ?></div>
<?php elseif (count($satirlar) === 0): ?>
    <p class="bos">Henüz ders kaydı yok.</p>
<?php else: ?>
    <table>
        <tr><th>Ders</th><th>Tarih</th><th>Salon</th><th>Kontenjan</th><th>Kayıtlı</th><th>Boş yer</th><th>Durum</th></tr>
        <?php foreach ($satirlar as $s): ?>
            <?php $bos = $s["kontenjan"] - $s["dolu_yer"]; ?>
            <tr>
                <td><?= h($s["ders"]) ?></td>
                <td><?= h(date("d.m.Y H:i", strtotime($s["baslangic"]))) ?></td>
                <td><?= h($s["salon"]) ?></td>
                <td><?= (int)$s["kontenjan"] ?></td>
                <td><?= (int)$s["dolu_yer"] ?></td>
                <td><?= $bos ?></td>
                <td>
                    <?php if ($bos <= 0): ?>
                        <span class="rozet pasif-rozet">Dolu</span>
                    <?php else: ?>
                        <span class="rozet aktif-rozet">Yer var</span>
                    <?php endif; ?>
                </td>
            </tr>
        <?php endforeach; ?>
    </table>
<?php endif; ?>
<?php sayfa_alt(); ?>
