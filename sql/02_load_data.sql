/* ============================================================
   02 - CSV dosyalarinin BULK INSERT ile yuklenmesi
   NOT: 'C:\OlistDB\' yolunu kendi bilgisayarina gore degistir.
   Veri: Kaggle > Brazilian E-Commerce Public Dataset by Olist
   LF (0x0a) satir sonlu dosyalar icin ROWTERMINATOR gerekir;
   reviews ve translation dosyalari CRLF oldugu icin gerekmez.
   ============================================================ */

USE OlistDB;
GO

-- Sira onemli: once parent, sonra child tablolar (FK nedeniyle)
BULK INSERT customers FROM 'C:\OlistDB\olist_customers_dataset.csv'
WITH (FORMAT='CSV', FIELDQUOTE='"', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);

BULK INSERT sellers FROM 'C:\OlistDB\olist_sellers_dataset.csv'
WITH (FORMAT='CSV', FIELDQUOTE='"', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);

BULK INSERT products FROM 'C:\OlistDB\olist_products_dataset.csv'
WITH (FORMAT='CSV', FIELDQUOTE='"', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);

BULK INSERT orders FROM 'C:\OlistDB\olist_orders_dataset.csv'
WITH (FORMAT='CSV', FIELDQUOTE='"', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);

BULK INSERT order_items FROM 'C:\OlistDB\olist_order_items_dataset.csv'
WITH (FORMAT='CSV', FIELDQUOTE='"', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);

BULK INSERT order_payments FROM 'C:\OlistDB\olist_order_payments_dataset.csv'
WITH (FORMAT='CSV', FIELDQUOTE='"', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);

BULK INSERT order_reviews FROM 'C:\OlistDB\olist_order_reviews_dataset.csv'
WITH (FORMAT='CSV', FIELDQUOTE='"', FIRSTROW=2, CODEPAGE='65001', TABLOCK);

BULK INSERT product_category_translation FROM 'C:\OlistDB\product_category_name_translation.csv'
WITH (FORMAT='CSV', FIELDQUOTE='"', FIRSTROW=2, CODEPAGE='65001', TABLOCK);
GO

-- geolocation: IDENTITY sutunu oldugu icin gecici view uzerinden yuklenir
CREATE VIEW v_geolocation_load AS
SELECT geolocation_zip_code_prefix, geolocation_lat, geolocation_lng,
       geolocation_city, geolocation_state
FROM geolocation;
GO

BULK INSERT v_geolocation_load FROM 'C:\OlistDB\olist_geolocation_dataset.csv'
WITH (FORMAT='CSV', FIELDQUOTE='"', FIRSTROW=2, CODEPAGE='65001', ROWTERMINATOR='0x0a', TABLOCK);
GO

DROP VIEW v_geolocation_load;
GO

-- Dogrulama: beklenen satir sayilari
SELECT 'customers' AS tablo, COUNT(*) AS satir FROM customers                  -- 99441
UNION ALL SELECT 'sellers',        COUNT(*) FROM sellers                       -- 3095
UNION ALL SELECT 'products',       COUNT(*) FROM products                      -- 32951
UNION ALL SELECT 'orders',         COUNT(*) FROM orders                        -- 99441
UNION ALL SELECT 'order_items',    COUNT(*) FROM order_items                   -- 112650
UNION ALL SELECT 'order_payments', COUNT(*) FROM order_payments                -- 103886
UNION ALL SELECT 'order_reviews',  COUNT(*) FROM order_reviews                 -- 99224
UNION ALL SELECT 'geolocation',    COUNT(*) FROM geolocation                   -- 1000163
UNION ALL SELECT 'product_category_translation', COUNT(*) FROM product_category_translation; -- 71
