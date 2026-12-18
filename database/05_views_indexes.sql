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

