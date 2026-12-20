# Spor Salonu ve Kişisel Antrenör Platformu

MBP 203 Veri Tabanı dönem sonu projesi

## Ekip
| Kişi | Ad Soyad | Numara | Konu |
|---|---|---|---|
| A |Mert DEMİRCİ |20242425011 | Üyeler, dersler, ders rezervasyonları |
| B |Umut FIRAT | 20242425021 | Antrenörler, programlar, ölçümler |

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
![ER Diyagramı](docs/er-diyagrami.png)

Diyagram [app.diagrams.net](https://app.diagrams.net) ile çizildi; düzenlenebilir hâli `docs/er-diyagrami.drawio` dosyasındadır. Veri tabanında 13 tablo vardır.

**1:N ilişkiler**
- `uyelik_paketleri` → `uyeler` (bir pakette birçok üye)
- `ders_turleri` → `dersler`
- `antrenor` → `program` (bir antrenör birçok program hazırlar)
- `uyeler` → `olcum` (bir üyenin birçok ölçümü olur)
- `antrenor` → `olcum` (ölçümü yapan antrenör)

**M:N ilişkiler (ara tablolarla)**
- `uyeler` ↔ `dersler`: `rezervasyonlar` tablosu
- `program` ↔ `egzersiz`: `program_egzersiz` tablosu (hangi programda hangi gün hangi egzersiz, kaç set ve tekrar)
- `uyeler` ↔ `program`: `uye_program` tablosu (üyenin hangi programı ne zaman başlattığı)

**ON DELETE / ON UPDATE kuralları**
| Kural | Nerede kullanıldı | Neden |
|---|---|---|
| `CASCADE` | `olcum.uye_id`, `program_egzersiz.program_id`, `uye_program.uye_id` | Üye ya da program silinirse bağlı satırların kalmasının anlamı yoktur. |
| `RESTRICT` | `program.antrenor_id`, `program_egzersiz.egzersiz_id`, `uye_program.program_id` | Programı olan antrenör, programda kullanılan egzersiz ve üyeye atanmış program silinemez. |
| `SET NULL` | `olcum.antrenor_id` | Antrenör ayrılsa bile üyenin ölçüm kaydı kalır, sadece antrenör alanı boşalır. |
| `ON UPDATE CASCADE` | Bütün yabancı anahtarlar | Ana tablodaki numara değişirse bağlı satırlar da güncellenir. |

`rezervasyon_arsiv` ve `antrenor_log` tablolarına yabancı anahtar bağlanmadı; bunlar trigger'larla dolan geçmiş kayıtlarıdır, ana kayıt silinse bile kalmalıdır. `dersler.antrenor_id` sütunu antrenör numarasını tutar ancak bu sütuna yabancı anahtar kısıtı eklenmemiştir; diyagramda kesik çizgiyle gösterilmiştir.

## Normalizasyon
<!-- B -->
Örnek olarak antrenman programı bilgisi, normalleştirilmeden önce tek bir tabloda şöyle tutulabilirdi:

`antrenman (program_id, program_adi, hedef, sure_hafta, antrenor_adi, antrenor_eposta, antrenor_uzmanlik, egzersizler)`

Burada `egzersizler` sütununa "Squat 3x15 Pazartesi; Plank 3x45 Çarşamba; ..." gibi birden fazla değer yazılıyordu.

### 1NF
Her sütun tek bir değer tutmalı. `egzersizler` sütunundaki liste atomik değil; her egzersiz ayrı bir satır olur. Tablonun anahtarı `(program_id, egzersiz_adi, hafta_gunu)` olur:

`antrenman (program_id, egzersiz_adi, hafta_gunu, kas_grubu, set_sayisi, tekrar_sayisi, program_adi, hedef, sure_hafta, antrenor_adi, antrenor_eposta, antrenor_uzmanlik)`

Sorun: program bilgisi her egzersiz satırında tekrar ediyor.

### 2NF
Anahtarın bir kısmına bağlı sütunlar ayrılmalı (kısmi bağımlılık yok olmalı):
- `program_adi`, `hedef`, `sure_hafta` ve antrenör bilgileri yalnızca `program_id`'ye bağlı. Bunlar `program` tablosuna taşındı.
- `kas_grubu` ve `zorluk_seviyesi` yalnızca egzersize bağlı. Bunlar `egzersiz` tablosuna taşındı.
- Geriye `program_egzersiz (program_id, egzersiz_id, hafta_gunu, set_sayisi, tekrar_sayisi)` kaldı. Set ve tekrar sayısı anahtarın tamamına bağlı.

### 3NF
Anahtar olmayan bir sütun başka bir anahtar olmayan sütuna bağlı olmamalı (geçişli bağımlılık yok olmalı). `program` tablosunda `antrenor_adi`, `antrenor_eposta` ve `antrenor_uzmanlik` aslında `program_id`'ye değil antrenöre bağlıydı (`program_id → antrenor → ad, e-posta, uzmanlık`). Bu sütunlar `antrenor` tablosuna taşındı, `program` tablosunda yalnızca `antrenor_id` yabancı anahtarı kaldı.

Sonuç olarak her bilgi tek bir yerde tutuluyor: `antrenor`, `egzersiz`, `program`, `program_egzersiz`. Aynı ilkeyle üye ölçümleri `olcum` tablosunda, üyenin programa katılımı `uye_program` tablosunda ayrı tutuldu. Bütün tablolar 3NF'dedir.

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
| `sp_antrenorleri_listele` | — | Antrenörleri hazırladıkları programlarla listeler; programı olmayan antrenörler de LEFT JOIN sayesinde görünür. | B |
| `sp_yogun_antrenor_raporu` | — | İki ya da daha çok programı olan antrenörlerin program sayısını ve ortalama program süresini verir (COUNT, AVG, GROUP BY, HAVING). | B |
| `sp_programlari_listele` | — | Programları antrenör adıyla birlikte listeler (INNER JOIN). | B |
| `sp_aktif_antrenorler` | — | Yalnızca aktif antrenörleri listeler (ölçüm formundaki seçim listesi için). | B |
| `sp_son_olcumler_listele` | — | Her üyenin son ölçümünü `vw_son_olcumler` view'ından getirir. | B |
| `sp_program_detay` | `p_program_id INT` | Bir programın egzersizlerini gün, set ve tekrar bilgisiyle listeler (INNER JOIN). | B |
| `sp_antrenor_durum_guncelle` | `p_antrenor_id INT, p_aktif TINYINT` | Antrenörü aktif (1) ya da pasif (0) yapar (UPDATE); geçersiz değer ve olmayan antrenör için hata verir. | B |
| `sp_program_sil` | `p_program_id INT` | Programı siler (DELETE); egzersiz satırları CASCADE ile silinir, üyeye atanmış program silinemez ve okunur bir hata mesajı döner. | B |
| `sp_olcum_ekle` | `p_uye_id INT, p_antrenor_id INT, p_olcum_tarihi DATE, p_kilo DECIMAL(5,2), p_boy_cm DECIMAL(5,1), p_yag_orani DECIMAL(4,1), p_bel_cevresi DECIMAL(5,1)` | Üyeye yeni ölçüm ekler (INSERT); üye ya da antrenör yoksa okunur bir hata verir. Arayüzdeki ölçüm formu bunu çağırır. | B |

## Trigger'lar
| Ad | Olay | Açıklama | Yazan |
|---|---|---|---|
| `trg_rezervasyon_once_ekle` | BEFORE INSERT — rezervasyonlar | Dersin kayıt sayısı kontenjana ulaştıysa yeni rezervasyonu SIGNAL ile engeller. | A |
| `trg_rezervasyon_once_guncelle` | BEFORE UPDATE — rezervasyonlar | Rezervasyon başka bir derse taşınırken yeni dersin kontenjanı doluysa güncellemeyi engeller. | A |
| `trg_rezervasyon_sonra_sil` | AFTER DELETE — rezervasyonlar | Silinen (iptal edilen) rezervasyonu `rezervasyon_arsiv` tablosuna yazar. | A |
| `trg_olcum_once_ekle` | BEFORE INSERT — olcum | Ölçüm tarihi gelecekte ise ya da kilo (20–400) ve boy (100–250) makul aralığın dışındaysa eklemeyi SIGNAL ile engeller. | B |
| `trg_antrenor_sonra_guncelle` | AFTER UPDATE — antrenor | Antrenörün aktif durumu değişirse eski ve yeni değeri, değişikliği yapan kullanıcıyla birlikte `antrenor_log` tablosuna yazar. | B |
| `trg_antrenor_once_sil` | BEFORE DELETE — antrenor | Antrenöre atanmış ders varsa antrenörün silinmesini SIGNAL ile engeller. | B |

## View'ler
| Ad | Açıklama | Yazan |
|---|---|---|
| `vw_ders_doluluk` | Her dersin adını, saatini, salonunu, kontenjanını, kayıtlı üye sayısını ve boş yerini gösterir; hiç rezervasyonu olmayan dersler de LEFT JOIN ile listelenir. | A |
| `vw_son_olcumler` | Her üyenin en son ölçümünü, kilo ve boydan hesaplanan vücut kitle indeksi (VKİ) ve ölçümü yapan antrenörle gösterir; en son tarihi bulmak için alt sorgu kullanılır, antrenörü olmayan ölçümler LEFT JOIN ile listelenir. | B |

## Index'ler
| Ad | Tablo ve sütun | Neden seçildi | Yazan |
|---|---|---|---|
| `idx_dersler_baslangic` | `dersler (baslangic)` | Dersler her listede başlangıç saatine göre sıralanıyor ve tarih aralığıyla aranıyor. `baslangic` sütununun tek başına index'i yoktu; `uq_salon_saat` index'i `salon` ile başladığı için yalnızca tarihle yapılan aramada kullanılamıyor. | A |
| `idx_olcum_uye_tarih` | `olcum (uye_id, olcum_tarihi)` | Ölçümler önce üyeye göre aranıyor, sonra tarihe göre sıralanıyor; her üyenin son ölçümü `MAX(olcum_tarihi)` ile bulunuyor (`vw_son_olcumler`). İki sütunu birlikte indexlemek bu sorguyu tek index'ten karşılıyor ve `uye_id` için InnoDB'nin kendiliğinden açtığı yabancı anahtar index'inin yerini alıyor. `EXPLAIN` çıktısında sorgunun bu index'i kullandığı görülüyor. | B |

## Kullanıcı ve Yetkiler
Arayüz için `spor_app` adında bir veri tabanı kullanıcısı oluşturuldu. Bu kullanıcıya yalnızca procedure çalıştırma (`EXECUTE`) ve view'ları okuma (`SELECT`) yetkisi verildi; `ALL PRIVILEGES` verilmedi. Arayüz sadece `CALL` ile procedure çağırdığı için bundan fazlasına gerek yoktur. Bu kullanıcı tablolara doğrudan `SELECT`, `INSERT`, `UPDATE`, `DELETE` gönderemez ve tablo silemez.

## Ekran Görüntüleri

Arayüz PHP ile yazıldı; veri tabanına doğrudan SQL göndermez, yalnızca `CALL` ile stored procedure çağırır.

| Ekran | Dosya | Kullandığı procedure |
|---|---|---|
| Ana sayfa | `index.php` | — |
| Üyeler | `uyeler.php` | `sp_uyeleri_listele` |
| Dersler | `dersler.php` | `sp_dersleri_listele` |
| Rezervasyonlar | `rezervasyonlar.php` | `sp_rezervasyonlari_listele`, `sp_rezervasyon_iptal` |
| Rezervasyon Yap | `rezervasyon_yap.php` | `sp_uyeleri_listele`, `sp_dersleri_listele`, `sp_rezervasyon_ekle` |
| Yeni Üye | `yeni_uye.php` | `sp_paketleri_listele`, `sp_dersleri_listele`, `sp_uye_kaydet_ve_rezerve_et` |
| Antrenörler | `antrenorler.php` | `sp_antrenorleri_listele` |
| Programlar | `programlar.php` | `sp_programlari_listele`, `sp_program_detay` |
| Ölçüm Ekle | `olcum_ekle.php` | `sp_uyeleri_listele`, `sp_aktif_antrenorler`, `sp_olcum_ekle`, `sp_son_olcumler_listele` |

### Ana sayfa
![Ana sayfa](docs/ekran-goruntuleri/ana-sayfa.png)

### Üyeler
![Üyeler](docs/ekran-goruntuleri/uyeler.png)

### Dersler
![Dersler](docs/ekran-goruntuleri/dersler.png)

### Rezervasyon Yap
![Rezervasyon yap](docs/ekran-goruntuleri/rezervasyon-yap.png)

### Kontenjan dolu uyarısı (trigger)
![Kontenjan dolu](docs/ekran-goruntuleri/kontenjan-dolu.png)

### Rezervasyonlar ve iptal
![Rezervasyonlar](docs/ekran-goruntuleri/rezervasyonlar.png)

### Antrenörler
`sp_antrenorleri_listele`: programı olmayan antrenörler de görünür.

![Antrenörler](docs/ekran-goruntuleri/antrenorler.png)

### Programlar
`sp_programlari_listele`:

![Programlar](docs/ekran-goruntuleri/programlar.png)

### Program detayı
`sp_program_detay`:

![Program detayı](docs/ekran-goruntuleri/program-detay.png)

### Ölçüm formu
`sp_aktif_antrenorler`, `sp_son_olcumler_listele`:

![Ölçüm formu](docs/ekran-goruntuleri/olcum-formu.png)

### Ölçüm ekleme
`sp_olcum_ekle`:

![Ölçüm kaydedildi](docs/ekran-goruntuleri/olcum-basarili.png)

### Ölçüm hatası: gelecek tarih (trigger)
`trg_olcum_once_ekle`:

![Gelecek tarih hatası](docs/ekran-goruntuleri/olcum-hata-tarih.png)

### Ölçüm hatası: geçersiz kilo (trigger)
`trg_olcum_once_ekle`:

![Geçersiz kilo hatası](docs/ekran-goruntuleri/olcum-hata-kilo.png)

### Yoğun antrenör raporu
`sp_yogun_antrenor_raporu` (COUNT, AVG, GROUP BY, HAVING):

![Yoğun antrenör raporu](docs/ekran-goruntuleri/sp-yogun-antrenor.png)

## Kullanılan Yapay Zekâ Araçları
| Araç | Ne için kullanıldı | Kullanan |
|---|---|---|
| Claude (Anthropic) | SQL dosyalarının taslaklarını hazırlarken yardım alındı, PHP arayüzünü oluşturmak ve README taslağının düzenini sağlamakiçin kullanıldı. Kodlar MAMP'te çalıştırılıp test edildi, çıkan hatalar düzeltildi.  | A |
| Claude (Anthropic) | B bölümünün PHP arayüz sayfalarının (`antrenorler.php`, `programlar.php`, `olcum_ekle.php`, `b_ortak.php`) kodları yazılırken yardım alındı. Sayfalar MAMP'te boş, hatalı ve doğru girdilerle denendi. | B |