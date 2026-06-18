select *
from pizza_sales;

describe pizza_sales;
-- clean column name--
ALTER TABLE pizza_sales
CHANGE ï»¿pizza_id pizza_id int(64);
-- text to date column
SET SQL_SAFE_UPDATES = 0;

UPDATE pizza_sales
SET order_date = STR_TO_DATE(order_date, '%Y-%m-%d');

SET SQL_SAFE_UPDATES = 1;

ALTER TABLE pizza_sales
MODIFY COLUMN order_date DATE;

-- text to time

SET SQL_SAFE_UPDATES = 0;

UPDATE pizza_sales
SET order_time = STR_TO_DATE(order_time, '%H:%i:%s');

SET SQL_SAFE_UPDATES = 1;

ALTER TABLE pizza_sales
MODIFY COLUMN order_time time;

-- 

select round(sum(total_price),2) as Total_revenue
from pizza_sales;

-- 2.	Average order value(total revenue/total number of orders)

select round(sum(total_price)/count(distinct(order_id)),2) as avg_order_value
from pizza_sales;

-- 3.total pizzas sold
select sum(quantity)
from pizza_sales;

-- 4.total orders placed

select count(distinct(order_id))
from pizza_sales;

-- 5. avg pizzas per order

select order_id, count(quantity)
from pizza_sales
group by 1;

select sum(quantity)/count(distinct(order_id)) as avg_piza_perorder
from pizza_sales;

-- daily trends for total orders
-- days, total orders
select dayname(order_date), count(distinct(order_id)) as total_orders
from pizza_sales
group by 1
order by 2 desc;

-- MOnthly trends for total orfers
select monthname(order_date), count(distinct(order_id)) as total_orders
from pizza_sales
group by 1, MONTH(order_date)
order by MONTH(order_date);


-- percentage of sales by pizza category\
-- pizzacategory, %of sales = sales of that pizza category/total sales

select pizza_category,
round(sum(total_price) * 100/(select sum(total_price) from pizza_sales),2) as saes_perc
from pizza_sales
group by 1
;

-- % sales by pizza size

select pizza_size,
round(sum(total_price) * 100/(select sum(total_price) from pizza_sales),2) as saes_perc
from pizza_sales
group by 1
;
-- above example but if u want for only jan-applying filters
-- apply filters to subquery also
select pizza_size, sum(total_price),
round(sum(total_price) * 100/(select sum(total_price) from pizza_sales ),2) as saes_perc
from pizza_sales
group by 1;

-- total pizzas sold by pizza category
select pizza_category, count(distinct(order_id))
from pizza_sales
group by 1;

-- top 5 best sellers by total pizzas sold
select *
from pizza_sales;

select pizza_name, count(quantity)
from pizza_sales
group by 1
order by 2 desc
limit 5;



-- bottom 5 worst sellers by total pizzas sold
select pizza_name, count(quantity)
from pizza_sales
group by 1
order by 2 
limit 5;

