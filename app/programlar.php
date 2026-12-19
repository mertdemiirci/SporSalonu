<?php
require_once __DIR__ . "/b_ortak.php";

$hata = "";
$programlar = [];
$detay = [];
$secili = null;
$id = filter_input(INPUT_GET, "id", FILTER_VALIDATE_INT);

try {
    $programlar = prosedur_cagir($baglanti, "CALL sp_programlari_listele()");
    if ($id !== null && $id !== false) {
        foreach ($programlar as $p) {
            if ((int)$p["program_id"] === $id) {
                $secili = $p;
            }
        }
        if ($secili !== null) {
            $detay = prosedur_cagir($baglanti, "CALL sp_program_detay(?)", "i", [$id]);
        }
    }
} catch (mysqli_sql_exception $e) {
    $hata = hata_mesaji($e);
}

sayfa_ust("Programlar", "programlar");
?>
<?php if ($hata !== ""): ?>
    <div class="mesaj hata"><?= h($hata) ?></div>
<?php endif; ?>

<?php if ($id !== null && $secili === null && $hata === ""): ?>
    <div class="mesaj hata">Seçilen program bulunamadı.</div>
<?php endif; ?>

<?php if ($secili !== null): ?>
    <h2><?= h($secili["program_adi"]) ?></h2>
    <p>Antrenör: <?= h($secili["antrenor"]) ?> | Hedef: <?= h($secili["hedef"]) ?> |
       Süre: <?= h($secili["sure_hafta"]) ?> hafta | Seviye: <?= h($secili["seviye"]) ?></p>
    <?php if (count($detay) === 0): ?>
        <p class="bos">Bu programa henüz egzersiz eklenmemiş.</p>
    <?php else: ?>
        <table>
            <tr><th>Gün</th><th>Egzersiz</th><th>Kas grubu</th><th>Set</th><th>Tekrar</th></tr>
            <?php foreach ($detay as $d): ?>
                <tr>
                    <td><?= h($d["hafta_gunu"]) ?></td>
                    <td><?= h($d["egzersiz_adi"]) ?></td>
                    <td><?= h($d["kas_grubu"]) ?></td>
                    <td><?= h($d["set_sayisi"]) ?></td>
                    <td><?= h($d["tekrar_sayisi"]) ?></td>
                </tr>
            <?php endforeach; ?>
        </table>
    <?php endif; ?>
    <p><a href="programlar.php">&larr; Bütün programlar</a></p>
<?php endif; ?>

<?php if ($secili === null && count($programlar) > 0): ?>
    <table>
        <tr><th>Program</th><th>Antrenör</th><th>Hedef</th><th>Süre</th><th>Seviye</th><th></th></tr>
        <?php foreach ($programlar as $p): ?>
            <tr>
                <td><?= h($p["program_adi"]) ?></td>
                <td><?= h($p["antrenor"]) ?></td>
                <td><?= h($p["hedef"]) ?></td>
                <td><?= h($p["sure_hafta"]) ?> hafta</td>
                <td><?= h($p["seviye"]) ?></td>
                <td><a href="programlar.php?id=<?= (int)$p["program_id"] ?>">Görüntüle</a></td>
            </tr>
        <?php endforeach; ?>
    </table>
<?php elseif ($secili === null && $hata === ""): ?>
    <p class="bos">Henüz program kaydı yok.</p>
<?php endif; ?>
<?php sayfa_alt(); ?>