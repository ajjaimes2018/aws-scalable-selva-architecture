
-- SELVA AWS Cloud Architecture Portfolio
-- Project 03: Amazon RDS MySQL Database
-- Sample development inventory data

USE selva;

-- Create the products table
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    price DECIMAL(10,2),
    stock_quantity INT
);

-- Insert sample inventory records
INSERT INTO products
(product_name, category, price, stock_quantity)
VALUES
('SELVA Half Tights', 'Running', 85.00, 100),
('SELVA 5-Inch Shorts', 'Running', 75.00, 150),
('SELVA Performance Singlet', 'Running', 55.00, 80);

-- Retrieve all product records
SELECT * FROM products;

-- Observed test results:
-- Records inserted: 3
-- Duplicates: 0
-- Warnings: 0
-- INSERT execution time: 0.011 seconds
-- SELECT execution time: 0.001 seconds

-- Prices and inventory quantities are fictional.
-- No database credentials are stored in this file.
