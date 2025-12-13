package Dao;
import Utils.DatabaseConnection;
import model.*;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * DAO for complete Customer management
 * Handles CRUD operations, validation, credit management, and customer analytics
 */
public class CustomerDAO {
    
    
    /**
     * Validate customer name format
     */
    public boolean validateCustomerName(String name) {
        if (name == null || name.trim().isEmpty()) {
            return false;
        }
        String trimmed = name.trim();
        return trimmed.length() >= 2 && trimmed.length() <= 200;
    }
    
    /**
     * Validate email format
     */
    public boolean validateEmail(String email) {
        if (email == null || email.trim().isEmpty()) {
            return true; // Email is optional
        }
        String emailRegex = "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$";
        return email.matches(emailRegex);
    }
    
    /**
     * Validate phone format
     */
    public boolean validatePhone(String phone) {
        if (phone == null || phone.trim().isEmpty()) {
            return false; // Phone is required
        }
        // Remove common separators
        String cleaned = phone.replaceAll("[\\s\\-\\(\\)]", "");
        // Check if contains only digits and + (for international)
        return cleaned.matches("^\\+?[0-9]{8,20}$");
    }
    
    /**
     * Validate customer type
     */
    public boolean validateCustomerType(String type) {
        if (type == null || type.trim().isEmpty()) {
            return false;
        }
        String[] validTypes = {"Individual", "Hospital", "Clinic", "Pharmacy", "Wholesale", "Government", "NGO", "Corporate"};
        for (String validType : validTypes) {
            if (validType.equalsIgnoreCase(type.trim())) {
                return true;
            }
        }
        return false;
    }
    
    /**
     * Validate credit limit
     */
    public boolean validateCreditLimit(double creditLimit) {
        return creditLimit >= 0 && creditLimit <= 10000000; // Max 10 million
    }
    
    /**
     * Format phone number
     */
    public String formatPhoneNumber(String phone) {
        if (phone == null) return null;
        // Remove all non-numeric characters except +
        return phone.replaceAll("[^0-9+]", "");
    }
    
    /**
     * Format email to lowercase
     */
    public String formatEmail(String email) {
        if (email == null || email.trim().isEmpty()) return null;
        return email.trim().toLowerCase();
    }
    
    /**
     * Format name (capitalize each word)
     */
    public String formatName(String name) {
        if (name == null || name.trim().isEmpty()) return null;
        
        String[] words = name.trim().split("\\s+");
        StringBuilder formatted = new StringBuilder();
        
        for (String word : words) {
            if (word.length() > 0) {
                formatted.append(Character.toUpperCase(word.charAt(0)))
                         .append(word.substring(1).toLowerCase())
                         .append(" ");
            }
        }
        
        return formatted.toString().trim();
    }
    
    /**
     * Check if customer exists
     */
    public boolean customerExists(int customerID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Customer customer = Customer.findById(conn, customerID);
            return customer != null;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Check if customer is active
     */
    public boolean isCustomerActive(int customerID) throws SQLException {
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
     * Check if customer name exists for another customer (for updates)
     */
    public boolean customerNameExistsForOther(String customerName, int excludeCustomerID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Customer existing = Customer.findByName(conn, customerName);
            return existing != null && existing.getCustomerID() != excludeCustomerID;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== CRUD OPERATIONS ====================
    
    /**
     * Create new customer with validation
     */
    public Map<String, Object> createCustomer(String customerName, String contactPerson,
                                              String email, String phone, String address,
                                              String customerType, double creditLimit,
                                              String paymentTerms) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Format inputs
            customerName = formatName(customerName);
            contactPerson = formatName(contactPerson);
            email = formatEmail(email);
            phone = formatPhoneNumber(phone);
            customerType = customerType != null ? customerType.trim() : "";
            address = address != null ? address.trim() : "";
            paymentTerms = paymentTerms != null ? paymentTerms.trim() : "";
            
            // Validation
            if (!validateCustomerName(customerName)) {
                result.put("success", false);
                result.put("message", "Invalid customer name. Name must be 2-200 characters.");
                return result;
            }
            
            if (!validatePhone(phone)) {
                result.put("success", false);
                result.put("message", "Invalid phone number. Must be 8-20 digits.");
                return result;
            }
            
            if (!validateEmail(email)) {
                result.put("success", false);
                result.put("message", "Invalid email format.");
                return result;
            }
            
            if (!validateCustomerType(customerType)) {
                result.put("success", false);
                result.put("message", "Invalid customer type. Valid types: Individual, Hospital, Clinic, Pharmacy, Wholesale, Government, NGO, Corporate.");
                return result;
            }
            
            if (!validateCreditLimit(creditLimit)) {
                result.put("success", false);
                result.put("message", "Invalid credit limit. Must be between 0 and 10,000,000.");
                return result;
            }
            
            if (customerNameExists(customerName)) {
                result.put("success", false);
                result.put("message", "Customer with this name already exists.");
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
                result.put("customer", customer);
            } else {
                result.put("success", false);
                result.put("message", "Failed to create customer. Database error.");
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
            // Check if customer exists
            if (!customerExists(customerID)) {
                result.put("success", false);
                result.put("message", "Customer not found.");
                return result;
            }
            
            // Format inputs
            customerName = formatName(customerName);
            contactPerson = formatName(contactPerson);
            email = formatEmail(email);
            phone = formatPhoneNumber(phone);
            customerType = customerType != null ? customerType.trim() : "";
            address = address != null ? address.trim() : "";
            paymentTerms = paymentTerms != null ? paymentTerms.trim() : "";
            
            // Validation
            if (!validateCustomerName(customerName)) {
                result.put("success", false);
                result.put("message", "Invalid customer name. Name must be 2-200 characters.");
                return result;
            }
            
            if (!validatePhone(phone)) {
                result.put("success", false);
                result.put("message", "Invalid phone number. Must be 8-20 digits.");
                return result;
            }
            
            if (!validateEmail(email)) {
                result.put("success", false);
                result.put("message", "Invalid email format.");
                return result;
            }
            
            if (!validateCustomerType(customerType)) {
                result.put("success", false);
                result.put("message", "Invalid customer type.");
                return result;
            }
            
            if (!validateCreditLimit(creditLimit)) {
                result.put("success", false);
                result.put("message", "Invalid credit limit. Must be between 0 and 10,000,000.");
                return result;
            }
            
            if (customerNameExistsForOther(customerName, customerID)) {
                result.put("success", false);
                result.put("message", "Another customer with this name already exists.");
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
                result.put("customer", customer);
            } else {
                result.put("success", false);
                result.put("message", "Failed to update customer. Database error.");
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
     * Deactivate customer (soft delete)
     */
    public Map<String, Object> deactivateCustomer(int customerID, String reason) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (!customerExists(customerID)) {
                result.put("success", false);
                result.put("message", "Customer not found.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            Customer customer = Customer.findById(conn, customerID);
            
            if (!customer.isActive()) {
                result.put("success", false);
                result.put("message", "Customer is already inactive.");
                return result;
            }
            
            // Check for pending orders or unpaid invoices
            int pendingOrders = getPendingOrdersCount(customerID);
            double outstandingBalance = customer.getOutstandingBalance(conn);
            
            if (pendingOrders > 0) {
                result.put("success", false);
                result.put("message", "Cannot deactivate customer with " + pendingOrders + " pending orders.");
                result.put("pendingOrders", pendingOrders);
                return result;
            }
            
            if (outstandingBalance > 0) {
                result.put("success", false);
                result.put("message", "Cannot deactivate customer with outstanding balance: $" + outstandingBalance);
                result.put("outstandingBalance", outstandingBalance);
                return result;
            }
            
            if (customer.delete(conn)) {
                result.put("success", true);
                result.put("message", "Customer deactivated successfully.");
                result.put("reason", reason);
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
     * Reactivate customer
     */
    public Map<String, Object> reactivateCustomer(int customerID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (!customerExists(customerID)) {
                result.put("success", false);
                result.put("message", "Customer not found.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            Customer customer = Customer.findById(conn, customerID);
            
            if (customer.isActive()) {
                result.put("success", false);
                result.put("message", "Customer is already active.");
                return result;
            }
            
            customer.setActive(true);
            
            if (customer.update(conn)) {
                result.put("success", true);
                result.put("message", "Customer reactivated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to reactivate customer.");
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
    
    // ==================== QUERY OPERATIONS ====================
    
    /**
     * Get customer by ID with full details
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
            
            // Get financial metrics
            int totalOrders = customer.getTotalOrders(conn);
            double totalPurchaseAmount = customer.getTotalPurchaseAmount(conn);
            double outstandingBalance = customer.getOutstandingBalance(conn);
            double availableCredit = customer.getCreditLimit() - outstandingBalance;
            
            // Get recent orders
            List<SalesOrder> recentOrders = SalesOrder.findByCustomer(conn, customerID);
            if (recentOrders.size() > 5) {
                recentOrders = recentOrders.subList(0, 5); // Get last 5 orders
            }
            
            result.put("success", true);
            result.put("customer", customer);
            result.put("totalOrders", totalOrders);
            result.put("totalPurchaseAmount", totalPurchaseAmount);
            result.put("outstandingBalance", outstandingBalance);
            result.put("availableCredit", availableCredit);
            result.put("creditUtilization", customer.getCreditLimit() > 0 ? 
                      (outstandingBalance / customer.getCreditLimit() * 100) : 0);
            result.put("recentOrders", recentOrders);
            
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
    public List<Customer> getAllActiveCustomers() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Customer.findAllActive(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get all customers (including inactive)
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
    public List<Customer> searchCustomersByName(String searchTerm) throws SQLException {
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
    
    /**
     * Get customers with outstanding balance
     */
    public List<Map<String, Object>> getCustomersWithOutstandingBalance() {
        List<Map<String, Object>> customers = new ArrayList<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT c.*, " +
                        "COALESCE(SUM(i.balance), 0) as outstandingBalance " +
                        "FROM Customer c " +
                        "LEFT JOIN Invoice i ON c.customerID = i.customerID " +
                        "AND i.status IN ('Unpaid', 'PartiallyPaid') " +
                        "WHERE c.isActive = true " +
                        "GROUP BY c.customerID " +
                        "HAVING COALESCE(SUM(i.balance), 0) > 0 " +
                        "ORDER BY outstandingBalance DESC";
            
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(sql)) {
                
                while (rs.next()) {
                    Map<String, Object> customerData = new HashMap<>();
                    customerData.put("customerID", rs.getInt("customerID"));
                    customerData.put("customerName", rs.getString("customerName"));
                    customerData.put("customerType", rs.getString("customerType"));
                    customerData.put("phone", rs.getString("phone"));
                    customerData.put("email", rs.getString("email"));
                    customerData.put("creditLimit", rs.getDouble("creditLimit"));
                    customerData.put("outstandingBalance", rs.getDouble("outstandingBalance"));
                    customers.add(customerData);
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return customers;
    }
    
    /**
     * Get customers exceeding credit limit
     */
    public List<Map<String, Object>> getCustomersExceedingCreditLimit() {
        List<Map<String, Object>> customers = new ArrayList<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT c.*, " +
                        "COALESCE(SUM(i.balance), 0) as outstandingBalance " +
                        "FROM Customer c " +
                        "LEFT JOIN Invoice i ON c.customerID = i.customerID " +
                        "AND i.status IN ('Unpaid', 'PartiallyPaid') " +
                        "WHERE c.isActive = true " +
                        "GROUP BY c.customerID " +
                        "HAVING COALESCE(SUM(i.balance), 0) > c.creditLimit " +
                        "ORDER BY (COALESCE(SUM(i.balance), 0) - c.creditLimit) DESC";
            
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(sql)) {
                
                while (rs.next()) {
                    Map<String, Object> customerData = new HashMap<>();
                    customerData.put("customerID", rs.getInt("customerID"));
                    customerData.put("customerName", rs.getString("customerName"));
                    customerData.put("customerType", rs.getString("customerType"));
                    customerData.put("phone", rs.getString("phone"));
                    customerData.put("creditLimit", rs.getDouble("creditLimit"));
                    double outstanding = rs.getDouble("outstandingBalance");
                    customerData.put("outstandingBalance", outstanding);
                    customerData.put("excessAmount", outstanding - rs.getDouble("creditLimit"));
                    customers.add(customerData);
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return customers;
    }
    
    // ==================== CREDIT MANAGEMENT ====================
    
    /**
     * Validate customer credit for new order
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
            
            if (!customer.isActive()) {
                result.put("valid", false);
                result.put("message", "Customer account is inactive.");
                return result;
            }
            
            double outstandingBalance = customer.getOutstandingBalance(conn);
            double totalExposure = outstandingBalance + orderAmount;
            double availableCredit = customer.getCreditLimit() - outstandingBalance;
            
            if (totalExposure > customer.getCreditLimit()) {
                result.put("valid", false);
                result.put("message", "Order exceeds credit limit. Available credit: $" + String.format("%.2f", availableCredit));
                result.put("creditLimit", customer.getCreditLimit());
                result.put("outstandingBalance", outstandingBalance);
                result.put("availableCredit", availableCredit);
                result.put("orderAmount", orderAmount);
                result.put("shortfall", totalExposure - customer.getCreditLimit());
            } else {
                result.put("valid", true);
                result.put("message", "Credit approved.");
                result.put("creditLimit", customer.getCreditLimit());
                result.put("outstandingBalance", outstandingBalance);
                result.put("availableCredit", availableCredit);
                result.put("orderAmount", orderAmount);
                result.put("remainingCredit", availableCredit - orderAmount);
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
     * Update customer credit limit
     */
    public Map<String, Object> updateCreditLimit(int customerID, double newCreditLimit, String updatedBy, String reason) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (!validateCreditLimit(newCreditLimit)) {
                result.put("success", false);
                result.put("message", "Invalid credit limit. Must be between 0 and 10,000,000.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            Customer customer = Customer.findById(conn, customerID);
            
            if (customer == null) {
                result.put("success", false);
                result.put("message", "Customer not found.");
                return result;
            }
            
            double oldCreditLimit = customer.getCreditLimit();
            customer.setCreditLimit(newCreditLimit);
            
            if (customer.update(conn)) {
                result.put("success", true);
                result.put("message", "Credit limit updated successfully.");
                result.put("oldCreditLimit", oldCreditLimit);
                result.put("newCreditLimit", newCreditLimit);
                result.put("updatedBy", updatedBy);
                result.put("reason", reason);
            } else {
                result.put("success", false);
                result.put("message", "Failed to update credit limit.");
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
    
    // ==================== ANALYTICS ====================
    
    /**
     * Get customer statistics
     */
    public Map<String, Object> getCustomerStatistics() {
        Map<String, Object> stats = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT " +
                        "COUNT(*) as totalCustomers, " +
                        "SUM(CASE WHEN isActive=true THEN 1 ELSE 0 END) as activeCustomers, " +
                        "SUM(CASE WHEN isActive=false THEN 1 ELSE 0 END) as inactiveCustomers, " +
                        "AVG(creditLimit) as avgCreditLimit " +
                        "FROM Customer";
            
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(sql)) {
                if (rs.next()) {
                    stats.put("totalCustomers", rs.getInt("totalCustomers"));
                    stats.put("activeCustomers", rs.getInt("activeCustomers"));
                    stats.put("inactiveCustomers", rs.getInt("inactiveCustomers"));
                    stats.put("avgCreditLimit", rs.getDouble("avgCreditLimit"));
                }
            }
            
            // Get total outstanding
            String outstandingSql = "SELECT COALESCE(SUM(balance), 0) as totalOutstanding " +
                                   "FROM Invoice WHERE status IN ('Unpaid', 'PartiallyPaid')";
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(outstandingSql)) {
                if (rs.next()) {
                    stats.put("totalOutstanding", rs.getDouble("totalOutstanding"));
                }
            }
            
            stats.put("success", true);
            
        } catch (SQLException e) {
            stats.put("success", false);
            stats.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return stats;
    }
    
    /**
     * Get customer purchase history summary
     */
    public Map<String, Object> getCustomerPurchaseHistory(int customerID, Date startDate, Date endDate) {
        Map<String, Object> history = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Customer customer = Customer.findById(conn, customerID);
            
            if (customer == null) {
                history.put("success", false);
                history.put("message", "Customer not found.");
                return history;
            }
            
            String sql = "SELECT " +
                        "COUNT(*) as orderCount, " +
                        "SUM(totalAmount) as totalPurchase, " +
                        "AVG(totalAmount) as avgOrderValue, " +
                        "MAX(orderDate) as lastOrderDate " +
                        "FROM SalesOrder " +
                        "WHERE customerID = ? AND orderDate BETWEEN ? AND ? " +
                        "AND status = 'Completed'";
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setInt(1, customerID);
                pstmt.setDate(2, startDate);
                pstmt.setDate(3, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        history.put("success", true);
                        history.put("customer", customer);
                        history.put("orderCount", rs.getInt("orderCount"));
                        history.put("totalPurchase", rs.getDouble("totalPurchase"));
                        history.put("avgOrderValue", rs.getDouble("avgOrderValue"));
                        history.put("lastOrderDate", rs.getDate("lastOrderDate"));
                        history.put("startDate", startDate);
                        history.put("endDate", endDate);
                    }
                }
            }
            
        } catch (SQLException e) {
            history.put("success", false);
            history.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return history;
    }
    
    // ==================== HELPER METHODS ====================
    
    /**
     * Get count of pending orders for customer
     */
    private int getPendingOrdersCount(int customerID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            String sql = "SELECT COUNT(*) FROM SalesOrder WHERE customerID=? AND status IN ('Pending', 'Approved')";
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setInt(1, customerID);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        return 0;
    }
}