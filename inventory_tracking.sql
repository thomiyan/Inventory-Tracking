-- inventory_tracking.sql
-- Complete Inventory Tracking Database (MySQL)

DROP DATABASE IF EXISTS inventory_tracking;
CREATE DATABASE inventory_tracking CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE inventory_tracking;

-- ===================================================================
-- Table: suppliers
-- Suppliers who provide products (Many-to-Many with products)
-- ===================================================================
CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(150) NOT NULL,
    contact_name VARCHAR(100),
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(30),
    address VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ===================================================================
-- Table: categories
-- Product categories (One-to-Many: category -> products)
-- ===================================================================
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ===================================================================
-- Table: products
-- Master product list
-- ===================================================================
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    sku VARCHAR(50) NOT NULL UNIQUE,
    product_name VARCHAR(200) NOT NULL,
    category_id INT,
    unit_price DECIMAL(12,2) NOT NULL CHECK (unit_price >= 0),
    reorder_level INT NOT NULL DEFAULT 0 CHECK (reorder_level >= 0),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_products_category FOREIGN KEY (category_id)
        REFERENCES categories(category_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ===================================================================
-- Table: product_details
-- Example of a One-to-One relationship with products (detailed specs)
-- product_details.product_id is PK and FK to products -> enforces 1:1
-- ===================================================================
CREATE TABLE product_details (
    product_id INT PRIMARY KEY,
    description TEXT,
    weight_kg DECIMAL(8,3) CHECK (weight_kg >= 0),
    dimensions VARCHAR(100),
    manufacturer VARCHAR(150),
    warranty_months INT DEFAULT 0 CHECK (warranty_months >= 0),
    CONSTRAINT fk_product_details_product FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ===================================================================
-- Table: warehouses
-- Locations where inventory is stored
-- ===================================================================
CREATE TABLE warehouses (
    warehouse_id INT AUTO_INCREMENT PRIMARY KEY,
    warehouse_name VARCHAR(150) NOT NULL,
    address VARCHAR(255),
    phone VARCHAR(30),
    manager_name VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (warehouse_name)
) ENGINE=InnoDB;

-- ===================================================================
-- Table: stock_levels
-- Tracks quantity of each product at each warehouse
-- Many-to-Many association (product <-> warehouse) with extra attributes
-- ===================================================================
CREATE TABLE stock_levels (
    stock_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    warehouse_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity >= 0),
    reserved INT NOT NULL DEFAULT 0 CHECK (reserved >= 0),
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_stock_product FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_stock_warehouse FOREIGN KEY (warehouse_id)
        REFERENCES warehouses(warehouse_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    UNIQUE KEY ux_stock_product_warehouse (product_id, warehouse_id)
) ENGINE=InnoDB;

-- ===================================================================
-- Table: product_suppliers
-- Many-to-Many: a product can have multiple suppliers and a supplier can provide many products
-- ===================================================================
CREATE TABLE product_suppliers (
    product_id INT NOT NULL,
    supplier_id INT NOT NULL,
    supplier_sku VARCHAR(100),
    lead_time_days INT DEFAULT 0 CHECK (lead_time_days >= 0),
    price DECIMAL(12,2) CHECK (price >= 0),
    PRIMARY KEY (product_id, supplier_id),
    CONSTRAINT fk_ps_product FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_ps_supplier FOREIGN KEY (supplier_id)
        REFERENCES suppliers(supplier_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ===================================================================
-- Table: purchase_orders (PO) - inbound stock
-- One purchase order can have many PO items (One-to-Many)
-- ===================================================================
CREATE TABLE purchase_orders (
    po_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    supplier_id INT NOT NULL,
    po_number VARCHAR(100) NOT NULL UNIQUE,
    order_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    expected_date DATE,
    status ENUM('PENDING','RECEIVED','PARTIALLY_RECEIVED','CANCELLED') DEFAULT 'PENDING',
    created_by VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_po_supplier FOREIGN KEY (supplier_id)
        REFERENCES suppliers(supplier_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE purchase_order_items (
    po_item_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    po_id BIGINT NOT NULL,
    product_id INT NOT NULL,
    quantity_ordered INT NOT NULL CHECK (quantity_ordered > 0),
    quantity_received INT DEFAULT 0 CHECK (quantity_received >= 0),
    unit_cost DECIMAL(12,2) NOT NULL CHECK (unit_cost >= 0),
    CONSTRAINT fk_poi_po FOREIGN KEY (po_id)
        REFERENCES purchase_orders(po_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_poi_product FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ===================================================================
-- Table: sales_orders (SO) - outbound stock / orders to customers
-- One sales order can have many sales order items
-- ===================================================================
CREATE TABLE customers (
    customer_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(200) NOT NULL,
    email VARCHAR(150),
    phone VARCHAR(30),
    address VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE sales_orders (
    so_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    customer_id BIGINT,
    so_number VARCHAR(100) NOT NULL UNIQUE,
    order_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    required_date DATE,
    status ENUM('NEW','PROCESSING','SHIPPED','COMPLETED','CANCELLED') DEFAULT 'NEW',
    created_by VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_so_customer FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE sales_order_items (
    so_item_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    so_id BIGINT NOT NULL,
    product_id INT NOT NULL,
    warehouse_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(12,2) NOT NULL CHECK (unit_price >= 0),
    CONSTRAINT fk_soi_so FOREIGN KEY (so_id)
        REFERENCES sales_orders(so_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_soi_product FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,
    CONSTRAINT fk_soi_warehouse FOREIGN KEY (warehouse_id)
        REFERENCES warehouses(warehouse_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ===================================================================
-- Table: inventory_movements
-- Records each movement of inventory (good practice for audit/history)
-- movement_type: 'IN' (received), 'OUT' (sold/ship), 'TRANSFER', 'ADJUSTMENT'
-- ===================================================================
CREATE TABLE inventory_movements (
    movement_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    from_warehouse_id INT,
    to_warehouse_id INT,
    quantity INT NOT NULL CHECK (quantity <> 0),
    movement_type ENUM('IN','OUT','TRANSFER','ADJUSTMENT') NOT NULL,
    reference VARCHAR(255), -- e.g., PO number, SO number, adjustment reason
    performed_by VARCHAR(100),
    performed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_im_product FOREIGN KEY (product_id)
        REFERENCES products(product_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_im_from_warehouse FOREIGN KEY (from_warehouse_id)
        REFERENCES warehouses(warehouse_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,
    CONSTRAINT fk_im_to_warehouse FOREIGN KEY (to_warehouse_id)
        REFERENCES warehouses(warehouse_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;