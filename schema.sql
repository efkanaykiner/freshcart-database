PRAGMA foreign_keys = ON;

CREATE TABLE CUSTOMERS(
customer_id    INTEGER PRIMARY KEY,
first_name     TEXT NOT NULL,
last_name      TEXT NOT NULL,
email          TEXT NOT NULL UNIQUE,
delivery_zone  TEXT NOT NULL CHECK (delivery_zone IN ('Downtown','Riverside','Northgate','Eastwood','Hillcrest'))
);

CREATE TABLE PRODUCTS(
product_id      INTEGER PRIMARY KEY,
product_name    TEXT NOT NULL,
category        TEXT NOT NULL CHECK (category IN ('Fruit & Vegetables','Dairy & Eggs','Bakery','Meat & Seafood','Pantry')),
price           REAL NOT NULL CHECK (price > 0),
stock_quantity  INTEGER NOT NULL CHECK (stock_quantity >= 0)
);

CREATE TABLE ORDERS(
order_id        INTEGER PRIMARY KEY,
customer_id     INTEGER NOT NULL REFERENCES CUSTOMERS(customer_id),
order_date      TEXT NOT NULL,
status          TEXT NOT NULL CHECK (status IN ('Delivered','Cancelled')),
payment_method  TEXT NOT NULL CHECK (payment_method IN ('Credit Card','Debit Card','Digital Wallet','Cash on Delivery'))
);

CREATE TABLE ORDER_LINES(
order_id    INTEGER NOT NULL REFERENCES ORDERS(order_id),
product_id  INTEGER NOT NULL REFERENCES PRODUCTS(product_id),
quantity    INTEGER NOT NULL CHECK (quantity > 0),
unit_price  REAL    NOT NULL CHECK (unit_price > 0),
PRIMARY KEY (order_id, product_id)
);