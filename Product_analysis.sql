---Project name:-- Product recommendation and customer behaviour analysis----
use Product_analysis;
select * from customers;
select * from products;
select * from transactions;

------Determine the total number of records in the dataset.----
select count(*) from customers
select count(*) from products
select count(*) from transactions

------Find out how many unique customers are in the dataset.----
select  count (distinct customer_id) from customers
select count (distinct product_id) from products
select count (distinct transaction_id) from transactions

---Data Cleaning----
--Check for any null values in the dataset and delete records with missing data.
--Missing values check--
select 
sum(case when first_name is null then 1 end ) as missing_first_name,
sum(case when age is null then 1 end ) as missing_age,
sum(case when loyalty_status is null  then 1 end ) as missing_loyalty
from customers;

--Remove duplicate transactions--
Delete from transactions
where transaction_id not in (
select min(transaction_id)
from transactions
group by customer_id,product_id,transaction_date
);

--Fill missing review ratings--
UPDATE transactions
SET review_rating = 3
WHERE review_rating IS NULL;


----Data Manipulation----
--1)Total revenue generated--
select sum(total_amount) as total_revenue from transactions;

--Insight
-- The business generated strong total revenue, indicating a healthy customer base and consistent purchasing behavior.

--2)Revenue by each product category--
select p.category,sum(t.total_amount) as Product_revenue
from transactions t
join products p on p.product_id  = t.product_id
group by p.category
Order by Product_revenue  desc
--Sports and Laptops categories dominate sales — these should be prioritized for marketing and inventory planning.

--3)Best-selling brand (by units sold)--
select p.brand,sum(t.quantity)as units_sold
from transactions t
join products p on p.product_id = t.product_id
group by p.brand
order by units_sold desc

--4)Revenue by Month--
select sum(total_amount) as monthly_revenue,format(transaction_date, 'yyyy-MM') as month
FROM transactions
GROUP BY FORMAT(transaction_date, 'yyyy-MM')
ORDER BY FORMAT(transaction_date, 'yyyy-MM')


--5)Top 10 Highest Spending Customers--
select top 10  max(total_spent) as total_spent,CONCAT(first_name,' ',last_name) as customer_name
from customers
group by CONCAT(first_name,' ',last_name)
order  by total_spent desc

--6)Revenue by Payment Method
--Insight: Understand customer payment trends.
select payment_method,sum(total_amount) as revenue
from transactions
group by payment_method
order by revenue desc;

--7)Top 5 Cities by Revenue
--Identify high-performing locations for expansion.
select c.city,sum(t.total_amount) as revenue
from transactions t
right join customers c on c.customer_id=t.customer_id
group by c.city
order by revenue desc

--8)Average Customer Lifetime Spending
select AVG(total_spent) as total_spent
from customers

--9)Low Stock Products
--Insight: Inventory planning and demand forecasting.
select product_id,category,brand,stock as low_stock
from products
where stock < 20
order by low_stock asc

--10)Most Returned / Low Rated Products
--Insight: Identify quality issues.
select p.product_id, p.brand, p.category,avg(t.review_rating) as avg_rating
from products p
join transactions t on p.product_id = t.product_id
group by p.product_id,p.brand,p.category
having avg(t.review_rating) < 2.5
order by avg(t.review_rating) asc

--11)Customer Age Group Analysis
--Insight: Identify target demographics.
select 
       case 
        when age between 18 and 25 then '18-25'
        when age between 26 and 35 then '26-36'
        when age between 36 and 45 then '36-45'
        when age between 45 and 60 then '45-60'
        else '60+'
        end as age_group,
       count(*) as total_customers
from customers
group by age
order by total_customers desc

--12)Category-wise Revenue Contribution
--Insight: Find top-performing product categories by value.
select p.category,max(t.total_amount) as revenue
from products p
join transactions t on p.product_id = p.product_id
group by p.category
order by revenue desc

--13)High-Value Transactions (Fraud Check / VIP)
--Insight: Spot unusually high purchases.
select * from transactions
where total_amount > 3000
order by total_amount DESC;

--14)Customer Loyalty Status Distribution
--Insight: Check loyalty program effectiveness.
select loyalty_status,count(*) as total_customers
from customers
group by loyalty_status

--15)Product Pricing vs Sales Volume
--Insight: Price sensitivity & optimization.
SELECT 
    p.product_id,
    p.brand,
    p.price,
    SUM(t.quantity) AS total_units_sold
FROM products p
JOIN transactions t ON p.product_id = t.product_id
GROUP BY p.product_id, p.brand, p.price
ORDER BY total_units_sold DESC;


--16)Repeat Purchase Rate
--Insight: Key retention metric.
select COUNT(customer_id) as repeat_customers
from (select customer_id from transactions
group by customer_id
having count(transaction_id) > 1) as sub





