-- Script de création de base de données MySQL - KeclaSARL (Yaoundé, Jouvence)
-- Base de données : keclasarl_stock

CREATE DATABASE IF NOT EXISTS keclasarl_stock CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE keclasarl_stock;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS Report;
DROP TABLE IF EXISTS Alert;
DROP TABLE IF EXISTS Payment;
DROP TABLE IF EXISTS Invoice;
DROP TABLE IF EXISTS SalesOrderItem;
DROP TABLE IF EXISTS SalesOrder;
DROP TABLE IF EXISTS Customer;
DROP TABLE IF EXISTS PurchaseOrderItem;
DROP TABLE IF EXISTS PurchaseOrder;
DROP TABLE IF EXISTS Supplier;
DROP TABLE IF EXISTS StockAdjustment;
DROP TABLE IF EXISTS StockMovement;
DROP TABLE IF EXISTS StockDispatch;
DROP TABLE IF EXISTS StockEntry;
DROP TABLE IF EXISTS Stock;
DROP TABLE IF EXISTS Location;
DROP TABLE IF EXISTS Batch;
DROP TABLE IF EXISTS Item;
DROP TABLE IF EXISTS Category;
DROP TABLE IF EXISTS Admin;
SET FOREIGN_KEY_CHECKS = 1;

-- Admin Table
CREATE TABLE Admin (
    adminID INT AUTO_INCREMENT PRIMARY KEY,
    userID VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    role VARCHAR(50) NOT NULL,
    createdDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    lastLogin DATETIME NULL,
    isActive BOOLEAN DEFAULT TRUE,
    locationID INT NULL, -- dépôt du compte (NULL = super admin, ou administrateur qui n'a pas encore créé son dépôt)
    tokensValidAfter DATETIME NULL -- les sessions ouvertes avant cette date sont refusées
) ENGINE=InnoDB;

-- Category Table
CREATE TABLE Category (
    categoryID INT AUTO_INCREMENT PRIMARY KEY,
    categoryName VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    isActive BOOLEAN DEFAULT TRUE,
    createdDate DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Item Table
CREATE TABLE Item (
    itemID INT AUTO_INCREMENT PRIMARY KEY,
    categoryID INT NOT NULL,
    itemName VARCHAR(200) NOT NULL,
    description TEXT,
    barcode VARCHAR(100),
    unitPrice DECIMAL(10,2) NOT NULL,
    unit VARCHAR(50) NOT NULL,
    reorderLevel INT DEFAULT 0,
    isActive BOOLEAN DEFAULT TRUE,
    createdDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    locationID INT NULL, -- dépôt propriétaire du produit
    catalogKey VARCHAR(120) NULL, -- article du catalogue d'origine (prix par défaut du super admin)
    priceIsCustom BOOLEAN NOT NULL DEFAULT FALSE, -- le dépôt a fixé son propre prix
    INDEX idx_item_catalog (catalogKey),
    FOREIGN KEY (categoryID) REFERENCES Category(categoryID) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Batch Table
CREATE TABLE Batch (
    batchID INT AUTO_INCREMENT PRIMARY KEY,
    itemID INT NOT NULL,
    batchNumber VARCHAR(100) UNIQUE NOT NULL,
    manufacturingDate DATE NOT NULL,
    expirationDate DATE NOT NULL,
    quantity INT NOT NULL DEFAULT 0,
    purchasePrice DECIMAL(10,2) NOT NULL,
    storageConditions TEXT,
    createdDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Location Table
CREATE TABLE Location (
    locationID INT AUTO_INCREMENT PRIMARY KEY,
    locationName VARCHAR(100) NOT NULL,
    locationType VARCHAR(50) NOT NULL,
    address TEXT,
    contactPerson VARCHAR(100),
    phone VARCHAR(20),
    isActive BOOLEAN DEFAULT TRUE,
    createdDate DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Stock Table
CREATE TABLE Stock (
    stockID INT AUTO_INCREMENT PRIMARY KEY,
    itemID INT NOT NULL,
    batchID INT NOT NULL,
    locationID INT NOT NULL,
    quantity INT NOT NULL DEFAULT 0,
    lastUpdated DATETIME DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50) DEFAULT 'Available',
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT,
    FOREIGN KEY (batchID) REFERENCES Batch(batchID) ON DELETE RESTRICT,
    FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT,
    UNIQUE KEY uq_stock_item_batch_loc (itemID, batchID, locationID)
) ENGINE=InnoDB;

-- Supplier Table
CREATE TABLE Supplier (
    supplierID INT AUTO_INCREMENT PRIMARY KEY,
    supplierName VARCHAR(200) UNIQUE NOT NULL,
    contactPerson VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20),
    address TEXT,
    leadTimeDays INT DEFAULT 0,
    rating DECIMAL(3,2) DEFAULT 0.00,
    paymentTerms TEXT,
    isActive BOOLEAN DEFAULT TRUE,
    createdDate DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- StockEntry Table
CREATE TABLE StockEntry (
    entryID INT AUTO_INCREMENT PRIMARY KEY,
    supplierID INT NOT NULL,
    itemID INT NOT NULL,
    batchID INT NOT NULL,
    locationID INT NOT NULL,
    quantity INT NOT NULL,
    unitPrice DECIMAL(10,2) NOT NULL,
    totalAmount DECIMAL(12,2) NOT NULL,
    entryDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    receivedBy VARCHAR(100) NOT NULL,
    status VARCHAR(50) DEFAULT 'Completed',
    notes TEXT,
    FOREIGN KEY (supplierID) REFERENCES Supplier(supplierID) ON DELETE RESTRICT,
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT,
    FOREIGN KEY (batchID) REFERENCES Batch(batchID) ON DELETE RESTRICT,
    FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- StockDispatch Table
CREATE TABLE StockDispatch (
    dispatchID INT AUTO_INCREMENT PRIMARY KEY,
    itemID INT NOT NULL,
    batchID INT NOT NULL,
    locationID INT NOT NULL,
    quantity INT NOT NULL,
    dispatchDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    dispatchedBy VARCHAR(100) NOT NULL,
    destination TEXT NOT NULL,
    status VARCHAR(50) DEFAULT 'Completed',
    notes TEXT,
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT,
    FOREIGN KEY (batchID) REFERENCES Batch(batchID) ON DELETE RESTRICT,
    FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- StockMovement Table
CREATE TABLE StockMovement (
    movementID INT AUTO_INCREMENT PRIMARY KEY,
    itemID INT NOT NULL,
    batchID INT NOT NULL,
    fromLocationID INT NOT NULL,
    toLocationID INT NOT NULL,
    quantity INT NOT NULL,
    movementType VARCHAR(20) NULL,
    movementDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    movedBy VARCHAR(100) NOT NULL,
    reason TEXT,
    status VARCHAR(50) DEFAULT 'Completed',
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT,
    FOREIGN KEY (batchID) REFERENCES Batch(batchID) ON DELETE RESTRICT,
    FOREIGN KEY (fromLocationID) REFERENCES Location(locationID) ON DELETE RESTRICT,
    FOREIGN KEY (toLocationID) REFERENCES Location(locationID) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- StockAdjustment Table
CREATE TABLE StockAdjustment (
    adjustmentID INT AUTO_INCREMENT PRIMARY KEY,
    itemID INT NOT NULL,
    batchID INT NOT NULL,
    locationID INT NOT NULL,
    quantityChange INT NOT NULL,
    adjustmentType VARCHAR(50) NOT NULL,
    reason TEXT NOT NULL,
    adjustmentDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    adjustedBy VARCHAR(100) NOT NULL,
    status VARCHAR(50) DEFAULT 'Pending',
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT,
    FOREIGN KEY (batchID) REFERENCES Batch(batchID) ON DELETE RESTRICT,
    FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- PurchaseOrder Table
CREATE TABLE PurchaseOrder (
    orderID INT AUTO_INCREMENT PRIMARY KEY,
    supplierID INT NOT NULL,
    orderDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    expectedDeliveryDate DATE,
    totalAmount DECIMAL(12,2) NOT NULL,
    status VARCHAR(50) DEFAULT 'Pending',
    createdBy VARCHAR(100) NOT NULL,
    notes TEXT,
    FOREIGN KEY (supplierID) REFERENCES Supplier(supplierID) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- PurchaseOrderItem Table
CREATE TABLE PurchaseOrderItem (
    orderItemID INT AUTO_INCREMENT PRIMARY KEY,
    orderID INT NOT NULL,
    itemID INT NOT NULL,
    quantity INT NOT NULL,
    unitPrice DECIMAL(10,2) NOT NULL,
    totalPrice DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (orderID) REFERENCES PurchaseOrder(orderID) ON DELETE CASCADE,
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Customer Table
CREATE TABLE Customer (
    customerID INT AUTO_INCREMENT PRIMARY KEY,
    customerName VARCHAR(200) NOT NULL,
    contactPerson VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20),
    address TEXT,
    customerType VARCHAR(50),
    creditLimit DECIMAL(12,2) DEFAULT 0.00,
    paymentTerms TEXT,
    isActive BOOLEAN DEFAULT TRUE,
    createdDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    locationID INT NULL -- dépôt dont c'est le client
) ENGINE=InnoDB;

-- SalesOrder Table
CREATE TABLE SalesOrder (
    salesOrderID INT AUTO_INCREMENT PRIMARY KEY,
    customerID INT NOT NULL,
    orderDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    deliveryDate DATE,
    subtotal DECIMAL(12,2) NOT NULL,
    tax DECIMAL(10,2) DEFAULT 0.00,
    discount DECIMAL(10,2) DEFAULT 0.00,
    totalAmount DECIMAL(12,2) NOT NULL,
    status VARCHAR(50) DEFAULT 'Pending',
    createdBy VARCHAR(100) NOT NULL,
    notes TEXT,
    locationID INT NULL,
    paymentMethod VARCHAR(20) NOT NULL DEFAULT 'ESPECES', -- ESPECES, ORANGE_MONEY, MTN_MOMO
    requestKey VARCHAR(64) NULL, -- clé envoyée par la caisse : la même vente n'est jamais enregistrée deux fois
    UNIQUE KEY uq_salesorder_request (locationID, requestKey),
    FOREIGN KEY (customerID) REFERENCES Customer(customerID) ON DELETE RESTRICT,
    FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- SalesOrderItem Table
CREATE TABLE SalesOrderItem (
    salesOrderItemID INT AUTO_INCREMENT PRIMARY KEY,
    salesOrderID INT NOT NULL,
    itemID INT NOT NULL,
    batchID INT NOT NULL,
    quantity INT NOT NULL,
    unitPrice DECIMAL(10,2) NOT NULL,
    discount DECIMAL(10,2) DEFAULT 0.00,
    totalPrice DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (salesOrderID) REFERENCES SalesOrder(salesOrderID) ON DELETE CASCADE,
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE RESTRICT,
    FOREIGN KEY (batchID) REFERENCES Batch(batchID) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Invoice Table
CREATE TABLE Invoice (
    invoiceID INT AUTO_INCREMENT PRIMARY KEY,
    salesOrderID INT NOT NULL,
    customerID INT NOT NULL,
    invoiceDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    dueDate DATE NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    tax DECIMAL(10,2) DEFAULT 0.00,
    totalAmount DECIMAL(12,2) NOT NULL,
    amountPaid DECIMAL(12,2) DEFAULT 0.00,
    balance DECIMAL(12,2) NOT NULL,
    status VARCHAR(50) DEFAULT 'Unpaid',
    FOREIGN KEY (salesOrderID) REFERENCES SalesOrder(salesOrderID) ON DELETE RESTRICT,
    FOREIGN KEY (customerID) REFERENCES Customer(customerID) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Payment Table
CREATE TABLE Payment (
    paymentID INT AUTO_INCREMENT PRIMARY KEY,
    paymentType VARCHAR(50) NOT NULL,
    referenceID INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    paymentDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    paymentMethod VARCHAR(50) NOT NULL,
    status VARCHAR(50) DEFAULT 'Completed',
    processedBy VARCHAR(100) NOT NULL,
    notes TEXT
) ENGINE=InnoDB;

-- Alert Table
CREATE TABLE Alert (
    alertID INT AUTO_INCREMENT PRIMARY KEY,
    alertType VARCHAR(50) NOT NULL,
    itemID INT,
    message TEXT NOT NULL,
    createdDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    isRead BOOLEAN DEFAULT FALSE,
    severity VARCHAR(20) DEFAULT 'Medium',
    FOREIGN KEY (itemID) REFERENCES Item(itemID) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Report Table
CREATE TABLE Report (
    reportID INT AUTO_INCREMENT PRIMARY KEY,
    reportType VARCHAR(100) NOT NULL,
    startDate DATE,
    endDate DATE,
    generatedBy VARCHAR(100) NOT NULL,
    generatedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    format VARCHAR(20) DEFAULT 'PDF',
    filePath TEXT
) ENGINE=InnoDB;

-- Indexes
CREATE INDEX idx_item_category ON Item(categoryID);
CREATE INDEX idx_item_barcode ON Item(barcode);
CREATE INDEX idx_batch_item ON Batch(itemID);
CREATE INDEX idx_batch_expiration ON Batch(expirationDate);
CREATE INDEX idx_stock_item ON Stock(itemID);
CREATE INDEX idx_stock_location ON Stock(locationID);
CREATE INDEX idx_stockentry_date ON StockEntry(entryDate);
CREATE INDEX idx_customer_name ON Customer(customerName);
CREATE INDEX idx_salesorder_customer ON SalesOrder(customerID);
CREATE INDEX idx_salesorder_date ON SalesOrder(orderDate);
CREATE INDEX idx_invoice_customer ON Invoice(customerID);
CREATE INDEX idx_invoice_status ON Invoice(status);
CREATE INDEX idx_alert_unread ON Alert(isRead);
CREATE INDEX idx_payment_reference ON Payment(referenceID, paymentType);

-- Chaque dépôt est un espace séparé : comptes, produits, clients et ventes y sont rattachés.
-- (La table Location est créée après Admin et Item.)
ALTER TABLE Admin ADD CONSTRAINT fk_admin_location FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT;
ALTER TABLE Item ADD CONSTRAINT fk_item_location FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT;
ALTER TABLE Customer ADD CONSTRAINT fk_customer_location FOREIGN KEY (locationID) REFERENCES Location(locationID) ON DELETE RESTRICT;
CREATE INDEX idx_salesorder_location ON SalesOrder(locationID);
CREATE INDEX idx_item_location ON Item(locationID);
CREATE INDEX idx_customer_location ON Customer(locationID);

-- Journal des actions sensibles (connexions, comptes, dépôts, produits, stock, ventes).
-- Prix par défaut du catalogue, fixés par le super admin
CREATE TABLE CataloguePrice (
    catalogKey VARCHAR(120) PRIMARY KEY,
    price DECIMAL(10,2) NOT NULL,
    updatedBy VARCHAR(100) NULL,
    updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE AuditLog (
    auditID BIGINT AUTO_INCREMENT PRIMARY KEY,
    createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    adminID INT NULL,
    actorName VARCHAR(100) NULL,
    actorRole VARCHAR(50) NULL,
    locationID INT NULL,
    action VARCHAR(50) NOT NULL,
    targetType VARCHAR(30) NULL,
    targetID INT NULL,
    details TEXT,
    ip VARCHAR(64) NULL,
    INDEX idx_audit_location (locationID, createdAt),
    INDEX idx_audit_created (createdAt)
) ENGINE=InnoDB;

-- Aucun dépôt au départ : chaque administrateur crée le sien.
