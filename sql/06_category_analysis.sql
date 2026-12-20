
select ISNULL( pct.product_category_name_english,'Diger') as kategori ,count(distinct o.order_id) as siparis_sayisi,
sum(ot.price) as gelir,cast(avg(ot.price) AS DECIMAL(10,2)) AS ortalama_urun_fiyat

from products p
left join product_category_translation pct 
on p.product_category_name=pct.product_category_name
inner join order_items ot on ot.product_id=p.product_id
inner join orders o on ot.order_id=o.order_id
where o.order_status = 'delivered' 

group by ISNULL( pct.product_category_name_english,'Diger')
order by gelir desc


