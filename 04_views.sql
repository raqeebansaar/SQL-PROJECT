-- ============================================================
-- PROJECT 2: Retail Store Analytics
-- File: 04_views.sql
-- Description: Reusable views for reporting and dashboards
-- ============================================================

USE retail_db;

-- ------------------------------------------------------------
-- View 1: vw_order_summary
-- Full order summary with totals
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_order_summary AS
SELECT
    o.order_id,
    o.order_date,
    o.status,
    o.ship_date,
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name)                            AS customer_name,
    c.city,
    c.state,
    r.region_name,
    CONCAT(e.first_name, ' ', e.last_name)                            AS sales_rep,
    COUNT(oi.item_id)                                                  AS line_items,
    SUM(oi.quantity)                                                   AS total_units,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount/100)), 2) AS subtotal,
    o.discount_pct                                                     AS order_discount_pct,
    o.shipping_fee,
    ROUND(
        SUM(oi.unit_price * oi.quantity * (1 - oi.discount/100))
        * (1 - o.discount_pct/100)
        + o.shipping_fee, 2
    )                                                                  AS order_total
FROM orders       o
JOIN customers    c  ON o.customer_id  = c.customer_id
LEFT JOIN employees    e  ON o.employee_id = e.employee_id
LEFT JOIN regions      r  ON c.region_id   = r.region_id
JOIN order_items  oi ON o.order_id    = oi.order_id
GROUP BY
    o.order_id, o.order_date, o.status, o.ship_date,
    c.customer_id, customer_name, c.city, c.state, r.region_name,
    sales_rep, o.discount_pct, o.shipping_fee;

-- Test it:
-- SELECT * FROM vw_order_summary ORDER BY order_total DESC LIMIT 10;


-- ------------------------------------------------------------
-- View 2: vw_product_performance
-- Product-level sales metrics
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_product_performance AS
SELECT
    p.product_id,
    p.product_name,
    cat.category_name,
    parent_cat.category_name                                           AS parent_category,
    s.supplier_name,
    p.unit_price,
    p.cost_price,
    ROUND(p.unit_price - p.cost_price, 2)                             AS unit_margin,
    ROUND((p.unit_price - p.cost_price) / p.unit_price * 100, 1)     AS margin_pct,
    p.stock_qty,
    p.reorder_level,
    COALESCE(sales.units_sold, 0)                                     AS units_sold,
    COALESCE(sales.total_revenue, 0)                                  AS total_revenue,
    COALESCE(sales.order_count, 0)                                    AS order_count,
    COALESCE(ROUND(sales.total_revenue - (p.cost_price * sales.units_sold), 2), 0) AS gross_profit
FROM products p
JOIN categories cat        ON p.category_id = cat.category_id
LEFT JOIN categories parent_cat ON cat.parent_id = parent_cat.category_id
JOIN suppliers  s          ON p.supplier_id = s.supplier_id
LEFT JOIN (
    SELECT
        oi.product_id,
        SUM(oi.quantity)                                               AS units_sold,
        ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount/100)), 2) AS total_revenue,
        COUNT(DISTINCT oi.order_id)                                    AS order_count
    FROM order_items oi
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.status != 'Cancelled'
    GROUP BY oi.product_id
) sales ON p.product_id = sales.product_id;

-- Test it:
-- SELECT * FROM vw_product_performance ORDER BY total_revenue DESC;


-- ------------------------------------------------------------
-- View 3: vw_customer_lifetime_value
-- Customer CLV and purchase behaviour
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_customer_lifetime_value AS
SELECT
    c.customer_id,
    CONCAT(c.first_name, ' ', c.last_name)                 AS customer_name,
    c.email,
    c.city,
    c.state,
    r.region_name,
    c.date_joined,
    TIMESTAMPDIFF(MONTH, c.date_joined, CURDATE())          AS months_as_customer,
    c.loyalty_points,
    COALESCE(stats.total_orders, 0)                         AS total_orders,
    COALESCE(stats.total_spent, 0)                          AS lifetime_value,
    COALESCE(stats.avg_order_value, 0)                      AS avg_order_value,
    stats.first_order_date,
    stats.last_order_date,
    CASE
        WHEN COALESCE(stats.total_spent, 0) >= 3000 THEN 'Platinum'
        WHEN COALESCE(stats.total_spent, 0) >= 1500 THEN 'Gold'
        WHEN COALESCE(stats.total_spent, 0) >= 500  THEN 'Silver'
        ELSE 'Bronze'
    END AS customer_tier
FROM customers c
LEFT JOIN regions r ON c.region_id = r.region_id
LEFT JOIN (
    SELECT
        o.customer_id,
        COUNT(DISTINCT o.order_id)                          AS total_orders,
        ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount/100)), 2) AS total_spent,
        ROUND(AVG(order_val.order_total), 2)                AS avg_order_value,
        MIN(DATE(o.order_date))                             AS first_order_date,
        MAX(DATE(o.order_date))                             AS last_order_date
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN (
        SELECT order_id, SUM(unit_price * quantity * (1 - discount/100)) AS order_total
        FROM order_items GROUP BY order_id
    ) order_val ON o.order_id = order_val.order_id
    WHERE o.status != 'Cancelled'
    GROUP BY o.customer_id
) stats ON c.customer_id = stats.customer_id;

-- Test it:
-- SELECT * FROM vw_customer_lifetime_value WHERE customer_tier IN ('Platinum','Gold') ORDER BY lifetime_value DESC;


-- ------------------------------------------------------------
-- View 4: vw_monthly_dashboard
-- Executive dashboard — monthly KPIs
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_monthly_dashboard AS
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m')                                AS month,
    YEAR(o.order_date)                                                AS yr,
    MONTH(o.order_date)                                               AS mo,
    COUNT(DISTINCT o.order_id)                                        AS total_orders,
    COUNT(DISTINCT o.customer_id)                                     AS unique_customers,
    SUM(oi.quantity)                                                  AS units_sold,
    ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount/100)), 2) AS gross_revenue,
    ROUND(AVG(order_totals.order_revenue), 2)                         AS avg_order_value,
    COUNT(CASE WHEN o.status = 'Cancelled' THEN 1 END)                AS cancelled_orders
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN (
    SELECT order_id,
           SUM(unit_price * quantity * (1 - discount/100)) AS order_revenue
    FROM order_items GROUP BY order_id
) order_totals ON o.order_id = order_totals.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m'), yr, mo
ORDER BY yr, mo;

-- Test it:
-- SELECT * FROM vw_monthly_dashboard;

SELECT 'Views created successfully!' AS message;
