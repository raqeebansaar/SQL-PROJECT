-- ============================================================
-- PROJECT 2: Retail Store Analytics
-- File: 01_schema.sql
-- Description: Create all tables for the retail database
-- Compatible: MySQL 8.0+ / PostgreSQL 14+
-- ============================================================

-- Create and use the database
CREATE DATABASE IF NOT EXISTS retail_db;
USE retail_db;

-- ------------------------------------------------------------
-- Drop tables if they exist (for clean re-runs)
-- ------------------------------------------------------------
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS suppliers;
DROP TABLE IF EXISTS regions;

-- ------------------------------------------------------------
-- Table: regions
-- ------------------------------------------------------------
CREATE TABLE regions (
    region_id   INT           PRIMARY KEY AUTO_INCREMENT,
    region_name VARCHAR(50)   NOT NULL,
    country     VARCHAR(50)   NOT NULL DEFAULT 'USA'
);

-- ------------------------------------------------------------
-- Table: employees
-- ------------------------------------------------------------
CREATE TABLE employees (
    employee_id   INT           PRIMARY KEY AUTO_INCREMENT,
    first_name    VARCHAR(50)   NOT NULL,
    last_name     VARCHAR(50)   NOT NULL,
    email         VARCHAR(100)  UNIQUE NOT NULL,
    phone         VARCHAR(20),
    hire_date     DATE          NOT NULL,
    job_title     VARCHAR(50)   NOT NULL,
    salary        DECIMAL(10,2) NOT NULL,
    manager_id    INT,          -- self-referencing FK
    region_id     INT,
    CONSTRAINT fk_emp_manager FOREIGN KEY (manager_id) REFERENCES employees(employee_id),
    CONSTRAINT fk_emp_region  FOREIGN KEY (region_id)  REFERENCES regions(region_id)
);

-- ------------------------------------------------------------
-- Table: customers
-- ------------------------------------------------------------
CREATE TABLE customers (
    customer_id    INT           PRIMARY KEY AUTO_INCREMENT,
    first_name     VARCHAR(50)   NOT NULL,
    last_name      VARCHAR(50)   NOT NULL,
    email          VARCHAR(100)  UNIQUE NOT NULL,
    phone          VARCHAR(20),
    address        VARCHAR(200),
    city           VARCHAR(50),
    state          VARCHAR(50),
    zip_code       VARCHAR(10),
    date_joined    DATE          NOT NULL,
    loyalty_points INT           NOT NULL DEFAULT 0,
    region_id      INT,
    CONSTRAINT fk_cust_region FOREIGN KEY (region_id) REFERENCES regions(region_id)
);

-- ------------------------------------------------------------
-- Table: categories
-- ------------------------------------------------------------
CREATE TABLE categories (
    category_id   INT          PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(50)  NOT NULL,
    description   TEXT,
    parent_id     INT,         -- for subcategories
    CONSTRAINT fk_cat_parent FOREIGN KEY (parent_id) REFERENCES categories(category_id)
);

-- ------------------------------------------------------------
-- Table: suppliers
-- ------------------------------------------------------------
CREATE TABLE suppliers (
    supplier_id   INT          PRIMARY KEY AUTO_INCREMENT,
    supplier_name VARCHAR(100) NOT NULL,
    contact_name  VARCHAR(100),
    email         VARCHAR(100),
    phone         VARCHAR(20),
    country       VARCHAR(50)  NOT NULL
);

-- ------------------------------------------------------------
-- Table: products
-- ------------------------------------------------------------
CREATE TABLE products (
    product_id    INT            PRIMARY KEY AUTO_INCREMENT,
    product_name  VARCHAR(100)   NOT NULL,
    description   TEXT,
    category_id   INT            NOT NULL,
    supplier_id   INT            NOT NULL,
    unit_price    DECIMAL(10,2)  NOT NULL,
    cost_price    DECIMAL(10,2)  NOT NULL,
    stock_qty     INT            NOT NULL DEFAULT 0,
    reorder_level INT            NOT NULL DEFAULT 10,
    is_active     BOOLEAN        NOT NULL DEFAULT TRUE,
    created_at    DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_prod_category FOREIGN KEY (category_id) REFERENCES categories(category_id),
    CONSTRAINT fk_prod_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
    CONSTRAINT chk_price CHECK (unit_price > 0),
    CONSTRAINT chk_cost  CHECK (cost_price > 0)
);

-- ------------------------------------------------------------
-- Table: orders
-- ------------------------------------------------------------
CREATE TABLE orders (
    order_id      INT            PRIMARY KEY AUTO_INCREMENT,
    customer_id   INT            NOT NULL,
    employee_id   INT,           -- sales rep
    order_date    DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ship_date     DATE,
    status        ENUM('Pending','Processing','Shipped','Delivered','Cancelled')
                                 NOT NULL DEFAULT 'Pending',
    shipping_fee  DECIMAL(8,2)   NOT NULL DEFAULT 0.00,
    discount_pct  DECIMAL(5,2)   NOT NULL DEFAULT 0.00,
    notes         TEXT,
    CONSTRAINT fk_ord_customer FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_ord_employee FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

-- ------------------------------------------------------------
-- Table: order_items
-- ------------------------------------------------------------
CREATE TABLE order_items (
    item_id     INT            PRIMARY KEY AUTO_INCREMENT,
    order_id    INT            NOT NULL,
    product_id  INT            NOT NULL,
    quantity    INT            NOT NULL,
    unit_price  DECIMAL(10,2)  NOT NULL,  -- price at time of purchase
    discount    DECIMAL(5,2)   NOT NULL DEFAULT 0.00,
    CONSTRAINT fk_oi_order   FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    CONSTRAINT fk_oi_product FOREIGN KEY (product_id) REFERENCES products(product_id),
    CONSTRAINT chk_qty CHECK (quantity > 0)
);

-- ------------------------------------------------------------
-- Indexes for performance
-- ------------------------------------------------------------
CREATE INDEX idx_orders_customer    ON orders(customer_id);
CREATE INDEX idx_orders_date        ON orders(order_date);
CREATE INDEX idx_orders_status      ON orders(status);
CREATE INDEX idx_order_items_order  ON order_items(order_id);
CREATE INDEX idx_order_items_prod   ON order_items(product_id);
CREATE INDEX idx_products_category  ON products(category_id);
CREATE INDEX idx_customers_region   ON customers(region_id);

SELECT 'Schema created successfully!' AS message;
