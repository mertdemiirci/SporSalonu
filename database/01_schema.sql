-- Tablolar
-- Veri tabanı: spor_salonu
-- Kural: bağlanılan tablo dosyada üstte olmalı.

-- A BÖLÜMÜ (üyeler, dersler, ders rezervasyonları)


-- B BÖLÜMÜ (antrenörler, programlar, ölçümler)

-- Antrenörler: salonda çalışan kişisel antrenörlerin bilgileri.
CREATE TABLE antrenor (
    antrenor_id        INT AUTO_INCREMENT PRIMARY KEY,
    ad                 VARCHAR(50)  NOT NULL,
    soyad              VARCHAR(50)  NOT NULL,
    eposta             VARCHAR(100) NOT NULL UNIQUE,
    telefon            VARCHAR(20)  NULL,
    uzmanlik_alani     VARCHAR(80)  NOT NULL DEFAULT 'Genel Fitness',
    ise_baslama_tarihi DATE         NOT NULL,
    aktif              TINYINT(1)   NOT NULL DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Egzersizler: programlarda kullanılabilecek hareketlerin listesi.
CREATE TABLE egzersiz (
    egzersiz_id     INT AUTO_INCREMENT PRIMARY KEY,
    egzersiz_adi    VARCHAR(80) NOT NULL UNIQUE,
    kas_grubu       VARCHAR(50) NOT NULL,
    zorluk_seviyesi VARCHAR(20) NOT NULL DEFAULT 'Orta'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Programlar: bir antrenörün hazırladığı antrenman programı şablonları.
-- Programı olan antrenör silinemez (RESTRICT); antrenör numarası değişirse programa yansır (CASCADE).
CREATE TABLE program (
    program_id   INT AUTO_INCREMENT PRIMARY KEY,
    antrenor_id  INT          NOT NULL,
    program_adi  VARCHAR(100) NOT NULL,
    hedef        VARCHAR(80)  NOT NULL,
    sure_hafta   INT          NOT NULL DEFAULT 8,
    seviye       VARCHAR(20)  NOT NULL DEFAULT 'Orta',
    CONSTRAINT fk_program_antrenor FOREIGN KEY (antrenor_id)
        REFERENCES antrenor (antrenor_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Program-egzersiz: hangi programda hangi gün hangi egzersiz kaç set ve tekrar yapılır (M:N ara tablo).
-- Program silinirse satırları da silinir (CASCADE); programda kullanılan egzersiz silinemez (RESTRICT).
CREATE TABLE program_egzersiz (
    program_id    INT         NOT NULL,
    egzersiz_id   INT         NOT NULL,
    hafta_gunu    VARCHAR(15) NOT NULL,
    set_sayisi    INT         NOT NULL DEFAULT 3,
    tekrar_sayisi INT         NOT NULL DEFAULT 10,
    PRIMARY KEY (program_id, egzersiz_id, hafta_gunu),
    CONSTRAINT fk_pe_program FOREIGN KEY (program_id)
        REFERENCES program (program_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pe_egzersiz FOREIGN KEY (egzersiz_id)
        REFERENCES egzersiz (egzersiz_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;