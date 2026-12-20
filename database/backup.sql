-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Dec 20, 2026 at 06:09 PM
-- Server version: 5.7.24
-- PHP Version: 8.5.12

SET FOREIGN_KEY_CHECKS=0;
SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `spor_salonu`
--

DELIMITER $$
--
-- Procedures
--
DROP PROCEDURE IF EXISTS `sp_aktif_antrenorler`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_aktif_antrenorler` ()   BEGIN
    SELECT antrenor_id,
           CONCAT(ad, ' ', soyad) AS antrenor
    FROM antrenor
    WHERE aktif = 1
    ORDER BY ad;
END$$

DROP PROCEDURE IF EXISTS `sp_antrenorleri_listele`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_antrenorleri_listele` ()   BEGIN
    SELECT a.antrenor_id,
           CONCAT(a.ad, ' ', a.soyad) AS antrenor,
           a.uzmanlik_alani,
           a.aktif,
           p.program_adi,
           p.hedef
    FROM antrenor a
    LEFT JOIN program p ON p.antrenor_id = a.antrenor_id
    ORDER BY a.ad, p.program_adi;
END$$

DROP PROCEDURE IF EXISTS `sp_antrenor_durum_guncelle`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_antrenor_durum_guncelle` (IN `p_antrenor_id` INT, IN `p_aktif` TINYINT)   BEGIN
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
END$$

DROP PROCEDURE IF EXISTS `sp_dersleri_listele`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_dersleri_listele` ()   BEGIN
    SELECT d.ders_id,
           t.tur_adi AS ders,
           d.baslangic,
           d.salon,
           d.kontenjan,
           (SELECT COUNT(*) FROM rezervasyonlar r WHERE r.ders_id = d.ders_id) AS dolu_yer
    FROM dersler d
    INNER JOIN ders_turleri t ON t.tur_id = d.tur_id
    ORDER BY d.baslangic;
END$$

DROP PROCEDURE IF EXISTS `sp_olcum_ekle`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_olcum_ekle` (IN `p_uye_id` INT, IN `p_antrenor_id` INT, IN `p_olcum_tarihi` DATE, IN `p_kilo` DECIMAL(5,2), IN `p_boy_cm` DECIMAL(5,1), IN `p_yag_orani` DECIMAL(4,1), IN `p_bel_cevresi` DECIMAL(5,1))   BEGIN
    DECLARE EXIT HANDLER FOR 1452
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Üye ya da antrenör bulunamadı.';

    IF p_kilo <= 0 OR p_boy_cm <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Kilo ve boy sıfırdan büyük olmalı.';
    END IF;

    INSERT INTO olcum (uye_id, antrenor_id, olcum_tarihi, kilo, boy_cm, yag_orani, bel_cevresi)
    VALUES (p_uye_id, p_antrenor_id, p_olcum_tarihi, p_kilo, p_boy_cm, p_yag_orani, p_bel_cevresi);
END$$

DROP PROCEDURE IF EXISTS `sp_paketleri_listele`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_paketleri_listele` ()   BEGIN
    SELECT paket_id, paket_adi, aylik_ucret
    FROM uyelik_paketleri;
END$$

DROP PROCEDURE IF EXISTS `sp_programlari_listele`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_programlari_listele` ()   BEGIN
    SELECT p.program_id,
           p.program_adi,
           p.hedef,
           p.sure_hafta,
           p.seviye,
           CONCAT(a.ad, ' ', a.soyad) AS antrenor
    FROM program p
    INNER JOIN antrenor a ON a.antrenor_id = p.antrenor_id
    ORDER BY p.program_adi;
END$$

DROP PROCEDURE IF EXISTS `sp_program_detay`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_program_detay` (IN `p_program_id` INT)   BEGIN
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
END$$

DROP PROCEDURE IF EXISTS `sp_program_sil`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_program_sil` (IN `p_program_id` INT)   BEGIN
    DECLARE EXIT HANDLER FOR 1451
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Bu programa atanmış üyeler var, program silinemez.';

    IF NOT EXISTS (SELECT 1 FROM program WHERE program_id = p_program_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Program bulunamadı.';
    END IF;

    DELETE FROM program
    WHERE program_id = p_program_id;
END$$

DROP PROCEDURE IF EXISTS `sp_rezervasyonlari_listele`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_rezervasyonlari_listele` ()   BEGIN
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
END$$

DROP PROCEDURE IF EXISTS `sp_rezervasyon_ekle`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_rezervasyon_ekle` (IN `p_uye_id` INT, IN `p_ders_id` INT)   BEGIN
    INSERT INTO rezervasyonlar (uye_id, ders_id)
    VALUES (p_uye_id, p_ders_id);
END$$

DROP PROCEDURE IF EXISTS `sp_rezervasyon_iptal`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_rezervasyon_iptal` (IN `p_rezervasyon_id` INT)   BEGIN
    DELETE FROM rezervasyonlar
    WHERE rezervasyon_id = p_rezervasyon_id;
END$$

DROP PROCEDURE IF EXISTS `sp_son_olcumler_listele`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_son_olcumler_listele` ()   BEGIN
    SELECT uye, olcum_tarihi, kilo, boy_cm, vki, yag_orani, olcen_antrenor
    FROM vw_son_olcumler
    ORDER BY olcum_tarihi DESC, uye;
END$$

DROP PROCEDURE IF EXISTS `sp_uyeleri_listele`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_uyeleri_listele` ()   BEGIN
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
END$$

DROP PROCEDURE IF EXISTS `sp_uye_kaydet_ve_rezerve_et`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_uye_kaydet_ve_rezerve_et` (IN `p_ad` VARCHAR(50), IN `p_soyad` VARCHAR(50), IN `p_eposta` VARCHAR(100), IN `p_telefon` VARCHAR(15), IN `p_paket_id` INT, IN `p_ders_id` INT)   BEGIN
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
END$$

DROP PROCEDURE IF EXISTS `sp_yogun_antrenor_raporu`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_yogun_antrenor_raporu` ()   BEGIN
    SELECT a.antrenor_id,
           CONCAT(a.ad, ' ', a.soyad) AS antrenor,
           COUNT(p.program_id)        AS program_sayisi,
           AVG(p.sure_hafta)          AS ortalama_sure_hafta
    FROM antrenor a
    INNER JOIN program p ON p.antrenor_id = a.antrenor_id
    GROUP BY a.antrenor_id, a.ad, a.soyad
    HAVING COUNT(p.program_id) >= 2
    ORDER BY program_sayisi DESC, antrenor;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `antrenor`
--

DROP TABLE IF EXISTS `antrenor`;
CREATE TABLE `antrenor` (
  `antrenor_id` int(11) NOT NULL,
  `ad` varchar(50) NOT NULL,
  `soyad` varchar(50) NOT NULL,
  `eposta` varchar(100) NOT NULL,
  `telefon` varchar(20) DEFAULT NULL,
  `uzmanlik_alani` varchar(80) NOT NULL DEFAULT 'Genel Fitness',
  `ise_baslama_tarihi` date NOT NULL,
  `aktif` tinyint(1) NOT NULL DEFAULT '1'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `antrenor`
--

INSERT INTO `antrenor` (`antrenor_id`, `ad`, `soyad`, `eposta`, `telefon`, `uzmanlik_alani`, `ise_baslama_tarihi`, `aktif`) VALUES
(1, 'Emre', 'Yıldırım', 'emre.yildirim@gucsalonu.com', '0532 410 22 18', 'Kas Geliştirme', '2019-03-11', 1),
(2, 'Selin', 'Aksoy', 'selin.aksoy@gucsalonu.com', '0533 520 31 47', 'Kilo Verme', '2020-09-01', 1),
(3, 'Burak', 'Çelik', 'burak.celik@gucsalonu.com', '0535 611 08 92', 'Güç Antrenmanı', '2018-01-15', 1),
(4, 'Derya', 'Kaplan', 'derya.kaplan@gucsalonu.com', '0536 702 55 13', 'Pilates', '2021-05-24', 1),
(5, 'Mehmet', 'Arslan', 'mehmet.arslan@gucsalonu.com', '0537 833 40 66', 'Kardiyo', '2017-10-02', 1),
(6, 'Zeynep', 'Korkmaz', 'zeynep.korkmaz@gucsalonu.com', '0538 944 17 29', 'Kilo Verme', '2022-02-14', 1),
(7, 'Can', 'Öztürk', 'can.ozturk@gucsalonu.com', '0539 055 63 71', 'Kas Geliştirme', '2023-06-05', 1),
(8, 'Elif', 'Demirci', 'elif.demirci@gucsalonu.com', '0541 166 82 05', 'Yoga', '2020-01-20', 1),
(9, 'Kerem', 'Şahin', 'kerem.sahin@gucsalonu.com', '0542 277 94 38', 'Güç Antrenmanı', '2019-11-18', 0),
(10, 'Ayşe', 'Polat', 'ayse.polat@gucsalonu.com', '0543 388 06 54', 'Rehabilitasyon', '2021-08-30', 1),
(11, 'Oğuz', 'Karaca', 'oguz.karaca@gucsalonu.com', '0544 499 17 80', 'Kardiyo', '2024-03-04', 1),
(12, 'Naz', 'Erdoğan', 'naz.erdogan@gucsalonu.com', NULL, 'Genel Fitness', '2025-09-15', 1);

--
-- Triggers `antrenor`
--
DROP TRIGGER IF EXISTS `trg_antrenor_once_sil`;
DELIMITER $$
CREATE TRIGGER `trg_antrenor_once_sil` BEFORE DELETE ON `antrenor` FOR EACH ROW BEGIN
    IF EXISTS (SELECT 1 FROM dersler WHERE antrenor_id = OLD.antrenor_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Bu antrenöre atanmış dersler var, antrenör silinemez.';
    END IF;
END
$$
DELIMITER ;
DROP TRIGGER IF EXISTS `trg_antrenor_sonra_guncelle`;
DELIMITER $$
CREATE TRIGGER `trg_antrenor_sonra_guncelle` AFTER UPDATE ON `antrenor` FOR EACH ROW BEGIN
    IF NEW.aktif <> OLD.aktif THEN
        INSERT INTO antrenor_log (antrenor_id, eski_aktif, yeni_aktif, yapan)
        VALUES (OLD.antrenor_id, OLD.aktif, NEW.aktif, CURRENT_USER());
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `antrenor_log`
--

DROP TABLE IF EXISTS `antrenor_log`;
CREATE TABLE `antrenor_log` (
  `log_id` int(11) NOT NULL,
  `antrenor_id` int(11) NOT NULL,
  `eski_aktif` tinyint(1) NOT NULL,
  `yeni_aktif` tinyint(1) NOT NULL,
  `degisim_zamani` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `yapan` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------

--
-- Table structure for table `dersler`
--

DROP TABLE IF EXISTS `dersler`;
CREATE TABLE `dersler` (
  `ders_id` int(11) NOT NULL,
  `tur_id` int(11) NOT NULL,
  `antrenor_id` int(11) DEFAULT NULL,
  `salon` varchar(30) NOT NULL,
  `baslangic` datetime NOT NULL,
  `sure_dk` smallint(6) NOT NULL DEFAULT '60',
  `kontenjan` smallint(6) NOT NULL DEFAULT '10'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `dersler`
--

INSERT INTO `dersler` (`ders_id`, `tur_id`, `antrenor_id`, `salon`, `baslangic`, `sure_dk`, `kontenjan`) VALUES
(1, 1, 8, 'Stüdyo 1', '2027-01-04 08:00:00', 60, 8),
(2, 2, 4, 'Stüdyo 2', '2027-01-04 10:00:00', 50, 5),
(3, 3, 3, 'Stüdyo 1', '2027-01-04 18:00:00', 45, 12),
(4, 4, 5, 'Bisiklet Salonu', '2027-01-05 19:00:00', 45, 10),
(5, 5, 11, 'Stüdyo 1', '2027-01-05 20:00:00', 60, 15),
(6, 6, 6, 'Dövüş Salonu', '2027-01-06 19:00:00', 60, 6),
(7, 1, 8, 'Stüdyo 1', '2027-01-07 08:00:00', 60, 8),
(8, 2, 4, 'Stüdyo 2', '2027-01-07 11:00:00', 50, 4),
(9, 3, NULL, 'Stüdyo 1', '2027-01-08 18:00:00', 45, 12),
(10, 4, 5, 'Bisiklet Salonu', '2027-01-09 10:00:00', 45, 10),
(11, 5, 11, 'Stüdyo 1', '2027-01-09 12:00:00', 60, 15),
(12, 6, 6, 'Dövüş Salonu', '2027-01-10 17:00:00', 60, 6);

-- --------------------------------------------------------

--
-- Table structure for table `ders_turleri`
--

DROP TABLE IF EXISTS `ders_turleri`;
CREATE TABLE `ders_turleri` (
  `tur_id` int(11) NOT NULL,
  `tur_adi` varchar(50) NOT NULL,
  `seviye` enum('Başlangıç','Orta','İleri') NOT NULL DEFAULT 'Başlangıç',
  `aciklama` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `ders_turleri`
--

INSERT INTO `ders_turleri` (`tur_id`, `tur_adi`, `seviye`, `aciklama`) VALUES
(1, 'Yoga', 'Başlangıç', 'Esneklik ve nefes çalışması'),
(2, 'Pilates', 'Orta', 'Reformer aletiyle core güçlendirme'),
(3, 'HIIT', 'İleri', 'Yüksek yoğunluklu interval antrenmanı'),
(4, 'Spinning', 'Orta', 'Müzik eşliğinde kondisyon bisikleti'),
(5, 'Zumba', 'Başlangıç', 'Dans tabanlı kardiyo'),
(6, 'Kickboks', 'İleri', 'Kondisyon ve savunma teknikleri');

-- --------------------------------------------------------

--
-- Table structure for table `egzersiz`
--

DROP TABLE IF EXISTS `egzersiz`;
CREATE TABLE `egzersiz` (
  `egzersiz_id` int(11) NOT NULL,
  `egzersiz_adi` varchar(80) NOT NULL,
  `kas_grubu` varchar(50) NOT NULL,
  `zorluk_seviyesi` varchar(20) NOT NULL DEFAULT 'Orta'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `egzersiz`
--

INSERT INTO `egzersiz` (`egzersiz_id`, `egzersiz_adi`, `kas_grubu`, `zorluk_seviyesi`) VALUES
(1, 'Bench Press', 'Göğüs', 'Orta'),
(2, 'Barfiks', 'Sırt', 'Zor'),
(3, 'Squat', 'Bacak', 'Orta'),
(4, 'Deadlift', 'Sırt', 'Zor'),
(5, 'Omuz Press', 'Omuz', 'Orta'),
(6, 'Biceps Curl', 'Kol', 'Kolay'),
(7, 'Triceps Dips', 'Kol', 'Orta'),
(8, 'Plank', 'Karın', 'Kolay'),
(9, 'Mekik', 'Karın', 'Kolay'),
(10, 'Koşu Bandı', 'Kardiyo', 'Kolay'),
(11, 'Kürek Çekme', 'Sırt', 'Orta'),
(12, 'Lunge', 'Bacak', 'Orta'),
(13, 'Şınav', 'Göğüs', 'Kolay'),
(14, 'Burpee', 'Kardiyo', 'Zor');

-- --------------------------------------------------------

--
-- Table structure for table `olcum`
--

DROP TABLE IF EXISTS `olcum`;
CREATE TABLE `olcum` (
  `olcum_id` int(11) NOT NULL,
  `uye_id` int(11) NOT NULL,
  `antrenor_id` int(11) DEFAULT NULL,
  `olcum_tarihi` date NOT NULL,
  `kilo` decimal(5,2) NOT NULL,
  `boy_cm` decimal(5,1) NOT NULL,
  `yag_orani` decimal(4,1) DEFAULT NULL,
  `bel_cevresi` decimal(5,1) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `olcum`
--

INSERT INTO `olcum` (`olcum_id`, `uye_id`, `antrenor_id`, `olcum_tarihi`, `kilo`, `boy_cm`, `yag_orani`, `bel_cevresi`) VALUES
(1, 1, 2, '2026-09-05', 68.50, 168.0, 27.5, 78.0),
(2, 1, 2, '2026-10-05', 67.20, 168.0, 26.4, 76.5),
(3, 1, 2, '2026-11-05', 66.00, 168.0, 25.3, 75.0),
(4, 1, 2, '2026-12-05', 65.10, 168.0, 24.6, 74.0),
(5, 2, 1, '2026-09-08', 84.00, 178.0, 21.0, 88.0),
(6, 2, 1, '2026-10-08', 85.20, 178.0, 20.5, 88.5),
(7, 2, 1, '2026-11-08', 86.10, 178.0, 20.1, 89.0),
(8, 3, 6, '2026-09-12', 58.40, 165.0, 25.0, 70.0),
(9, 3, 6, '2026-11-12', 57.30, 165.0, 24.1, 69.0),
(10, 4, 3, '2026-09-20', 92.00, 183.0, 24.0, 98.0),
(11, 4, 3, '2026-10-20', 90.30, 183.0, 23.2, 96.5),
(12, 4, 3, '2026-12-01', 88.00, 183.0, 22.0, 94.0),
(13, 5, 5, '2026-10-03', 72.50, 170.0, 28.0, 82.0),
(14, 5, 5, '2026-11-03', 71.00, 170.0, 27.0, 80.5),
(15, 6, 7, '2026-10-06', 76.00, 180.0, 18.5, 80.0),
(16, 7, 2, '2026-10-14', 63.80, 166.0, 26.0, 74.0),
(17, 7, 2, '2026-11-14', 62.50, 166.0, 25.1, 73.0),
(18, 8, NULL, '2026-10-22', 81.00, 176.0, NULL, 86.0),
(19, 8, 3, '2026-12-10', 79.20, 176.0, 21.8, 84.5),
(20, 9, 6, '2026-11-05', 66.00, 162.0, 29.0, 79.0),
(21, 11, NULL, '2026-12-03', 59.00, 170.0, NULL, NULL);

--
-- Triggers `olcum`
--
DROP TRIGGER IF EXISTS `trg_olcum_once_ekle`;
DELIMITER $$
CREATE TRIGGER `trg_olcum_once_ekle` BEFORE INSERT ON `olcum` FOR EACH ROW BEGIN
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
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `program`
--

DROP TABLE IF EXISTS `program`;
CREATE TABLE `program` (
  `program_id` int(11) NOT NULL,
  `antrenor_id` int(11) NOT NULL,
  `program_adi` varchar(100) NOT NULL,
  `hedef` varchar(80) NOT NULL,
  `sure_hafta` int(11) NOT NULL DEFAULT '8',
  `seviye` varchar(20) NOT NULL DEFAULT 'Orta'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `program`
--

INSERT INTO `program` (`program_id`, `antrenor_id`, `program_adi`, `hedef`, `sure_hafta`, `seviye`) VALUES
(1, 1, 'Kas Kazanımı Başlangıç', 'Kas Geliştirme', 12, 'Kolay'),
(2, 1, 'Üst Vücut Hipertrofi', 'Kas Geliştirme', 8, 'Orta'),
(3, 1, 'İleri Seviye Güç ve Kas', 'Kas Geliştirme', 10, 'Zor'),
(4, 2, 'Yağ Yakım 8 Hafta', 'Kilo Verme', 8, 'Orta'),
(5, 2, 'Başlangıç Kilo Verme', 'Kilo Verme', 6, 'Kolay'),
(6, 3, 'Güç Temelleri 5x5', 'Güç Artırma', 12, 'Orta'),
(7, 3, 'Powerlifting Hazırlık', 'Güç Artırma', 16, 'Zor'),
(8, 4, 'Core ve Duruş', 'Esneklik ve Duruş', 6, 'Kolay'),
(9, 5, 'Kardiyo Dayanıklılık', 'Dayanıklılık', 8, 'Orta'),
(10, 6, 'Yaz Öncesi Form', 'Kilo Verme', 10, 'Orta'),
(11, 7, 'Bacak Güçlendirme', 'Kas Geliştirme', 8, 'Orta'),
(12, 8, 'Mobilite ve Esneklik', 'Esneklik ve Duruş', 4, 'Kolay'),
(13, 10, 'Rehabilitasyon Sonrası Güçlenme', 'Rehabilitasyon', 6, 'Kolay');

-- --------------------------------------------------------

--
-- Table structure for table `program_egzersiz`
--

DROP TABLE IF EXISTS `program_egzersiz`;
CREATE TABLE `program_egzersiz` (
  `program_id` int(11) NOT NULL,
  `egzersiz_id` int(11) NOT NULL,
  `hafta_gunu` varchar(15) NOT NULL,
  `set_sayisi` int(11) NOT NULL DEFAULT '3',
  `tekrar_sayisi` int(11) NOT NULL DEFAULT '10'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `program_egzersiz`
--

INSERT INTO `program_egzersiz` (`program_id`, `egzersiz_id`, `hafta_gunu`, `set_sayisi`, `tekrar_sayisi`) VALUES
(1, 3, 'Pazartesi', 3, 12),
(1, 6, 'Çarşamba', 3, 12),
(1, 12, 'Cuma', 3, 10),
(1, 13, 'Pazartesi', 3, 10),
(2, 1, 'Pazartesi', 4, 8),
(2, 5, 'Pazartesi', 3, 10),
(2, 6, 'Perşembe', 3, 12),
(2, 7, 'Perşembe', 3, 12),
(3, 1, 'Cuma', 5, 5),
(3, 2, 'Salı', 4, 6),
(3, 4, 'Salı', 5, 5),
(4, 3, 'Perşembe', 3, 15),
(4, 12, 'Salı', 3, 15),
(4, 13, 'Cuma', 3, 12),
(4, 14, 'Pazartesi', 4, 12),
(5, 3, 'Salı', 3, 12),
(5, 11, 'Cumartesi', 3, 12),
(5, 13, 'Perşembe', 3, 8),
(6, 1, 'Çarşamba', 5, 5),
(6, 3, 'Pazartesi', 5, 5),
(6, 4, 'Cuma', 5, 5),
(7, 1, 'Perşembe', 5, 3),
(7, 2, 'Cuma', 4, 6),
(7, 3, 'Salı', 5, 3),
(7, 4, 'Pazartesi', 5, 3),
(8, 9, 'Pazartesi', 3, 20),
(8, 12, 'Çarşamba', 3, 12),
(8, 13, 'Cuma', 3, 10),
(9, 11, 'Cuma', 3, 15),
(9, 12, 'Çarşamba', 3, 20),
(9, 14, 'Pazartesi', 4, 10),
(10, 3, 'Pazartesi', 4, 12),
(10, 5, 'Cuma', 3, 12),
(10, 12, 'Salı', 3, 12),
(10, 14, 'Perşembe', 3, 10),
(11, 3, 'Pazartesi', 4, 10),
(11, 4, 'Perşembe', 4, 6),
(11, 12, 'Pazartesi', 3, 12),
(12, 9, 'Çarşamba', 2, 15),
(12, 12, 'Pazartesi', 2, 10),
(13, 11, 'Perşembe', 2, 10),
(13, 12, 'Cumartesi', 2, 8),
(13, 13, 'Salı', 2, 8);

-- --------------------------------------------------------

--
-- Table structure for table `rezervasyonlar`
--

DROP TABLE IF EXISTS `rezervasyonlar`;
CREATE TABLE `rezervasyonlar` (
  `rezervasyon_id` int(11) NOT NULL,
  `uye_id` int(11) NOT NULL,
  `ders_id` int(11) NOT NULL,
  `rezervasyon_tarihi` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `katilim` enum('Bekliyor','Katıldı','Gelmedi') NOT NULL DEFAULT 'Bekliyor'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `rezervasyonlar`
--

INSERT INTO `rezervasyonlar` (`rezervasyon_id`, `uye_id`, `ders_id`, `rezervasyon_tarihi`, `katilim`) VALUES
(1, 1, 2, '2026-12-10 09:12:00', 'Bekliyor'),
(2, 2, 2, '2026-12-10 09:40:00', 'Bekliyor'),
(3, 3, 2, '2026-12-10 13:05:00', 'Bekliyor'),
(4, 4, 2, '2026-12-11 08:22:00', 'Bekliyor'),
(5, 5, 2, '2026-12-11 21:47:00', 'Bekliyor'),
(6, 2, 8, '2026-12-12 10:00:00', 'Bekliyor'),
(7, 6, 8, '2026-12-12 10:31:00', 'Bekliyor'),
(8, 7, 8, '2026-12-12 17:18:00', 'Bekliyor'),
(9, 8, 8, '2026-12-13 19:02:00', 'Bekliyor'),
(10, 1, 1, '2026-12-09 20:15:00', 'Bekliyor'),
(11, 3, 1, '2026-12-10 07:55:00', 'Bekliyor'),
(12, 6, 1, '2026-12-11 12:40:00', 'Bekliyor'),
(13, 9, 1, '2026-12-14 08:10:00', 'Bekliyor'),
(14, 2, 3, '2026-12-09 18:30:00', 'Bekliyor'),
(15, 4, 3, '2026-12-10 19:45:00', 'Bekliyor'),
(16, 5, 3, '2026-12-11 07:20:00', 'Bekliyor'),
(17, 7, 3, '2026-12-12 22:05:00', 'Bekliyor'),
(18, 9, 3, '2026-12-13 09:35:00', 'Bekliyor'),
(19, 10, 3, '2026-12-15 18:50:00', 'Bekliyor'),
(20, 1, 4, '2026-12-12 14:00:00', 'Bekliyor'),
(21, 8, 4, '2026-12-13 16:25:00', 'Bekliyor'),
(22, 10, 4, '2026-12-15 19:10:00', 'Bekliyor'),
(23, 3, 5, '2026-12-11 15:30:00', 'Bekliyor'),
(24, 5, 5, '2026-12-12 08:45:00', 'Bekliyor'),
(25, 6, 5, '2026-12-13 20:20:00', 'Bekliyor'),
(26, 9, 5, '2026-12-16 10:05:00', 'Bekliyor'),
(27, 4, 6, '2026-12-14 21:00:00', 'Bekliyor'),
(28, 7, 6, '2026-12-15 11:15:00', 'Bekliyor'),
(29, 1, 7, '2026-12-15 08:05:00', 'Bekliyor'),
(30, 9, 7, '2026-12-16 07:40:00', 'Bekliyor'),
(31, 2, 9, '2026-12-14 17:55:00', 'Bekliyor'),
(32, 3, 9, '2026-12-15 13:25:00', 'Bekliyor'),
(33, 10, 9, '2026-12-16 18:35:00', 'Bekliyor'),
(34, 5, 11, '2026-12-16 09:50:00', 'Bekliyor'),
(35, 8, 11, '2026-12-16 20:30:00', 'Bekliyor'),
(36, 6, 12, '2026-12-16 12:00:00', 'Bekliyor'),
(37, 10, 12, '2026-12-17 08:15:00', 'Bekliyor');

--
-- Triggers `rezervasyonlar`
--
DROP TRIGGER IF EXISTS `trg_rezervasyon_once_ekle`;
DELIMITER $$
CREATE TRIGGER `trg_rezervasyon_once_ekle` BEFORE INSERT ON `rezervasyonlar` FOR EACH ROW BEGIN
    DECLARE v_kontenjan INT;
    DECLARE v_dolu INT;

    SELECT kontenjan INTO v_kontenjan FROM dersler WHERE ders_id = NEW.ders_id;
    SELECT COUNT(*) INTO v_dolu FROM rezervasyonlar WHERE ders_id = NEW.ders_id;

    IF v_dolu >= v_kontenjan THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Bu dersin kontenjanı dolu, rezervasyon yapılamaz.';
    END IF;
END
$$
DELIMITER ;
DROP TRIGGER IF EXISTS `trg_rezervasyon_once_guncelle`;
DELIMITER $$
CREATE TRIGGER `trg_rezervasyon_once_guncelle` BEFORE UPDATE ON `rezervasyonlar` FOR EACH ROW BEGIN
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
END
$$
DELIMITER ;
DROP TRIGGER IF EXISTS `trg_rezervasyon_sonra_sil`;
DELIMITER $$
CREATE TRIGGER `trg_rezervasyon_sonra_sil` AFTER DELETE ON `rezervasyonlar` FOR EACH ROW BEGIN
    INSERT INTO rezervasyon_arsiv (rezervasyon_id, uye_id, ders_id, rezervasyon_tarihi, iptal_eden)
    VALUES (OLD.rezervasyon_id, OLD.uye_id, OLD.ders_id, OLD.rezervasyon_tarihi, CURRENT_USER());
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `rezervasyon_arsiv`
--

DROP TABLE IF EXISTS `rezervasyon_arsiv`;
CREATE TABLE `rezervasyon_arsiv` (
  `arsiv_id` int(11) NOT NULL,
  `rezervasyon_id` int(11) NOT NULL,
  `uye_id` int(11) NOT NULL,
  `ders_id` int(11) NOT NULL,
  `rezervasyon_tarihi` datetime NOT NULL,
  `iptal_tarihi` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `iptal_eden` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `rezervasyon_arsiv`
--

INSERT INTO `rezervasyon_arsiv` (`arsiv_id`, `rezervasyon_id`, `uye_id`, `ders_id`, `rezervasyon_tarihi`, `iptal_tarihi`, `iptal_eden`) VALUES
(1, 38, 11, 4, '2026-12-08 10:00:00', '2026-12-09 14:30:00', 'root@localhost'),
(2, 39, 12, 1, '2026-12-08 11:20:00', '2026-12-10 09:00:00', 'root@localhost'),
(3, 40, 6, 3, '2026-12-09 16:45:00', '2026-12-12 18:10:00', 'root@localhost');

-- --------------------------------------------------------

--
-- Table structure for table `uyeler`
--

DROP TABLE IF EXISTS `uyeler`;
CREATE TABLE `uyeler` (
  `uye_id` int(11) NOT NULL,
  `ad` varchar(50) NOT NULL,
  `soyad` varchar(50) NOT NULL,
  `eposta` varchar(100) NOT NULL,
  `telefon` varchar(15) NOT NULL,
  `dogum_tarihi` date DEFAULT NULL,
  `cinsiyet` enum('K','E') DEFAULT NULL,
  `kayit_tarihi` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `durum` enum('aktif','pasif') NOT NULL DEFAULT 'aktif',
  `paket_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `uyeler`
--

INSERT INTO `uyeler` (`uye_id`, `ad`, `soyad`, `eposta`, `telefon`, `dogum_tarihi`, `cinsiyet`, `kayit_tarihi`, `durum`, `paket_id`) VALUES
(1, 'Elif', 'Yılmaz', 'elif.yilmaz@gmail.com', '05321234501', '1998-04-12', 'K', '2026-09-02 10:15:00', 'aktif', 2),
(2, 'Mehmet', 'Kaya', 'mehmet.kaya@hotmail.com', '05331234502', '1995-11-03', 'E', '2026-09-05 18:40:00', 'aktif', 4),
(3, 'Zeynep', 'Demir', 'zeynepdemir@gmail.com', '05441234503', '2001-02-27', 'K', '2026-09-10 09:05:00', 'aktif', 5),
(4, 'Burak', 'Şahin', 'burak.sahin@outlook.com', '05051234504', '1992-07-19', 'E', '2026-09-18 19:20:00', 'aktif', 1),
(5, 'Ayşe', 'Çelik', 'ayse.celik@gmail.com', '05361234505', '1989-12-08', 'K', '2026-10-01 08:30:00', 'aktif', 3),
(6, 'Emre', 'Aydın', 'emre.aydin@yandex.com', '05421234506', '2000-05-30', 'E', '2026-10-04 17:45:00', 'aktif', 5),
(7, 'Selin', 'Öztürk', 'selin.ozturk@gmail.com', '05301234507', '1997-09-14', 'K', '2026-10-12 12:10:00', 'aktif', 2),
(8, 'Can', 'Arslan', 'can.arslan@hotmail.com', '05551234508', '1994-01-22', 'E', '2026-10-20 20:00:00', 'aktif', 4),
(9, 'Deniz', 'Koç', 'deniz.koc@gmail.com', '05381234509', '1999-03-05', 'K', '2026-11-03 07:50:00', 'aktif', 1),
(10, 'Kerem', 'Yıldız', 'kerem.yildiz@outlook.com', '05461234510', '1996-08-17', 'E', '2026-11-15 18:25:00', 'aktif', NULL),
(11, 'Ece', 'Kurt', 'ece.kurt@gmail.com', '05061234511', '2002-10-09', 'K', '2026-12-01 11:00:00', 'aktif', 3),
(12, 'Oğuz', 'Polat', 'oguz.polat@yandex.com', '05341234512', '1990-06-25', 'E', '2026-06-10 16:35:00', 'pasif', 1);

-- --------------------------------------------------------

--
-- Table structure for table `uyelik_paketleri`
--

DROP TABLE IF EXISTS `uyelik_paketleri`;
CREATE TABLE `uyelik_paketleri` (
  `paket_id` int(11) NOT NULL,
  `paket_adi` varchar(50) NOT NULL,
  `sure_ay` tinyint(4) NOT NULL DEFAULT '1',
  `aylik_ucret` decimal(8,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `uyelik_paketleri`
--

INSERT INTO `uyelik_paketleri` (`paket_id`, `paket_adi`, `sure_ay`, `aylik_ucret`) VALUES
(1, 'Aylık Standart', 1, 1200.00),
(2, '3 Aylık Standart', 3, 1050.00),
(3, '6 Aylık Avantaj', 6, 950.00),
(4, 'Yıllık Premium', 12, 850.00),
(5, 'Öğrenci', 1, 750.00);

-- --------------------------------------------------------

--
-- Table structure for table `uye_program`
--

DROP TABLE IF EXISTS `uye_program`;
CREATE TABLE `uye_program` (
  `uye_id` int(11) NOT NULL,
  `program_id` int(11) NOT NULL,
  `baslangic_tarihi` date NOT NULL,
  `bitis_tarihi` date DEFAULT NULL,
  `durum` enum('Devam','Tamamlandı','İptal') NOT NULL DEFAULT 'Devam'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Dumping data for table `uye_program`
--

INSERT INTO `uye_program` (`uye_id`, `program_id`, `baslangic_tarihi`, `bitis_tarihi`, `durum`) VALUES
(1, 4, '2026-10-19', NULL, 'Devam'),
(1, 5, '2026-09-06', '2026-10-18', 'Tamamlandı'),
(2, 2, '2026-09-09', '2026-11-04', 'Tamamlandı'),
(2, 3, '2026-11-09', NULL, 'Devam'),
(3, 10, '2026-09-13', NULL, 'Devam'),
(4, 6, '2026-09-21', '2026-12-14', 'Tamamlandı'),
(5, 9, '2026-10-04', NULL, 'Devam'),
(6, 1, '2026-10-07', NULL, 'Devam'),
(7, 4, '2026-10-15', '2026-11-15', 'İptal'),
(7, 8, '2026-11-16', NULL, 'Devam'),
(8, 11, '2026-10-25', NULL, 'Devam'),
(9, 5, '2026-11-06', NULL, 'Devam');

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_ders_doluluk`
-- (See below for the actual view)
--
DROP VIEW IF EXISTS `vw_ders_doluluk`;
CREATE TABLE `vw_ders_doluluk` (
`ders_id` int(11)
,`ders` varchar(50)
,`baslangic` datetime
,`salon` varchar(30)
,`kontenjan` smallint(6)
,`kayitli_uye` bigint(21)
,`bos_yer` bigint(22)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_son_olcumler`
-- (See below for the actual view)
--
DROP VIEW IF EXISTS `vw_son_olcumler`;
CREATE TABLE `vw_son_olcumler` (
`uye_id` int(11)
,`uye` varchar(101)
,`olcum_tarihi` date
,`kilo` decimal(5,2)
,`boy_cm` decimal(5,1)
,`vki` double(18,1)
,`yag_orani` decimal(4,1)
,`olcen_antrenor` varchar(101)
);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `antrenor`
--
ALTER TABLE `antrenor`
  ADD PRIMARY KEY (`antrenor_id`),
  ADD UNIQUE KEY `eposta` (`eposta`);

--
-- Indexes for table `antrenor_log`
--
ALTER TABLE `antrenor_log`
  ADD PRIMARY KEY (`log_id`);

--
-- Indexes for table `dersler`
--
ALTER TABLE `dersler`
  ADD PRIMARY KEY (`ders_id`),
  ADD UNIQUE KEY `uq_salon_saat` (`salon`,`baslangic`),
  ADD KEY `fk_ders_tur` (`tur_id`),
  ADD KEY `idx_dersler_baslangic` (`baslangic`);

--
-- Indexes for table `ders_turleri`
--
ALTER TABLE `ders_turleri`
  ADD PRIMARY KEY (`tur_id`),
  ADD UNIQUE KEY `tur_adi` (`tur_adi`);

--
-- Indexes for table `egzersiz`
--
ALTER TABLE `egzersiz`
  ADD PRIMARY KEY (`egzersiz_id`),
  ADD UNIQUE KEY `egzersiz_adi` (`egzersiz_adi`);

--
-- Indexes for table `olcum`
--
ALTER TABLE `olcum`
  ADD PRIMARY KEY (`olcum_id`),
  ADD KEY `fk_olcum_antrenor` (`antrenor_id`),
  ADD KEY `idx_olcum_uye_tarih` (`uye_id`,`olcum_tarihi`);

--
-- Indexes for table `program`
--
ALTER TABLE `program`
  ADD PRIMARY KEY (`program_id`),
  ADD KEY `fk_program_antrenor` (`antrenor_id`);

--
-- Indexes for table `program_egzersiz`
--
ALTER TABLE `program_egzersiz`
  ADD PRIMARY KEY (`program_id`,`egzersiz_id`,`hafta_gunu`),
  ADD KEY `fk_pe_egzersiz` (`egzersiz_id`);

--
-- Indexes for table `rezervasyonlar`
--
ALTER TABLE `rezervasyonlar`
  ADD PRIMARY KEY (`rezervasyon_id`),
  ADD UNIQUE KEY `uq_uye_ders` (`uye_id`,`ders_id`),
  ADD KEY `fk_rez_ders` (`ders_id`);

--
-- Indexes for table `rezervasyon_arsiv`
--
ALTER TABLE `rezervasyon_arsiv`
  ADD PRIMARY KEY (`arsiv_id`);

--
-- Indexes for table `uyeler`
--
ALTER TABLE `uyeler`
  ADD PRIMARY KEY (`uye_id`),
  ADD UNIQUE KEY `eposta` (`eposta`),
  ADD UNIQUE KEY `telefon` (`telefon`),
  ADD KEY `fk_uye_paket` (`paket_id`);

--
-- Indexes for table `uyelik_paketleri`
--
ALTER TABLE `uyelik_paketleri`
  ADD PRIMARY KEY (`paket_id`),
  ADD UNIQUE KEY `paket_adi` (`paket_adi`);

--
-- Indexes for table `uye_program`
--
ALTER TABLE `uye_program`
  ADD PRIMARY KEY (`uye_id`,`program_id`,`baslangic_tarihi`),
  ADD KEY `fk_up_program` (`program_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `antrenor`
--
ALTER TABLE `antrenor`
  MODIFY `antrenor_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `antrenor_log`
--
ALTER TABLE `antrenor_log`
  MODIFY `log_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `dersler`
--
ALTER TABLE `dersler`
  MODIFY `ders_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `ders_turleri`
--
ALTER TABLE `ders_turleri`
  MODIFY `tur_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `egzersiz`
--
ALTER TABLE `egzersiz`
  MODIFY `egzersiz_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT for table `olcum`
--
ALTER TABLE `olcum`
  MODIFY `olcum_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=22;

--
-- AUTO_INCREMENT for table `program`
--
ALTER TABLE `program`
  MODIFY `program_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `rezervasyonlar`
--
ALTER TABLE `rezervasyonlar`
  MODIFY `rezervasyon_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=38;

--
-- AUTO_INCREMENT for table `rezervasyon_arsiv`
--
ALTER TABLE `rezervasyon_arsiv`
  MODIFY `arsiv_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `uyeler`
--
ALTER TABLE `uyeler`
  MODIFY `uye_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=13;

--
-- AUTO_INCREMENT for table `uyelik_paketleri`
--
ALTER TABLE `uyelik_paketleri`
  MODIFY `paket_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

-- --------------------------------------------------------

--
-- Structure for view `vw_ders_doluluk`
--
DROP TABLE IF EXISTS `vw_ders_doluluk`;

DROP VIEW IF EXISTS `vw_ders_doluluk`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vw_ders_doluluk`  AS SELECT `d`.`ders_id` AS `ders_id`, `t`.`tur_adi` AS `ders`, `d`.`baslangic` AS `baslangic`, `d`.`salon` AS `salon`, `d`.`kontenjan` AS `kontenjan`, count(`r`.`rezervasyon_id`) AS `kayitli_uye`, (`d`.`kontenjan` - count(`r`.`rezervasyon_id`)) AS `bos_yer` FROM ((`dersler` `d` join `ders_turleri` `t` on((`t`.`tur_id` = `d`.`tur_id`))) left join `rezervasyonlar` `r` on((`r`.`ders_id` = `d`.`ders_id`))) GROUP BY `d`.`ders_id`, `t`.`tur_adi`, `d`.`baslangic`, `d`.`salon`, `d`.`kontenjan` ;

-- --------------------------------------------------------

--
-- Structure for view `vw_son_olcumler`
--
DROP TABLE IF EXISTS `vw_son_olcumler`;

DROP VIEW IF EXISTS `vw_son_olcumler`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vw_son_olcumler`  AS SELECT `u`.`uye_id` AS `uye_id`, concat(`u`.`ad`,' ',`u`.`soyad`) AS `uye`, `o`.`olcum_tarihi` AS `olcum_tarihi`, `o`.`kilo` AS `kilo`, `o`.`boy_cm` AS `boy_cm`, round((`o`.`kilo` / pow((`o`.`boy_cm` / 100),2)),1) AS `vki`, `o`.`yag_orani` AS `yag_orani`, concat(`a`.`ad`,' ',`a`.`soyad`) AS `olcen_antrenor` FROM ((`olcum` `o` join `uyeler` `u` on((`u`.`uye_id` = `o`.`uye_id`))) left join `antrenor` `a` on((`a`.`antrenor_id` = `o`.`antrenor_id`))) WHERE (`o`.`olcum_tarihi` = (select max(`o2`.`olcum_tarihi`) from `olcum` `o2` where (`o2`.`uye_id` = `o`.`uye_id`))) ;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `dersler`
--
ALTER TABLE `dersler`
  ADD CONSTRAINT `fk_ders_tur` FOREIGN KEY (`tur_id`) REFERENCES `ders_turleri` (`tur_id`) ON UPDATE CASCADE;

--
-- Constraints for table `olcum`
--
ALTER TABLE `olcum`
  ADD CONSTRAINT `fk_olcum_antrenor` FOREIGN KEY (`antrenor_id`) REFERENCES `antrenor` (`antrenor_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_olcum_uye` FOREIGN KEY (`uye_id`) REFERENCES `uyeler` (`uye_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `program`
--
ALTER TABLE `program`
  ADD CONSTRAINT `fk_program_antrenor` FOREIGN KEY (`antrenor_id`) REFERENCES `antrenor` (`antrenor_id`) ON UPDATE CASCADE;

--
-- Constraints for table `program_egzersiz`
--
ALTER TABLE `program_egzersiz`
  ADD CONSTRAINT `fk_pe_egzersiz` FOREIGN KEY (`egzersiz_id`) REFERENCES `egzersiz` (`egzersiz_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_pe_program` FOREIGN KEY (`program_id`) REFERENCES `program` (`program_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `rezervasyonlar`
--
ALTER TABLE `rezervasyonlar`
  ADD CONSTRAINT `fk_rez_ders` FOREIGN KEY (`ders_id`) REFERENCES `dersler` (`ders_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_rez_uye` FOREIGN KEY (`uye_id`) REFERENCES `uyeler` (`uye_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `uyeler`
--
ALTER TABLE `uyeler`
  ADD CONSTRAINT `fk_uye_paket` FOREIGN KEY (`paket_id`) REFERENCES `uyelik_paketleri` (`paket_id`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `uye_program`
--
ALTER TABLE `uye_program`
  ADD CONSTRAINT `fk_up_program` FOREIGN KEY (`program_id`) REFERENCES `program` (`program_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_up_uye` FOREIGN KEY (`uye_id`) REFERENCES `uyeler` (`uye_id`) ON DELETE CASCADE ON UPDATE CASCADE;
SET FOREIGN_KEY_CHECKS=1;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
