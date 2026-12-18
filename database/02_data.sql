-- Örnek veri
-- Veri tabanı: spor_salonu
-- Kural: önce bağlanılan tabloya veri eklenir.

-- A BÖLÜMÜ (üyeler, dersler, ders rezervasyonları)


-- B BÖLÜMÜ (antrenörler, programlar, ölçümler)

INSERT INTO antrenor (ad, soyad, eposta, telefon, uzmanlik_alani, ise_baslama_tarihi, aktif) VALUES
('Emre',   'Yıldırım', 'emre.yildirim@gucsalonu.com',   '0532 410 22 18', 'Kas Geliştirme',  '2019-03-11', 1),
('Selin',  'Aksoy',    'selin.aksoy@gucsalonu.com',     '0533 520 31 47', 'Kilo Verme',      '2020-09-01', 1),
('Burak',  'Çelik',    'burak.celik@gucsalonu.com',     '0535 611 08 92', 'Güç Antrenmanı',  '2018-01-15', 1),
('Derya',  'Kaplan',   'derya.kaplan@gucsalonu.com',    '0536 702 55 13', 'Pilates',         '2021-05-24', 1),
('Mehmet', 'Arslan',   'mehmet.arslan@gucsalonu.com',   '0537 833 40 66', 'Kardiyo',         '2017-10-02', 1),
('Zeynep', 'Korkmaz',  'zeynep.korkmaz@gucsalonu.com',  '0538 944 17 29', 'Kilo Verme',      '2022-02-14', 1),
('Can',    'Öztürk',   'can.ozturk@gucsalonu.com',      '0539 055 63 71', 'Kas Geliştirme',  '2023-06-05', 1),
('Elif',   'Demirci',  'elif.demirci@gucsalonu.com',    '0541 166 82 05', 'Yoga',            '2020-01-20', 1),
('Kerem',  'Şahin',    'kerem.sahin@gucsalonu.com',     '0542 277 94 38', 'Güç Antrenmanı',  '2019-11-18', 0),
('Ayşe',   'Polat',    'ayse.polat@gucsalonu.com',      '0543 388 06 54', 'Rehabilitasyon',  '2021-08-30', 1),
('Oğuz',   'Karaca',   'oguz.karaca@gucsalonu.com',     '0544 499 17 80', 'Kardiyo',         '2024-03-04', 1),
('Naz',    'Erdoğan',  'naz.erdogan@gucsalonu.com',     NULL,             'Genel Fitness',   '2025-09-15', 1);

INSERT INTO egzersiz (egzersiz_adi, kas_grubu, zorluk_seviyesi) VALUES
('Bench Press',  'Göğüs',   'Orta'),
('Barfiks',      'Sırt',    'Zor'),
('Squat',        'Bacak',   'Orta'),
('Deadlift',     'Sırt',    'Zor'),
('Omuz Press',   'Omuz',    'Orta'),
('Biceps Curl',  'Kol',     'Kolay'),
('Triceps Dips', 'Kol',     'Orta'),
('Plank',        'Karın',   'Kolay'),
('Mekik',        'Karın',   'Kolay'),
('Koşu Bandı',   'Kardiyo', 'Kolay'),
('Kürek Çekme',  'Sırt',    'Orta'),
('Lunge',        'Bacak',   'Orta'),
('Şınav',        'Göğüs',   'Kolay'),
('Burpee',       'Kardiyo', 'Zor');