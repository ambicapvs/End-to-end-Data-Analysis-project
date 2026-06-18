# 🍕 Pizza Sales Analysis (SQL + Power BI)

An end-to-end analytics project that cleans a raw pizza sales dataset in MySQL, answers a set of core business questions with SQL, and feeds the cleaned data into a Power BI dashboard for interactive reporting. The goal is to turn transactional order data into KPIs and trends that a restaurant manager or analytics team could use to drive decisions.

## Tech Stack
- **MySQL** for data cleaning, transformation, and analysis
- **Power BI** for the interactive dashboard layer, connected to the cleaned MySQL table
- Raw dataset: `pizza_sales` (one row per pizza line item, including order id, date, time, pizza name/category/size, quantity, and price)

## Project Workflow
1. Load raw CSV into MySQL.
2. Clean and type-cast the data with SQL (see below).
3. Validate KPIs and trends directly in SQL (queries in `pizza_sales_analysis.sql`).
4. Connect Power BI to the MySQL database and build the dashboard on top of the cleaned `pizza_sales` table.
5. Recreate the SQL aggregations as DAX measures/visuals so the dashboard stays interactive (filterable by date, category, size) rather than static.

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

## Power BI Dashboard
The cleaned `pizza_sales` table is connected to Power BI (via the MySQL connector) so the same KPIs and breakdowns from the SQL layer become interactive, filterable visuals instead of one-off query results. Suggested dashboard layout:

| Dashboard Element | Visual Type | Maps to SQL Query |
|---|---|---|
| Total Revenue, Avg Order Value, Total Pizzas Sold, Total Orders, Avg Pizzas/Order | KPI cards | Queries 1–5 |
| Orders by day of week | Bar chart | Query 6 (daily trend) |
| Orders by month | Line chart | Query 7 (monthly trend) |
| Revenue % by pizza category | Donut/pie chart | Query 8 |
| Revenue % by pizza size | Donut/pie chart | Query 9 |
| Pizzas sold by category | Bar chart | Query 10 |
| Top 5 best sellers | Horizontal bar chart | Query 11 |
| Bottom 5 worst sellers | Horizontal bar chart | Query 12 |
| Date / category / size slicers | Slicers | Filters applied across all visuals |

This setup lets a stakeholder slice the same revenue and order metrics by month, category, or size without re-running SQL — the dashboard becomes the day-to-day reporting tool, while the SQL scripts remain the source of truth for how each metric is defined.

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
4. In Power BI Desktop, use **Get Data → MySQL database**, point it at the same database/table, and load `pizza_sales`.
5. Build the visuals listed in the Power BI Dashboard section above, using DAX measures that mirror the SQL aggregations (e.g., `Total Revenue = SUM(pizza_sales[total_price])`).
6. Add slicers for date, pizza category, and pizza size so the dashboard can be filtered interactively.

## Possible Next Steps
- Add a query/visual to break down revenue by hour of day to optimize staffing during peak hours.
- Build a view or stored procedure for the top-line KPIs so Power BI always pulls pre-aggregated, refreshed data.
- Set up a scheduled refresh in Power BI Service so the dashboard updates automatically as new orders are added to MySQL.
- Layer in cost data (if available) to calculate profit margin by pizza, not just revenue.
