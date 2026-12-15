--Satışlar aylara göre nasıl değişiyor? Büyüme var mı

with tablo as (

     select datefromparts(year(order_delivered_customer_date),month(order_delivered_customer_date),1) as ay, 
     count(distinct order_id) as teslim_sayi   from orders
     where order_status='delivered' AND order_delivered_customer_date IS NOT NULL

     group by datefromparts(year(order_delivered_customer_date),month(order_delivered_customer_date),1)
    ),
 karsilastirma as (

     select ay,teslim_sayi,
     lag(teslim_sayi) over(order by ay) as oncekiay
     from tablo)

     select ay,teslim_sayi,oncekiay ,teslim_sayi-oncekiay as fark
     from karsilastirma
     order by ay
