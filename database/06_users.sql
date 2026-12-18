-- Kullanıcı ve yetki (GRANT)
-- Veri tabanı: spor_salonu

-- A BÖLÜMÜ
CREATE USER IF NOT EXISTS 'spor_app'@'localhost' IDENTIFIED BY 'SporApp.2026';

GRANT EXECUTE ON spor_salonu.* TO 'spor_app'@'localhost';

GRANT SELECT ON spor_salonu.vw_ders_doluluk TO 'spor_app'@'localhost';

FLUSH PRIVILEGES;
