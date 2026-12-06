create database case_study;
use case_study;


/*=========================================================
  BLINKIT SQL CASE STUDY
  Customer Retention & Revenue Analysis
  Database: MySQL 8.0
=========================================================*/

/*=========================================================
LEVEL 1 : BASIC SQL
=========================================================*/

/* Q1. How many customers have signed up? */
SELECT COUNT(*) AS total_customers
FROM customers;

/* Q2. How many orders were placed? */
SELECT COUNT(*) AS total_orders
FROM orders;

/* Q3. What is the total revenue generated? */
SELECT ROUND(SUM(total_amount),2) AS total_revenue
FROM orders;

/* Q4. What is the average order value? */
SELECT ROUND(AVG(total_amount),2) AS average_order_value
FROM orders;

/* Q5. Which cities placed the most orders? */
SELECT
    c.city,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.city
ORDER BY total_orders DESC;

/* Q6. Which payment method is used the most? */
SELECT
    payment_method,
    COUNT(*) AS orders
FROM orders
GROUP BY payment_method
ORDER BY orders DESC;

/* Q7. Which product categories sold the most units? */
SELECT
    cat.category_name,
    SUM(oi.quantity) AS quantity_sold
FROM order_items oi
JOIN products p
ON oi.product_id=p.product_id
JOIN categories cat
ON p.category_id=cat.category_id
GROUP BY cat.category_name
ORDER BY quantity_sold DESC;


/*=========================================================
LEVEL 2 : INTERMEDIATE SQL
=========================================================*/

/* Q8. Who are the top 10 highest-spending customers? */
SELECT
    customer_id,
    ROUND(SUM(total_amount),2) AS spending
FROM orders
GROUP BY customer_id
ORDER BY spending DESC
LIMIT 10;

/* Q9. Which customers placed more than one order? */
SELECT
    customer_id,
    COUNT(*) AS total_orders
FROM orders
GROUP BY customer_id
HAVING COUNT(*) > 1;

/* Q10. What is each customer's lifetime value? */
SELECT
    customer_id,
    ROUND(SUM(total_amount),2) AS lifetime_value
FROM orders
GROUP BY customer_id
ORDER BY lifetime_value DESC;

/* Q11. Which cities have the fastest and slowest deliveries? */
SELECT
    c.city,
    ROUND(AVG(o.delivery_time),2) AS avg_delivery_time
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.city
ORDER BY avg_delivery_time;

/* Q12. What is the monthly revenue trend? */
SELECT
    DATE_FORMAT(order_date,'%Y-%m') AS month,
    ROUND(SUM(total_amount),2) AS revenue
FROM orders
GROUP BY month
ORDER BY month;

/* Q13. How many orders were placed each month? */
SELECT
    DATE_FORMAT(order_date,'%Y-%m') AS month,
    COUNT(*) AS orders
FROM orders
GROUP BY month
ORDER BY month;

/* Q14. Which orders received the highest discounts? */
SELECT *
FROM orders
ORDER BY discount DESC
LIMIT 20;

/* Q15. How do discounts affect average order value? */
SELECT
    CASE
        WHEN discount=0 THEN 'No Discount'
        WHEN discount<=50 THEN 'Low'
        WHEN discount<=100 THEN 'Medium'
        ELSE 'High'
    END AS discount_group,
    COUNT(*) AS orders,
    ROUND(AVG(total_amount),2) AS avg_order_value
FROM orders
GROUP BY discount_group;

/* Q16. Which payment method generates the highest revenue? */
SELECT
    payment_method,
    ROUND(SUM(total_amount),2) AS revenue
FROM orders
GROUP BY payment_method
ORDER BY revenue DESC;

/* Q17. What are the top-selling products? */
SELECT
    p.product_name,
    SUM(oi.quantity) AS units_sold
FROM order_items oi
JOIN products p
ON oi.product_id=p.product_id
GROUP BY p.product_name
ORDER BY units_sold DESC
LIMIT 15;

/* Q18. Which products sell the least? */
SELECT
    p.product_name,
    SUM(oi.quantity) AS units_sold
FROM order_items oi
JOIN products p
ON oi.product_id=p.product_id
GROUP BY p.product_name
ORDER BY units_sold ASC
LIMIT 10;

/* Q19. Which customers placed the most orders? */
SELECT
    customer_id,
    COUNT(*) AS orders
FROM orders
GROUP BY customer_id
ORDER BY orders DESC
LIMIT 10;

/* Q20. Which categories generate the highest revenue? */
SELECT
    cat.category_name,
    ROUND(SUM(oi.quantity*p.price),2) AS revenue
FROM order_items oi
JOIN products p
ON oi.product_id=p.product_id
JOIN categories cat
ON p.category_id=cat.category_id
GROUP BY cat.category_name
ORDER BY revenue DESC;


/*=========================================================
LEVEL 3 : ADVANCED SQL
=========================================================*/

/* Q21. Rank customers based on spending. */
SELECT
    customer_id,
    SUM(total_amount) AS spending,
    RANK() OVER(ORDER BY SUM(total_amount) DESC) AS customer_rank
FROM orders
GROUP BY customer_id;

/* Q22. Dense rank customers by spending. */
SELECT
    customer_id,
    SUM(total_amount) AS spending,
    DENSE_RANK() OVER(ORDER BY SUM(total_amount) DESC) AS dense_ran
FROM orders
GROUP BY customer_id;

/* Q23. What percentage of total revenue does each customer contribute? */
SELECT
    customer_id,
    SUM(total_amount) AS revenue,
    ROUND(
        SUM(total_amount)*100/
        (SUM(SUM(total_amount)) OVER()),2
    ) AS contribution_percent
FROM orders
GROUP BY customer_id
ORDER BY revenue DESC;

/* Q24. What was each customer's first and last purchase date? */
SELECT
    customer_id,
    MIN(order_date) AS first_order,
    MAX(order_date) AS last_order
FROM orders
GROUP BY customer_id;

/* Q25. How long has each customer remained active? */
SELECT
    customer_id,
    DATEDIFF(MAX(order_date),MIN(order_date)) AS active_days
FROM orders
GROUP BY customer_id
ORDER BY active_days DESC;

/* Q26. Which customers haven't ordered in the last 30 days? */
SELECT
    customer_id,
    MAX(order_date) AS last_order
FROM orders
GROUP BY customer_id
HAVING MAX(order_date)
< DATE_SUB(CURDATE(),INTERVAL 30 DAY);

/* Q27. Which customers placed only one order? */
SELECT
    customer_id
FROM orders
GROUP BY customer_id
HAVING COUNT(*)=1;

/* Q28. What is the cumulative revenue over time? */
SELECT
    order_date,
    SUM(total_amount) AS daily_revenue,
    SUM(SUM(total_amount))
    OVER(ORDER BY order_date) AS running_revenue
FROM orders
GROUP BY order_date;

/* Q29. What is the 7-day moving average revenue? */
SELECT
    order_date,
    SUM(total_amount) AS revenue,
    ROUND(
        AVG(SUM(total_amount))
        OVER(
            ORDER BY order_date
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ),2
    ) AS moving_average
FROM orders
GROUP BY order_date;

/* Q30. Which product pairs are frequently purchased together? */
SELECT
    p1.product_name AS product_1,
    p2.product_name AS product_2,
    COUNT(*) AS frequency
FROM order_items oi1
JOIN order_items oi2
ON oi1.order_id=oi2.order_id
AND oi1.product_id<oi2.product_id
JOIN products p1
ON oi1.product_id=p1.product_id
JOIN products p2
ON oi2.product_id=p2.product_id
GROUP BY product_1,product_2
ORDER BY frequency DESC
LIMIT 10;

/* Q31. What is the average basket size? */
SELECT
    ROUND(AVG(items),2) AS average_basket_size
FROM(
    SELECT
        order_id,
        SUM(quantity) AS items
    FROM order_items
    GROUP BY order_id
)t;

/* Q32. How much revenue was lost due to discounts? */
SELECT
    SUM(discount) AS total_discount_given
FROM orders;

/* Q33. Which month generated the highest revenue? */
SELECT
    DATE_FORMAT(order_date,'%Y-%m') AS month,
    SUM(total_amount) AS revenue
FROM orders
GROUP BY month
ORDER BY revenue DESC
LIMIT 1;

/* Q34. Which city generated the highest revenue? */
SELECT
    c.city,
    SUM(o.total_amount) AS revenue
FROM customers c
JOIN orders o
ON c.customer_id=o.customer_id
GROUP BY c.city
ORDER BY revenue DESC
LIMIT 1;

/* Q35. Perform RFM customer segmentation. */
WITH rfm AS(
SELECT
    customer_id,
    DATEDIFF(CURDATE(),MAX(order_date)) AS recency,
    COUNT(order_id) AS frequency,
    SUM(total_amount) AS monetary
FROM orders
GROUP BY customer_id
)

SELECT
    customer_id,
    recency,
    frequency,
    monetary,
    CASE
        WHEN recency<=30 AND frequency>=10 THEN 'Champions'
        WHEN frequency>=5 THEN 'Loyal'
        WHEN recency<=60 THEN 'Potential Loyal'
        ELSE 'At Risk'
    END AS customer_segment
FROM rfm
ORDER BY monetary DESC;



/* Q36. Which product is the best seller in each category? */
WITH product_sales AS(
SELECT
    cat.category_name,
    p.product_name,
    SUM(oi.quantity) AS units_sold
FROM order_items oi
JOIN products p
ON oi.product_id=p.product_id
JOIN categories cat
ON p.category_id=cat.category_id
GROUP BY cat.category_name,p.product_name
)

SELECT *
FROM(
SELECT *,
RANK() OVER(
PARTITION BY category_name
ORDER BY units_sold DESC
) AS rank_number
FROM product_sales
)x
WHERE rank_number=1;

/* Q37. What is the daily order growth percentage? */
SELECT
    order_date,
    COUNT(*) AS orders,
    ROUND(
        (COUNT(*)-
        LAG(COUNT(*))
        OVER(ORDER BY order_date))
        *100/
        LAG(COUNT(*))
        OVER(ORDER BY order_date),2
    ) AS growth_percent
FROM orders
GROUP BY order_date;

/* Q38. How many customers joined each monthly cohort? */
SELECT
    DATE_FORMAT(signup_date,'%Y-%m') AS cohort,
    COUNT(DISTINCT customer_id) AS customers
FROM customers
GROUP BY cohort
ORDER BY cohort;

/* Q39. What is the average number of days between customer orders? */
WITH customer_orders AS(
SELECT
    customer_id,
    order_date,
    LAG(order_date)
    OVER(
        PARTITION BY customer_id
        ORDER BY order_date
    ) AS previous_order
FROM orders
)

SELECT
    customer_id,
    ROUND(
        AVG(DATEDIFF(order_date,previous_order)),2
    ) AS avg_days_between_orders
FROM customer_orders
WHERE previous_order IS NOT NULL
GROUP BY customer_id;

/* Q40. How would you rate Blinkit's delivery performance? */
SELECT
    CASE
        WHEN delivery_time<=15 THEN 'Excellent'
        WHEN delivery_time<=25 THEN 'Good'
        WHEN delivery_time<=35 THEN 'Average'
        ELSE 'Poor'
    END AS delivery_rating,
    COUNT(*) AS total_orders
FROM orders
GROUP BY delivery_rating
ORDER BY total_orders DESC;
