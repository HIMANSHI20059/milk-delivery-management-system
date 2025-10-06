-- Milk Delivery Management System Database Schema
-- n8n Workflow Automation Project

-- Create database
CREATE DATABASE milk_delivery_system;
\c milk_delivery_system;

-- Customers table
CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    address TEXT,
    payment_preference VARCHAR(50) DEFAULT 'cash', -- cash, upi, credit
    order_frequency VARCHAR(50) DEFAULT 'daily', -- daily, alternate, weekly
    preferred_delivery_time TIME,
    vip_customer BOOLEAN DEFAULT FALSE,
    total_credit DECIMAL(10,2) DEFAULT 0,
    total_debt DECIMAL(10,2) DEFAULT 0,
    loyalty_points INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Suppliers table
CREATE TABLE suppliers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    phone VARCHAR(15),
    address TEXT,
    milk_rate DECIMAL(8,2), -- Rate per liter
    quality_rating DECIMAL(3,2) DEFAULT 5.00, -- 1.00 to 5.00
    payment_terms VARCHAR(255),
    contact_person VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Milk Inventory/Batches table
CREATE TABLE milk_inventory (
    id SERIAL PRIMARY KEY,
    supplier_id INTEGER REFERENCES suppliers(id),
    batch_number VARCHAR(50) UNIQUE,
    quantity_liters DECIMAL(8,2) NOT NULL,
    quality_rating DECIMAL(3,2) DEFAULT 5.00,
    purchase_price DECIMAL(8,2),
    purchase_date DATE DEFAULT CURRENT_DATE,
    expiry_date DATE,
    status VARCHAR(20) DEFAULT 'available', -- available, used, expired
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Transactions table
CREATE TABLE transactions (
    id SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(id),
    inventory_id INTEGER REFERENCES milk_inventory(id),
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    quantity_liters DECIMAL(8,2) NOT NULL,
    price_per_liter DECIMAL(8,2) NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL, -- cash, credit, upi, card
    payment_status VARCHAR(20) DEFAULT 'pending', -- pending, paid, overdue
    due_date DATE,
    invoice_number VARCHAR(50) UNIQUE,
    delivery_status VARCHAR(20) DEFAULT 'pending', -- pending, delivered, cancelled
    delivery_address TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Payment records table
CREATE TABLE payment_records (
    id SERIAL PRIMARY KEY,
    transaction_id INTEGER REFERENCES transactions(id),
    customer_id INTEGER REFERENCES customers(id),
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    reference_number VARCHAR(255), -- UPI ID, transaction ID, etc.
    status VARCHAR(20) DEFAULT 'completed',
    notes TEXT
);

-- Expenses table
CREATE TABLE expenses (
    id SERIAL PRIMARY KEY,
    category VARCHAR(100) NOT NULL, -- fuel, packaging, labor, maintenance
    amount DECIMAL(10,2) NOT NULL,
    description TEXT,
    expense_date DATE DEFAULT CURRENT_DATE,
    payment_method VARCHAR(50),
    supplier_id INTEGER REFERENCES suppliers(id), -- if paid to supplier
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Delivery routes table
CREATE TABLE delivery_routes (
    id SERIAL PRIMARY KEY,
    route_name VARCHAR(100),
    customer_ids INTEGER[], -- Array of customer IDs in route order
    estimated_duration INTERVAL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Quality feedback table
CREATE TABLE quality_feedback (
    id SERIAL PRIMARY KEY,
    transaction_id INTEGER REFERENCES transactions(id),
    customer_id INTEGER REFERENCES customers(id),
    rating INTEGER CHECK (rating >= 1 AND rating <= 5),
    feedback TEXT,
    feedback_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for performance
CREATE INDEX idx_customers_phone ON customers(phone);
CREATE INDEX idx_transactions_customer_id ON transactions(customer_id);
CREATE INDEX idx_transactions_date ON transactions(transaction_date);
CREATE INDEX idx_transactions_payment_status ON transactions(payment_status);
CREATE INDEX idx_inventory_batch ON milk_inventory(batch_number);
CREATE INDEX idx_payments_transaction ON payment_records(transaction_id);

-- Triggers for updated_at columns
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_customers_updated_at BEFORE UPDATE ON customers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_suppliers_updated_at BEFORE UPDATE ON suppliers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_transactions_updated_at BEFORE UPDATE ON transactions FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_delivery_routes_updated_at BEFORE UPDATE ON delivery_routes FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Sample data for testing
INSERT INTO customers (name, phone, address, payment_preference) VALUES
('Rajesh Sharma', '+919876543210', '123 MG Road, Bangalore', 'cash'),
('Priya Patel', '+919876543211', '456 Brigade Road, Bangalore', 'upi'),
('Amit Kumar', '+919876543212', '789 Commercial Street, Bangalore', 'credit');

INSERT INTO suppliers (name, phone, milk_rate, quality_rating) VALUES
('Krishna Dairy', '+918765432100', 45.50, 4.8),
('Amul Cooperative', '+918765432101', 42.00, 4.9);

INSERT INTO milk_inventory (supplier_id, batch_number, quantity_liters, purchase_price) VALUES
(1, 'KRISHNA_20241201', 100.00, 4450.00),
(2, 'AMUL_20241201', 150.00, 6300.00);
