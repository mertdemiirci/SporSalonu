<?php
require_once __DIR__ . "/b_ortak.php";

sayfa_ust("Ana Sayfa", "ana");
?>
<section class="hero">
    <div>
        <span class="etiket">Spor Salonu ve Kişisel Antrenör Platformu</span>
        <h1>Daha güçlü bir sen,<br>tek panelden yönetilir.</h1>
        <p>Üyeleri, antrenörleri, dersleri ve rezervasyonları buradan takip et.</p>
        <a class="hero-buton" href="uyeler.php">Hemen başla →</a>
    </div>
    <svg class="hero-gorsel" viewBox="0 0 320 200" aria-hidden="true">
        <defs>
            <linearGradient id="g1" x1="0" x2="1">
                <stop offset="0" stop-color="#fca311"/><stop offset="1" stop-color="#ff6b35"/>
            </linearGradient>
        </defs>
        <circle cx="230" cy="100" r="95" fill="rgba(255,255,255,.06)"/>
        <circle cx="230" cy="100" r="65" fill="rgba(255,255,255,.06)"/>
        <g transform="rotate(-20 160 100)">
            <rect x="70" y="92" width="180" height="16" rx="8" fill="#e5e7eb"/>
            <rect x="40" y="55" width="26" height="90" rx="8" fill="url(#g1)"/>
            <rect x="66" y="68" width="16" height="64" rx="6" fill="#ff8c42"/>
            <rect x="254" y="55" width="26" height="90" rx="8" fill="url(#g1)"/>
            <rect x="238" y="68" width="16" height="64" rx="6" fill="#ff8c42"/>
        </g>
        <path d="M20 175 L60 175 L72 150 L88 190 L102 160 L112 175 L160 175" fill="none" stroke="#fca311" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>
    </svg>
</section>

<h2>İşlemler</h2>
<div class="kartlar">
    <?php foreach (menu_listesi() as $oge): ?>
        <a class="kart" href="<?= $oge[0] ?>" style="--renk: <?= $oge[3] ?>">
            <span class="k-ikon"><?= $oge[2] ?></span>
            <strong><?= h($oge[1]) ?></strong>
            <small><?= h($oge[4]) ?></small>
            <span class="k-ok">→</span>
        </a>
    <?php endforeach; ?>
</div>
<?php sayfa_alt(); ?>
