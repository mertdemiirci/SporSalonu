-- Trigger'lar
-- Veri tabanı: spor_salonu

-- A BÖLÜMÜ (üyeler, dersler, ders rezervasyonları)
DELIMITER $$

CREATE TRIGGER trg_rezervasyon_once_ekle
BEFORE INSERT ON rezervasyonlar
FOR EACH ROW
BEGIN
    DECLARE v_kontenjan INT;
    DECLARE v_dolu INT;

    SELECT kontenjan INTO v_kontenjan FROM dersler WHERE ders_id = NEW.ders_id;
    SELECT COUNT(*) INTO v_dolu FROM rezervasyonlar WHERE ders_id = NEW.ders_id;

    IF v_dolu >= v_kontenjan THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Bu dersin kontenjanı dolu, rezervasyon yapılamaz.';
    END IF;
END $$

CREATE TRIGGER trg_rezervasyon_once_guncelle
BEFORE UPDATE ON rezervasyonlar
FOR EACH ROW
BEGIN
    DECLARE v_kontenjan INT;
    DECLARE v_dolu INT;

    IF NEW.ders_id <> OLD.ders_id THEN
        SELECT kontenjan INTO v_kontenjan FROM dersler WHERE ders_id = NEW.ders_id;
        SELECT COUNT(*) INTO v_dolu FROM rezervasyonlar WHERE ders_id = NEW.ders_id;

        IF v_dolu >= v_kontenjan THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Taşınmak istenen dersin kontenjanı dolu.';
        END IF;
    END IF;
END $$

CREATE TRIGGER trg_rezervasyon_sonra_sil
AFTER DELETE ON rezervasyonlar
FOR EACH ROW
BEGIN
    INSERT INTO rezervasyon_arsiv (rezervasyon_id, uye_id, ders_id, rezervasyon_tarihi, iptal_eden)
    VALUES (OLD.rezervasyon_id, OLD.uye_id, OLD.ders_id, OLD.rezervasyon_tarihi, CURRENT_USER());
END $$

DELIMITER ;

-- B BÖLÜMÜ (antrenörler, programlar, ölçümler)

DELIMITER $$

-- T1: ölçüm eklenmeden önce tarih ve değerleri doğrular (BEFORE INSERT)
CREATE TRIGGER trg_olcum_once_ekle
BEFORE INSERT ON olcum
FOR EACH ROW
BEGIN
    IF NEW.olcum_tarihi > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ölçüm tarihi bugünden ileri olamaz.';
    END IF;

    IF NEW.kilo NOT BETWEEN 20 AND 400 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Kilo 20 ile 400 arasında olmalı.';
    END IF;

    IF NEW.boy_cm NOT BETWEEN 100 AND 250 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Boy 100 ile 250 cm arasında olmalı.';
    END IF;
END $$

-- T2: antrenörün aktif durumu değişince log tablosuna kayıt yazar (AFTER UPDATE)
CREATE TRIGGER trg_antrenor_sonra_guncelle
AFTER UPDATE ON antrenor
FOR EACH ROW
BEGIN
    IF NEW.aktif <> OLD.aktif THEN
        INSERT INTO antrenor_log (antrenor_id, eski_aktif, yeni_aktif, yapan)
        VALUES (OLD.antrenor_id, OLD.aktif, NEW.aktif, CURRENT_USER());
    END IF;
END $$

-- T3: dersi olan antrenörün silinmesini engeller (BEFORE DELETE)
CREATE TRIGGER trg_antrenor_once_sil
BEFORE DELETE ON antrenor
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT 1 FROM dersler WHERE antrenor_id = OLD.antrenor_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Bu antrenöre atanmış dersler var, antrenör silinemez.';
    END IF;
END $$

DELIMITER ;