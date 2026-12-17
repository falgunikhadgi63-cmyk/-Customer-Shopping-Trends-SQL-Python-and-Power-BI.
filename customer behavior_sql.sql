CREATE DATABASE customer_behaviour;
use customer_behaviour;
select *from customer;

-- 1.Revenue Analysis --
-- compared total revenue generated male and female customer.

select gender,sum(purchase_amount) as total_revenue
	from customer
    group by gender;
    
-- 2. discount & spending analysis
-- identifyed discount users whose purchase amount were at or above the overoll average

select customer_id , purchase_amount 
	from customer 
    where discount_applied ="Yes" 
    and purchase_amount >= (select avg(purchase_amount) from customer); 

-- 3 product rating analysis
-- rankes the top 5 products by average reviwe rating


SELECT
    item_purchased,
    ROUND(AVG(review_rating), 2) AS `Average product rating`
FROM customer
GROUP BY item_purchased
ORDER BY AVG(review_rating) DESC
LIMIT 5;


-- 4 .shipping analysis -
-- compared average purchase amount for stanaderd and express shipping


SELECT
    shipping_type,
    ROUND(AVG(purchase_amount), 2) AS average_purchase_amount
FROM customer
WHERE shipping_type IN ('Standard', 'Express')
GROUP BY shipping_type;

-- 5 subscription analysis
-- compared customer counts, average spending, total revenue between subscribers 
-- and non-- subscribers

SELECT
    subscription_status,
    COUNT(*) AS total_customers,
    ROUND(AVG(purchase_amount), 2) AS average_spending,
    SUM(purchase_amount) AS total_revenue
FROM customer
GROUP BY subscription_status;

-- 6. discount dependency analysis 
-- identified the top 5 products by percentage of purchase with discounts applied
SELECT
    item_purchased,
    COUNT(*) AS total_purchases,

    SUM(CASE
        WHEN discount_applied = 'Yes' THEN 1
        ELSE 0
    END) AS discounted_purchases,

    ROUND(
        SUM(CASE
            WHEN discount_applied = 'Yes' THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS discount_percentage

FROM customer
GROUP BY item_purchased
ORDER BY discount_percentage DESC
LIMIT 5;

-- 7. customer segmentation
-- classifeid customer into new returing and loyaal segments based on previous purchase

SELECT
    Customer_ID,
    Previous_Purchases,

    CASE
        WHEN Previous_Purchases = 1 THEN 'New Customer'
        WHEN Previous_Purchases BETWEEN 2 AND 4 THEN 'Returning Customer'
        WHEN Previous_Purchases >= 5 THEN 'Loyal Customer'
        ELSE 'Unknown'
    END AS Customer_Segment

FROM customer;

-- 8 product popularity analysis
--  identified the top 3 purchase product withhi each category
WITH product_counts AS (
    SELECT
        category,
        item_purchased,
        COUNT(*) AS total_purchases,

        RANK() OVER (
            PARTITION BY category
            ORDER BY COUNT(*) DESC
        ) AS product_rank

    FROM customer
    GROUP BY category, item_purchased
)

SELECT
    category,
    item_purchased,
    total_purchases,
    product_rank
FROM product_counts
WHERE product_rank <= 3
ORDER BY category, product_rank;

-- 9 repeat buyer analysis
--  compared subscription status among customers with more then 5 precious purchase

SELECT
    subscription_status,
    COUNT(*) AS total_customers,
    ROUND(AVG(purchase_amount), 2) AS average_spending
FROM customer
WHERE previous_purchases > 5
GROUP BY subscription_status;
select *from customer;   

-- 10 ab=vg group reveneu analysis

-- comapred total revenue acrocc customer age gropus 

SELECT
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        ELSE '56+'
    END AS age_group,
    SUM(purchase_amount) AS total_revenue
FROM customer
GROUP BY
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 55 THEN '46-55'
        ELSE '56+'
    END
ORDER BY total_revenue DESC;

 