# Olist E-Ticaret SQL Analizi

SQL Server ile Brezilya e-ticaret verisi (Olist) üzerinde veri kalitesi kontrolü, teslimat performansı ve satış analizi. Sonuçlar Excel dashboard'unda raporlanır.

## Proje Amacı

- Ham CSV verisini ilişkisel bir veritabanına doğru veri tipleri, primary key ve foreign key ile yüklemek
- Analizden önce veri kalitesini doğrulamak
- Satış trendi, teslimat gecikmesi ve müşteri memnuniyeti sorularını SQL ile yanıtlamak
- Sonuçları Excel'de dashboard olarak sunmak

## Veri Seti

[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle). 2016-2018 arası yaklaşık 100 bin sipariş, 9 tablo. Ham veri bu repoda yer almaz.

| Tablo | Satır |
|---|---|
| customers | 99.441 |
| orders | 99.441 |
| order_items | 112.650 |
| order_payments | 103.886 |
| order_reviews | 99.224 |
| products | 32.951 |
| sellers | 3.095 |
| geolocation | 1.000.163 |
| product_category_translation | 71 |

## Teknik Kararlar

- **ID'ler:** Olist'in anonimleştirilmiş 32 karakterlik ID'leri `VARCHAR(32)` olarak tutuldu, tablolar arası ilişki PK/FK ile kuruldu.
- **Birleşik PK:** `order_items (order_id, order_item_id)`, `order_payments (order_id, payment_sequential)`, `order_reviews (review_id, order_id)`. Son durumda `review_id` tek başına benzersiz değil.
- **Müşteri kimliği:** `customer_id` her sipariş için yeniden üretilir. Gerçek müşteri sayısı `customer_unique_id` ile hesaplanır.
- **Geolocation:** Doğal PK olmadığı için `IDENTITY` ile yapay anahtar eklendi.
- **Veri yükleme:** `BULK INSERT`. Dosyaların satır sonu karakteri (LF/CRLF) farklı olduğu için dosyaya göre `ROWTERMINATOR` ayarı kullanıldı.

## Klasör Yapısı

```
sql/          SQL scriptleri (sırayla çalıştırılır)
dashboard/    olist_dashboard.xlsx, dashboard.png
docs/         ER diyagramı, ekran görüntüleri
data/         Veri kaynağı bilgisi
```

## Nasıl Çalıştırılır

1. Veri setini Kaggle'dan indirip bir klasöre çıkarın.
2. `sql/01_create_database_tables.sql` dosyasını çalıştırın.
3. `sql/02_load_data.sql` içindeki dosya yolunu güncelleyip çalıştırın.
4. `sql/03_data_quality_checks.sql` ile veriyi doğrulayın.

## Veri Kalitesi Bulguları

Analizden önce 5 kontrol yapıldı (`sql/03_data_quality_checks.sql`):

| Bulgu | Sonuç | Analizdeki karşılığı |
|---|---|---|
| Sipariş durumu dağılımı | %97 teslim edildi (96.478), kalanı yolda/iptal | Teslimat analizi sadece `delivered` siparişlerle yapıldı |
| Teslim tarihi `delivered` olup boş | 8 sipariş | Analizden çıkarıldı |
| Kargo tarihi sipariş tarihinden önce | 166 sipariş | Mantıksız tarih, teslim süresi hesabından çıkarıldı |
| Teslim tarihi kargo tarihinden önce | 23 sipariş | Mantıksız tarih, teslim süresi hesabından çıkarıldı |
| Ürünsüz sipariş (`order_items`'ta yok) | 775 sipariş | Satış hesabı `order_items` üzerinden yapıldığı için dışarıda kalır |
| Ödemesiz sipariş | 1 sipariş | Etkisi ihmal edilebilir |
| `products` kategorisi çeviri tablosunda yok | 2 kategori | `LEFT JOIN` kullanıldı |

## Analizler ve Bulgular

### 1. Aylık satış trendi (`sql/04_monthly_sales_trend.sql`)
CTE ve LAG ile aylık sipariş sayısı, gelir ve bir önceki aya göre büyüme oranı hesaplandı.
- Satışlar 2017 boyunca düzenli büyüdü; Kasım 2017'de (Black Friday) 7.289 siparişle zirve yaptı (+%52,37).
- Ocak 2017'deki çok yüksek büyüme yüzdesi yanıltıcıdır: Aralık 2016'da yalnızca 1 sipariş vardır. Bu yüzden analiz dönemi Ocak 2017 – Ağustos 2018 alınmıştır.

### 2. Genel gecikme oranı (`sql/05_delivery_delay_analysis.sql`)
Gecikme: müşteriye teslim tarihi > tahmini teslim tarihi. Tarihleri tutarsız 189 kayıt analiz dışı bırakıldı.
- 96.281 teslim edilen siparişin 7.822'si (%8,12) gecikmeli.

### 3. Eyalet bazlı teslimat süresi ve gecikme
| Eyalet | Teslim | Ort. teslim (gün) | Gecikme oranı |
|---|---|---|---|
| AL | 397 | 24,50 | %23,93 |
| MA | 714 | 21,55 | %19,75 |
| PI | 473 | 19,45 | %16,07 |
| SP | 40.427 | 8,70 | %5,90 |

- En çok geciken eyaletler kuzeydoğuda. AL'de gecikme oranı SP'nin 4 katı.
- En çok gecikmeli sipariş sayısı SP'de, ama bunun sebebi siparişlerin %42'sinin SP'den gelmesi. Karşılaştırmada sayı yerine oran kullanıldı.

### 4. Gecikmenin yorum puanına etkisi
| Teslim durumu | Sipariş | Ortalama puan (1-5) |
|---|---|---|
| Gecikmeli | 7.696 | 2,57 |
| Zamanında | 88.469 | 4,29 |

- Geciken siparişlerin puanı ortalama 1,7 puan düşük. Teslimat performansı müşteri memnuniyetini doğrudan etkiliyor.

## Dashboard

SQL'de hazırlanan 4 VIEW (`sql/07_views_for_excel.sql`), Excel'e **Power Query** ile bağlandı. Veri değiştiğinde "Tümünü Yenile" ile dashboard güncellenir.

![Dashboard](https://github.com/ozlemgdk/olist-sql-analysis/blob/main/dashboard.png?raw=true)

**İçerik:**
- **KPI kartları:** Toplam sipariş (96.478), toplam gelir (13,2 milyon), gecikme oranı (%8,12), zamanında/gecikmeli sipariş puanı (4,29 / 2,57)
- **Aylık gelir trendi:** 2017 boyunca büyüme, Kasım 2017'de Black Friday zirvesi
- **Eyaletlere göre gecikme oranı:** Kuzeydoğu eyaletlerinde (AL, MA, PI) gecikme en yüksek
- **En çok gelir getiren 10 kategori**

Dosya: `dashboard/olist_dashboard.xlsx`

## Kullanılan Araçlar

SQL Server, SSMS, Excel (Power Query), GitHub
