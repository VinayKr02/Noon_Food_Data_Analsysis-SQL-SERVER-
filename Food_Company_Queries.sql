
/* Noon Launched a food in dubai and their Manager has asked to share the ley performance metrics to gauge the performance of the verticals.*/

-- Create the orders table
CREATE TABLE noon_order
(
    Order_id VARCHAR(20) PRIMARY KEY,
    Customer_code VARCHAR(20),
    Placed_at DATETIME,
    Restaurant_id VARCHAR(10),
    Cuisine VARCHAR(20),
    Order_status VARCHAR(20),
    Promo_code_Name VARCHAR(20)
);

select * from noon_order

/* Top 3 Outlets by cuisine type without using limit and top function */

with cte as 
(
select Cuisine,Restaurant_id,COUNT(cuisine) as count_
from noon_order
group by Cuisine,Restaurant_id
--order by count_ desc
)select * from (
select *,ROW_NUMBER() over(partition by cuisine order by count_ desc) as rn
from cte ) a 
where rn=1



/* find the daily new customer count from the launch date (everyday how many new customers are we acquiring*/

with cte as 
(
select Customer_code,cast(min(placed_at) as date) as first_order
from noon_order
group by Customer_code
--order by first_order 
)
select first_order,count(*) as no_of_new_customer
from cte
group by first_order
order by first_order


/*count of all the users who are acquired in jan 2025 and only placed one order in jan and did not place any other order*/

select  customer_code, count(*) as no_of_orders
from noon_order
where MONTH(placed_at)=1 and year(placed_at)=2025 
and Customer_code not in (select distinct Customer_code from noon_order where not(MONTH(placed_at)=1 and year(placed_at)=2025)
)
group by Customer_code,Placed_at
having count(*)=1

/* List all the customer with no order in the last 7 days but we acquired one month ago with their first order on Promo.*/

with cte as 
(
select Customer_code,MIN(placed_at) as first_order_date,max(placed_at) as latest_order_date
from noon_order
group by Customer_code
)
select ct.*,no.Promo_code_Name as first_order_promp
from cte ct inner join noon_order no on ct.first_order_date=no.Placed_at and ct.Customer_code=no.Customer_code
where latest_order_date< DATEADD(day,-7,GETDATE())
and first_order_date<DATEADD(month	,-1,getdate()) and no.Promo_code_Name	is not null

/* Growth team is planning to create a trigger that will target customers after their every third order with a personalized
communication and they have asked to create a query for this */

with cte as 
(
select *
,ROW_NUMBER() over(partition by customer_code order by placed_at ) as rn
from noon_order
)
select * from cte 
where rn%3=0 and cast( Placed_at as date) = CAST(getdate() as date)


/* list customer who placed more than 1 order and all their orders on promo only. */

select Customer_code,count(*) as no_of_orders , count(promo_code_name) as promo_orders
from noon_order
group by Customer_code
having count(*)>1 and count(*)=COUNT(promo_code_name)


/* what percent of customer were originally acquired in jan 2025. (placed their first order without promo code) */

with cte as
(
select *,
ROW_NUMBER() over(partition by customer_code order by placed_at) as rn
from noon_order
where MONTH(placed_at)=1 
)
select count(case when rn=1 and promo_code_name is null then customer_code end )*100.0/count(distinct Customer_code) as per
from cte
