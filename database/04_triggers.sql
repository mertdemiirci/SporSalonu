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

