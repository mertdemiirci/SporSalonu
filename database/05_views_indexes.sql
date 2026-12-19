-- View ve index'ler
-- Veri tabanı: spor_salonu

-- A BÖLÜMÜ (üyeler, dersler, ders rezervasyonları)
CREATE VIEW vw_ders_doluluk AS
SELECT d.ders_id,
       t.tur_adi AS ders,
       d.baslangic,
       d.salon,
       d.kontenjan,
       COUNT(r.rezervasyon_id) AS kayitli_uye,
       d.kontenjan - COUNT(r.rezervasyon_id) AS bos_yer
FROM dersler d
INNER JOIN ders_turleri t ON t.tur_id = d.tur_id
LEFT JOIN rezervasyonlar r ON r.ders_id = d.ders_id
GROUP BY d.ders_id, t.tur_adi, d.baslangic, d.salon, d.kontenjan;

CREATE INDEX idx_dersler_baslangic ON dersler (baslangic);

-- B BÖLÜMÜ (antrenörler, programlar, ölçümler)

-- V1: her üyenin en son ölçümünü, vücut kitle indeksiyle (VKİ) ve ölçümü yapan antrenörle gösterir
CREATE VIEW vw_son_olcumler AS
SELECT u.uye_id,
       CONCAT(u.ad, ' ', u.soyad)                    AS uye,
       o.olcum_tarihi,
       o.kilo,
       o.boy_cm,
       ROUND(o.kilo / POWER(o.boy_cm / 100, 2), 1)   AS vki,
       o.yag_orani,
       CONCAT(a.ad, ' ', a.soyad)                    AS olcen_antrenor
FROM olcum o
INNER JOIN uyeler u ON u.uye_id = o.uye_id
LEFT JOIN antrenor a ON a.antrenor_id = o.antrenor_id
WHERE o.olcum_tarihi = (SELECT MAX(o2.olcum_tarihi)
                        FROM olcum o2
                        WHERE o2.uye_id = o.uye_id);

-- İ1: ölçümler üyeye ve tarihe göre aranıp sıralandığı için ikisini birlikte indexler
CREATE INDEX idx_olcum_uye_tarih ON olcum (uye_id, olcum_tarihi);