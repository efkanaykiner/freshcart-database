# FreshCart: an online grocery database (SQLite)

A small relational database and star-schema warehouse for **FreshCart**, a fictional online grocery shop with home delivery. Made for an *Introduction to Databases* course (Case A) and built with SQLite and DB Browser for SQLite.

The managers want to know who buys, what is sold, and when people order.

## What is inside

| File | Content |
|---|---|
| `schema.sql` | Four tables with PRIMARY KEY, FOREIGN KEY, NOT NULL, UNIQUE and CHECK constraints |
| `data/*.csv` | Sample data (35 customers, 35 products, 120 orders, 315 order lines). It was generated with an AI tool, so the names and e-mails are fake |
| `queries.sql` | Eight queries, Q1 to Q8 |
| `warehouse.sql` | Star schema, load, a check and two reports |
| `docs/` | ER diagram and star schema diagram |

## Operational design

![ER diagram](docs/er_diagram.png)

- `CUSTOMERS` 1 : 0..N `ORDERS`
- `ORDERS` 1 : 1..N `ORDER_LINES`
- `PRODUCTS` 1 : 0..N `ORDER_LINES`
- `ORDER_LINES` solves the many-to-many relationship between orders and products. Its primary key is `(order_id, product_id)`.

Assumptions: the price at order time is stored in `ORDER_LINES.unit_price`; a product appears once per order (use `quantity` for more); cancelled orders stay in the database but are not sales.

## Queries

| # | Idea |
|---|---|
| Q1 | `WHERE` + `ORDER BY`: products that cost more than $8 |
| Q2 | `LIKE`: products with the word Organic |
| Q3 | `JOIN` + `BETWEEN`: orders in March 2025 with the customer name |
| Q4 | `LEFT JOIN` + `GROUP BY`: order count per customer, including 0 |
| Q5 | Three-table `JOIN` + `SUM`: revenue per category (delivered orders) |
| Q6 | `HAVING`: customers with more than 5 orders |
| Q7 | `NOT IN` subquery: products that were never sold |
| Q8 | `UPDATE`: Bakery prices +10% |

## Star schema

![Star schema](docs/star_schema_diagram.png)

- `fact_sales`: one row is one product on one delivered order (`quantity`, `revenue`).
- `dim_date` and `dim_product` use surrogate keys (`date_key`, `product_key`). The real values (`full_date`, `product_id`) are kept in the dimensions.
- Check: total revenue from the operational tables and from `fact_sales` are both **3570.13**.
- Reports: A1 is a roll-up (revenue by quarter and category), A2 is a slice (only Q2).

## How to run

1. In DB Browser for SQLite, create a new database.
2. Run `schema.sql`.
3. Import the CSV files in this order: `CUSTOMERS`, `PRODUCTS`, `ORDERS`, `ORDER_LINES` (File > Import > Table from CSV file, first row as column names).
4. Check: `PRAGMA foreign_key_check;` should return no rows.
5. Run `queries.sql`. **Q8 changes data**, so run it only once on a fresh database.
6. Run `warehouse.sql`.

## Author

Recep Efkan Aykiner

## License

For learning purposes. The data is fictional.

