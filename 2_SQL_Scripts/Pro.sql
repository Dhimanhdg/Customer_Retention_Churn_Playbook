use pro;

select distinct Subscription_status
from customer_data;

select min(signup_date), max(signup_date), 
		min(last_purchase_date), max(last_purchase_date)
from 	customer_data;

-- To check for any dublicate.
select order_id, count(*)
from customer_data
group by order_id
having count(*) > 1;


-- Question 1: Write a query to find the average purchase_frequency for customers grouped by their subscription_status.
-- (Goal: Do cancelled customers purchase less frequently than active ones?)

select avg(purchase_frequency), subscription_status
from customer_data
group by subscription_status; 


-- Question 2: Find the top 3 countries with the highest number of cancelled subscriptions.
-- (Goal: Are there specific regions where retention is struggling?)


SELECT country, COUNT(subscription_status) AS cancel_count
FROM customer_data
WHERE subscription_status = 'cancelled'
GROUP BY country
ORDER BY cancel_count DESC
LIMIT 3;



-- Question 3: Calculate the average cancellations_count for customers who are in the Electronics category versus those in the Clothing category.

SELECT category, AVG(cancellations_count)
FROM customer_data
WHERE category IN ('Electronics', 'Clothing') -- This filters to only those two!
GROUP BY category;

-- The Goal: Identify which customers are truly valuable by calculating the total spent (unit_price * quantity) for every individual customer.


select customer_id, sum(unit_price * quantity) as total_spent
from customer_data
group by customer_id
order by total_spent desc
limit 5;



-- The Goal: We want to know if 'active' customers and 'paused' customers are different in terms of their average age.

SELECT 
    subscription_status,
    CASE WHEN age < 35 THEN 'Young' ELSE 'Mature' END AS age_group,
    COUNT(*) AS total_customers
FROM customer_data
GROUP BY subscription_status, age_group;

-- Question 8: Customer Spending Tiers                                      (  PRACTICE OF CASE WHEN  ) 
-- The Logic: If unit_price * quantity is > 500, label it 'High Value'.
-- If it is between 200 and 500, label it 'Mid Value'. Otherwise, label it 'Low Value'.

SELECT 
    customer_id, 
    SUM(unit_price * quantity) AS total_spent,
    CASE 
        WHEN SUM(unit_price * quantity) > 500 THEN 'High Value'
        WHEN SUM(unit_price * quantity) BETWEEN 200 AND 500 THEN 'Mid Value'
        ELSE 'Low Value' 
    END AS spending_segment
FROM customer_data
GROUP BY customer_id
order by total_spent desc ;


-- The "Churm Recovery" priority ( Logical Segmentation )

select customer_id, cancellations_count,
		case when subscription_status = 'paused' then 'Low Priority'
        when cancellations_count > 3 then 'High Priority'
		when cancellations_count <= 3 then 'Medium Priority'
		else 'No Action'
        end as Priority_level
	from customer_data;
    
-- The Goal: Management wants to see which countries are driving the most value for 2024 sign-ups.
    
select sum(unit_price * quantity) as total_sales, country
from customer_data
where signup_date > '1/1/2024'
group by country
order by total_sales desc;


-- Creating view for Power BI 

create view customer_analytics as 
select customer_id, sum(unit_price*quantity) as total_spent,
	case 
		when sum(unit_price*quantity) > 500 then 'High Value'
        when sum(unit_price*quantity) between 200 and 500 then 'Mid Value'
        else 'Low'
        end as Spending_segment
	from customer_data
group by customer_id;

SELECT * FROM customer_analytics WHERE spending_segment = 'High Value';



-- Total Revenue
select sum(unit_price*quantity) as total_revenue
from customer_data;

-- Total Active Customers

select distinct(customer_id) as Active_customers
from customer_data
where subscription_status = 'active';


-- Overall Churn Rate

SELECT 
    (SUM(CASE WHEN subscription_status = 'cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) AS churn_rate
FROM customer_data;

-- Kpi_Summary 

CREATE VIEW kpi_summary AS
SELECT 
    SUM(unit_price * quantity) AS total_revenue,
    COUNT(DISTINCT CASE WHEN subscription_status = 'active' THEN customer_id END) AS active_customers,
    (SUM(CASE WHEN subscription_status = 'cancelled' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)) AS churn_rate
FROM customer_data;


SELECT * FROM Kpi_summary











