# Inventory Tracking Database Management System

## Assignment Question

**Question 1: Build a Complete Database Management System**

### Objective:
Design and implement a full-featured relational database using MySQL.

### Instructions:
- Choose a real-world use case (e.g., Library Management, Student Records, Clinic Booking System, Inventory Tracking, E-commerce Store, etc.).  
- Create a relational database schema that includes:  
  - Well-structured tables.  
  - Proper constraints (PRIMARY KEY, FOREIGN KEY, NOT NULL, UNIQUE).  
  - Relationships (One-to-One, One-to-Many, Many-to-Many, where applicable).  
- Use SQL to implement your design.  

### Deliverables:
A single `.sql` file containing:  
- CREATE DATABASE statement  
- CREATE TABLE statements  
- Relationship constraints  

---

## Chosen Use Case: **Inventory Tracking System**

This database manages inventory for a store. It tracks products, suppliers, categories, customers, orders, and stock transactions.

---

## SQL Implementation

```sql
-- Inventory Tracking Database

-- Create Database
CREATE DATABASE IF NOT EXISTS inventory_tracking_db;
USE inventory_tracking_db;

-- Table: Users (Admin/Staff)
CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('Admin', 'Staff') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table: Suppliers
CREATE TABLE Suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(100) NOT NULL,
    contact_person VARCHAR(100),
    phone VARCHAR(20),
    email VARCHAR(100) UNIQUE,
    address TEXT
);

-- Table: Categories
CREATE TABLE Categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

-- Table: Products
CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category_id INT NOT NULL,
    supplier_id INT,
    sku VARCHAR(50) UNIQUE,
    unit_price DECIMAL(10,2) NOT NULL,
    quantity_in_stock INT DEFAULT 0,
    reorder_level INT DEFAULT 5,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id) ON DELETE CASCADE,
    FOREIGN KEY (supplier_id) REFERENCES Suppliers(supplier_id) ON DELETE SET NULL
);

-- Table: Customers
CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    email VARCHAR(100) UNIQUE,
    address TEXT
);

-- Table: Orders
CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Pending','Completed','Cancelled') DEFAULT 'Pending',
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE
);

-- Table: OrderDetails (Many-to-Many relationship between Orders and Products)
CREATE TABLE OrderDetails (
    order_detail_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE
);

-- Table: InventoryTransactions (Tracking product in/out movements)
CREATE TABLE InventoryTransactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    transaction_type ENUM('IN','OUT') NOT NULL,
    quantity INT NOT NULL,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    user_id INT NOT NULL,
    remarks TEXT,
    FOREIGN KEY (product_id) REFERENCES Products(product_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- Insert sample data for testing
INSERT INTO Users (username, password_hash, role) VALUES
('admin', 'hashed_password1', 'Admin'),
('staff1', 'hashed_password2', 'Staff');

INSERT INTO Suppliers (supplier_name, contact_person, phone, email, address) VALUES
('Global Supplies Ltd.', 'John Doe', '+26876000001', 'supplier1@example.com', 'Mbabane, Eswatini'),
('Tech Distributors', 'Mary Smith', '+26876000002', 'supplier2@example.com', 'Manzini, Eswatini');

INSERT INTO Categories (category_name, description) VALUES
('Electronics', 'Electronic gadgets and accessories'),
('Furniture', 'Office and home furniture');

INSERT INTO Products (product_name, category_id, supplier_id, sku, unit_price, quantity_in_stock, reorder_level) VALUES
('Laptop Dell XPS 13', 1, 1, 'SKU12345', 18000.00, 10, 3),
('Office Chair', 2, 2, 'SKU67890', 2500.00, 15, 5);

INSERT INTO Customers (customer_name, phone, email, address) VALUES
('Ayanda Mbuyisa', '+26876416393', 'ayandambuyisa5@gmail.com', 'Lobamba, Eswatini'),
('Jane Doe', '+26879081803', 'janedoe@example.com', 'Manzini, Eswatini');

INSERT INTO Orders (customer_id, status) VALUES
(1, 'Completed'),
(2, 'Pending');

INSERT INTO OrderDetails (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 18000.00),
(1, 2, 2, 2500.00),
(2, 2, 1, 2500.00);

INSERT INTO InventoryTransactions (product_id, transaction_type, quantity, user_id, remarks) VALUES
(1, 'OUT', 1, 2, 'Sold to customer Ayanda'),
(2, 'OUT', 2, 2, 'Sold to customer Ayanda'),
(2, 'OUT', 1, 2, 'Reserved for Jane Doe');
```

---

## How to Use
1. Open MySQL Workbench or any MySQL client.  
2. Copy and paste the SQL code above, or run the included `.sql` file.  
3. The database will be created with sample data ready for testing.  

---
