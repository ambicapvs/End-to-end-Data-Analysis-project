# 🍕 Pizza Sales Analysis (SQL)

An end-to-end SQL project that cleans a raw pizza sales dataset and answers a set of core business questions about revenue, order behavior, and product performance. The goal is to turn transactional order data into KPIs and trends that a restaurant manager or analytics team could use to drive decisions.

## Tech Stack
- **MySQL** for data cleaning, transformation, and analysis
- Raw dataset: `pizza_sales` (one row per pizza line item, including order id, date, time, pizza name/category/size, quantity, and price)

## Data Cleaning & Preparation
Before any analysis, the raw table needed several fixes:

1. **Column name encoding issue** — the `pizza_id` column header contained a UTF-8 BOM artifact (`ï»¿pizza_id`) from the source CSV, which was renamed and cast to `INT`.
2. **Date formatting** — `order_date` was stored as text and converted using `STR_TO_DATE` before being cast to a proper `DATE` type.
3. **Time formatting** — `order_time` was similarly stored as text and converted to a `TIME` type.
4. **Safe update mode** — temporarily disabled (`SQL_SAFE_UPDATES = 0`) to allow the bulk `UPDATE` statements on the full table, then re-enabled afterward as good practice.

This ensures all downstream date/time functions (`DAYNAME`, `MONTHNAME`, `MONTH`) work correctly and that aggregations aren't silently breaking on string-typed numeric or date fields.

## Business Problems Addressed

Each query in this project maps to a specific business question:

| # | Business Question | Approach |
|---|---|---|
| 1 | What is the total revenue generated? | `SUM(total_price)` across all orders |
| 2 | What is the average value of an order? | Total revenue ÷ distinct order count |
| 3 | How many total pizzas have been sold? | `SUM(quantity)` |
| 4 | How many total orders have been placed? | `COUNT(DISTINCT order_id)` |
| 5 | On average, how many pizzas does a customer order? | Total pizzas sold ÷ total orders |
| 6 | Which days of the week drive the most orders? | Orders grouped by `DAYNAME(order_date)` |
| 7 | How do orders trend month to month? | Orders grouped by `MONTHNAME(order_date)`, ordered chronologically |
| 8 | Which pizza categories contribute most to revenue? | Category revenue as a % of total revenue (subquery) |
| 9 | Which pizza sizes contribute most to revenue? | Size revenue as a % of total revenue (subquery) |
| 10 | How many pizzas are sold per category? | Pizzas grouped and counted by category |
| 11 | What are the top 5 best-selling pizzas? | Pizza name grouped by quantity sold, descending, limited to 5 |
| 12 | What are the bottom 5 worst-selling pizzas? | Pizza name grouped by quantity sold, ascending, limited to 5 |

## Key KPIs Calculated
- **Total Revenue**
- **Average Order Value**
- **Total Pizzas Sold**
- **Total Orders Placed**
- **Average Pizzas per Order**

These five numbers form the top-line dashboard view: they answer "how big is the business" and "how do customers typically order" in a single glance.

## Insights This Analysis Enables
While the exact figures depend on running the queries against your copy of the dataset, this analysis is structured to surface insights such as:

- **Demand seasonality** — whether certain months consistently outperform others, which informs staffing and inventory planning.
- **Weekly demand patterns** — whether weekends or specific weekdays see disproportionately higher order volume, useful for scheduling and promotions.
- **Category performance** — which pizza categories (e.g., Classic, Supreme, Veggie, Chicken) are the primary revenue drivers versus underperformers.
- **Size preference** — whether customers gravitate toward Small, Medium, Large, or XL, which can guide pricing and ingredient purchasing.
- **Menu engineering** — identifying the best-selling pizzas to protect and promote, and the worst-selling pizzas that may be candidates for recipe changes, repricing, or removal from the menu.

## How to Use
1. Load the raw pizza sales CSV into a MySQL table named `pizza_sales`.
2. Run the cleaning script section first (column rename, date/time conversion).
3. Run each analysis query independently — they are self-contained and don't depend on temp tables or views.
4. Plug the results into a BI tool (Power BI, Tableau, Excel) for visualization, or read them directly from the SQL output.

## Possible Next Steps
- Add a query to break down revenue by hour of day to optimize staffing during peak hours.
- Build a view or stored procedure for the top-line KPIs so they can be refreshed automatically.
- Layer in cost data (if available) to calculate profit margin by pizza, not just revenue.
