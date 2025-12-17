SELECT * FROM customer LIMIT 10;

-- Q1: what is the total revenue generated  by male vs female customer?
SELECT gender, SUM(purchase_amount) as revenue
FROM customer
GROUP BY gender; 

-- Q2: Which customer use a discount but still more then the average purchase amount?
select customer_id, purchase_amount
from customer
where  discount_applied = 'Yes' and purchase_amount >= (select avg(purchase_amount) from customer);

-- Q3: Which are the top 5 product with the highest average review rating?
select item_purchased,
ROUND(avg(review_rating:: numeric),2) as "Average Product Rating"
from customer
group by item_purchased
order by avg(review_rating) desc
limit 5;

-- Q4: Compare the average purchase Amount between (Standard Express) Shipping.
 select shipping_type,
 ROUND(avg(purchase_amount),2) from customer
 where shipping_type in ('Standard','Express')
group by shipping_type;

-- Q5: Do subscribe customers speed more? compare average spend to total revenue between subscribe and non-subscribes
select subscription_status,
COUNT(customer_id) as total_customers,
ROUND(AVG(purchase_amount),2) as avg_spend,
ROUND(SUM(purchase_amount)) as total_revenue
from customer
group by subscription_status
order by total_revenue , avg_spend desc;

-- Q6: Which 5 Product have the highest percentage of purchase with amount with discount applied?
select item_purchased,
ROUND(100 * SUM(CASE WHEN discount_applied = 'Yes' THEN 1 ELSE 0 END)/COUNT(*),2) as discount_rate 
from customer
group by item_purchased
order by discount_rate desc
limit 5;

-- Q7. Segment customers into New, Returning, and Loyal based on their total number of previous purchases,
-- and show the count of each segment. 
with customer_type as (
select customer_id , previous_purchase,
CASE 
	WHEN previous_purchase = 1 THEN 'New'
	WHEN previous_purchase BETWEEN 2 AND 10 THEN 'Returning'
	ELSE 'Loyal'
	END as customer_segment
from customer
)

select customer_segment, count(*) as "Number of Customer"
from customer_type
group by customer_segment

-- Q8. What are the top 3 most purchased products within each category?

with item_count as (
select category,
item_purchased,
count (customer_id) as total_orders,
row_number() over(partition by category order by count(customer_id)DESC) as item_rank 
from customer
group by Category, item_purchased
)
select item_rank, category, item_purchased, total_orders
from item_count
where item_rank >= 3;


-- Q9. Are customers who are repeat buyers (more than 5 previous purchases) also likely to subscribe?
select subscription_status, 
count (customer_id) as repeat_buyers
from customer
where previous_purchase > 5
group by subscription_status

-- Q10. What is the revenue contribution of each age group?
select age,
SUM(purchase_amount) as total_revenue
from customer 
group by age
order by total_revenue desc 
limit 4



















