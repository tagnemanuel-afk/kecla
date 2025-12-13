package Dao;
import model.*;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import Utils.*;

import java.util.Calendar;

/**
 * Complete DAO for handling all sales-related operations
 * Manages Customers, SalesOrders, SalesOrderItems, Invoices, and Payments
 * Integrates with StockDAO for inventory management
 */
public class SalesDAO {
    
    private StockDAO stockDAO = new StockDAO();
    
    // ==================== VALIDATION METHODS ====================
    
    /**
     * Validate customer exists and is active
     */
    public boolean validateCustomer(int customerID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Customer customer = Customer.findById(conn, customerID);
            return customer != null && customer.isActive();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Validate customer name format
     */
    public boolean validateCustomerName(String name) {
        return name != null && !name.trim().isEmpty() && name.length() <= 200;
    }
    
    /**
     * Validate email format
     */
    public boolean validateEmail(String email) {
        if (email == null || email.trim().isEmpty()) return true; // Optional
        String emailRegex = "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$";
        return email.matches(emailRegex);
    }
    
    /**
     * Validate phone format
     */
    public boolean validatePhone(String phone) {
        if (phone == null || phone.trim().isEmpty()) return false; // Required
        return phone.length() >= 8 && phone.length() <= 20;
    }
    
    /**
     * Validate sales order exists
     */
    public boolean validateSalesOrder(int salesOrderID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            SalesOrder order = SalesOrder.findById(conn, salesOrderID);
            return order != null;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Check if customer name already exists
     */
    public boolean customerNameExists(String customerName) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Customer.nameExists(conn, customerName);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Check if customer name exists (excluding specific customer ID)
     */
    public boolean customerNameExistsExcluding(String customerName, int excludeCustomerID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Customer existingCustomer = Customer.findByName(conn, customerName);
            return existingCustomer != null && existingCustomer.getCustomerID() != excludeCustomerID;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Validate customer credit limit
     */
    public Map<String, Object> validateCustomerCredit(int customerID, double orderAmount) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Customer customer = Customer.findById(conn, customerID);
            
            if (customer == null) {
                result.put("valid", false);
                result.put("message", "Customer not found.");
                return result;
            }
            
            double outstandingBalance = customer.getOutstandingBalance(conn);
            double availableCredit = customer.getCreditLimit() - outstandingBalance;
            
            if (orderAmount > availableCredit) {
                result.put("valid", false);
                result.put("message", "Exceeds credit limit. Available credit: " + availableCredit);
                result.put("availableCredit", availableCredit);
                result.put("outstandingBalance", outstandingBalance);
            } else {
                result.put("valid", true);
                result.put("availableCredit", availableCredit);
                result.put("outstandingBalance", outstandingBalance);
            }
            
        } catch (SQLException e) {
            result.put("valid", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Validate payment method
     */
    public boolean validatePaymentMethod(String paymentMethod) {
        String[] validMethods = {"Cash", "Card", "Credit Card", "Debit Card", "Check", "Bank Transfer", "Mobile Money"};
        for (String method : validMethods) {
            if (method.equalsIgnoreCase(paymentMethod)) {
                return true;
            }
        }
        return false;
    }
    
    // ==================== CUSTOMER OPERATIONS ====================
    
    /**
     * Create new customer
     */
    public Map<String, Object> createCustomer(String customerName, String contactPerson,
                                              String email, String phone, String address,
                                              String customerType, double creditLimit,
                                              String paymentTerms) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateCustomerName(customerName)) {
                result.put("success", false);
                result.put("message", "Invalid customer name. Name is required and must be less than 200 characters.");
                return result;
            }
            
            if (!validatePhone(phone)) {
                result.put("success", false);
                result.put("message", "Invalid phone format. Must be 8-20 characters.");
                return result;
            }
            
            if (!validateEmail(email)) {
                result.put("success", false);
                result.put("message", "Invalid email format.");
                return result;
            }
            
            if (customerNameExists(customerName)) {
                result.put("success", false);
                result.put("message", "Customer with this name already exists.");
                return result;
            }
            
            if (creditLimit < 0) {
                result.put("success", false);
                result.put("message", "Credit limit cannot be negative.");
                return result;
            }
            
            // Create customer
            conn = DatabaseConnection.getConnection();
            Customer customer = new Customer(customerName, phone, customerType);
            customer.setContactPerson(contactPerson);
            customer.setEmail(email);
            customer.setAddress(address);
            customer.setCreditLimit(creditLimit);
            customer.setPaymentTerms(paymentTerms);
            
            if (customer.create(conn)) {
                result.put("success", true);
                result.put("message", "Customer created successfully.");
                result.put("customerID", customer.getCustomerID());
            } else {
                result.put("success", false);
                result.put("message", "Failed to create customer.");
            }
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Update customer information
     */
    public Map<String, Object> updateCustomer(int customerID, String customerName,
                                              String contactPerson, String email, String phone,
                                              String address, String customerType,
                                              double creditLimit, String paymentTerms) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateCustomer(customerID)) {
                result.put("success", false);
                result.put("message", "Customer not found or inactive.");
                return result;
            }
            
            if (!validateCustomerName(customerName)) {
                result.put("success", false);
                result.put("message", "Invalid customer name.");
                return result;
            }
            
            if (!validatePhone(phone)) {
                result.put("success", false);
                result.put("message", "Invalid phone format.");
                return result;
            }
            
            if (!validateEmail(email)) {
                result.put("success", false);
                result.put("message", "Invalid email format.");
                return result;
            }
            
            if (customerNameExistsExcluding(customerName, customerID)) {
                result.put("success", false);
                result.put("message", "Customer with this name already exists.");
                return result;
            }
            
            if (creditLimit < 0) {
                result.put("success", false);
                result.put("message", "Credit limit cannot be negative.");
                return result;
            }
            
            // Update customer
            conn = DatabaseConnection.getConnection();
            Customer customer = Customer.findById(conn, customerID);
            
            customer.setCustomerName(customerName);
            customer.setContactPerson(contactPerson);
            customer.setEmail(email);
            customer.setPhone(phone);
            customer.setAddress(address);
            customer.setCustomerType(customerType);
            customer.setCreditLimit(creditLimit);
            customer.setPaymentTerms(paymentTerms);
            
            if (customer.update(conn)) {
                result.put("success", true);
                result.put("message", "Customer updated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to update customer.");
            }
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Deactivate customer
     */
    public Map<String, Object> deactivateCustomer(int customerID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Customer customer = Customer.findById(conn, customerID);
            
            if (customer == null) {
                result.put("success", false);
                result.put("message", "Customer not found.");
                return result;
            }
            
            // Check for outstanding balance
            double outstanding = customer.getOutstandingBalance(conn);
            if (outstanding > 0) {
                result.put("success", false);
                result.put("message", "Cannot deactivate customer with outstanding balance: $" + outstanding);
                result.put("outstandingBalance", outstanding);
                return result;
            }
            
            if (customer.delete(conn)) {
                result.put("success", true);
                result.put("message", "Customer deactivated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to deactivate customer.");
            }
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Get customer with financial summary
     */
    public Map<String, Object> getCustomerDetails(int customerID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Customer customer = Customer.findById(conn, customerID);
            
            if (customer == null) {
                result.put("success", false);
                result.put("message", "Customer not found.");
                return result;
            }
            
            int totalOrders = customer.getTotalOrders(conn);
            double totalPurchaseAmount = customer.getTotalPurchaseAmount(conn);
            double outstandingBalance = customer.getOutstandingBalance(conn);
            double availableCredit = customer.getCreditLimit() - outstandingBalance;
            
            result.put("success", true);
            result.put("customer", customer);
            result.put("totalOrders", totalOrders);
            result.put("totalPurchaseAmount", totalPurchaseAmount);
            result.put("outstandingBalance", outstandingBalance);
            result.put("availableCredit", availableCredit);
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Get all active customers
     */
    public List<Customer> getActiveCustomers() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Customer.findAllActive(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get all customers
     */
    public List<Customer> getAllCustomers() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Customer.findAll(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Search customers by name
     */
    public List<Customer> searchCustomers(String searchTerm) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Customer.searchByName(conn, searchTerm);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get customers by type
     */
    public List<Customer> getCustomersByType(String customerType) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Customer.findByType(conn, customerType);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== SALES ORDER OPERATIONS ====================
    
    /**
     * Create new sales order with items
     */
    public Map<String, Object> createSalesOrder(int customerID, Date deliveryDate,
                                                 double taxRate, double discountAmount,
                                                 String createdBy, String notes,
                                                 List<Map<String, Object>> orderItems) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateCustomer(customerID)) {
                result.put("success", false);
                result.put("message", "Invalid or inactive customer.");
                return result;
            }
            
            if (orderItems == null || orderItems.isEmpty()) {
                result.put("success", false);
                result.put("message", "Sales order must have at least one item.");
                return result;
            }
            
            if (taxRate < 0 || taxRate > 1) {
                result.put("success", false);
                result.put("message", "Invalid tax rate. Must be between 0 and 1 (e.g., 0.1 for 10%).");
                return result;
            }
            
            if (discountAmount < 0) {
                result.put("success", false);
                result.put("message", "Discount amount cannot be negative.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            conn.setAutoCommit(false);
            
            // Create sales order
            SalesOrder order = new SalesOrder(customerID, createdBy);
            order.setDeliveryDate(deliveryDate);
            order.setNotes(notes);
            
            if (!order.create(conn)) {
                conn.rollback();
                result.put("success", false);
                result.put("message", "Failed to create sales order.");
                return result;
            }
            
            // Add order items and validate
            double subtotal = 0;
            List<Integer> createdItemIDs = new ArrayList<>();
            
            for (Map<String, Object> itemData : orderItems) {
                int itemID = (int) itemData.get("itemID");
                int batchID = (int) itemData.get("batchID");
                int quantity = (int) itemData.get("quantity");
                double unitPrice = (double) itemData.get("unitPrice");
                double itemDiscount = itemData.containsKey("discount") ? 
                                     (double) itemData.get("discount") : 0.0;
                
                // Validate item
                if (!stockDAO.validateItem(itemID)) {
                    conn.rollback();
                    result.put("success", false);
                    result.put("message", "Invalid item with ID: " + itemID);
                    return result;
                }
                
                // Validate batch
                if (!stockDAO.validateBatch(batchID, itemID)) {
                    conn.rollback();
                    result.put("success", false);
                    result.put("message", "Invalid batch for item ID: " + itemID);
                    return result;
                }
                
                // Check if batch is expired
                if (stockDAO.isBatchExpired(batchID)) {
                    conn.rollback();
                    result.put("success", false);
                    result.put("message", "Cannot sell expired batch for item ID: " + itemID);
                    return result;
                }
                
                // Validate quantity and price
                if (!stockDAO.validateQuantity(quantity) || !stockDAO.validatePrice(unitPrice)) {
                    conn.rollback();
                    result.put("success", false);
                    result.put("message", "Invalid quantity or price for item ID: " + itemID);
                    return result;
                }
                
                if (itemDiscount < 0) {
                    conn.rollback();
                    result.put("success", false);
                    result.put("message", "Item discount cannot be negative for item ID: " + itemID);
                    return result;
                }
                
                SalesOrderItem orderItem = new SalesOrderItem(order.getSalesOrderID(),
                                                              itemID, batchID, quantity, unitPrice);
                orderItem.setDiscount(itemDiscount);
                double itemTotal = (quantity * unitPrice) - itemDiscount;
                orderItem.setTotalPrice(itemTotal);
                
                if (orderItem.create(conn)) {
                    subtotal += itemTotal;
                    createdItemIDs.add(orderItem.getSalesOrderItemID());
                } else {
                    conn.rollback();
                    result.put("success", false);
                    result.put("message", "Failed to add item to sales order.");
                    return result;
                }
            }
            
            // Calculate totals
            double tax = subtotal * taxRate;
            double totalAmount = subtotal + tax - discountAmount;
            
            if (totalAmount < 0) {
                conn.rollback();
                result.put("success", false);
                result.put("message", "Total amount cannot be negative. Check discount amounts.");
                return result;
            }
            
            order.setSubtotal(subtotal);
            order.setTax(tax);
            order.setDiscount(discountAmount);
            order.setTotalAmount(totalAmount);
            order.update(conn);
            
            // Check customer credit limit
            Map<String, Object> creditCheck = validateCustomerCredit(customerID, totalAmount);
            if (!(boolean) creditCheck.get("valid")) {
                conn.rollback();
                result.put("success", false);
                result.put("message", "Credit limit validation failed: " + creditCheck.get("message"));
                result.put("creditInfo", creditCheck);
                return result;
            }
            
            conn.commit();
            
            result.put("success", true);
            result.put("message", "Sales order created successfully.");
            result.put("salesOrderID", order.getSalesOrderID());
            result.put("subtotal", subtotal);
            result.put("tax", tax);
            result.put("discount", discountAmount);
            result.put("totalAmount", totalAmount);
            result.put("itemCount", createdItemIDs.size());
            
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Update sales order status
     */
    public Map<String, Object> updateSalesOrderStatus(int salesOrderID, String action) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (!validateSalesOrder(salesOrderID)) {
                result.put("success", false);
                result.put("message", "Sales order not found.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            SalesOrder order = SalesOrder.findById(conn, salesOrderID);
            
            boolean success = false;
            String message = "";
            
            switch (action.toUpperCase()) {
                case "APPROVE":
                    if ("Pending".equals(order.getStatus())) {
                        success = order.approve(conn);
                        message = success ? "Sales order approved." : "Failed to approve sales order.";
                    } else {
                        message = "Only pending orders can be approved. Current status: " + order.getStatus();
                    }
                    break;
                    
                case "CANCEL":
                    if (!"Completed".equals(order.getStatus()) && !"Cancelled".equals(order.getStatus())) {
                        success = order.cancel(conn);
                        message = success ? "Sales order cancelled." : "Failed to cancel sales order.";
                    } else {
                        message = "Cannot cancel completed or already cancelled orders.";
                    }
                    break;
                    
                case "COMPLETE":
                    if ("Approved".equals(order.getStatus())) {
                        success = order.complete(conn);
                        message = success ? "Sales order completed." : "Failed to complete sales order.";
                    } else {
                        message = "Only approved orders can be completed. Current status: " + order.getStatus();
                    }
                    break;
                    
                default:
                    message = "Invalid action. Use: APPROVE, CANCEL, or COMPLETE";
            }
            
            result.put("success", success);
            result.put("message", message);
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Fulfill sales order (dispatch stock for all items)
     */
    public Map<String, Object> fulfillSalesOrder(int salesOrderID, int locationID,
                                                  String dispatchedBy, String destination) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (!validateSalesOrder(salesOrderID)) {
                result.put("success", false);
                result.put("message", "Sales order not found.");
                return result;
            }
            
            if (!stockDAO.validateLocation(locationID)) {
                result.put("success", false);
                result.put("message", "Invalid or inactive location.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            conn.setAutoCommit(false);
            
            SalesOrder order = SalesOrder.findById(conn, salesOrderID);
            
            if (!"Approved".equals(order.getStatus())) {
                conn.rollback();
                result.put("success", false);
                result.put("message", "Only approved orders can be fulfilled. Current status: " + order.getStatus());
                return result;
            }
            
            // Get order items
            List<SalesOrderItem> orderItems = SalesOrderItem.findBySalesOrder(conn, salesOrderID);
            List<Integer> dispatchIDs = new ArrayList<>();
            
            // Validate all stock availability first
            for (SalesOrderItem orderItem : orderItems) {
                if (!stockDAO.checkStockAvailability(orderItem.getItemID(), 
                                                     orderItem.getBatchID(),
                                                     locationID,
                                                     orderItem.getQuantity())) {
                    int available = stockDAO.getAvailableQuantity(orderItem.getItemID(),
                                                                  orderItem.getBatchID(),
                                                                  locationID);
                    conn.rollback();
                    result.put("success", false);
                    result.put("message", "Insufficient stock for item ID " + orderItem.getItemID() + 
                                         ". Available: " + available + ", Required: " + orderItem.getQuantity());
                    return result;
                }
            }
            
            // Dispatch all items
            for (SalesOrderItem orderItem : orderItems) {
                StockDispatch dispatch = new StockDispatch(orderItem.getItemID(),
                                                          orderItem.getBatchID(),
                                                          locationID,
                                                          orderItem.getQuantity(),
                                                          dispatchedBy,
                                                          destination);
                dispatch.setNotes("Sales Order #" + salesOrderID);
                
                if (dispatch.create(conn)) {
                    dispatchIDs.add(dispatch.getDispatchID());
                } else {
                    conn.rollback();
                    result.put("success", false);
                    result.put("message", "Failed to dispatch item ID: " + orderItem.getItemID());
                    return result;
                }
            }
            
            // Mark order as completed
            order.complete(conn);
            
            conn.commit();
            
            result.put("success", true);
            result.put("message", "Sales order fulfilled successfully.");
            result.put("dispatchesCreated", dispatchIDs.size());
            result.put("dispatchIDs", dispatchIDs);
            
            // Generate alerts for low stock
            stockDAO.generateSystemAlerts(30);
            
        } catch (SQLException e) {
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Get sales order with items
     */
    public Map<String, Object> getSalesOrderDetails(int salesOrderID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            SalesOrder order = SalesOrder.findById(conn, salesOrderID);
            
            if (order == null) {
                result.put("success", false);
                result.put("message", "Sales order not found.");
                return result;
            }
            
            List<SalesOrderItem> items = SalesOrderItem.findBySalesOrder(conn, salesOrderID);
            Customer customer = Customer.findById(conn, order.getCustomerID());
            
            result.put("success", true);
            result.put("order", order);
            result.put("items", items);
            result.put("customer", customer);
            result.put("itemCount", items.size());
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Get sales orders by status
     */
    public List<SalesOrder> getSalesOrdersByStatus(String status) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return SalesOrder.findByStatus(conn, status);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get sales orders by customer
     */
    public List<SalesOrder> getSalesOrdersByCustomer(int customerID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return SalesOrder.findByCustomer(conn, customerID);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get sales orders by date range
     */
    public List<SalesOrder> getSalesOrdersByDateRange(Date startDate, Date endDate) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return SalesOrder.findByDateRange(conn, startDate, endDate);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get all sales orders
     */
    public List<SalesOrder> getAllSalesOrders() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return SalesOrder.findAll(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== INVOICE OPERATIONS ====================
    
    /**
     * Generate invoice from sales order
     */
    public Map<String, Object> generateInvoice(int salesOrderID, int dueDays) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (!validateSalesOrder(salesOrderID)) {
                result.put("success", false);
                result.put("message", "Sales order not found.");
                return result;
            }
            
            if (dueDays < 0 || dueDays > 365) {
                result.put("success", false);
                result.put("message", "Invalid due days. Must be between 0 and 365.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            SalesOrder order = SalesOrder.findById(conn, salesOrderID);
            
            if (!"Completed".equals(order.getStatus())) {
                result.put("success", false);
                result.put("message", "Only completed orders can be invoiced. Current status: " + order.getStatus());
                return result;
            }
            
            // Check if invoice already exists
            Invoice existingInvoice = Invoice.findBySalesOrder(conn, salesOrderID);
            if (existingInvoice != null) {
                result.put("success", false);
                result.put("message", "Invoice already exists for this sales order.");
                result.put("invoiceID", existingInvoice.getInvoiceID());
                return result;
            }
            
            // Calculate due date
            Calendar cal = Calendar.getInstance();
            cal.add(Calendar.DAY_OF_MONTH, dueDays);
            Date dueDate = new Date(cal.getTimeInMillis());
            
            // Create invoice
            Invoice invoice = new Invoice(salesOrderID, order.getCustomerID(),
                                         dueDate, order.getSubtotal(), order.getTax());
            
            if (invoice.create(conn)) {
                result.put("success", true);
                result.put("message", "Invoice generated successfully.");
                result.put("invoiceID", invoice.getInvoiceID());
                result.put("totalAmount", invoice.getTotalAmount());
                result.put("dueDate", invoice.getDueDate());
            } else {
                result.put("success", false);
                result.put("message", "Failed to generate invoice.");
            }
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Get invoice details
     */
    public Map<String, Object> getInvoiceDetails(int invoiceID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Invoice invoice = Invoice.findById(conn, invoiceID);
            
            if (invoice == null) {
                result.put("success", false);
                result.put("message", "Invoice not found.");
                return result;
            }
            
            SalesOrder order = SalesOrder.findById(conn, invoice.getSalesOrderID());
            Customer customer = Customer.findById(conn, invoice.getCustomerID());
            List<Payment> payments = Payment.findByReference(conn, "Invoice", invoiceID);
            
            result.put("success", true);
            result.put("invoice", invoice);
            result.put("order", order);
            result.put("customer", customer);
            result.put("payments", payments);
            result.put("isOverdue", invoice.isOverdue());
            result.put("daysOverdue", invoice.getDaysOverdue());
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Get invoices by status
     */
    public List<Invoice> getInvoicesByStatus(String status) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Invoice.findByStatus(conn, status);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get overdue invoices
     */
    public List<Invoice> getOverdueInvoices() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Invoice.findOverdue(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get invoices by customer
     */
    public List<Invoice> getInvoicesByCustomer(int customerID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Invoice.findByCustomer(conn, customerID);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get invoices by date range
     */
    public List<Invoice> getInvoicesByDateRange(Date startDate, Date endDate) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Invoice.findByDateRange(conn, startDate, endDate);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get all invoices
     */
    public List<Invoice> getAllInvoices() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Invoice.findAll(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== PAYMENT OPERATIONS ====================
    
    /**
     * Process payment for invoice
     */
    public Map<String, Object> processPayment(int invoiceID, double amount,
                                              String paymentMethod, String processedBy,
                                              String notes) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Invoice invoice = Invoice.findById(conn, invoiceID);
            
            if (invoice == null) {
                result.put("success", false);
                result.put("message", "Invoice not found.");
                return result;
            }
            
            if (amount <= 0) {
                result.put("success", false);
                result.put("message", "Payment amount must be greater than 0.");
                return result;
            }
            
            if (amount > invoice.getBalance()) {
                result.put("success", false);
                result.put("message", "Payment amount exceeds invoice balance. Balance: $" + invoice.getBalance());
                result.put("invoiceBalance", invoice.getBalance());
                return result;
            }
            
            if ("Paid".equals(invoice.getStatus())) {
                result.put("success", false);
                result.put("message", "Invoice is already fully paid.");
                return result;
            }
            
            if (!validatePaymentMethod(paymentMethod)) {
                result.put("success", false);
                result.put("message", "Invalid payment method. Use: Cash, Card, Check, Bank Transfer, or Mobile Money.");
                return result;
            }
            
            // Create payment
            Payment payment = new Payment("Invoice", invoiceID, amount, paymentMethod, processedBy);
            payment.setNotes(notes);
            
            if (payment.create(conn)) {
                // Get updated invoice
                invoice = Invoice.findById(conn, invoiceID);
                
                result.put("success", true);
                result.put("message", "Payment processed successfully.");
                result.put("paymentID", payment.getPaymentID());
                result.put("amountPaid", amount);
                result.put("remainingBalance", invoice.getBalance());
                result.put("invoiceStatus", invoice.getStatus());
            } else {
                result.put("success", false);
                result.put("message", "Failed to process payment.");
            }
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Process full payment for invoice
     */
    public Map<String, Object> processFullPayment(int invoiceID, String paymentMethod,
                                                  String processedBy, String notes) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Invoice invoice = Invoice.findById(conn, invoiceID);
            
            if (invoice == null) {
                result.put("success", false);
                result.put("message", "Invoice not found.");
                return result;
            }
            
            if ("Paid".equals(invoice.getStatus())) {
                result.put("success", false);
                result.put("message", "Invoice is already fully paid.");
                return result;
            }
            
            if (!validatePaymentMethod(paymentMethod)) {
                result.put("success", false);
                result.put("message", "Invalid payment method.");
                return result;
            }
            
            double paymentAmount = invoice.getBalance();
            
            // Create payment
            Payment payment = new Payment("Invoice", invoiceID, paymentAmount, paymentMethod, processedBy);
            payment.setNotes(notes);
            
            if (payment.create(conn)) {
                result.put("success", true);
                result.put("message", "Full payment processed successfully.");
                result.put("paymentID", payment.getPaymentID());
                result.put("amountPaid", paymentAmount);
            } else {
                result.put("success", false);
                result.put("message", "Failed to process payment.");
            }
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Get payment history for invoice
     */
    public List<Payment> getPaymentHistory(int invoiceID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Payment.findByReference(conn, "Invoice", invoiceID);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get payments by date range
     */
    public List<Payment> getPaymentsByDateRange(Date startDate, Date endDate) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Payment.findByDateRange(conn, startDate, endDate);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get payments by method
     */
    public List<Payment> getPaymentsByMethod(String paymentMethod) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Payment.findByMethod(conn, paymentMethod);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get all payments
     */
    public List<Payment> getAllPayments() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Payment.findAll(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== SALES ANALYTICS ====================
    
    /**
     * Get sales summary for date range
     */
    public Map<String, Object> getSalesSummary(Date startDate, Date endDate) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT " +
                        "COUNT(*) as totalOrders, " +
                        "SUM(totalAmount) as totalRevenue, " +
                        "AVG(totalAmount) as averageOrderValue, " +
                        "SUM(CASE WHEN status='Completed' THEN 1 ELSE 0 END) as completedOrders, " +
                        "SUM(CASE WHEN status='Pending' THEN 1 ELSE 0 END) as pendingOrders, " +
                        "SUM(CASE WHEN status='Cancelled' THEN 1 ELSE 0 END) as cancelledOrders " +
                        "FROM SalesOrder " +
                        "WHERE orderDate BETWEEN ? AND ?";
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        result.put("success", true);
                        result.put("totalOrders", rs.getInt("totalOrders"));
                        result.put("totalRevenue", rs.getDouble("totalRevenue"));
                        result.put("averageOrderValue", rs.getDouble("averageOrderValue"));
                        result.put("completedOrders", rs.getInt("completedOrders"));
                        result.put("pendingOrders", rs.getInt("pendingOrders"));
                        result.put("cancelledOrders", rs.getInt("cancelledOrders"));
                    }
                }
            }
            
            // Get payment summary
            double totalPayments = Payment.getTotalPaymentsByType(conn, "Invoice", startDate, endDate);
            result.put("totalPaymentsReceived", totalPayments);
            
            // Get outstanding amount
            double outstandingAmount = Invoice.getTotalUnpaidAmount(conn);
            result.put("totalOutstanding", outstandingAmount);
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Get top customers by purchase amount
     */
    public List<Map<String, Object>> getTopCustomers(int limit, Date startDate, Date endDate) {
        List<Map<String, Object>> topCustomers = new ArrayList<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT c.customerID, c.customerName, c.customerType, " +
                        "COUNT(so.salesOrderID) as orderCount, " +
                        "SUM(so.totalAmount) as totalPurchase " +
                        "FROM Customer c " +
                        "JOIN SalesOrder so ON c.customerID = so.customerID " +
                        "WHERE so.orderDate BETWEEN ? AND ? AND so.status='Completed' " +
                        "GROUP BY c.customerID, c.customerName, c.customerType " +
                        "ORDER BY totalPurchase DESC " +
                        "LIMIT ?";
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                pstmt.setInt(3, limit);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> customer = new HashMap<>();
                        customer.put("customerID", rs.getInt("customerID"));
                        customer.put("customerName", rs.getString("customerName"));
                        customer.put("customerType", rs.getString("customerType"));
                        customer.put("orderCount", rs.getInt("orderCount"));
                        customer.put("totalPurchase", rs.getDouble("totalPurchase"));
                        topCustomers.add(customer);
                    }
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return topCustomers;
    }
    
    /**
     * Get top selling items
     */
    public List<Map<String, Object>> getTopSellingItems(int limit, Date startDate, Date endDate) {
        List<Map<String, Object>> topItems = new ArrayList<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT i.itemID, i.itemName, c.categoryName, " +
                        "SUM(soi.quantity) as totalQuantitySold, " +
                        "SUM(soi.totalPrice) as totalRevenue " +
                        "FROM Item i " +
                        "JOIN Category c ON i.categoryID = c.categoryID " +
                        "JOIN SalesOrderItem soi ON i.itemID = soi.itemID " +
                        "JOIN SalesOrder so ON soi.salesOrderID = so.salesOrderID " +
                        "WHERE so.orderDate BETWEEN ? AND ? AND so.status='Completed' " +
                        "GROUP BY i.itemID, i.itemName, c.categoryName " +
                        "ORDER BY totalQuantitySold DESC " +
                        "LIMIT ?";
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                pstmt.setInt(3, limit);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> item = new HashMap<>();
                        item.put("itemID", rs.getInt("itemID"));
                        item.put("itemName", rs.getString("itemName"));
                        item.put("categoryName", rs.getString("categoryName"));
                        item.put("totalQuantitySold", rs.getInt("totalQuantitySold"));
                        item.put("totalRevenue", rs.getDouble("totalRevenue"));
                        topItems.add(item);
                    }
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return topItems;
    }
}
