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

DELIMITER $$

-- P1: antrenörleri programlarıyla listeler; programı olmayan antrenör de görünür (LEFT JOIN)
CREATE PROCEDURE sp_antrenorleri_listele()
BEGIN
    SELECT a.antrenor_id,
           CONCAT(a.ad, ' ', a.soyad) AS antrenor,
           a.uzmanlik_alani,
           a.aktif,
           p.program_adi,
           p.hedef
    FROM antrenor a
    LEFT JOIN program p ON p.antrenor_id = a.antrenor_id
    ORDER BY a.ad, p.program_adi;
END $$

-- P2: iki ya da daha çok programı olan antrenörlerin raporu (COUNT, AVG, GROUP BY, HAVING)
CREATE PROCEDURE sp_yogun_antrenor_raporu()
BEGIN
    SELECT a.antrenor_id,
           CONCAT(a.ad, ' ', a.soyad) AS antrenor,
           COUNT(p.program_id)        AS program_sayisi,
           AVG(p.sure_hafta)          AS ortalama_sure_hafta
    FROM antrenor a
    INNER JOIN program p ON p.antrenor_id = a.antrenor_id
    GROUP BY a.antrenor_id, a.ad, a.soyad
    HAVING COUNT(p.program_id) >= 2
    ORDER BY program_sayisi DESC, antrenor;
END $$

DELIMITER ;