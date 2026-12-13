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
dashboard/    Excel dashboard
docs/         ER diyagramı, ekran görüntüleri
data/         Veri kaynağı bilgisi
```

## Nasıl Çalıştırılır

1. Veri setini Kaggle'dan indirip bir klasöre çıkarın.
2. `sql/01_create_database_tables.sql` dosyasını çalıştırın.
3. `sql/02_load_data.sql` içindeki dosya yolunu güncelleyip çalıştırın.
4. `sql/03_data_quality_checks.sql` ile veriyi doğrulayın.

## Veri Kalitesi Bulguları

(Analiz sonrası doldurulacak)

## Analizler ve Bulgular

(Analiz sonrası doldurulacak)

## Dashboard

(Excel dashboard ekran görüntüsü eklenecek)

## Kullanılan Araçlar

SQL Server, SSMS, Excel (Power Query), GitHub
