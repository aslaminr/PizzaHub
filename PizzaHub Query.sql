--Project Pizzahut
--Basic
--Qustions
--1) Retrieve the total number of orders placed.
select COUNT(order_id) total_orders from orders;
select COUNT(*) FROM order_details;

--2) Calculate the total revenue generated from pizza sales.
SELECT * FROM orders;
SELECT * FROM order_details;
SELECT * FROM pizza_types;
SELECT * FROM pizzas;
SELECT SUM(P.price) FROM order_details OD
LEFT JOIN pizzas P ON OD.pizza_id = P.pizza_id;
select SUM(price) from pizzas;

--Identify the highest-priced pizza.
select MAX(price) from pizzas;

--Identify the most common pizza size ordered.
select top 1 pizza_id,COUNT(pizza_id) no_pizzas from order_details
group by pizza_id
order by no_pizzas desc
select * from pizza_types;

--List the top 5 most ordered pizza types along with their quantities.

select top 5 pt.name,COUNT(od.pizza_id) as qty_sold,RANK() over(order by COUNT(od.pizza_id) desc) as sale_rank from order_details od
left join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pt.name
order by qty_sold desc;


/*
Intermediate:
1) Join the necessary tables to find the total quantity of each pizza category ordered.
*/
select pt.name,SUM(od.quantity) total_qty, RANK() over(order by sum(od.quantity) desc) pizza_rank from order_details od
join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pt.name
order by total_qty desc;

--Determine the distribution of orders by hour of the day.
with cte_hr_orders as (select date,DATEPART(hour,time) order_hr,COUNT(order_id) total_orders from orders
group by date,DATEPART(hour,time))
select MIN(total_orders) min_order,MAX(total_orders) from cte_hr_orders


select *,lag(price) over(order by price asc) predicted_price from pizzas
order by price

--Join relevant tables to find the category-wise distribution of pizzas.
select * from pizzas
select * from pizza_types;

select pt.category,COUNT(p.pizza_id) nos_pizza from pizzas p
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pt.category
order by pt.category;

--Group the orders by date and calculate the average number of pizzas ordered per day.
with cte_pizza_per_day as (select date,COUNT(order_id) total_orders from orders
group by date)
select AVG(total_orders) as avg_daily_order from cte_pizza_per_day;

--Determine the top 3 most ordered pizza types based on revenue.

select top 3 pt.name,SUM(p.price) as total_revenue from order_details od
join pizzas p on p.pizza_id = od.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pt.name
order by total_revenue desc;


/*Advanced:
Calculate the percentage contribution of each pizza type to total revenue.*/
with cte_revenue as(select pt.name as pizza_type_name,SUM(p.price) as revenue,
CAST((SUM(p.price)/(select SUM(p.price) as total_rev  from order_details od
join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id))*100 as decimal(10,2)) as percent_
from order_details od
join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pt.name)
select pizza_type_name,revenue,percent_,SUM(percent_) over(order by pizza_type_name) as cumulative_percent from cte_revenue
order by pizza_type_name;

--Analyze the cumulative revenue generated over time.
with cte_cumulative as(select o.date as order_date,
SUM(p.price) as revenue
from order_details od
join orders o on od.order_id = o.order_id
join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by o.date)
select order_date,revenue,SUM(revenue) over(order by order_date rows between unbounded preceding and current row) from cte_cumulative
order by order_date;

--Determine the top 3 most ordered pizza types based on revenue for each pizza category.
with cte_pizza_rank as(select pt.category as pizza_category,
pt.name as pizza_type,
SUM(p.price) as revenue from order_details od
join pizzas p on od.pizza_id = p.pizza_id
join pizza_types pt on p.pizza_type_id = pt.pizza_type_id
group by pt.category,pt.name),
ranked_pizzas as(
select pizza_category,
pizza_type,revenue,
DENSE_RANK() over(partition by pizza_category order by revenue desc) as pizza_rank from cte_pizza_rank)
select * from ranked_pizzas
where pizza_rank <= 3
order by pizza_category,pizza_rank;