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

DELIMITER $$

-- P3: antrenörü aktif (1) ya da pasif (0) yapar (UPDATE)
CREATE PROCEDURE sp_antrenor_durum_guncelle(IN p_antrenor_id INT, IN p_aktif TINYINT)
BEGIN
    IF p_aktif NOT IN (0, 1) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Durum yalnızca 0 (pasif) ya da 1 (aktif) olabilir.';
    END IF;

    IF NOT EXISTS (SELECT 1 FROM antrenor WHERE antrenor_id = p_antrenor_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Antrenör bulunamadı.';
    END IF;

    UPDATE antrenor
    SET aktif = p_aktif
    WHERE antrenor_id = p_antrenor_id;
END $$

-- P4: programı siler (DELETE); egzersiz satırları CASCADE ile gider, üyeye atanmış program silinemez (RESTRICT)
CREATE PROCEDURE sp_program_sil(IN p_program_id INT)
BEGIN
    DECLARE EXIT HANDLER FOR 1451
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Bu programa atanmış üyeler var, program silinemez.';

    IF NOT EXISTS (SELECT 1 FROM program WHERE program_id = p_program_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Program bulunamadı.';
    END IF;

    DELETE FROM program
    WHERE program_id = p_program_id;
END $$

-- P5: üyeye yeni ölçüm ekler (INSERT); arayüzdeki ölçüm formu bunu çağırır
CREATE PROCEDURE sp_olcum_ekle(
    IN p_uye_id       INT,
    IN p_antrenor_id  INT,
    IN p_olcum_tarihi DATE,
    IN p_kilo         DECIMAL(5,2),
    IN p_boy_cm       DECIMAL(5,1),
    IN p_yag_orani    DECIMAL(4,1),
    IN p_bel_cevresi  DECIMAL(5,1)
)
BEGIN
    DECLARE EXIT HANDLER FOR 1452
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Üye ya da antrenör bulunamadı.';

    IF p_kilo <= 0 OR p_boy_cm <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Kilo ve boy sıfırdan büyük olmalı.';
    END IF;

    INSERT INTO olcum (uye_id, antrenor_id, olcum_tarihi, kilo, boy_cm, yag_orani, bel_cevresi)
    VALUES (p_uye_id, p_antrenor_id, p_olcum_tarihi, p_kilo, p_boy_cm, p_yag_orani, p_bel_cevresi);
END $$

DELIMITER ;


DELIMITER $$

-- P6: programları antrenör adıyla listeler (arayüzde program seçimi için)
CREATE PROCEDURE sp_programlari_listele()
BEGIN
    SELECT p.program_id,
           p.program_adi,
           p.hedef,
           p.sure_hafta,
           p.seviye,
           CONCAT(a.ad, ' ', a.soyad) AS antrenor
    FROM program p
    INNER JOIN antrenor a ON a.antrenor_id = p.antrenor_id
    ORDER BY p.program_adi;
END $$

-- P7: seçilen programın egzersizlerini gün gün listeler
CREATE PROCEDURE sp_program_detay(IN p_program_id INT)
BEGIN
    SELECT pe.hafta_gunu,
           e.egzersiz_adi,
           e.kas_grubu,
           pe.set_sayisi,
           pe.tekrar_sayisi
    FROM program_egzersiz pe
    INNER JOIN egzersiz e ON e.egzersiz_id = pe.egzersiz_id
    WHERE pe.program_id = p_program_id
    ORDER BY FIELD(pe.hafta_gunu, 'Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'),
             e.egzersiz_adi;
END $$

-- P8: aktif antrenörleri listeler (ölçüm formundaki seçim kutusu için)
CREATE PROCEDURE sp_aktif_antrenorler()
BEGIN
    SELECT antrenor_id,
           CONCAT(ad, ' ', soyad) AS antrenor
    FROM antrenor
    WHERE aktif = 1
    ORDER BY ad;
END $$

-- P9: her üyenin son ölçümünü view'dan getirir (ölçüm sayfasında listelenir)
CREATE PROCEDURE sp_son_olcumler_listele()
BEGIN
    SELECT uye, olcum_tarihi, kilo, boy_cm, vki, yag_orani, olcen_antrenor
    FROM vw_son_olcumler
    ORDER BY olcum_tarihi DESC, uye;
END $$

DELIMITER ;