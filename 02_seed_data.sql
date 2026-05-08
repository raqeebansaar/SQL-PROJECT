-- ============================================================
-- PROJECT 2: Retail Store Analytics
-- File: 02_seed_data.sql
-- Description: Populate all tables with realistic sample data
-- ============================================================

USE retail_db;

-- ------------------------------------------------------------
-- Regions
-- ------------------------------------------------------------
INSERT INTO regions (region_name, country) VALUES
('Northeast', 'USA'),
('Southeast', 'USA'),
('Midwest',   'USA'),
('Southwest',  'USA'),
('West',       'USA');

-- ------------------------------------------------------------
-- Employees (manager_id NULL for top-level managers)
-- ------------------------------------------------------------
INSERT INTO employees (first_name, last_name, email, phone, hire_date, job_title, salary, manager_id, region_id) VALUES
('Diana',   'Prince',   'diana.prince@retail.com',   '555-0101', '2018-03-15', 'VP of Sales',        95000.00, NULL, 1),
('Bruce',   'Wayne',    'bruce.wayne@retail.com',    '555-0102', '2019-06-01', 'Sales Manager',      72000.00, 1,    2),
('Clark',   'Kent',     'clark.kent@retail.com',     '555-0103', '2019-08-20', 'Sales Manager',      70000.00, 1,    3),
('Natasha', 'Romanoff', 'natasha.r@retail.com',      '555-0104', '2020-01-10', 'Sales Associate',    48000.00, 2,    2),
('Tony',    'Stark',    'tony.stark@retail.com',     '555-0105', '2020-04-15', 'Sales Associate',    51000.00, 2,    2),
('Peter',   'Parker',   'peter.parker@retail.com',   '555-0106', '2021-07-01', 'Sales Associate',    44000.00, 3,    3),
('Wanda',   'Maximoff', 'wanda.m@retail.com',        '555-0107', '2021-09-15', 'Sales Associate',    46000.00, 3,    3),
('Steve',   'Rogers',   'steve.rogers@retail.com',   '555-0108', '2022-02-28', 'Junior Associate',   39000.00, 4,    2),
('Carol',   'Danvers',  'carol.danvers@retail.com',  '555-0109', '2022-05-10', 'Junior Associate',   40000.00, 6,    3),
('Thor',    'Odinson',  'thor.odinson@retail.com',   '555-0110', '2023-01-20', 'Junior Associate',   38000.00, 7,    3);

-- ------------------------------------------------------------
-- Categories (with subcategories)
-- ------------------------------------------------------------
INSERT INTO categories (category_name, description, parent_id) VALUES
('Electronics',     'Electronic devices and accessories',        NULL),
('Clothing',        'Apparel and fashion items',                  NULL),
('Home & Kitchen',  'Home appliances and kitchen tools',         NULL),
('Sports',          'Sports and outdoor equipment',              NULL),
('Books',           'Books and educational material',            NULL),
('Smartphones',     'Mobile phones and accessories',             1),
('Laptops',         'Notebooks and portable computers',          1),
('Mens Clothing',   'Clothing for men',                          2),
('Womens Clothing', 'Clothing for women',                        2),
('Kitchen Tools',   'Tools and gadgets for cooking',             3);

-- ------------------------------------------------------------
-- Suppliers
-- ------------------------------------------------------------
INSERT INTO suppliers (supplier_name, contact_name, email, phone, country) VALUES
('TechSource Inc.',      'Alan Turing',    'sales@techsource.com',    '800-111-2222', 'USA'),
('FashionHub Ltd.',      'Coco Chanel',    'orders@fashionhub.com',   '800-333-4444', 'France'),
('HomeGoods Co.',        'Martha Stewart', 'supply@homegoods.com',    '800-555-6666', 'USA'),
('ActiveLife Sports',    'Serena Williams','info@activelife.com',     '800-777-8888', 'USA'),
('GlobalBooks Dist.',    'Mark Twain',     'orders@globalbooks.com',  '800-999-0000', 'UK');

-- ------------------------------------------------------------
-- Products
-- ------------------------------------------------------------
INSERT INTO products (product_name, description, category_id, supplier_id, unit_price, cost_price, stock_qty, reorder_level) VALUES
-- Electronics > Smartphones
('iPhone 15 Pro',          'Apple flagship smartphone',         6, 1,  999.99,  650.00, 150,  20),
('Samsung Galaxy S24',     'Android flagship phone',            6, 1,  849.99,  530.00, 200,  25),
('Google Pixel 8',         'Pure Android experience',           6, 1,  699.99,  420.00,  80,  15),
-- Electronics > Laptops
('MacBook Pro 14"',        'Apple M3 laptop',                   7, 1, 1999.99, 1300.00,  60,  10),
('Dell XPS 15',            'Premium Windows laptop',            7, 1, 1499.99,  950.00,  75,  10),
('Lenovo ThinkPad X1',     'Business ultrabook',                7, 1, 1299.99,  820.00,  90,  10),
-- Clothing > Mens
('Classic Denim Jacket',   'Men\'s denim jacket',               8, 2,   89.99,   35.00, 300,  50),
('Slim Fit Chinos',        'Men\'s casual trousers',            8, 2,   59.99,   22.00, 400,  60),
('Polo Shirt Pack (3)',    'Pack of 3 polo shirts',             8, 2,   49.99,   18.00, 500,  80),
-- Clothing > Womens
('Floral Maxi Dress',      'Summer dress',                      9, 2,   79.99,   28.00, 350,  50),
('Yoga Pants',             'High-waist yoga pants',             9, 2,   54.99,   20.00, 600,  80),
('Cashmere Sweater',       'Premium wool sweater',              9, 2,  129.99,   55.00, 180,  30),
-- Home & Kitchen
('Instant Pot 7-in-1',    'Multi-use pressure cooker',        10, 3,   99.99,   52.00, 200,  30),
('KitchenAid Mixer',       'Stand mixer 5Qt',                  10, 3,  349.99,  190.00,  80,  10),
('Air Fryer XL',           '5.8 Qt digital air fryer',        10, 3,   89.99,   42.00, 220,  25),
-- Sports
('Yoga Mat Premium',       'Non-slip 6mm yoga mat',            4, 4,   39.99,   14.00, 500,  80),
('Resistance Band Set',    'Set of 5 bands',                   4, 4,   24.99,    9.00, 800, 100),
('Running Shoes Pro',      'Cushioned running shoes',          4, 4,  119.99,   55.00, 250,  40),
-- Books
('SQL in 30 Days',         'Beginner SQL textbook',            5, 5,   29.99,   12.00, 300,  50),
('Data Science Handbook',  'Comprehensive DS guide',           5, 5,   49.99,   20.00, 200,  40),
('Python for Analysts',    'Data analysis with Python',        5, 5,   39.99,   16.00, 250,  40);

-- ------------------------------------------------------------
-- Customers
-- ------------------------------------------------------------
INSERT INTO customers (first_name, last_name, email, phone, city, state, zip_code, date_joined, loyalty_points, region_id) VALUES
('Alice',   'Walker',    'alice.w@email.com',     '212-555-0001', 'New York',    'NY', '10001', '2020-01-15', 4500, 1),
('Bob',     'Smith',     'bob.s@email.com',       '617-555-0002', 'Boston',      'MA', '02101', '2020-03-22', 1200, 1),
('Carol',   'Johnson',   'carol.j@email.com',     '404-555-0003', 'Atlanta',     'GA', '30301', '2020-05-10', 8900, 2),
('David',   'Brown',     'david.b@email.com',     '312-555-0004', 'Chicago',     'IL', '60601', '2020-07-08', 3100, 3),
('Emma',    'Davis',     'emma.d@email.com',      '214-555-0005', 'Dallas',      'TX', '75201', '2020-09-14', 6700, 4),
('Frank',   'Wilson',    'frank.w@email.com',     '310-555-0006', 'Los Angeles', 'CA', '90001', '2021-01-05', 2300, 5),
('Grace',   'Moore',     'grace.m@email.com',     '206-555-0007', 'Seattle',     'WA', '98101', '2021-02-18', 5500, 5),
('Henry',   'Taylor',    'henry.t@email.com',     '305-555-0008', 'Miami',       'FL', '33101', '2021-04-25', 900,  2),
('Iris',    'Anderson',  'iris.a@email.com',      '713-555-0009', 'Houston',     'TX', '77001', '2021-06-30', 7200, 4),
('Jack',    'Thomas',    'jack.t@email.com',      '602-555-0010', 'Phoenix',     'AZ', '85001', '2021-08-11', 1800, 4),
('Karen',   'Jackson',   'karen.j@email.com',     '215-555-0011', 'Philadelphia','PA', '19101', '2021-10-20', 4100, 1),
('Leo',     'White',     'leo.w@email.com',       '415-555-0012', 'San Francisco','CA','94101', '2022-01-07', 3600, 5),
('Mia',     'Harris',    'mia.h@email.com',       '503-555-0013', 'Portland',    'OR', '97201', '2022-03-15', 2700, 5),
('Nate',    'Martin',    'nate.m@email.com',      '615-555-0014', 'Nashville',   'TN', '37201', '2022-05-22', 1100, 2),
('Olivia',  'Garcia',    'olivia.g@email.com',    '702-555-0015', 'Las Vegas',   'NV', '89101', '2022-07-30', 5800, 4),
('Paul',    'Martinez',  'paul.m@email.com',      '303-555-0016', 'Denver',      'CO', '80201', '2022-09-05', 2200, 4),
('Quinn',   'Robinson',  'quinn.r@email.com',     '901-555-0017', 'Memphis',     'TN', '38101', '2022-11-12', 800,  2),
('Rachel',  'Clark',     'rachel.c@email.com',    '612-555-0018', 'Minneapolis', 'MN', '55401', '2023-01-19', 3900, 3),
('Sam',     'Rodriguez', 'sam.r@email.com',       '816-555-0019', 'Kansas City', 'MO', '64101', '2023-03-28', 1500, 3),
('Tina',    'Lewis',     'tina.l@email.com',      '513-555-0020', 'Cincinnati',  'OH', '45201', '2023-06-01', 600,  3);

-- ------------------------------------------------------------
-- Orders
-- ------------------------------------------------------------
INSERT INTO orders (customer_id, employee_id, order_date, ship_date, status, shipping_fee, discount_pct) VALUES
(1,  4,  '2023-01-05 10:30:00', '2023-01-07', 'Delivered',   5.99, 0.00),
(2,  5,  '2023-01-12 14:15:00', '2023-01-14', 'Delivered',   0.00, 5.00),
(3,  6,  '2023-01-20 09:00:00', '2023-01-22', 'Delivered',   5.99, 0.00),
(4,  7,  '2023-02-03 11:45:00', '2023-02-05', 'Delivered',   0.00, 0.00),
(5,  4,  '2023-02-14 16:00:00', '2023-02-16', 'Delivered',   5.99,10.00),
(6,  5,  '2023-03-01 08:30:00', '2023-03-03', 'Delivered',   0.00, 0.00),
(7,  8,  '2023-03-15 13:00:00', '2023-03-17', 'Delivered',   5.99, 0.00),
(8,  9,  '2023-04-02 10:00:00', '2023-04-04', 'Delivered',   0.00, 5.00),
(9,  10, '2023-04-18 15:30:00', '2023-04-20', 'Delivered',   5.99, 0.00),
(10, 4,  '2023-05-06 09:15:00', '2023-05-08', 'Delivered',   0.00, 0.00),
(1,  5,  '2023-05-22 14:00:00', '2023-05-24', 'Delivered',   5.99,10.00),
(11, 6,  '2023-06-08 11:30:00', '2023-06-10', 'Delivered',   0.00, 0.00),
(12, 7,  '2023-06-25 16:45:00', '2023-06-27', 'Delivered',   5.99, 0.00),
(3,  4,  '2023-07-11 08:00:00', '2023-07-13', 'Delivered',   0.00, 5.00),
(13, 5,  '2023-07-28 10:30:00', '2023-07-30', 'Delivered',   5.99, 0.00),
(14, 8,  '2023-08-14 13:15:00', '2023-08-16', 'Delivered',   0.00, 0.00),
(5,  9,  '2023-08-30 09:00:00', '2023-09-01', 'Delivered',   5.99,15.00),
(15, 10, '2023-09-16 15:00:00', '2023-09-18', 'Delivered',   0.00, 0.00),
(16, 4,  '2023-10-03 11:00:00', '2023-10-05', 'Delivered',   5.99, 0.00),
(7,  5,  '2023-10-20 14:30:00', '2023-10-22', 'Delivered',   0.00, 5.00),
(17, 6,  '2023-11-06 08:45:00', '2023-11-08', 'Delivered',   5.99, 0.00),
(18, 7,  '2023-11-23 10:00:00', '2023-11-25', 'Delivered',   0.00, 0.00),
(1,  4,  '2023-12-10 16:30:00', '2023-12-12', 'Delivered',   5.99,20.00),
(2,  5,  '2023-12-26 09:30:00', '2023-12-28', 'Delivered',   0.00, 0.00),
(19, 8,  '2024-01-08 13:00:00', '2024-01-10', 'Delivered',   5.99, 0.00),
(20, 9,  '2024-01-25 15:45:00', '2024-01-27', 'Delivered',   0.00, 5.00),
(3,  10, '2024-02-11 08:30:00', '2024-02-13', 'Delivered',   5.99, 0.00),
(4,  4,  '2024-02-28 11:15:00', '2024-03-01', 'Delivered',   0.00, 0.00),
(9,  5,  '2024-03-16 14:00:00', '2024-03-18', 'Shipped',     5.99, 0.00),
(10, 6,  '2024-04-02 10:30:00', NULL,          'Processing',  0.00, 5.00),
(11, 7,  '2024-04-15 09:00:00', NULL,          'Pending',     5.99, 0.00),
(12, 4,  '2024-04-20 16:00:00', NULL,          'Cancelled',   0.00, 0.00);

-- ------------------------------------------------------------
-- Order Items
-- ------------------------------------------------------------
INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount) VALUES
-- Order 1
(1,  1,  1, 999.99,  0.00),
(1,  19, 1,  29.99,  0.00),
-- Order 2
(2,  4,  1,1999.99,  5.00),
-- Order 3
(3,  7,  2,  89.99,  0.00),
(3,  9,  1,  49.99,  0.00),
-- Order 4
(4,  5,  1,1499.99,  0.00),
(4,  20, 1,  49.99,  0.00),
-- Order 5
(5,  2,  1, 849.99, 10.00),
(5,  17, 2,  24.99,  0.00),
-- Order 6
(6,  13, 1,  99.99,  0.00),
(6,  15, 1,  89.99,  0.00),
(6,  16, 1,  39.99,  0.00),
-- Order 7
(7,  10, 2,  79.99,  0.00),
(7,  11, 1,  54.99,  0.00),
-- Order 8
(8,  18, 1, 119.99,  5.00),
(8,  17, 1,  24.99,  0.00),
-- Order 9
(9,  3,  1, 699.99,  0.00),
(9,  21, 1,  39.99,  0.00),
-- Order 10
(10, 6,  1,1299.99,  0.00),
-- Order 11
(11, 1,  1, 999.99, 10.00),
(11, 20, 2,  49.99,  0.00),
-- Order 12
(12, 14, 1, 349.99,  0.00),
(12, 13, 1,  99.99,  0.00),
-- Order 13
(13, 12, 1, 129.99,  0.00),
(13, 10, 1,  79.99,  0.00),
-- Order 14
(14, 2,  1, 849.99,  5.00),
(14, 19, 2,  29.99,  0.00),
-- Order 15
(15, 8,  2,  59.99,  0.00),
(15, 9,  1,  49.99,  0.00),
-- Order 16
(16, 5,  1,1499.99,  0.00),
-- Order 17
(17, 18, 2, 119.99, 15.00),
(17, 16, 2,  39.99,  0.00),
-- Order 18
(18, 1,  1, 999.99,  0.00),
(18, 3,  1, 699.99,  0.00),
-- Order 19
(19, 4,  1,1999.99,  0.00),
(19, 21, 1,  39.99,  0.00),
-- Order 20
(20, 11, 2,  54.99,  5.00),
(20, 17, 3,  24.99,  0.00),
-- Order 21
(21, 6,  1,1299.99,  0.00),
-- Order 22
(22, 13, 2,  99.99,  0.00),
(22, 15, 1,  89.99,  0.00),
-- Order 23
(23, 2,  1, 849.99, 20.00),
(23, 20, 1,  49.99,  0.00),
-- Order 24
(24, 7,  3,  89.99,  0.00),
(24, 8,  2,  59.99,  0.00),
-- Order 25
(25, 5,  1,1499.99,  0.00),
(25, 19, 1,  29.99,  0.00),
-- Order 26
(26, 18, 1, 119.99,  5.00),
(26, 16, 2,  39.99,  0.00),
-- Order 27
(27, 1,  2, 999.99,  0.00),
-- Order 28
(28, 4,  1,1999.99,  0.00),
(28, 21, 2,  39.99,  0.00),
-- Order 29
(29, 3,  1, 699.99,  0.00),
-- Order 30
(30, 9,  2,  49.99,  0.00),
(30, 17, 1,  24.99,  0.00),
-- Order 31
(31, 14, 1, 349.99,  0.00),
-- Order 32 (Cancelled)
(32, 2,  1, 849.99,  0.00);

SELECT 'Seed data inserted successfully!' AS message;
