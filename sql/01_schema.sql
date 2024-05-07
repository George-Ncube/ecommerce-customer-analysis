-- =============================================================
-- 01_schema.sql
-- Creates the ecommerce database schema and loads CSV data.
-- Run this first before any analysis queries.
-- =============================================================

CREATE DATABASE IF NOT EXISTS ecommerce_db;
USE ecommerce_db;

-- ── Customers ──────────────────────────────────────────────
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS sessions;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;

CREATE TABLE customers (
    customer_id       VARCHAR(10)  PRIMARY KEY,
    first_name        VARCHAR(50)  NOT NULL,
    last_name         VARCHAR(50)  NOT NULL,
    email             VARCHAR(100) UNIQUE,
    country           VARCHAR(50),
    city              VARCHAR(50),
    segment           VARCHAR(20),
    registration_date DATE,
    age_group         VARCHAR(10)
);

-- ── Products ───────────────────────────────────────────────
CREATE TABLE products (
    product_id    VARCHAR(5)   PRIMARY KEY,
    product_name  VARCHAR(100) NOT NULL,
    category      VARCHAR(50),
    brand         VARCHAR(50),
    unit_price    DECIMAL(8,2),
    cost_price    DECIMAL(8,2)
);

-- ── Sessions ───────────────────────────────────────────────
CREATE TABLE sessions (
    session_id           VARCHAR(10) PRIMARY KEY,
    customer_id          VARCHAR(10),
    session_date         DATE,
    source               VARCHAR(20),
    device               VARCHAR(20),
    pages_viewed         INT,
    session_duration_sec INT,
    converted            TINYINT(1),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- ── Orders ─────────────────────────────────────────────────
CREATE TABLE orders (
    order_id       VARCHAR(10)  PRIMARY KEY,
    customer_id    VARCHAR(10),
    session_id     VARCHAR(10),
    order_date     DATE,
    status         VARCHAR(20),
    subtotal       DECIMAL(10,2),
    shipping_cost  DECIMAL(8,2),
    total_amount   DECIMAL(10,2),
    payment_method VARCHAR(30),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (session_id)  REFERENCES sessions(session_id)
);

-- ── Order Items ────────────────────────────────────────────
CREATE TABLE order_items (
    item_id    VARCHAR(10)  PRIMARY KEY,
    order_id   VARCHAR(10),
    product_id VARCHAR(5),
    quantity   INT,
    unit_price DECIMAL(8,2),
    discount   DECIMAL(4,2),
    line_total DECIMAL(10,2),
    FOREIGN KEY (order_id)   REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- ── Load CSV data (adjust paths to match your machine) ─────
-- NOTE: Run these LOAD commands from MySQL with LOCAL INFILE enabled.
-- Alternatively, use the Python loader: python scripts/load_data.py

/*
LOAD DATA LOCAL INFILE '/path/to/data/customers.csv'
INTO TABLE customers FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/path/to/data/products.csv'
INTO TABLE products FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/path/to/data/sessions.csv'
INTO TABLE sessions FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/path/to/data/orders.csv'
INTO TABLE orders FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE '/path/to/data/order_items.csv'
INTO TABLE order_items FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 ROWS;
*/
