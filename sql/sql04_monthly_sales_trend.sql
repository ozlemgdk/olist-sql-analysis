
WITH aylik_satis AS(


select datefromparts(year(o.order_purchase_timestamp),month(o.order_purchase_timestamp),1) as ay,
count(distinct o.order_id) as siparis_sayisi, sum(ot.price) as toplamfiyat,
cast((sum(ot.price)/count(distinct o.order_id)) as decimal(10,2)) as ortalama_siparis_tutari
from orders o
inner join order_items ot on ot.order_id=o.order_id
where order_status = 'delivered'
group by datefromparts(year(o.order_purchase_timestamp),month(o.order_purchase_timestamp),1)),

onceki_ay AS (

select ay,siparis_sayisi,toplamfiyat,ortalama_siparis_tutari, LAG(toplamfiyat) over(order by ay) as onceki_gelir 
from aylik_satis)


select ay,siparis_sayisi,toplamfiyat,ortalama_siparis_tutari,onceki_gelir, 
CAST((( toplamfiyat-onceki_gelir)/onceki_gelir)*100.0 AS DECIMAL(10,2)) AS aylik_buyume_yuzde

from onceki_ay
order by ay

