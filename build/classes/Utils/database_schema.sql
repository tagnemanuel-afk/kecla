-- Database Creation Script for Perishable Products Stock Management System
-- PostgreSQL

-- Drop tables if they exist (in reverse order of dependencies)
DROP TABLE IF EXISTS Report CASCADE;
DROP TABLE IF EXISTS Alert CASCADE;
DROP TABLE IF EXISTS Payment CASCADE;
DROP TABLE IF EXISTS Invoice CASCADE;
DROP TABLE IF EXISTS SalesOrderItem CASCADE;
DROP TABLE IF EXISTS SalesOrder CASCADE;
DROP TABLE IF EXISTS Customer CASCADE;
DROP TABLE IF EXISTS PurchaseOrderItem CASCADE;
DROP TABLE IF EXISTS PurchaseOrder CASCADE;
DROP TABLE IF EXISTS Supplier CASCADE;
DROP TABLE IF EXISTS StockAdjustment CASCADE;
DROP TABLE IF EXISTS StockMovement CASCADE;
DROP TABLE IF EXISTS StockDispatch CASCADE;
DROP TABLE IF EXISTS StockEntry CASCADE;
DROP TABLE IF EXISTS Stock CASCADE;
DROP TABLE IF EXISTS Location CASCADE;
DROP TABLE IF EXISTS Batch CASCADE;
DROP TABLE IF EXISTS Item CASCADE;
DROP TABLE IF EXISTS Category CASCADE;
DROP TABLE IF EXISTS Admin CASCADE;

-- Admin Table
CREATE TABLE Admin (
    adminID SERIAL PRIMARY KEY,
    userID VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    role VARCHAR(50) NOT NULL,
    createdDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    lastLogin TIMESTAMP,
    isActive BOOLEAN DEFAULT TRUE
);

-- Category Table
CREATE TABLE Category (
    categoryID SERIAL PRIMARY KEY,
    categoryName VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    isActive BOOLEAN DEFAULT TRUE,
    createdDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Item Table
CREATE TABLE Item (
    itemID SERIAL PRIMARY KEY,
    categoryID INTEGER NOT NULL,
    itemName VARCHAR(200) NOT NULL,
    description TEXT,
    barcode VARCHAR(100) UNIQUE,
    unitPrice DECIMAL(10,2) NOT NULL,
    unit VARCHAR(50) NOT NULL,
    reorderLevel INTEGER DEFAULT 0,
    isActive BOOLEAN DEFAULT TRUE,
    createdDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (categoryID) REFERENCES Category(categoryID) ON DELETE RESTRICT
);

-- Batch Table
CREATE TABLE Batch (
    batchID SERIAL PRIMARY KEY,
    itemID INTEGER NOT NULL,
    batchNumber VARCHAR(100) UNIQUE NOT NULL,
    manufacturingDate DATE NOT NULL,
    expirationDate DATE NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 0,
    purchasePrice DECIMAL(10,2) NOT NULL,
    storageConditions TEXT,
    createdDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT
);

-- Location Table
CREATE TABLE Location (
    locationID SERIAL PRIMARY KEY,
    locationName VARCHAR(100) UNIQUE NOT NULL,
    locationType VARCHAR(50) NOT NULL,
    address TEXT,
    contactPerson VARCHAR(100),
    phone VARCHAR(20),
    isActive BOOLEAN DEFAULT TRUE,
    createdDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Stock Table
CREATE TABLE Stock (
    stockID SERIAL PRIMARY KEY,
    itemID INTEGER NOT NULL,
    batchID INTEGER NOT NULL,
    locationID INTEGER NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 0,
    lastUpdated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50) DEFAULT 'Available',
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT,
    FOREIGN KEY (batchID) REFERENCES Batch(batchID) ON DELETE RESTRICT,
    FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT,
    UNIQUE(itemID, batchID, locationID)
);

-- Supplier Table
CREATE TABLE Supplier (
    supplierID SERIAL PRIMARY KEY,
    supplierName VARCHAR(200) UNIQUE NOT NULL,
    contactPerson VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20),
    address TEXT,
    leadTimeDays INTEGER DEFAULT 0,
    rating DECIMAL(3,2) DEFAULT 0.00,
    paymentTerms TEXT,
    isActive BOOLEAN DEFAULT TRUE,
    createdDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- StockEntry Table
CREATE TABLE StockEntry (
    entryID SERIAL PRIMARY KEY,
    supplierID INTEGER NOT NULL,
    itemID INTEGER NOT NULL,
    batchID INTEGER NOT NULL,
    locationID INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    unitPrice DECIMAL(10,2) NOT NULL,
    totalAmount DECIMAL(12,2) NOT NULL,
    entryDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    receivedBy VARCHAR(100) NOT NULL,
    status VARCHAR(50) DEFAULT 'Completed',
    notes TEXT,
    FOREIGN KEY (supplierID) REFERENCES Supplier(supplierID) ON DELETE RESTRICT,
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT,
    FOREIGN KEY (batchID) REFERENCES Batch(batchID) ON DELETE RESTRICT,
    FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT
);

-- StockDispatch Table
CREATE TABLE StockDispatch (
    dispatchID SERIAL PRIMARY KEY,
    itemID INTEGER NOT NULL,
    batchID INTEGER NOT NULL,
    locationID INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    dispatchDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dispatchedBy VARCHAR(100) NOT NULL,
    destination TEXT NOT NULL,
    status VARCHAR(50) DEFAULT 'Completed',
    notes TEXT,
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT,
    FOREIGN KEY (batchID) REFERENCES Batch(batchID) ON DELETE RESTRICT,
    FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT
);

-- StockMovement Table
CREATE TABLE StockMovement (
    movementID SERIAL PRIMARY KEY,
    itemID INTEGER NOT NULL,
    batchID INTEGER NOT NULL,
    fromLocationID INTEGER NOT NULL,
    toLocationID INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    movementDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    movedBy VARCHAR(100) NOT NULL,
    reason TEXT,
    status VARCHAR(50) DEFAULT 'Completed',
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT,
    FOREIGN KEY (batchID) REFERENCES Batch(batchID) ON DELETE RESTRICT,
    FOREIGN KEY (fromLocationID) REFERENCES Location(locationID) ON DELETE RESTRICT,
    FOREIGN KEY (toLocationID) REFERENCES Location(locationID) ON DELETE RESTRICT
);

-- StockAdjustment Table
CREATE TABLE StockAdjustment (
    adjustmentID SERIAL PRIMARY KEY,
    itemID INTEGER NOT NULL,
    batchID INTEGER NOT NULL,
    locationID INTEGER NOT NULL,
    quantityChange INTEGER NOT NULL,
    adjustmentType VARCHAR(50) NOT NULL,
    reason TEXT NOT NULL,
    adjustmentDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    adjustedBy VARCHAR(100) NOT NULL,
    status VARCHAR(50) DEFAULT 'Pending',
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT,
    FOREIGN KEY (batchID) REFERENCES Batch(batchID) ON DELETE RESTRICT,
    FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT
);

-- PurchaseOrder Table
CREATE TABLE PurchaseOrder (
    orderID SERIAL PRIMARY KEY,
    supplierID INTEGER NOT NULL,
    orderDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expectedDeliveryDate DATE,
    totalAmount DECIMAL(12,2) NOT NULL,
    status VARCHAR(50) DEFAULT 'Pending',
    createdBy VARCHAR(100) NOT NULL,
    notes TEXT,
    FOREIGN KEY (supplierID) REFERENCES Supplier(supplierID) ON DELETE RESTRICT
);

-- PurchaseOrderItem Table
CREATE TABLE PurchaseOrderItem (
    orderItemID SERIAL PRIMARY KEY,
    orderID INTEGER NOT NULL,
    itemID INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    unitPrice DECIMAL(10,2) NOT NULL,
    totalPrice DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (orderID) REFERENCES PurchaseOrder(orderID) ON DELETE CASCADE,
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT
);

-- Customer Table
CREATE TABLE Customer (
    customerID SERIAL PRIMARY KEY,
    customerName VARCHAR(200) UNIQUE NOT NULL,
    contactPerson VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20),
    address TEXT,
    customerType VARCHAR(50),
    creditLimit DECIMAL(12,2) DEFAULT 0.00,
    paymentTerms TEXT,
    isActive BOOLEAN DEFAULT TRUE,
    createdDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- SalesOrder Table
CREATE TABLE SalesOrder (
    salesOrderID SERIAL PRIMARY KEY,
    customerID INTEGER NOT NULL,
    orderDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    deliveryDate DATE,
    subtotal DECIMAL(12,2) NOT NULL,
    tax DECIMAL(10,2) DEFAULT 0.00,
    discount DECIMAL(10,2) DEFAULT 0.00,
    totalAmount DECIMAL(12,2) NOT NULL,
    status VARCHAR(50) DEFAULT 'Pending',
    createdBy VARCHAR(100) NOT NULL,
    notes TEXT,
    FOREIGN KEY (customerID) REFERENCES Customer(customerID) ON DELETE RESTRICT
);

-- SalesOrderItem Table
CREATE TABLE SalesOrderItem (
    salesOrderItemID SERIAL PRIMARY KEY,
    salesOrderID INTEGER NOT NULL,
    itemID INTEGER NOT NULL,
    batchID INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    unitPrice DECIMAL(10,2) NOT NULL,
    discount DECIMAL(10,2) DEFAULT 0.00,
    totalPrice DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (salesOrderID) REFERENCES SalesOrder(salesOrderID) ON DELETE CASCADE,
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT,
    FOREIGN KEY (batchID) REFERENCES Batch(batchID) ON DELETE RESTRICT
);

-- Invoice Table
CREATE TABLE Invoice (
    invoiceID SERIAL PRIMARY KEY,
    salesOrderID INTEGER NOT NULL,
    customerID INTEGER NOT NULL,
    invoiceDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    dueDate DATE NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    tax DECIMAL(10,2) DEFAULT 0.00,
    totalAmount DECIMAL(12,2) NOT NULL,
    amountPaid DECIMAL(12,2) DEFAULT 0.00,
    balance DECIMAL(12,2) NOT NULL,
    status VARCHAR(50) DEFAULT 'Unpaid',
    FOREIGN KEY (salesOrderID) REFERENCES SalesOrder(salesOrderID) ON DELETE RESTRICT,
    FOREIGN KEY (customerID) REFERENCES Customer(customerID) ON DELETE RESTRICT
);

-- Payment Table
CREATE TABLE Payment (
    paymentID SERIAL PRIMARY KEY,
    paymentType VARCHAR(50) NOT NULL,
    referenceID INTEGER NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    paymentDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    paymentMethod VARCHAR(50) NOT NULL,
    status VARCHAR(50) DEFAULT 'Completed',
    processedBy VARCHAR(100) NOT NULL,
    notes TEXT
);

-- Alert Table
CREATE TABLE Alert (
    alertID SERIAL PRIMARY KEY,
    alertType VARCHAR(50) NOT NULL,
    itemID INTEGER,
    message TEXT NOT NULL,
    createdDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    isRead BOOLEAN DEFAULT FALSE,
    severity VARCHAR(20) DEFAULT 'Medium',
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE CASCADE
);

-- Report Table
CREATE TABLE Report (
    reportID SERIAL PRIMARY KEY,
    reportType VARCHAR(100) NOT NULL,
    startDate DATE,
    endDate DATE,
    generatedBy VARCHAR(100) NOT NULL,
    generatedDate TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    format VARCHAR(20) DEFAULT 'PDF',
    filePath TEXT
);

-- Create Indexes for Performance
CREATE INDEX idx_item_category ON Item(categoryID);
CREATE INDEX idx_item_barcode ON Item(barcode);
CREATE INDEX idx_batch_item ON Batch(itemID);
CREATE INDEX idx_batch_expiration ON Batch(expirationDate);
CREATE INDEX idx_stock_item ON Stock(itemID);
CREATE INDEX idx_stock_location ON Stock(locationID);
CREATE INDEX idx_stockentry_date ON StockEntry(entryDate);
CREATE INDEX idx_salesorder_customer ON SalesOrder(customerID);
CREATE INDEX idx_salesorder_date ON SalesOrder(orderDate);
CREATE INDEX idx_invoice_customer ON Invoice(customerID);
CREATE INDEX idx_invoice_status ON Invoice(status);
CREATE INDEX idx_alert_unread ON Alert(isRead);
CREATE INDEX idx_payment_reference ON Payment(referenceID, paymentType);