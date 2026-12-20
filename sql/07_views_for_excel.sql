/* ============================================================
   07 - Excel (Power Query) dashboard icin VIEW'lar
   Her VIEW bir analiz sorgusunun kaydedilmis halidir.
   Excel bu VIEW'lara baglanir; veri degisince yenilemek yeterli.
   CREATE OR ALTER: VIEW yoksa olusturur, varsa gunceller
   (dosya tekrar calistirilinca "zaten var" hatasi vermez).
   ============================================================ */
USE OlistDB;
GO

-- 1. Aylik satis trendi (Gorev 1)
CREATE OR ALTER VIEW v_aylik_satis AS
WITH aylik_satis AS (
    select datefromparts(year(o.order_purchase_timestamp),month(o.order_purchase_timestamp),1) as ay,
    count(distinct o.order_id) as siparis_sayisi, sum(ot.price) as gelir,
    cast((sum(ot.price)/count(distinct o.order_id)) as decimal(10,2)) as ortalama_siparis_tutari
    from orders o
    inner join order_items ot on ot.order_id=o.order_id
    where order_status = 'delivered'
    group by datefromparts(year(o.order_purchase_timestamp),month(o.order_purchase_timestamp),1)),
onceki_ay AS (
    select ay,siparis_sayisi,gelir,ortalama_siparis_tutari, LAG(gelir) over(order by ay) as onceki_gelir
    from aylik_satis)
select ay,siparis_sayisi,gelir,ortalama_siparis_tutari,onceki_gelir,
CAST(((gelir-onceki_gelir)/onceki_gelir)*100.0 AS DECIMAL(10,2)) AS aylik_buyume_yuzde
from onceki_ay;
GO

-- 2. Eyalet bazli teslimat suresi ve gecikme (Gorev 3)
CREATE OR ALTER VIEW v_eyalet_teslimat AS
SELECT c.customer_state, count(order_id) as teslim_sayisi,
CAST(AVG(DATEDIFF(day,order_purchase_timestamp,order_delivered_customer_date)*1.0) as DECIMAL(10,2)) AS ortalama_teslim_gunu,
SUM(CASE WHEN order_estimated_delivery_date<order_delivered_customer_date THEN 1 ELSE 0 END) AS geciken_siparis,
cast(sum(CASE WHEN order_estimated_delivery_date<order_delivered_customer_date THEN 1 ELSE 0 END)*100.0/count(o.order_id) AS DECIMAL(10,2)) AS geciken_siparis_yuzde
from orders o
inner join customers c on o.customer_id=c.customer_id
where order_status= 'delivered' AND order_delivered_customer_date >= order_delivered_carrier_date
AND order_purchase_timestamp <= order_delivered_carrier_date
group by c.customer_state;
GO

-- 3. Gecikmenin yorum puanina etkisi (Gorev 4)
CREATE OR ALTER VIEW v_gecikme_puan AS
SELECT CASE WHEN order_estimated_delivery_date<order_delivered_customer_date THEN 'GECIKMELI' ELSE 'ZAMANINDA' end as siparis_durum,
count(o.order_id) AS siparis_sayi,
CAST(AVG(orr.review_score*1.0) AS DECIMAL(10,2)) AS ortalama_puan
FROM orders o
inner join order_reviews orr on o.order_id=orr.order_id
WHERE order_status ='delivered' and
order_delivered_customer_date>=order_delivered_carrier_date and order_purchase_timestamp<=order_delivered_carrier_date
group by CASE WHEN order_estimated_delivery_date<order_delivered_customer_date THEN 'GECIKMELI' ELSE 'ZAMANINDA' end;
GO

-- 4. Kategori bazli gelir (Gorev 5)
CREATE OR ALTER VIEW v_kategori_gelir AS
select ISNULL(pct.product_category_name_english,'Diger') as kategori,
count(distinct o.order_id) as siparis_sayisi,
sum(ot.price) as gelir,
cast(avg(ot.price) AS DECIMAL(10,2)) AS ortalama_urun_fiyat
from products p
left join product_category_translation pct on p.product_category_name=pct.product_category_name
inner join order_items ot on ot.product_id=p.product_id
inner join orders o on ot.order_id=o.order_id
where o.order_status = 'delivered'
group by ISNULL(pct.product_category_name_english,'Diger');
GO

-- Kontrol (beklenen satir sayilari: 23, 27, 2, 72)
SELECT 'v_aylik_satis' AS view_adi, COUNT(*) AS satir FROM v_aylik_satis
UNION ALL SELECT 'v_eyalet_teslimat', COUNT(*) FROM v_eyalet_teslimat
UNION ALL SELECT 'v_gecikme_puan',    COUNT(*) FROM v_gecikme_puan
UNION ALL SELECT 'v_kategori_gelir',  COUNT(*) FROM v_kategori_gelir;
