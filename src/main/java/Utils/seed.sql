-- Seed Data for Perishable Products Stock Management System
-- Admin password: nNjCjpAAe/Gfb03uXaL4AK6+IZ5XeAF+bkHXCbqvf+05LuefZsgIWfR5dDsN4w/G

-- Insert Admin Users
INSERT INTO Admin (userID, password, name, email, role, createdDate, lastLogin, isActive) VALUES
('admin1', 'nNjCjpAAe/Gfb03uXaL4AK6+IZ5XeAF+bkHXCbqvf+05LuefZsgIWfR5dDsN4w/G', 'John Smith', 'john.smith@company.com', 'Super Admin', '2024-01-15 09:00:00', '2024-03-20 14:30:00', TRUE),
('admin2', 'nNjCjpAAe/Gfb03uXaL4AK6+IZ5XeAF+bkHXCbqvf+05LuefZsgIWfR5dDsN4w/G', 'Sarah Johnson', 'sarah.j@company.com', 'Inventory Manager', '2024-01-20 10:15:00', '2024-03-20 11:45:00', TRUE),
('warehouse1', 'nNjCjpAAe/Gfb03uXaL4AK6+IZ5XeAF+bkHXCbqvf+05LuefZsgIWfR5dDsN4w/G', 'Mike Wilson', 'mike.w@company.com', 'Warehouse Staff', '2024-02-01 08:30:00', '2024-03-19 16:20:00', TRUE);

-- Insert Categories
INSERT INTO Category (categoryName, description, isActive, createdDate) VALUES
('Dairy Products', 'Milk, cheese, yogurt, butter and other dairy items', TRUE, '2024-01-01 08:00:00'),
('Meat & Poultry', 'Fresh meat, chicken, turkey, and processed meats', TRUE, '2024-01-01 08:00:00'),
('Fresh Produce', 'Fruits and vegetables', TRUE, '2024-01-01 08:00:00'),
('Bakery Items', 'Bread, pastries, cakes, and other baked goods', TRUE, '2024-01-01 08:00:00'),
('Seafood', 'Fresh fish, shrimp, and other seafood products', TRUE, '2024-01-01 08:00:00'),
('Frozen Foods', 'Frozen vegetables, meals, and desserts', TRUE, '2024-01-01 08:00:00');

-- Insert Items
INSERT INTO Item (categoryID, itemName, description, barcode, unitPrice, unit, reorderLevel, isActive, createdDate) VALUES
(1, 'Fresh Milk 1L', 'Full cream pasteurized milk', '5901234123457', 2.50, 'Bottle', 100, TRUE, '2024-01-02 09:00:00'),
(1, 'Cheddar Cheese 500g', 'Aged cheddar cheese block', '5901234123458', 8.99, 'Package', 50, TRUE, '2024-01-02 09:00:00'),
(1, 'Greek Yogurt 500g', 'Plain Greek yogurt', '5901234123459', 3.99, 'Container', 75, TRUE, '2024-01-02 09:00:00'),
(2, 'Chicken Breast 1kg', 'Boneless chicken breast', '5901234123460', 12.99, 'Package', 60, TRUE, '2024-01-02 09:00:00'),
(2, 'Ground Beef 500g', 'Lean ground beef', '5901234123461', 7.99, 'Package', 80, TRUE, '2024-01-02 09:00:00'),
(3, 'Organic Apples 1kg', 'Fresh organic apples', '5901234123462', 4.99, 'Bag', 120, TRUE, '2024-01-02 09:00:00'),
(3, 'Romaine Lettuce', 'Fresh romaine lettuce heads', '5901234123463', 2.99, 'Each', 150, TRUE, '2024-01-02 09:00:00'),
(4, 'Whole Wheat Bread', 'Fresh whole wheat bread loaf', '5901234123464', 3.49, 'Loaf', 90, TRUE, '2024-01-02 09:00:00'),
(5, 'Salmon Fillets 500g', 'Fresh Atlantic salmon', '5901234123465', 18.99, 'Package', 40, TRUE, '2024-01-02 09:00:00'),
(5, 'Large Shrimp 1kg', 'Fresh large shrimp', '5901234123466', 24.99, 'Package', 30, TRUE, '2024-01-02 09:00:00');

-- Insert Batches
INSERT INTO Batch (itemID, batchNumber, manufacturingDate, expirationDate, quantity, purchasePrice, storageConditions, createdDate) VALUES
(1, 'MILK-2024-03-15', '2024-03-15', '2024-03-22', 200, 1.80, 'Refrigerate at 2-4°C', '2024-03-15 08:00:00'),
(1, 'MILK-2024-03-18', '2024-03-18', '2024-03-25', 150, 1.85, 'Refrigerate at 2-4°C', '2024-03-18 08:00:00'),
(2, 'CHEDDAR-2024-02-20', '2024-02-20', '2024-05-20', 100, 6.50, 'Refrigerate at 2-4°C', '2024-02-20 09:00:00'),
(3, 'YOGURT-2024-03-10', '2024-03-10', '2024-04-10', 150, 2.80, 'Refrigerate at 2-4°C', '2024-03-10 10:00:00'),
(4, 'CHICKEN-2024-03-19', '2024-03-19', '2024-03-26', 120, 9.50, 'Refrigerate at 0-2°C', '2024-03-19 07:00:00'),
(6, 'APPLES-2024-03-01', '2024-03-01', '2024-04-15', 200, 3.20, 'Store at 0-5°C', '2024-03-01 11:00:00'),
(8, 'BREAD-2024-03-20', '2024-03-20', '2024-03-27', 180, 2.20, 'Store at room temperature', '2024-03-20 06:00:00'),
(9, 'SALMON-2024-03-18', '2024-03-18', '2024-03-25', 80, 14.50, 'Refrigerate at 0-2°C', '2024-03-18 09:00:00'),
(10, 'SHRIMP-2024-03-19', '2024-03-19', '2024-03-26', 60, 18.50, 'Refrigerate at 0-2°C', '2024-03-19 08:00:00');

-- Insert Locations
INSERT INTO Location (locationName, locationType, address, contactPerson, phone, isActive, createdDate) VALUES
('Main Cold Room', 'Cold Storage', 'Warehouse A, Floor 1, Section 1', 'John Smith', '555-0101', TRUE, '2024-01-05 09:00:00'),
('Freezer Section', 'Freezer', 'Warehouse A, Floor 1, Section 2', 'Mike Wilson', '555-0102', TRUE, '2024-01-05 09:00:00'),
('Produce Area', 'Temperature Controlled', 'Warehouse A, Floor 1, Section 3', 'Sarah Johnson', '555-0103', TRUE, '2024-01-05 09:00:00'),
('Dry Storage', 'Room Temperature', 'Warehouse B, Floor 1', 'Robert Brown', '555-0104', TRUE, '2024-01-05 09:00:00'),
('Loading Dock', 'Transfer Area', 'Main Loading Dock, Warehouse A', 'David Lee', '555-0105', TRUE, '2024-01-05 09:00:00');

-- Insert Stock
INSERT INTO Stock (itemID, batchID, locationID, quantity, lastUpdated, status) VALUES
(1, 1, 1, 150, '2024-03-20 10:00:00', 'Available'),
(1, 2, 1, 120, '2024-03-20 10:00:00', 'Available'),
(2, 3, 1, 80, '2024-03-20 10:00:00', 'Available'),
(3, 4, 1, 100, '2024-03-20 10:00:00', 'Available'),
(4, 5, 1, 90, '2024-03-20 10:00:00', 'Available'),
(6, 6, 3, 150, '2024-03-20 10:00:00', 'Available'),
(8, 7, 4, 120, '2024-03-20 10:00:00', 'Available'),
(9, 8, 2, 60, '2024-03-20 10:00:00', 'Available'),
(10, 9, 2, 40, '2024-03-20 10:00:00', 'Available');

-- Insert Suppliers
INSERT INTO Supplier (supplierName, contactPerson, email, phone, address, leadTimeDays, rating, paymentTerms, isActive, createdDate) VALUES
('Fresh Dairy Co.', 'Michael Chen', 'michael@freshdairy.com', '555-0201', '123 Farm Road, Dairyville', 1, 4.8, 'Net 30', TRUE, '2024-01-10 09:00:00'),
('Premium Meats Ltd.', 'Jessica Wong', 'jessica@premiummeats.com', '555-0202', '456 Ranch Road, Meatville', 2, 4.5, 'Net 15', TRUE, '2024-01-10 09:00:00'),
('Organic Farms Inc.', 'David Green', 'david@organicfarms.com', '555-0203', '789 Green Street, Organic City', 1, 4.9, 'Net 30', TRUE, '2024-01-10 09:00:00'),
('City Bakery', 'Anna Baker', 'anna@citybakery.com', '555-0204', '321 Baker Street, Breadtown', 1, 4.7, 'Net 15', TRUE, '2024-01-10 09:00:00'),
('Ocean Seafood Co.', 'Robert Fisher', 'robert@oceanseafood.com', '555-0205', '654 Harbor Road, Fishport', 2, 4.6, 'Net 30', TRUE, '2024-01-10 09:00:00');

-- Insert Stock Entries
INSERT INTO StockEntry (supplierID, itemID, batchID, locationID, quantity, unitPrice, totalAmount, entryDate, receivedBy, status, notes) VALUES
(1, 1, 1, 1, 200, 1.80, 360.00, '2024-03-15 10:00:00', 'Mike Wilson', 'Completed', 'Morning delivery'),
(1, 1, 2, 1, 150, 1.85, 277.50, '2024-03-18 09:30:00', 'John Smith', 'Completed', 'Regular restock'),
(2, 4, 5, 1, 120, 9.50, 1140.00, '2024-03-19 08:15:00', 'Mike Wilson', 'Completed', 'Chicken delivery'),
(5, 9, 8, 2, 80, 14.50, 1160.00, '2024-03-18 10:30:00', 'Sarah Johnson', 'Completed', 'Fresh salmon'),
(5, 10, 9, 2, 60, 18.50, 1110.00, '2024-03-19 09:00:00', 'Mike Wilson', 'Completed', 'Shrimp delivery');

-- Insert Customers
INSERT INTO Customer (customerName, contactPerson, email, phone, address, customerType, creditLimit, paymentTerms, isActive, createdDate) VALUES
('Gourmet Restaurant', 'Chef Marco', 'orders@gourmetrestaurant.com', '555-0301', '101 Fine Dining Street, Downtown', 'Restaurant', 5000.00, 'Net 15', TRUE, '2024-01-15 10:00:00'),
('City Supermarket', 'Lisa Manager', 'procurement@citysuper.com', '555-0302', '202 Shopping Center, Main Street', 'Retail', 10000.00, 'Net 30', TRUE, '2024-01-15 10:00:00'),
('University Cafeteria', 'Tom Wilson', 'supplies@univcafe.edu', '555-0303', '303 University Avenue, Campus', 'Institution', 3000.00, 'Net 30', TRUE, '2024-01-15 10:00:00'),
('Hotel Grand', 'Maria Rodriguez', 'purchasing@hotelgrand.com', '555-0304', '404 Luxury Lane, Uptown', 'Hotel', 8000.00, 'Net 15', TRUE, '2024-01-15 10:00:00'),
('Corp Office Canteen', 'James Miller', 'james@corpcanteen.com', '555-0305', '505 Business Park, Industrial Area', 'Corporate', 4000.00, 'Net 15', TRUE, '2024-01-15 10:00:00');

-- Insert Sales Orders
INSERT INTO SalesOrder (customerID, orderDate, deliveryDate, subtotal, tax, discount, totalAmount, status, createdBy, notes) VALUES
(1, '2024-03-20 09:00:00', '2024-03-20', 145.95, 14.60, 10.00, 150.55, 'Delivered', 'John Smith', 'Regular restaurant order'),
(2, '2024-03-19 14:30:00', '2024-03-20', 289.80, 28.98, 0.00, 318.78, 'Processing', 'Sarah Johnson', 'Weekly supermarket order'),
(3, '2024-03-18 11:00:00', '2024-03-19', 98.50, 9.85, 5.00, 103.35, 'Completed', 'John Smith', 'Cafeteria supply');

-- Insert Sales Order Items
INSERT INTO SalesOrderItem (salesOrderID, itemID, batchID, quantity, unitPrice, discount, totalPrice) VALUES
(1, 1, 1, 20, 2.50, 0.00, 50.00),x
(1, 4, 5, 5, 12.99, 2.00, 62.95),
(1, 9, 8, 2, 18.99, 1.00, 37.98),
(2, 1, 2, 40, 2.50, 0.00, 100.00),
(2, 2, 3, 15, 8.99, 0.00, 134.85),
(2, 6, 6, 25, 4.99, 0.00, 124.75),
(3, 3, 4, 10, 3.99, 0.50, 39.40),
(3, 8, 7, 15, 3.49, 0.50, 52.35);

-- Insert Invoices
INSERT INTO Invoice (salesOrderID, customerID, invoiceDate, dueDate, subtotal, tax, totalAmount, amountPaid, balance, status) VALUES
(1, 1, '2024-03-20 16:00:00', '2024-04-04', 145.95, 14.60, 150.55, 150.55, 0.00, 'Paid'),
(3, 3, '2024-03-19 15:30:00', '2024-04-03', 98.50, 9.85, 103.35, 50.00, 53.35, 'Partial');

-- Insert Payments
INSERT INTO Payment (paymentType, referenceID, amount, paymentDate, paymentMethod, status, processedBy, notes) VALUES
('Invoice', 1, 150.55, '2024-03-21 10:00:00', 'Bank Transfer', 'Completed', 'John Smith', 'Full payment received'),
('Invoice', 2, 50.00, '2024-03-20 14:00:00', 'Credit Card', 'Completed', 'Sarah Johnson', 'Partial payment');

-- Insert Alerts
INSERT INTO Alert (alertType, itemID, message, createdDate, isRead, severity) VALUES
('Low Stock', 2, 'Cheddar Cheese is below reorder level (80/100)', '2024-03-20 08:00:00', FALSE, 'High'),
('Expiring Soon', 1, 'Batch MILK-2024-03-15 expires in 2 days', '2024-03-20 09:00:00', FALSE, 'Medium'),
('Expiring Soon', 8, 'Batch BREAD-2024-03-20 expires in 7 days', '2024-03-20 09:15:00', TRUE, 'Low'),
('Low Stock', 10, 'Large Shrimp is below reorder level (40/50)', '2024-03-19 16:30:00', TRUE, 'High');

-- Insert Reports
INSERT INTO Report (reportType, startDate, endDate, generatedBy, generatedDate, format, filePath) VALUES
('Monthly Sales', '2024-03-01', '2024-03-31', 'John Smith', '2024-03-01 09:00:00', 'PDF', '/reports/sales_mar_2024.pdf'),
('Inventory Valuation', '2024-03-01', '2024-03-20', 'Sarah Johnson', '2024-03-20 14:00:00', 'PDF', '/reports/inventory_mar_2024.pdf'),
('Expiry Report', '2024-03-20', '2024-04-20', 'Mike Wilson', '2024-03-20 10:00:00', 'CSV', '/reports/expiry_next30.csv');

-- Insert Purchase Orders
INSERT INTO PurchaseOrder (supplierID, orderDate, expectedDeliveryDate, totalAmount, status, createdBy, notes) VALUES
(2, '2024-03-21 10:00:00', '2024-03-23', 380.00, 'Pending', 'Sarah Johnson', 'Restock chicken'),
(5, '2024-03-21 11:00:00', '2024-03-23', 600.00, 'Approved', 'John Smith', 'Weekly seafood order');

-- Insert Purchase Order Items
INSERT INTO PurchaseOrderItem (orderID, itemID, quantity, unitPrice, totalPrice) VALUES
(1, 4, 40, 9.50, 380.00),
(2, 9, 20, 18.99, 379.80),
(2, 10, 10, 24.99, 249.90);

-- Insert Stock Movements
INSERT INTO StockMovement (itemID, batchID, fromLocationID, toLocationID, quantity, movementDate, movedBy, reason, status) VALUES
(1, 1, 1, 5, 30, '2024-03-20 11:00:00', 'Mike Wilson', 'Loading for delivery', 'Completed'),
(4, 5, 1, 5, 10, '2024-03-20 11:15:00', 'Mike Wilson', 'Loading for delivery', 'Completed');

-- Insert Stock Adjustments
INSERT INTO StockAdjustment (itemID, batchID, locationID, quantityChange, adjustmentType, reason, adjustmentDate, adjustedBy, status) VALUES
(1, 1, 1, -5, 'Damage', 'Broken bottles during handling', '2024-03-19 16:00:00', 'Mike Wilson', 'Approved'),
(6, 6, 3, -10, 'Waste', 'Spoiled produce', '2024-03-18 17:30:00', 'Sarah Johnson', 'Approved'),
(8, 7, 4, 5, 'Correction', 'Counting error correction', '2024-03-17 10:00:00', 'John Smith', 'Pending');