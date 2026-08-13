-- Superstore Sales Data Analysis
-- Skills used: Joins, CTEs, Window Functions, CASE, Views, Aggregates

USE superstore_project;

-- 1.List all orders from the "Consumer" segment, sorted by Sales descending
SELECT order_id, category , sub_category, sales
FROM superstore 
WHERE segment= "Consumer"
ORDER BY sales DESC;

-- 2.Find all orders where Discount is greater than 0.3 (heavy discounting)
SELECT order_id, category , sub_category, discount
FROM superstore
WHERE discount > 0.3;

-- 3.Find orders where Category is "Furniture" AND Region is "West"
SELECT order_id,region , category
FROM superstore
WHERE category = 'Furniture'
AND region = 'West';

-- 4.Find all Product Names containing the word "Chair"

SELECT product_name
FROM superstore
WHERE product_name LIKE "%chair%";

-- 5.Find orders shipped via "First Class" or "Same Day" (using IN)
SELECT order_id,ship_mode
FROM superstore
WHERE ship_mode IN ( "First Class", "Same Day");

-- 6.Find orders with Sales between 500 and 1000
SELECT order_id, sales
FROM superstore
WHERE sales BETWEEN  500 AND 1000;

-- 7.Total Sales and Profit by Category
SELECT category,SUM(sales), SUM(profit)
From superstore 
GROUP BY Category;

-- 8.Average Discount by Sub-Category
SELECT sub_category AS 'Sub-category', AVG(discount)
FROM superstore
GROUP BY Sub_Category;

-- 9.Regions where total Profit is negative
SELECT region, sum(profit) AS total_profit
FROM superstore
GROUP BY region
HAVING total_profit < 0;

-- 10.Self-join: find customers who ordered the same Product on different dates
SELECT ss.customer_name, ss.product_name, ss.order_date_fixed, st.order_date_fixed
FROM superstore ss
JOIN superstore st
    ON ss.customer_id = st.customer_id
    AND ss.product_id = st.product_id
    AND ss.order_date_fixed <> st.order_date_fixed
ORDER BY ss.Customer_Name  ;  
    
-- 11.Rank products within each Category by total Sales (RANK/ROW_NUMBER + PARTITION BY)
WITH product_sales AS
(
SELECT category, product_name, sum(Sales) AS total_sales
FROM superstore
GROUP BY category , product_name
)
SELECT category, product_name , total_sales,
	RANK() OVER(PARTITION BY category ORDER BY total_sales DESC) AS sales_rank
FROM product_sales
ORDER BY category, sales_rank;    

-- Running total of Sales per Region ordered by date
SELECT sales, region,
	SUM(sales) OVER(PARTITION BY region ORDER BY Order_Date) AS running_total
FROM superstore
ORDER BY region, order_date;
    
-- 12.Find customers whose total spending is above the average customer spending
WITH customer_total AS
(
	SELECT customer_name, SUM(sales) AS total_spent
	FROM superstore
	GROUP BY customer_name
),
avg_spending AS
(
	SELECT AVG(total_spent) AS avg_spent
    FROM customer_total
    )
SELECT customer_total.customer_name , customer_total.total_spent, avg_spending.avg_spent
FROM customer_total , avg_spending
WHERE customer_total.total_spent > avg_spending.avg_spent;    

-- 13.Categorize orders into "High Value" (>500),"Medium" (100-500), "Low" (<100) using CASE
SELECT order_id, sales,
CASE
	WHEN sales >500 THEN "High Value"
    WHEN sales BETWEEN 100 AND 500 THEN "Medium Value"
    WHEN sales <100 THEN "Low value"
    ELSE "default result"
END AS sales_catogory
FROM superstore;
    
-- 14.Create a View summarizing yearly sales by Region
CREATE VIEW yearly_sales_by_region AS
SELECT YEAR(order_date_fixed) AS order_year, region, SUM(sales) AS total_sales
FROM superstore
GROUP BY YEAR(order_date_fixed), region
ORDER BY order_year, region;
    