/* ============================================================
   03 - Veri kalitesi kontrolleri
   Analizden once verinin guvenilirligi dogrulanir.
   ============================================================ */
USE OlistDB;
GO

-- Kontrol 1: Siparis durumlarinin dagilimi
SELECT order_status, COUNT(*) AS siparis_sayisi,
       CAST(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS yuzde
FROM orders
GROUP BY order_status
ORDER BY siparis_sayisi DESC;

-- Kontrol 2: Tarih sutunlarindaki NULL sayilari
SELECT
    COUNT(*) AS toplam,
    SUM(CASE WHEN order_approved_at IS NULL THEN 1 ELSE 0 END)             AS onay_null,
    SUM(CASE WHEN order_delivered_carrier_date IS NULL THEN 1 ELSE 0 END)  AS kargo_null,
    SUM(CASE WHEN order_delivered_customer_date IS NULL THEN 1 ELSE 0 END) AS teslim_null
FROM orders;

-- Kontrol 3: Mantiksiz tarih sirasi
SELECT
    SUM(CASE WHEN order_delivered_carrier_date < order_purchase_timestamp THEN 1 ELSE 0 END)      AS kargo_siparisten_once,
    SUM(CASE WHEN order_delivered_customer_date < order_delivered_carrier_date THEN 1 ELSE 0 END) AS teslim_kargodan_once
FROM orders;

-- Kontrol 4: 'delivered' durumunda ama teslim tarihi bos olanlar
SELECT COUNT(*) AS tutarsiz_siparis
FROM orders
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NULL;

-- Kontrol 5: Urunsuz ve odemesiz siparisler
SELECT
    (SELECT COUNT(*) FROM orders o
     WHERE NOT EXISTS (SELECT 1 FROM order_items i WHERE i.order_id = o.order_id))    AS urunsuz_siparis,
    (SELECT COUNT(*) FROM orders o
     WHERE NOT EXISTS (SELECT 1 FROM order_payments p WHERE p.order_id = o.order_id)) AS odemesiz_siparis;
