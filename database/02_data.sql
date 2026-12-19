-- Örnek veri
-- Veri tabanı: spor_salonu
-- Kural: önce bağlanılan tabloya veri eklenir.

-- A BÖLÜMÜ (üyeler, dersler, ders rezervasyonları)
INSERT INTO uyelik_paketleri (paket_id, paket_adi, sure_ay, aylik_ucret) VALUES
(1, 'Aylık Standart',     1, 1200.00),
(2, '3 Aylık Standart',   3, 1050.00),
(3, '6 Aylık Avantaj',    6,  950.00),
(4, 'Yıllık Premium',    12,  850.00),
(5, 'Öğrenci',            1,  750.00);

INSERT INTO uyeler (uye_id, ad, soyad, eposta, telefon, dogum_tarihi, cinsiyet, kayit_tarihi, durum, paket_id) VALUES
(1,  'Elif',    'Yılmaz',   'elif.yilmaz@gmail.com',     '05321234501', '1998-04-12', 'K', '2026-09-02 10:15:00', 'aktif', 2),
(2,  'Mehmet',  'Kaya',     'mehmet.kaya@hotmail.com',   '05331234502', '1995-11-03', 'E', '2026-09-05 18:40:00', 'aktif', 4),
(3,  'Zeynep',  'Demir',    'zeynepdemir@gmail.com',     '05441234503', '2001-02-27', 'K', '2026-09-10 09:05:00', 'aktif', 5),
(4,  'Burak',   'Şahin',    'burak.sahin@outlook.com',   '05051234504', '1992-07-19', 'E', '2026-09-18 19:20:00', 'aktif', 1),
(5,  'Ayşe',    'Çelik',    'ayse.celik@gmail.com',      '05361234505', '1989-12-08', 'K', '2026-10-01 08:30:00', 'aktif', 3),
(6,  'Emre',    'Aydın',    'emre.aydin@yandex.com',     '05421234506', '2000-05-30', 'E', '2026-10-04 17:45:00', 'aktif', 5),
(7,  'Selin',   'Öztürk',   'selin.ozturk@gmail.com',    '05301234507', '1997-09-14', 'K', '2026-10-12 12:10:00', 'aktif', 2),
(8,  'Can',     'Arslan',   'can.arslan@hotmail.com',    '05551234508', '1994-01-22', 'E', '2026-10-20 20:00:00', 'aktif', 4),
(9,  'Deniz',   'Koç',      'deniz.koc@gmail.com',       '05381234509', '1999-03-05', 'K', '2026-11-03 07:50:00', 'aktif', 1),
(10, 'Kerem',   'Yıldız',   'kerem.yildiz@outlook.com',  '05461234510', '1996-08-17', 'E', '2026-11-15 18:25:00', 'aktif', NULL),
(11, 'Ece',     'Kurt',     'ece.kurt@gmail.com',        '05061234511', '2002-10-09', 'K', '2026-12-01 11:00:00', 'aktif', 3),
(12, 'Oğuz',    'Polat',    'oguz.polat@yandex.com',     '05341234512', '1990-06-25', 'E', '2026-06-10 16:35:00', 'pasif', 1);

INSERT INTO ders_turleri (tur_id, tur_adi, seviye, aciklama) VALUES
(1, 'Yoga',      'Başlangıç', 'Esneklik ve nefes çalışması'),
(2, 'Pilates',   'Orta',      'Reformer aletiyle core güçlendirme'),
(3, 'HIIT',      'İleri',     'Yüksek yoğunluklu interval antrenmanı'),
(4, 'Spinning',  'Orta',      'Müzik eşliğinde kondisyon bisikleti'),
(5, 'Zumba',     'Başlangıç', 'Dans tabanlı kardiyo'),
(6, 'Kickboks',  'İleri',     'Kondisyon ve savunma teknikleri');

INSERT INTO dersler (ders_id, tur_id, antrenor_id, salon, baslangic, sure_dk, kontenjan) VALUES
(1,  1, NULL, 'Stüdyo 1',        '2027-01-04 08:00:00', 60,  8),
(2,  2, NULL, 'Stüdyo 2',        '2027-01-04 10:00:00', 50,  5),
(3,  3, NULL, 'Stüdyo 1',        '2027-01-04 18:00:00', 45, 12),
(4,  4, NULL, 'Bisiklet Salonu', '2027-01-05 19:00:00', 45, 10),
(5,  5, NULL, 'Stüdyo 1',        '2027-01-05 20:00:00', 60, 15),
(6,  6, NULL, 'Dövüş Salonu',    '2027-01-06 19:00:00', 60,  6),
(7,  1, NULL, 'Stüdyo 1',        '2027-01-07 08:00:00', 60,  8),
(8,  2, NULL, 'Stüdyo 2',        '2027-01-07 11:00:00', 50,  4),
(9,  3, NULL, 'Stüdyo 1',        '2027-01-08 18:00:00', 45, 12),
(10, 4, NULL, 'Bisiklet Salonu', '2027-01-09 10:00:00', 45, 10),
(11, 5, NULL, 'Stüdyo 1',        '2027-01-09 12:00:00', 60, 15),
(12, 6, NULL, 'Dövüş Salonu',    '2027-01-10 17:00:00', 60,  6);

INSERT INTO rezervasyonlar (rezervasyon_id, uye_id, ders_id, rezervasyon_tarihi) VALUES
(1,  1, 2, '2026-12-10 09:12:00'),
(2,  2, 2, '2026-12-10 09:40:00'),
(3,  3, 2, '2026-12-10 13:05:00'),
(4,  4, 2, '2026-12-11 08:22:00'),
(5,  5, 2, '2026-12-11 21:47:00'),
(6,  2, 8, '2026-12-12 10:00:00'),
(7,  6, 8, '2026-12-12 10:31:00'),
(8,  7, 8, '2026-12-12 17:18:00'),
(9,  8, 8, '2026-12-13 19:02:00'),
(10, 1, 1, '2026-12-09 20:15:00'),
(11, 3, 1, '2026-12-10 07:55:00'),
(12, 6, 1, '2026-12-11 12:40:00'),
(13, 9, 1, '2026-12-14 08:10:00'),
(14, 2,  3, '2026-12-09 18:30:00'),
(15, 4,  3, '2026-12-10 19:45:00'),
(16, 5,  3, '2026-12-11 07:20:00'),
(17, 7,  3, '2026-12-12 22:05:00'),
(18, 9,  3, '2026-12-13 09:35:00'),
(19, 10, 3, '2026-12-15 18:50:00'),
(20, 1,  4, '2026-12-12 14:00:00'),
(21, 8,  4, '2026-12-13 16:25:00'),
(22, 10, 4, '2026-12-15 19:10:00'),
(23, 3, 5, '2026-12-11 15:30:00'),
(24, 5, 5, '2026-12-12 08:45:00'),
(25, 6, 5, '2026-12-13 20:20:00'),
(26, 9, 5, '2026-12-16 10:05:00'),
(27, 4, 6, '2026-12-14 21:00:00'),
(28, 7, 6, '2026-12-15 11:15:00'),
(29, 1, 7, '2026-12-15 08:05:00'),
(30, 9, 7, '2026-12-16 07:40:00'),
(31, 2,  9, '2026-12-14 17:55:00'),
(32, 3,  9, '2026-12-15 13:25:00'),
(33, 10, 9, '2026-12-16 18:35:00'),
(34, 5, 11, '2026-12-16 09:50:00'),
(35, 8, 11, '2026-12-16 20:30:00'),
(36, 6,  12, '2026-12-16 12:00:00'),
(37, 10, 12, '2026-12-17 08:15:00');

INSERT INTO rezervasyon_arsiv (rezervasyon_id, uye_id, ders_id, rezervasyon_tarihi, iptal_tarihi, iptal_eden) VALUES
(38, 11, 4, '2026-12-08 10:00:00', '2026-12-09 14:30:00', 'root@localhost'),
(39, 12, 1, '2026-12-08 11:20:00', '2026-12-10 09:00:00', 'root@localhost'),
(40, 6,  3, '2026-12-09 16:45:00', '2026-12-12 18:10:00', 'root@localhost');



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

UPDATE dersler SET antrenor_id = 8  WHERE ders_id IN (1, 7);
UPDATE dersler SET antrenor_id = 4  WHERE ders_id IN (2, 8);
UPDATE dersler SET antrenor_id = 3  WHERE ders_id = 3;
UPDATE dersler SET antrenor_id = 5  WHERE ders_id IN (4, 10);
UPDATE dersler SET antrenor_id = 11 WHERE ders_id IN (5, 11);
UPDATE dersler SET antrenor_id = 6  WHERE ders_id IN (6, 12);

INSERT INTO program (antrenor_id, program_adi, hedef, sure_hafta, seviye) VALUES
(1,  'Kas Kazanımı Başlangıç',          'Kas Geliştirme',     12, 'Kolay'),
(1,  'Üst Vücut Hipertrofi',            'Kas Geliştirme',      8, 'Orta'),
(1,  'İleri Seviye Güç ve Kas',         'Kas Geliştirme',     10, 'Zor'),
(2,  'Yağ Yakım 8 Hafta',               'Kilo Verme',          8, 'Orta'),
(2,  'Başlangıç Kilo Verme',            'Kilo Verme',          6, 'Kolay'),
(3,  'Güç Temelleri 5x5',               'Güç Artırma',        12, 'Orta'),
(3,  'Powerlifting Hazırlık',           'Güç Artırma',        16, 'Zor'),
(4,  'Core ve Duruş',                   'Esneklik ve Duruş',   6, 'Kolay'),
(5,  'Kardiyo Dayanıklılık',            'Dayanıklılık',        8, 'Orta'),
(6,  'Yaz Öncesi Form',                 'Kilo Verme',         10, 'Orta'),
(7,  'Bacak Güçlendirme',               'Kas Geliştirme',      8, 'Orta'),
(8,  'Mobilite ve Esneklik',            'Esneklik ve Duruş',   4, 'Kolay'),
(10, 'Rehabilitasyon Sonrası Güçlenme', 'Rehabilitasyon',      6, 'Kolay');

INSERT INTO program_egzersiz (program_id, egzersiz_id, hafta_gunu, set_sayisi, tekrar_sayisi) VALUES
(1, 13, 'Pazartesi', 3, 10), (1, 3,  'Pazartesi', 3, 12), (1, 6,  'Çarşamba',  3, 12), (1, 12, 'Cuma',      3, 10),
(2, 1,  'Pazartesi', 4, 8),  (2, 5,  'Pazartesi', 3, 10), (2, 7,  'Perşembe',  3, 12), (2, 6,  'Perşembe',  3, 12),
(3, 4,  'Salı',      5, 5),  (3, 2,  'Salı',      4, 6),  (3, 1,  'Cuma',      5, 5),
(4, 14, 'Pazartesi', 4, 12), (4, 12, 'Salı',      3, 15), (4, 3,  'Perşembe',  3, 15), (4, 13, 'Cuma',      3, 12),
(5, 3,  'Salı',      3, 12), (5, 13, 'Perşembe',  3, 8),  (5, 11, 'Cumartesi', 3, 12),
(6, 3,  'Pazartesi', 5, 5),  (6, 1,  'Çarşamba',  5, 5),  (6, 4,  'Cuma',      5, 5),
(7, 4,  'Pazartesi', 5, 3),  (7, 3,  'Salı',      5, 3),  (7, 1,  'Perşembe',  5, 3),  (7, 2,  'Cuma',      4, 6),
(8, 9,  'Pazartesi', 3, 20), (8, 12, 'Çarşamba',  3, 12), (8, 13, 'Cuma',      3, 10),
(9, 14, 'Pazartesi', 4, 10), (9, 12, 'Çarşamba',  3, 20), (9, 11, 'Cuma',      3, 15),
(10, 3, 'Pazartesi', 4, 12), (10, 12,'Salı',      3, 12), (10, 14,'Perşembe',  3, 10), (10, 5, 'Cuma',      3, 12),
(11, 3, 'Pazartesi', 4, 10), (11, 12,'Pazartesi', 3, 12), (11, 4, 'Perşembe',  4, 6),
(12, 12,'Pazartesi', 2, 10), (12, 9, 'Çarşamba',  2, 15),
(13, 13,'Salı',      2, 8),  (13, 11,'Perşembe',  2, 10), (13, 12,'Cumartesi', 2, 8);

INSERT INTO olcum (uye_id, antrenor_id, olcum_tarihi, kilo, boy_cm, yag_orani, bel_cevresi) VALUES
(1, 2,    '2026-09-05', 68.50, 168.0, 27.5, 78.0),
(1, 2,    '2026-10-05', 67.20, 168.0, 26.4, 76.5),
(1, 2,    '2026-11-05', 66.00, 168.0, 25.3, 75.0),
(1, 2,    '2026-12-05', 65.10, 168.0, 24.6, 74.0),
(2, 1,    '2026-09-08', 84.00, 178.0, 21.0, 88.0),
(2, 1,    '2026-10-08', 85.20, 178.0, 20.5, 88.5),
(2, 1,    '2026-11-08', 86.10, 178.0, 20.1, 89.0),
(3, 6,    '2026-09-12', 58.40, 165.0, 25.0, 70.0),
(3, 6,    '2026-11-12', 57.30, 165.0, 24.1, 69.0),
(4, 3,    '2026-09-20', 92.00, 183.0, 24.0, 98.0),
(4, 3,    '2026-10-20', 90.30, 183.0, 23.2, 96.5),
(4, 3,    '2026-12-01', 88.00, 183.0, 22.0, 94.0),
(5, 5,    '2026-10-03', 72.50, 170.0, 28.0, 82.0),
(5, 5,    '2026-11-03', 71.00, 170.0, 27.0, 80.5),
(6, 7,    '2026-10-06', 76.00, 180.0, 18.5, 80.0),
(7, 2,    '2026-10-14', 63.80, 166.0, 26.0, 74.0),
(7, 2,    '2026-11-14', 62.50, 166.0, 25.1, 73.0),
(8, NULL, '2026-10-22', 81.00, 176.0, NULL, 86.0),
(8, 3,    '2026-12-10', 79.20, 176.0, 21.8, 84.5),
(9, 6,    '2026-11-05', 66.00, 162.0, 29.0, 79.0),
(11, NULL,'2026-12-03', 59.00, 170.0, NULL, NULL);

INSERT INTO uye_program (uye_id, program_id, baslangic_tarihi, bitis_tarihi, durum) VALUES
(1, 5,  '2026-09-06', '2026-10-18', 'Tamamlandı'),
(1, 4,  '2026-10-19', NULL,         'Devam'),
(2, 2,  '2026-09-09', '2026-11-04', 'Tamamlandı'),
(2, 3,  '2026-11-09', NULL,         'Devam'),
(3, 10, '2026-09-13', NULL,         'Devam'),
(4, 6,  '2026-09-21', '2026-12-14', 'Tamamlandı'),
(5, 9,  '2026-10-04', NULL,         'Devam'),
(6, 1,  '2026-10-07', NULL,         'Devam'),
(7, 4,  '2026-10-15', '2026-11-15', 'İptal'),
(7, 8,  '2026-11-16', NULL,         'Devam'),
(8, 11, '2026-10-25', NULL,         'Devam'),
(9, 5,  '2026-11-06', NULL,         'Devam');