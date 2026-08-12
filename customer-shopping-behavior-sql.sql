create database customer_bahaviour;
show databases;
SELECT * FROM customer_shopping_behavior LIMIT 10;

ALTER TABLE customer_shopping_behavior
RENAME COLUMN `Purchase Amount (USD)` TO purchase_amount;

ALTER TABLE customer_shopping_behavior
RENAME COLUMN `ï»¿Customer ID` TO customer_id;

ALTER TABLE customer_shopping_behavior
RENAME COLUMN `Discount Applied` TO discount_applied;

ALTER TABLE customer_shopping_behavior
RENAME COLUMN `Item Purchased` TO item_purchased;

ALTER TABLE customer_shopping_behavior
RENAME COLUMN `Review Rating` TO review_rating;

ALTER TABLE customer_shopping_behavior
RENAME COLUMN `Shipping Type` TO shipping_type;

ALTER TABLE customer_shopping_behavior
RENAME COLUMN `Subscription Status` TO subscription_status;

ALTER TABLE customer_shopping_behavior
RENAME COLUMN `Previous Purchases` TO previous_purchases;

ALTER TABLE customer_shopping_behavior
ADD COLUMN age_group VARCHAR(20);

SET SQL_SAFE_UPDATES = 0;
UPDATE customer_shopping_behavior
SET age_group = 
    CASE
        WHEN Age < 18 THEN 'Under 18'
        WHEN Age BETWEEN 18 AND 25 THEN '18-25'
        WHEN Age BETWEEN 26 AND 35 THEN '26-35'
        WHEN Age BETWEEN 36 AND 50 THEN '36-50'
        ELSE '50+'
    END;

-- Q1. What is the total revenue genrated by male and female customers?
select gender, sum(purchase_amount) as revenue from customer_shopping_behavior group by gender;

-- Q2. Which customers used a discount but still spent more than the average purchase amount? 
select customer_id, purchase_amount
from customer_shopping_behavior
where discount_applied = 'yes' and purchase_amount >= (select avg(purchase_amount) from customer_shopping_behavior);

-- Q3. Which are the top 5 products with the highest average review rating?
select item_purchased, round(avg(review_rating), 2) as "Average Product Rating"
from customer_shopping_behavior
group by item_purchased
order by avg(review_rating) desc
limit 5;

-- Q4. Compare the average purchase amounts between standard and average shipping.
select shipping_type,
round(avg(purchase_amount), 2)
from customer_shopping_behavior
where shipping_type in ('Standard', 'Express')
group by shipping_type;

-- Q5. Do subscribed customers spend more? Compare average spend and total revenue between subscribers and non-subscribers.
select subscription_status,
count(customer_id) as total_customers,
round(avg(purchase_amount), 2) as avg_spend,
round(sum(purchase_amount), 2) as total_revenue
from customer_shopping_behavior
group by subscription_status
order by total_revenue, avg_spend desc;

-- Q6. Which 5 products have the highest percentage of purchases with discounts applies?
select item_purchased,
round(100 * sum(case when discount_applied = 'yes' then 1 else 0 end) / count(*), 2) as discount_rate
from customer_shopping_behavior
group by item_purchased
order by discount_rate desc
limit 5;

-- Q7. Segment customers into new, returning and loyal based on their total number of previous purchases and show the count of each segment.
with customer_type as (
select customer_id, previous_purchases,
case 
	when previous_purchases = 1 then 'new'
    when previous_purchases between 2 and 10 then 'Returning'
    else 'Loyal'
    end as 'customer_segment'
    from customer_shopping_behavior
)
select customer_segment, count(*) as "Number Of Customers"
from customer_type
group by customer_segment;

-- Q8. What are the top 3 most purchased products within each category?
with item_counts as (
select category,
item_purchased,
count(customer_id) as total_orders,
row_number() over(partition by category order by count(customer_id) desc) as item_rank
from customer_shopping_behavior
group by category, item_purchased
)
select item_rank, category, item_purchased, total_orders
from item_counts
where item_rank <= 3;

-- Q9. Are customers who are repeat buyers (more than 5 previous purchases) also likely to subscribe?
select subscription_status,
count(customer_id) as repeat_buyers
from customer_shopping_behavior
where previous_purchases > 5
group by subscription_status;

-- Q10. What is the revenue contribution of each age group?
SELECT age_group, SUM(purchase_amount) AS total_revenue
FROM (
    SELECT 
        purchase_amount,
        CASE 
            WHEN Age < 25 THEN 'Young Adult'
            WHEN Age BETWEEN 25 AND 40 THEN 'Adult'
            WHEN Age BETWEEN 41 AND 60 THEN 'Middle-aged'
            ELSE 'Senior'
        END AS age_group
    FROM customer_shopping_behavior
) t
GROUP BY age_group
ORDER BY total_revenue DESC;
SELECT age, age_group 
FROM customer_shopping_behavior
LIMIT 20;