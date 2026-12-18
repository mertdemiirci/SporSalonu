-- Stored procedure'ler
-- Veri tabanı: spor_salonu

-- A BÖLÜMÜ (üyeler, dersler, ders rezervasyonları)
DELIMITER $$

CREATE PROCEDURE sp_rezervasyonlari_listele()
BEGIN
    SELECT r.rezervasyon_id,
           CONCAT(u.ad, ' ', u.soyad) AS uye,
           t.tur_adi AS ders,
           d.baslangic,
           d.salon,
           r.katilim
    FROM rezervasyonlar r
    INNER JOIN uyeler u ON u.uye_id = r.uye_id
    INNER JOIN dersler d ON d.ders_id = r.ders_id
    INNER JOIN ders_turleri t ON t.tur_id = d.tur_id
    ORDER BY d.baslangic;
END $$

CREATE PROCEDURE sp_dersleri_listele()
BEGIN
    SELECT d.ders_id,
           t.tur_adi AS ders,
           d.baslangic,
           d.salon,
           d.kontenjan,
           (SELECT COUNT(*) FROM rezervasyonlar r WHERE r.ders_id = d.ders_id) AS dolu_yer
    FROM dersler d
    INNER JOIN ders_turleri t ON t.tur_id = d.tur_id
    ORDER BY d.baslangic;
END $$

CREATE PROCEDURE sp_rezervasyon_ekle(IN p_uye_id INT, IN p_ders_id INT)
BEGIN
    INSERT INTO rezervasyonlar (uye_id, ders_id)
    VALUES (p_uye_id, p_ders_id);
END $$

CREATE PROCEDURE sp_uye_kaydet_ve_rezerve_et(
    IN p_ad VARCHAR(50),
    IN p_soyad VARCHAR(50),
    IN p_eposta VARCHAR(100),
    IN p_telefon VARCHAR(15),
    IN p_paket_id INT,
    IN p_ders_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    INSERT INTO uyeler (ad, soyad, eposta, telefon, paket_id)
    VALUES (p_ad, p_soyad, p_eposta, p_telefon, p_paket_id);

    INSERT INTO rezervasyonlar (uye_id, ders_id)
    VALUES (LAST_INSERT_ID(), p_ders_id);

    COMMIT;
END $$

CREATE PROCEDURE sp_uyeleri_listele()
BEGIN
    SELECT u.uye_id,
           u.ad,
           u.soyad,
           u.eposta,
           u.telefon,
           p.paket_adi,
           u.durum
    FROM uyeler u
    LEFT JOIN uyelik_paketleri p ON p.paket_id = u.paket_id
    ORDER BY u.ad;
END $$

CREATE PROCEDURE sp_rezervasyon_iptal(IN p_rezervasyon_id INT)
BEGIN
    DELETE FROM rezervasyonlar
    WHERE rezervasyon_id = p_rezervasyon_id;
END $$

CREATE PROCEDURE sp_paketleri_listele()
BEGIN
    SELECT paket_id, paket_adi, aylik_ucret
    FROM uyelik_paketleri;
END $$

DELIMITER ;

-- B BÖLÜMÜ (antrenörler, programlar, ölçümler)

