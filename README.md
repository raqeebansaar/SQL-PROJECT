# 🛒 Project 2: Retail Store Analytics

**Difficulty:** ⭐⭐ Intermediate  
**Database:** `retail_db`  
**Compatible:** MySQL 8.0+ / PostgreSQL 14+

---

## 📋 Overview

A real-world retail database covering customers, products, orders, employees, and suppliers. You'll practice multi-table JOINs, aggregate reporting, subqueries, date functions, views, and stored procedures.

---

## 🗂️ Files

| File | Description |
|------|-------------|
| `01_schema.sql` | Creates all 8 tables with constraints & indexes |
| `02_seed_data.sql` | Inserts 20 customers, 21 products, 32 orders, 50+ order items |
| `03_queries.sql` | 20+ analytical queries (JOINs, GROUP BY, subqueries, dates) |
| `04_views.sql` | 4 reusable views for dashboards and reporting |
| `05_stored_procedures.sql` | 4 stored procedures for business operations |

---

## 🗄️ Database Schema

```
regions ←── customers ←── orders ←── order_items ──→ products ──→ categories
                              │                                        │
                           employees                               suppliers
                           (self-ref mgr)
```

### Tables at a glance
- **regions** — 5 US regions
- **employees** — 10 staff with manager hierarchy
- **customers** — 20 customers across all regions
- **categories** — product taxonomy with parent/child
- **suppliers** — 5 suppliers
- **products** — 21 products with pricing & stock
- **orders** — 32 orders (2023–2024), various statuses
- **order_items** — line items linking orders to products

---

## 🚀 Quick Start

```bash
# Step 1: Create schema
mysql -u root -p < 01_schema.sql

# Step 2: Load data
mysql -u root -p retail_db < 02_seed_data.sql

# Step 3: Run queries
mysql -u root -p retail_db < 03_queries.sql

# Step 4: Create views
mysql -u root -p retail_db < 04_views.sql

# Step 5: Create stored procedures
mysql -u root -p retail_db < 05_stored_procedures.sql
```

---

## 🔍 Key Queries Covered

### Section A — JOINs
- Multi-table joins across 4–5 tables
- LEFT JOIN for optional relationships (e.g., unassigned orders)
- Self-join for employee–manager hierarchy

### Section B — Aggregations
- Revenue per order, product, category, region
- Monthly & quarterly sales summaries
- TOP N products by units sold and revenue

### Section C — Subqueries
- Customers with multiple orders
- Products never ordered
- Customers above average spend
- Low-stock alert with supplier info

### Section D — Date Functions
- Orders in last 90 days
- Average shipping time per employee
- Customer anniversary queries
- Quarterly revenue pivot

### Section E — Employee Performance
- Sales leaderboard by employee
- Manager vs team contribution analysis

---

## 📊 Views Reference

| View | Purpose |
|------|---------|
| `vw_order_summary` | Full order details with calculated totals |
| `vw_product_performance` | Product sales metrics + margin |
| `vw_customer_lifetime_value` | CLV, tier classification (Bronze/Silver/Gold/Platinum) |
| `vw_monthly_dashboard` | Monthly KPIs for executive reporting |

---

## ⚙️ Stored Procedures Reference

| Procedure | Parameters | Description |
|-----------|-----------|-------------|
| `sp_get_customer_report` | `customer_id` | Full customer profile + order history |
| `sp_sales_by_date_range` | `start_date`, `end_date` | Sales report for a date range |
| `sp_restock_alert` | `supplier_id` (NULL = all) | Products at or below reorder level |
| `sp_place_order` | `customer_id`, `employee_id`, `product_id`, `quantity` | Creates order, updates stock |

---

## 💡 Practice Challenges

Try these on your own after running the project files:

1. Find the most popular product in each category
2. Calculate month-over-month revenue growth
3. Identify customers who haven't ordered in 6+ months (churn risk)
4. Rank employees by total sales within their region
5. Create a stored procedure to apply a loyalty discount for Platinum customers

---

*Next: [Project 3 — Advanced SQL](../project3-advanced/) — Window functions, CTEs, recursive queries*
