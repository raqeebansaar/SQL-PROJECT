-- ============================================================
-- PROJECT 2: Retail Store Analytics
-- File: 05_stored_procedures.sql
-- Description: Stored procedures for common business operations
-- ============================================================

USE retail_db;

DELIMITER $$

-- ------------------------------------------------------------
-- Procedure 1: sp_get_customer_report
-- Get full profile + purchase history for a customer
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_get_customer_report$$
CREATE PROCEDURE sp_get_customer_report(IN p_customer_id INT)
BEGIN
    -- Customer info
    SELECT
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
        c.email,
        c.phone,
        c.city,
        c.state,
        c.date_joined,
        c.loyalty_points,
        r.region_name
    FROM customers c
    LEFT JOIN regions r ON c.region_id = r.region_id
    WHERE c.customer_id = p_customer_id;

    -- Order history
    SELECT
        o.order_id,
        o.order_date,
        o.status,
        ROUND(SUM(oi.unit_price * oi.quantity * (1 - oi.discount/100)), 2) AS order_total
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.customer_id = p_customer_id
    GROUP BY o.order_id, o.order_date, o.status
    ORDER BY o.order_date DESC;

    -- Summary stats
    SELECT
        COUNT(DISTINCT o.order_id)                                    AS total_orders,
        ROUND(SUM(oi.unit_price * oi.quantity * (1-oi.discount/100)),2) AS lifetime_value,
        ROUND(AVG(oi.unit_price * oi.quantity * (1-oi.discount/100)),2) AS avg_item_value,
        MAX(DATE(o.order_date))                                       AS last_order_date
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.customer_id = p_customer_id
      AND o.status != 'Cancelled';
END$$


-- ------------------------------------------------------------
-- Procedure 2: sp_sales_by_date_range
-- Flexible sales report filtered by date range
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_sales_by_date_range$$
CREATE PROCEDURE sp_sales_by_date_range(
    IN p_start_date DATE,
    IN p_end_date   DATE
)
BEGIN
    SELECT
        o.order_id,
        DATE(o.order_date)                                            AS order_date,
        CONCAT(c.first_name, ' ', c.last_name)                       AS customer_name,
        CONCAT(e.first_name, ' ', e.last_name)                       AS sales_rep,
        o.status,
        ROUND(SUM(oi.unit_price * oi.quantity * (1-oi.discount/100))
              * (1 - o.discount_pct/100) + o.shipping_fee, 2)        AS order_total
    FROM orders o
    JOIN customers   c  ON o.customer_id = c.customer_id
    LEFT JOIN employees e  ON o.employee_id = e.employee_id
    JOIN order_items oi ON o.order_id    = oi.order_id
    WHERE DATE(o.order_date) BETWEEN p_start_date AND p_end_date
    GROUP BY o.order_id, order_date, customer_name, sales_rep, o.status, o.discount_pct, o.shipping_fee
    ORDER BY order_date;

    -- Summary
    SELECT
        COUNT(DISTINCT o.order_id)                                     AS total_orders,
        COUNT(DISTINCT o.customer_id)                                  AS unique_customers,
        ROUND(SUM(oi.unit_price * oi.quantity * (1-oi.discount/100)), 2) AS gross_revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE DATE(o.order_date) BETWEEN p_start_date AND p_end_date
      AND o.status != 'Cancelled';
END$$


-- ------------------------------------------------------------
-- Procedure 3: sp_restock_alert
-- Show products needing restocking, optionally by supplier
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_restock_alert$$
CREATE PROCEDURE sp_restock_alert(IN p_supplier_id INT)
BEGIN
    SELECT
        p.product_id,
        p.product_name,
        cat.category_name,
        s.supplier_name,
        s.email                            AS supplier_email,
        p.stock_qty                        AS current_stock,
        p.reorder_level,
        p.reorder_level - p.stock_qty      AS units_to_order,
        p.cost_price,
        ROUND((p.reorder_level - p.stock_qty) * p.cost_price, 2) AS estimated_cost
    FROM products p
    JOIN categories cat ON p.category_id = cat.category_id
    JOIN suppliers  s   ON p.supplier_id = s.supplier_id
    WHERE p.stock_qty <= p.reorder_level
      AND p.is_active = TRUE
      AND (p_supplier_id IS NULL OR p.supplier_id = p_supplier_id)
    ORDER BY units_to_order DESC;
END$$


-- ------------------------------------------------------------
-- Procedure 4: sp_place_order
-- Simulates placing an order (inserts order + items, updates stock)
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS sp_place_order$$
CREATE PROCEDURE sp_place_order(
    IN  p_customer_id  INT,
    IN  p_employee_id  INT,
    IN  p_product_id   INT,
    IN  p_quantity     INT,
    OUT p_order_id     INT,
    OUT p_message      VARCHAR(200)
)
BEGIN
    DECLARE v_stock      INT;
    DECLARE v_unit_price DECIMAL(10,2);

    -- Check stock
    SELECT stock_qty, unit_price
    INTO   v_stock, v_unit_price
    FROM products
    WHERE product_id = p_product_id AND is_active = TRUE;

    IF v_stock IS NULL THEN
        SET p_message = 'ERROR: Product not found or inactive.';
        SET p_order_id = NULL;
    ELSEIF v_stock < p_quantity THEN
        SET p_message = CONCAT('ERROR: Insufficient stock. Available: ', v_stock);
        SET p_order_id = NULL;
    ELSE
        -- Create order
        INSERT INTO orders (customer_id, employee_id, order_date, status)
        VALUES (p_customer_id, p_employee_id, NOW(), 'Processing');

        SET p_order_id = LAST_INSERT_ID();

        -- Add order item
        INSERT INTO order_items (order_id, product_id, quantity, unit_price)
        VALUES (p_order_id, p_product_id, p_quantity, v_unit_price);

        -- Deduct stock
        UPDATE products
        SET stock_qty = stock_qty - p_quantity
        WHERE product_id = p_product_id;

        SET p_message = CONCAT('SUCCESS: Order #', p_order_id, ' created.');
    END IF;
END$$


DELIMITER ;

-- ============================================================
-- Usage Examples
-- ============================================================
-- CALL sp_get_customer_report(1);
-- CALL sp_sales_by_date_range('2023-01-01', '2023-12-31');
-- CALL sp_restock_alert(NULL);      -- all suppliers
-- CALL sp_restock_alert(1);         -- TechSource only
-- 
-- Place an order:
-- CALL sp_place_order(5, 4, 3, 2, @oid, @msg);
-- SELECT @oid AS order_id, @msg AS message;

SELECT 'Stored procedures created successfully!' AS message;
