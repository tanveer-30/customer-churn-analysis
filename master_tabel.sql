create table logistics_performence(
select o.order_id,datediff(o.order_delivered_customer_date,o.order_estimated_delivery_date)
as days_delivery_dely,
datediff(o.order_delivered_customer_date,o.order_purchase_timestamp) as actual_shipping_days
from orders o
where o.order_status='delivered');

select * from logistics_performence;

create table financial_friction (
select o.order_id, sum(oi.price) as order_value,
sum(oi.freight_value) as freight_value,
sum(oi.freight_value)/sum(oi.price+oi.freight_value) as freight_ratio
from orders o
join order_items oi on oi.order_id=o.order_id
group by o.order_id); 



create table payment_behavior(
select order_id,max(case when payment_type='voucher' then 1 else 0 end) as used_voucher,
max(payment_installments) as max_installments
from order_payments
group by order_id);


create table master_table
(
select c.customer_unique_id,max(c.customer_state) as customer_state,
count(distinct o.order_id) as order_count,
min(o.order_purchase_timestamp) as first_order_date,
max(o.order_purchase_timestamp) as last_order_date,
case when
datediff('2018-10-17',max(o.order_purchase_timestamp)) >180 then 1 else 0 
end as is_churned,
avg(f.order_value) as avg_ticket_size,
avg(f.freight_ratio) as avg_freight_sensitivity,
avg(l.days_delivery_dely) as avg_delivered_delay,
avg(l.actual_shipping_days) as avg_wait_time,
avg(r.review_score) as avg_satisfaction_score,
avg(p.used_voucher) as has_used_voucher
from customers c
join orders o on c.customer_id=o.customer_id
left join logistics_performence l on o.order_id=l.order_id
left join financial_friction f on o.order_id=f.order_id
left join payment_behavior p on o.order_id=p.order_id
left join order_reviews r on o.order_id=r.order_id
group by c.customer_unique_id
);
select * from master_table;
drop table master_table;