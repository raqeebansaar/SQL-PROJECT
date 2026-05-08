-- ============================================================
-- PROJECT 2: Retail Store Analytics
-- File: 03_queries.sql
-- Description: Intermediate SQL queries — JOINs, aggregations,
--              subqueries, date functions, and more
-- ============================================================

USE retail_db;

-- ============================================================
-- SECTION A: Basic SELECT with JOINs
-- ============================================================

-- A1. List all orders with customer names and status
SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.city,
    c.state,
    o.order_date,
    o.status,
    o.shipping_fee
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.order_date DESC;

-- A2. Full order details: customer + employee + order
SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name)  AS customer_name,
    CONCAT(e.first_name, ' ', e.last_name)  AS sales_rep,
    o.order_date,
    o.status,
    o.discount_pct,
    o.shipping_fee
FROM orders o
JOIN customers  c ON o.customer_id  = c.customer_id
LEFT JOIN employees e ON o.employee_id = e.employee_id
ORDER BY o.order_id;

-- A3. Products with category and supplier info
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    s.supplier_name,
    p.unit_price,
    p.cost_price,
    ROUND(p.unit_price - p.cost_price, 2)                        AS gross_profit,
    ROUND((p.unit_price - p.cost_price) / p.unit_price * 100, 1) AS margin_pct,
    p.stock_qty
FROM products p
JOIN categories c ON p.category_id = c.category_id
JOIN suppliers  s ON p.supplier_id  = s.supplier_id
WHERE p.is_active = TRUE
ORDER BY margin_pct DESC;

-- A4. Order line items with product names and totals
SELECT
    oi.order_id,
    p.product_name,
    cat.category_name,
    oi.quantity,
    oi.unit_price,
    oi.discount                                                         AS discount_pct,
    ROUND(oi.unit_price * oi.quantity * (1 - oi.discount / 100), 2)   AS line_total
FROM order_items oi
JOIN products   p   ON oi.product_id  = p.product_id
JOIN categories cat ON p.category_id  = cat.category_id
ORDER BY oi.order_id, line_total DESC;


-- ============================================================
-- SECTION B: Aggregations & GROUP BY
-- ============================================================

-- B1. Total revenue by order
SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name)                          AS customer_name,
    o.order_date,
    o.status,
    SUM(oi.unit_price * oi.quantity * (1 - oi.discount / 100))      AS subtotal,
    o.shipping_fee,
    ROUND(
        SUM(oi.unit_price * oi.quantity * (1 - oi.discount / 100))
        * (1 - o.discount_pct / 100)
        + o.shipping_fee, 2
    )                                                                AS order_total
FROM orders o
JOIN customers  c  ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id   = oi.order_id
GROUP BY o.order_id, customer_name, o.order_date, o.status, o.shipping_fee, o.discount_pct
ORDER BY order_total DESC;

-- B2. Revenue by product (all time)
SELECT
    p.product_name,
    cat.category_name,
    COUNT(DISTINCT oi.order_id)                                      AS times_ordered,
    SUM(oi.quantity)                                                 AS units_sold,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount/100)), 2) AS total_revenue,
    ROUND(AVG(oi.unit_price), 2)                                     AS avg_selling_price
FROM order_items oi
JOIN products   p   ON oi.product_id = p.product_id
JOIN categories cat ON p.category_id = cat.category_id
GROUP BY p.product_id, p.product_name, cat.category_name
ORDER BY total_revenue DESC;

-- B3. Monthly sales summary
SELECT
    YEAR(o.order_date)                                               AS sale_year,
    MONTH(o.order_date)                                              AS sale_month,
    DATE_FORMAT(o.order_date, '%Y-%m')                               AS month_label,
    COUNT(DISTINCT o.order_id)                                       AS num_orders,
    COUNT(DISTINCT o.customer_id)                                    AS unique_customers,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount/100)), 2) AS gross_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status != 'Cancelled'
GROUP BY sale_year, sale_month, month_label
ORDER BY sale_year, sale_month;

-- B4. Sales by region
SELECT
    r.region_name,
    COUNT(DISTINCT o.order_id)                                        AS num_orders,
    COUNT(DISTINCT o.customer_id)                                     AS num_customers,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount/100)), 2) AS total_revenue
FROM orders o
JOIN customers   c  ON o.customer_id = c.customer_id
JOIN regions     r  ON c.region_id   = r.region_id
JOIN order_items oi ON o.order_id    = oi.order_id
WHERE o.status != 'Cancelled'
GROUP BY r.region_id, r.region_name
ORDER BY total_revenue DESC;

-- B5. Top 5 best-selling products
SELECT
    p.product_name,
    SUM(oi.quantity)                                                  AS total_units_sold,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount/100)), 2) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_units_sold DESC
LIMIT 5;

-- B6. Category revenue breakdown
SELECT
    COALESCE(parent.category_name, cat.category_name)               AS parent_category,
    cat.category_name,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount/100)), 2) AS revenue,
    COUNT(DISTINCT oi.order_id)                                      AS orders
FROM order_items  oi
JOIN products     p    ON oi.product_id  = p.product_id
JOIN categories   cat  ON p.category_id  = cat.category_id
LEFT JOIN categories parent ON cat.parent_id = parent.category_id
WHERE (SELECT status FROM orders WHERE order_id = oi.order_id) != 'Cancelled'
GROUP BY parent_category, cat.category_id, cat.category_name
ORDER BY revenue DESC;


-- ============================================================
-- SECTION C: Subqueries
-- ============================================================

-- C1. Customers who have placed more than 1 order
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.email,
    order_count.total_orders
FROM customers c
JOIN (
    SELECT customer_id, COUNT(*) AS total_orders
    FROM orders
    WHERE status != 'Cancelled'
    GROUP BY customer_id
    HAVING COUNT(*) > 1
) AS order_count ON c.customer_id = order_count.customer_id
ORDER BY order_count.total_orders DESC;

-- C2. Products that have never been ordered
SELECT
    p.product_id,
    p.product_name,
    cat.category_name,
    p.stock_qty,
    p.unit_price
FROM products p
JOIN categories cat ON p.category_id = cat.category_id
WHERE p.product_id NOT IN (
    SELECT DISTINCT product_id FROM order_items
)
AND p.is_active = TRUE;

-- C3. Customers who spent above average
SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    c.city,
    ROUND(customer_totals.lifetime_value, 2) AS lifetime_value
FROM customers c
JOIN (
    SELECT
        o.customer_id,
        SUM(oi.unit_price * oi.quantity * (1 - oi.discount/100)) AS lifetime_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status != 'Cancelled'
    GROUP BY o.customer_id
) AS customer_totals ON c.customer_id = customer_totals.customer_id
WHERE customer_totals.lifetime_value > (
    SELECT AVG(total_spend)
    FROM (
        SELECT o.customer_id, SUM(oi.unit_price * oi.quantity) AS total_spend
        FROM orders o
        JOIN order_items oi ON o.order_id = oi.order_id
        WHERE o.status != 'Cancelled'
        GROUP BY o.customer_id
    ) avg_sub
)
ORDER BY lifetime_value DESC;

-- C4. Products with below-reorder-level stock
SELECT
    p.product_name,
    p.stock_qty,
    p.reorder_level,
    p.reorder_level - p.stock_qty AS units_to_reorder,
    s.supplier_name,
    s.email AS supplier_email
FROM products p
JOIN suppliers s ON p.supplier_id = s.supplier_id
WHERE p.stock_qty <= p.reorder_level
  AND p.is_active = TRUE
ORDER BY units_to_reorder DESC;


-- ============================================================
-- SECTION D: Date Functions
-- ============================================================

-- D1. Orders placed in the last 90 days
SELECT
    o.order_id,
    CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    o.order_date,
    o.status,
    DATEDIFF(CURDATE(), o.order_date)       AS days_ago
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_date >= DATE_SUB(CURDATE(), INTERVAL 90 DAY)
ORDER BY o.order_date DESC;

-- D2. Average days from order to ship per employee
SELECT
    CONCAT(e.first_name, ' ', e.last_name) AS employee_name,
    e.job_title,
    COUNT(o.order_id)                       AS total_orders,
    ROUND(AVG(DATEDIFF(o.ship_date, DATE(o.order_date))), 1) AS avg_ship_days
FROM orders o
JOIN employees e ON o.employee_id = e.employee_id
WHERE o.ship_date IS NOT NULL
GROUP BY e.employee_id, employee_name, e.job_title
ORDER BY avg_ship_days;

-- D3. Customer anniversary report (joined this month in past years)
SELECT
    CONCAT(first_name, ' ', last_name)      AS customer_name,
    email,
    date_joined,
    TIMESTAMPDIFF(YEAR, date_joined, CURDATE()) AS years_as_customer
FROM customers
WHERE MONTH(date_joined) = MONTH(CURDATE())
ORDER BY YEAR(date_joined);

-- D4. Quarterly revenue
SELECT
    YEAR(o.order_date)                                               AS yr,
    QUARTER(o.order_date)                                            AS qtr,
    CONCAT('Q', QUARTER(o.order_date), '-', YEAR(o.order_date))     AS period,
    COUNT(DISTINCT o.order_id)                                       AS orders,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount/100)), 2) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status != 'Cancelled'
GROUP BY yr, qtr, period
ORDER BY yr, qtr;


-- ============================================================
-- SECTION E: Employee Performance
-- ============================================================

-- E1. Sales performance by employee
SELECT
    CONCAT(e.first_name, ' ', e.last_name)                           AS employee_name,
    e.job_title,
    r.region_name,
    COUNT(DISTINCT o.order_id)                                        AS orders_handled,
    COUNT(DISTINCT o.customer_id)                                     AS customers_served,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount/100)), 2) AS total_sales,
    ROUND(AVG(oi.unit_price * oi.quantity * (1 - oi.discount/100)), 2) AS avg_order_value
FROM employees  e
LEFT JOIN orders     o  ON e.employee_id = o.employee_id AND o.status != 'Cancelled'
LEFT JOIN order_items oi ON o.order_id   = oi.order_id
LEFT JOIN regions    r  ON e.region_id   = r.region_id
GROUP BY e.employee_id, employee_name, e.job_title, r.region_name
ORDER BY total_sales DESC;

-- E2. Manager and their team's total sales (self-join)
SELECT
    CONCAT(m.first_name, ' ', m.last_name)                           AS manager_name,
    CONCAT(e.first_name, ' ', e.last_name)                           AS team_member,
    e.job_title,
    COALESCE(ROUND(SUM(oi.unit_price * oi.quantity * (1-oi.discount/100)), 2), 0) AS member_sales
FROM employees e
JOIN employees   m  ON e.manager_id  = m.employee_id
LEFT JOIN orders o  ON e.employee_id = o.employee_id AND o.status != 'Cancelled'
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY m.employee_id, manager_name, e.employee_id, team_member, e.job_title
ORDER BY manager_name, member_sales DESC;
