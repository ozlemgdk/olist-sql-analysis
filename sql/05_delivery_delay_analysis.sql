-- Genel gecikme oranı

--İş sorusu: Teslim edilen siparişlerin yüzde kaçı, müşteriye söylenen tahmini tarihten geç geldi?

select COUNT(order_id) as toplam_siparis,


SUM(case when order_estimated_delivery_date<(order_delivered_customer_date) then 1 else 0  end ) as geciken_teslim,
CAST ((SUM(case when order_estimated_delivery_date<(order_delivered_customer_date) then 1 else 0  end )*100.0)/COUNT(order_id) 
as DECIMAL(10,2)) AS gecikme_yüzde

FROM ORDERS

WHERE order_status ='delivered' and
order_delivered_customer_date>=order_delivered_carrier_date and order_purchase_timestamp<=order_delivered_carrier_date


-- Gorev 4: Gecikmenin yorum puanina etkisi
-- Is sorusu: Gec gelen siparisler daha dusuk puan mi aliyor?

SELECT count(o.order_id) AS Siparis_sayi,CAST(AVG(orr.review_score*1.0) AS DECIMAL(10,2)) AS ortalamapuan,
CASE WHEN order_estimated_delivery_date<order_delivered_customer_date THEN 'GECIKMELI' ELSE 'ZAMANINDA' end as siparis_durum

FROM ORDERS o
inner join order_reviews orr on o.order_id=orr.order_id

WHERE order_status ='delivered' and
order_delivered_customer_date>=order_delivered_carrier_date and order_purchase_timestamp<=order_delivered_carrier_date

group by CASE WHEN order_estimated_delivery_date<order_delivered_customer_date THEN 'GECIKMELI' ELSE 'ZAMANINDA' end



