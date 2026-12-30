CREATE DATABASE IF NOT EXISTS supply_chain;
USE supply_chain;

DROP TABLE IF EXISTS purchase_orders;
DROP TABLE IF EXISTS inventory;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS suppliers;

CREATE TABLE suppliers (
    supplier_id    INT PRIMARY KEY,
    name           VARCHAR(100) NOT NULL UNIQUE,
    country        VARCHAR(50),
    lead_time_days INT NOT NULL,
    CHECK (lead_time_days > 0)
);

CREATE TABLE products (
    product_id    INT PRIMARY KEY,
    name          VARCHAR(100) NOT NULL UNIQUE,
    category      VARCHAR(50),
    unit_cost     DECIMAL(10,2) NOT NULL,
    supplier_id   INT NOT NULL,
    reorder_level INT NOT NULL,
    CHECK (unit_cost > 0),
    CHECK (reorder_level >= 0),
    FOREIGN KEY (supplier_id) REFERENCES suppliers (supplier_id)
);

CREATE TABLE inventory (
    product_id       INT NOT NULL,
    warehouse        VARCHAR(50) NOT NULL,
    quantity_on_hand INT NOT NULL,
    PRIMARY KEY (product_id, warehouse),
    CHECK (quantity_on_hand >= 0),
    FOREIGN KEY (product_id) REFERENCES products (product_id)
);

CREATE TABLE purchase_orders (
    po_id         INT PRIMARY KEY,
    product_id    INT NOT NULL,
    supplier_id   INT NOT NULL,
    quantity      INT NOT NULL,
    order_date    DATE NOT NULL,
    expected_date DATE NOT NULL,
    received_date DATE NULL,            -- NULL = PO still open / in transit
    CHECK (quantity > 0),
    FOREIGN KEY (product_id)  REFERENCES products (product_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers (supplier_id)
);

CREATE INDEX idx_po_supplier ON purchase_orders (supplier_id);
CREATE INDEX idx_po_product  ON purchase_orders (product_id);

