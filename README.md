# Spor Salonu ve Kişisel Antrenör Platformu

MBP 203 Veri Tabanı dönem sonu projesi

## Ekip
| Kişi | Ad Soyad | Numara | Konu |
|---|---|---|---|
| A |Mert DEMİRCİ |20242425011 | Üyeler, dersler, ders rezervasyonları |
| B | | | Antrenörler, programlar, ölçümler |

## Senaryo
Senaryo 14: Spor salonu ve kişisel antrenör platformu.

Bu veri tabanı bir spor salonunun üyelerini, üyelik paketlerini, grup derslerini ve bu derslere yapılan rezervasyonları; salonda çalışan antrenörleri, antrenman programlarını ve üyelerin ölçümlerini yönetir. Her dersin bir kontenjanı vardır ve kontenjan dolduğunda yeni rezervasyon yapılamaz. İptal edilen rezervasyonlar arşiv tablosunda saklanır.

## Kurulum
1. MAMP'i başlatın; Apache ve MySQL çalışıyor olmalı.
2. Tarayıcıda phpMyAdmin'i açın (`http://localhost/phpMyAdmin`).
3. `spor_salonu` adında boş bir veri tabanı oluşturun (karşılaştırma: `utf8mb4_turkish_ci`).
4. `spor_salonu` seçiliyken **İçe Aktar** sekmesinden `database` klasöründeki dosyaları sırayla çalıştırın:
   `01_schema.sql` → `02_data.sql` → `03_procedures.sql` → `04_triggers.sql` → `05_views_indexes.sql` → `06_users.sql`
5. Alternatif olarak boş veri tabanına `database/backup.sql` dosyasını içe aktarabilirsiniz.
6. `app` klasörünü MAMP'in `htdocs` klasörüne kopyalayın (ör. `C:\MAMP\htdocs\spor`).
7. Bağlantı ayarları `app/baglanti.php` dosyasındadır (MAMP varsayılanı: `root` / `root`).
8. Tarayıcıda `http://localhost/spor/` adresini açın.

## ER Diyagramı
![ER diyagramı](docs/er-diyagrami.png)

## Normalizasyon
<!-- B -->
### 1NF
### 2NF
### 3NF

## Stored Procedure'ler
| Ad | Parametreler | Açıklama | Yazan |
|---|---|---|---|
| `sp_rezervasyonlari_listele` | — | Rezervasyonları üye adı, ders adı, ders saati ve salonla INNER JOIN kullanarak listeler. | A |
| `sp_dersleri_listele` | — | Dersleri kontenjanıyla listeler; her dersin dolu yer sayısını alt sorguyla hesaplar. | A |
| `sp_uyeleri_listele` | — | Üyeleri paket adlarıyla listeler; paketi olmayan üyeler de LEFT JOIN sayesinde görünür. | A |
| `sp_paketleri_listele` | — | Üyelik paketlerini listeler (yeni üye formundaki seçim listesi için). | A |
| `sp_rezervasyon_ekle` | `p_uye_id INT, p_ders_id INT` | Bir üyeyi bir derse yazar (INSERT). | A |
| `sp_uye_kaydet_ve_rezerve_et` | `p_ad VARCHAR(50), p_soyad VARCHAR(50), p_eposta VARCHAR(100), p_telefon VARCHAR(15), p_paket_id INT, p_ders_id INT` | Yeni üyeyi kaydedip ilk dersine yazar; iki işlem tek transaction içindedir, ders doluysa ROLLBACK ile üye kaydı da geri alınır. | A |
| `sp_rezervasyon_iptal` | `p_rezervasyon_id INT` | Bir rezervasyonu siler (DELETE); silinen kayıt trigger ile arşive yazılır. | A |

## Trigger'lar
| Ad | Olay | Açıklama | Yazan |
|---|---|---|---|
| `trg_rezervasyon_once_ekle` | BEFORE INSERT — rezervasyonlar | Dersin kayıt sayısı kontenjana ulaştıysa yeni rezervasyonu SIGNAL ile engeller. | A |
| `trg_rezervasyon_once_guncelle` | BEFORE UPDATE — rezervasyonlar | Rezervasyon başka bir derse taşınırken yeni dersin kontenjanı doluysa güncellemeyi engeller. | A |
| `trg_rezervasyon_sonra_sil` | AFTER DELETE — rezervasyonlar | Silinen (iptal edilen) rezervasyonu `rezervasyon_arsiv` tablosuna yazar. | A |

## View'ler
| Ad | Açıklama | Yazan |
|---|---|---|
| `vw_ders_doluluk` | Her dersin adını, saatini, salonunu, kontenjanını, kayıtlı üye sayısını ve boş yerini gösterir; hiç rezervasyonu olmayan dersler de LEFT JOIN ile listelenir. | A |

## Index'ler
| Ad | Tablo ve sütun | Neden seçildi | Yazan |
|---|---|---|---|
| `idx_dersler_baslangic` | `dersler (baslangic)` | Dersler her listede başlangıç saatine göre sıralanıyor ve tarih aralığıyla aranıyor. `baslangic` sütununun tek başına index'i yoktu; `uq_salon_saat` index'i `salon` ile başladığı için yalnızca tarihle yapılan aramada kullanılamıyor. | A |

## Kullanıcı ve Yetkiler
Arayüz için `spor_app` adında bir veri tabanı kullanıcısı oluşturuldu. Bu kullanıcıya yalnızca procedure çalıştırma (`EXECUTE`) ve view'ları okuma (`SELECT`) yetkisi verildi; `ALL PRIVILEGES` verilmedi. Arayüz sadece `CALL` ile procedure çağırdığı için bundan fazlasına gerek yoktur. Bu kullanıcı tablolara doğrudan `SELECT`, `INSERT`, `UPDATE`, `DELETE` gönderemez ve tablo silemez.

## Ekran Görüntüleri
Arayüz veri tabanına doğrudan SQL göndermez; yalnızca `CALL` ile stored procedure çağırır.

![Üyeler](docs/ekran-goruntuleri/uyeler.png)
![Dersler](docs/ekran-goruntuleri/dersler.png)
![Rezervasyon yap](docs/ekran-goruntuleri/rezervasyon-yap.png)
![Kontenjan dolu uyarısı](docs/ekran-goruntuleri/kontenjan-dolu.png)

## Kullanılan Yapay Zekâ Araçları
| Araç | Ne için kullanıldı | Kullanan |
|---|---|---|
| Claude (Anthropic) | SQL dosyalarının taslaklarını hazırlamak, PHP arayüzünü oluşturmak ve README taslağını yazmak için kullanıldı. Kodlar MAMP'te çalıştırılıp test edildi, çıkan hatalar düzeltildi. ER diyagramı yapay zekâ ile çizilmedi. | A |
