/*

You are working on an e-commerce platform (Amazon-like).

Every day:

Customers place orders

Some customers are new (first-time buyers)

Some customers are repeat buyers

🎯 Goal

For each day, find:

Number of new customers

Number of repeat customers

🧱 Table Structure

CREATE TABLE customer_orders (
    order_id INTEGER,
    customer_id INTEGER,
    order_date TEXT,      -- YYYY-MM-DD
    order_amount INTEGER
);

*/

reate table customer_orders (
order_id integer,
customer_id integer,
order_date date,
order_amount integer
);

insert into customer_orders values(1,100,cast('2022-01-01' as date),2000),(2,200,cast('2022-01-01' as date),2500),(3,300,cast('2022-01-01' as date),2100)
,(4,100,cast('2022-01-02' as date),2000),(5,400,cast('2022-01-02' as date),2200),(6,500,cast('2022-01-02' as date),2700)
,(7,100,cast('2022-01-03' as date),3000),(8,400,cast('2022-01-03' as date),1000),(9,600,cast('2022-01-03' as date),3000);


select * from customer_orders;




with first_order as (
select customer_id,
		min(order_date) as first_visit_order_date
from customer_orders
group by customer_id )

select co.order_date,
		sum(case when order_date = first_visit_order_date then 1 else 0 end ) new_customer,
		sum(case when order_date = first_visit_order_date then 0 else 1 end ) repeat_customer
from 
customer_orders co
join first_order fo
on co.customer_id = fo.customer_id 
group by co.order_date


-- Gemini solution

select order_date,
		sum(case when order_date = first_visit then 1 else 0 END) as new_customers,
		sum(case when order_date > first_visit then 1 else 0 END) as repeat_customers 
from (
select order_date,
		MIN(order_date) OVER(partition by customer_id) as first_visit
from customer_orders
) as temp
group by order_date;
