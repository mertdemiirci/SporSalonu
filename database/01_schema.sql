-- Tablolar
-- Veri tabanı: spor_salonu
-- Kural: bağlanılan tablo dosyada üstte olmalı.

-- A BÖLÜMÜ (üyeler, dersler, ders rezervasyonları)
CREATE TABLE uyelik_paketleri (
    paket_id     INT AUTO_INCREMENT PRIMARY KEY,
    paket_adi    VARCHAR(50)  NOT NULL UNIQUE,
    sure_ay      TINYINT      NOT NULL DEFAULT 1,
    aylik_ucret  DECIMAL(8,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE uyeler (
    uye_id        INT AUTO_INCREMENT PRIMARY KEY,
    ad            VARCHAR(50)  NOT NULL,
    soyad         VARCHAR(50)  NOT NULL,
    eposta        VARCHAR(100) NOT NULL UNIQUE,
    telefon       VARCHAR(15)  NOT NULL UNIQUE,
    dogum_tarihi  DATE         NULL,
    cinsiyet      ENUM('K','E') NULL,
    kayit_tarihi  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    durum         ENUM('aktif','pasif') NOT NULL DEFAULT 'aktif',
    paket_id      INT          NULL,
    CONSTRAINT fk_uye_paket FOREIGN KEY (paket_id)
        REFERENCES uyelik_paketleri (paket_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE ders_turleri (
    tur_id    INT AUTO_INCREMENT PRIMARY KEY,
    tur_adi   VARCHAR(50)  NOT NULL UNIQUE,
    seviye    ENUM('Başlangıç','Orta','İleri') NOT NULL DEFAULT 'Başlangıç',
    aciklama  VARCHAR(255) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE dersler (
    ders_id      INT AUTO_INCREMENT PRIMARY KEY,
    tur_id       INT         NOT NULL,
    antrenor_id  INT         NULL,
    salon        VARCHAR(30) NOT NULL,
    baslangic    DATETIME    NOT NULL,
    sure_dk      SMALLINT    NOT NULL DEFAULT 60,
    kontenjan    SMALLINT    NOT NULL DEFAULT 10,
    UNIQUE KEY uq_salon_saat (salon, baslangic),
    CONSTRAINT fk_ders_tur FOREIGN KEY (tur_id)
        REFERENCES ders_turleri (tur_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE rezervasyonlar (
    rezervasyon_id      INT AUTO_INCREMENT PRIMARY KEY,
    uye_id              INT      NOT NULL,
    ders_id             INT      NOT NULL,
    rezervasyon_tarihi  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    katilim             ENUM('Bekliyor','Katıldı','Gelmedi') NOT NULL DEFAULT 'Bekliyor',
    UNIQUE KEY uq_uye_ders (uye_id, ders_id),
    CONSTRAINT fk_rez_uye FOREIGN KEY (uye_id)
        REFERENCES uyeler (uye_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_rez_ders FOREIGN KEY (ders_id)
        REFERENCES dersler (ders_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE rezervasyon_arsiv (
    arsiv_id            INT AUTO_INCREMENT PRIMARY KEY,
    rezervasyon_id      INT          NOT NULL,
    uye_id              INT          NOT NULL,
    ders_id             INT          NOT NULL,
    rezervasyon_tarihi  DATETIME     NOT NULL,
    iptal_tarihi        DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    iptal_eden          VARCHAR(100) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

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

-- Ölçümler: üyelerin tarihli vücut ölçüleri; antrenör ayrılırsa kayıt kalır, antrenör boşalır.
CREATE TABLE olcum (
    olcum_id     INT AUTO_INCREMENT PRIMARY KEY,
    uye_id       INT          NOT NULL,
    antrenor_id  INT          NULL,
    olcum_tarihi DATE         NOT NULL,
    kilo         DECIMAL(5,2) NOT NULL,
    boy_cm       DECIMAL(5,1) NOT NULL,
    yag_orani    DECIMAL(4,1) NULL,
    bel_cevresi  DECIMAL(5,1) NULL,
    CONSTRAINT fk_olcum_uye FOREIGN KEY (uye_id)
        REFERENCES uyeler (uye_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_olcum_antrenor FOREIGN KEY (antrenor_id)
        REFERENCES antrenor (antrenor_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Üye-program: hangi üye hangi programı ne zaman başlattı (üyeler ile program arasında M:N ara tablo).
CREATE TABLE uye_program (
    uye_id           INT  NOT NULL,
    program_id       INT  NOT NULL,
    baslangic_tarihi DATE NOT NULL,
    bitis_tarihi     DATE NULL,
    durum            ENUM('Devam','Tamamlandı','İptal') NOT NULL DEFAULT 'Devam',
    PRIMARY KEY (uye_id, program_id, baslangic_tarihi),
    CONSTRAINT fk_up_uye FOREIGN KEY (uye_id)
        REFERENCES uyeler (uye_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_up_program FOREIGN KEY (program_id)
        REFERENCES program (program_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Antrenör log: antrenörün aktif/pasif durumu değiştiğinde eski ve yeni değeri saklar.
CREATE TABLE antrenor_log (
    log_id         INT AUTO_INCREMENT PRIMARY KEY,
    antrenor_id    INT          NOT NULL,
    eski_aktif     TINYINT(1)   NOT NULL,
    yeni_aktif     TINYINT(1)   NOT NULL,
    degisim_zamani DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    yapan          VARCHAR(100) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;