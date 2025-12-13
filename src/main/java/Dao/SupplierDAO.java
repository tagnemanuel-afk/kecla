package Dao;
import model.Supplier;
import Utils.DatabaseConnection;

import java.sql.*;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
public class SupplierDAO {
	  /**
     * Validate supplier exists and is active
     */
    public boolean validateSupplier(int supplierID) {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Supplier supplier = Supplier.findById(conn, supplierID);
            return supplier != null && supplier.isActive();
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Validate supplier name format
     */
    public boolean validateSupplierName(String name) {
        if (name == null || name.trim().isEmpty()) {
            return false;
        }
        String trimmedName = name.trim();
        return trimmedName.length() >= 2 && trimmedName.length() <= 200;
    }
    
    /**
     * Validate email format
     */
    public boolean validateEmail(String email) {
        if (email == null || email.trim().isEmpty()) {
            return true; // Email is optional
        }
        String emailRegex = "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$";
        return email.trim().matches(emailRegex);
    }
    
    /**
     * Validate phone format
     */
    public boolean validatePhone(String phone) {
        if (phone == null || phone.trim().isEmpty()) {
            return true; // Phone is optional but recommended
        }
        String trimmed = phone.trim().replaceAll("[\\s()-]", "");
        return trimmed.length() >= 8 && trimmed.length() <= 20 && trimmed.matches("\\+?\\d+");
    }
    
    /**
     * Validate lead time days
     */
    public boolean validateLeadTime(int leadTimeDays) {
        return leadTimeDays >= 0 && leadTimeDays <= 365;
    }
    
    /**
     * Validate rating
     */
    public boolean validateRating(double rating) {
        return rating >= 0.0 && rating <= 5.0;
    }
    
    /**
     * Check if supplier name already exists
     */
    public boolean supplierNameExists(String supplierName) {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Supplier.nameExists(conn, supplierName);
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Check if supplier name exists for another supplier (for updates)
     */
    public boolean supplierNameExistsForOther(String supplierName, int currentSupplierID) {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Supplier supplier = Supplier.findByName(conn, supplierName);
            return supplier != null && supplier.getSupplierID() != currentSupplierID;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Format phone number (remove spaces and special characters except +)
     */
    public String formatPhone(String phone) {
        if (phone == null || phone.trim().isEmpty()) {
            return phone;
        }
        return phone.trim().replaceAll("[\\s()-]", "");
    }
    
    /**
     * Format email (trim and lowercase)
     */
    public String formatEmail(String email) {
        if (email == null || email.trim().isEmpty()) {
            return email;
        }
        return email.trim().toLowerCase();
    }
    
    // ==================== CRUD OPERATIONS ====================
    
    /**
     * Create new supplier with full validation
     */
    public Map<String, Object> createSupplier(String supplierName, String contactPerson,
                                              String email, String phone, String address,
                                              int leadTimeDays, String paymentTerms) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateSupplierName(supplierName)) {
                result.put("success", false);
                result.put("message", "Invalid supplier name. Name must be between 2 and 200 characters.");
                return result;
            }
            
            if (!validateEmail(email)) {
                result.put("success", false);
                result.put("message", "Invalid email format.");
                return result;
            }
            
            if (!validatePhone(phone)) {
                result.put("success", false);
                result.put("message", "Invalid phone format. Phone must be 8-20 digits.");
                return result;
            }
            
            if (!validateLeadTime(leadTimeDays)) {
                result.put("success", false);
                result.put("message", "Invalid lead time. Must be between 0 and 365 days.");
                return result;
            }
            
            if (supplierNameExists(supplierName)) {
                result.put("success", false);
                result.put("message", "Supplier with this name already exists.");
                return result;
            }
            
            // Format data
            String formattedEmail = formatEmail(email);
            String formattedPhone = formatPhone(phone);
            String trimmedName = supplierName.trim();
            
            // Create supplier
            conn = DatabaseConnection.getConnection();
            Supplier supplier = new Supplier(trimmedName, contactPerson, formattedPhone);
            supplier.setEmail(formattedEmail);
            supplier.setAddress(address != null ? address.trim() : null);
            supplier.setLeadTimeDays(leadTimeDays);
            supplier.setPaymentTerms(paymentTerms != null ? paymentTerms.trim() : null);
            supplier.setRating(0.0); // Initial rating
            
            if (supplier.create(conn)) {
                result.put("success", true);
                result.put("message", "Supplier created successfully.");
                result.put("supplierID", supplier.getSupplierID());
                result.put("supplier", supplier);
            } else {
                result.put("success", false);
                result.put("message", "Failed to create supplier. Database error.");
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
     * Update supplier information with validation
     */
    public Map<String, Object> updateSupplier(int supplierID, String supplierName,
                                              String contactPerson, String email, String phone,
                                              String address, int leadTimeDays, double rating,
                                              String paymentTerms) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateSupplier(supplierID)) {
                result.put("success", false);
                result.put("message", "Supplier not found or inactive.");
                return result;
            }
            
            if (!validateSupplierName(supplierName)) {
                result.put("success", false);
                result.put("message", "Invalid supplier name. Name must be between 2 and 200 characters.");
                return result;
            }
            
            if (!validateEmail(email)) {
                result.put("success", false);
                result.put("message", "Invalid email format.");
                return result;
            }
            
            if (!validatePhone(phone)) {
                result.put("success", false);
                result.put("message", "Invalid phone format. Phone must be 8-20 digits.");
                return result;
            }
            
            if (!validateLeadTime(leadTimeDays)) {
                result.put("success", false);
                result.put("message", "Invalid lead time. Must be between 0 and 365 days.");
                return result;
            }
            
            if (!validateRating(rating)) {
                result.put("success", false);
                result.put("message", "Invalid rating. Must be between 0.0 and 5.0.");
                return result;
            }
            
            if (supplierNameExistsForOther(supplierName, supplierID)) {
                result.put("success", false);
                result.put("message", "Another supplier with this name already exists.");
                return result;
            }
            
            // Format data
            String formattedEmail = formatEmail(email);
            String formattedPhone = formatPhone(phone);
            String trimmedName = supplierName.trim();
            
            // Update supplier
            conn = DatabaseConnection.getConnection();
            Supplier supplier = Supplier.findById(conn, supplierID);
            
            supplier.setSupplierName(trimmedName);
            supplier.setContactPerson(contactPerson != null ? contactPerson.trim() : null);
            supplier.setEmail(formattedEmail);
            supplier.setPhone(formattedPhone);
            supplier.setAddress(address != null ? address.trim() : null);
            supplier.setLeadTimeDays(leadTimeDays);
            supplier.setRating(rating);
            supplier.setPaymentTerms(paymentTerms != null ? paymentTerms.trim() : null);
            
            if (supplier.update(conn)) {
                result.put("success", true);
                result.put("message", "Supplier updated successfully.");
                result.put("supplier", supplier);
            } else {
                result.put("success", false);
                result.put("message", "Failed to update supplier. Database error.");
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
     * Deactivate supplier (soft delete)
     */
    public Map<String, Object> deactivateSupplier(int supplierID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Supplier supplier = Supplier.findById(conn, supplierID);
            
            if (supplier == null) {
                result.put("success", false);
                result.put("message", "Supplier not found.");
                return result;
            }
            
            if (!supplier.isActive()) {
                result.put("success", false);
                result.put("message", "Supplier is already inactive.");
                return result;
            }
            
            // Check if supplier has pending purchase orders
            String sql = "SELECT COUNT(*) FROM PurchaseOrder WHERE supplierID=? AND status IN ('Pending', 'Approved')";
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setInt(1, supplierID);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next() && rs.getInt(1) > 0) {
                        result.put("success", false);
                        result.put("message", "Cannot deactivate supplier with pending or approved purchase orders.");
                        result.put("pendingOrders", rs.getInt(1));
                        return result;
                    }
                }
            }
            
            if (supplier.delete(conn)) {
                result.put("success", true);
                result.put("message", "Supplier deactivated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to deactivate supplier.");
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
     * Reactivate supplier
     */
    public Map<String, Object> reactivateSupplier(int supplierID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Supplier supplier = Supplier.findById(conn, supplierID);
            
            if (supplier == null) {
                result.put("success", false);
                result.put("message", "Supplier not found.");
                return result;
            }
            
            if (supplier.isActive()) {
                result.put("success", false);
                result.put("message", "Supplier is already active.");
                return result;
            }
            
            supplier.setActive(true);
            if (supplier.update(conn)) {
                result.put("success", true);
                result.put("message", "Supplier reactivated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to reactivate supplier.");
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
     * Get supplier by ID
     */
    public Map<String, Object> getSupplierById(int supplierID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Supplier supplier = Supplier.findById(conn, supplierID);
            
            if (supplier == null) {
                result.put("success", false);
                result.put("message", "Supplier not found.");
            } else {
                result.put("success", true);
                result.put("supplier", supplier);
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
     * Get supplier with performance metrics
     */
    public Map<String, Object> getSupplierDetails(int supplierID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Supplier supplier = Supplier.findById(conn, supplierID);
            
            if (supplier == null) {
                result.put("success", false);
                result.put("message", "Supplier not found.");
                return result;
            }
            
            // Get performance metrics
            int totalOrders = supplier.getTotalPurchaseOrders(conn);
            double totalPurchaseAmount = supplier.getTotalPurchaseAmount(conn);
            
            // Get order status breakdown
            String sql = "SELECT status, COUNT(*) as count FROM PurchaseOrder WHERE supplierID=? GROUP BY status";
            Map<String, Integer> ordersByStatus = new HashMap<>();
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setInt(1, supplierID);
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        ordersByStatus.put(rs.getString("status"), rs.getInt("count"));
                    }
                }
            }
            
            // Get last order date
            sql = "SELECT MAX(orderDate) as lastOrderDate FROM PurchaseOrder WHERE supplierID=?";
            Timestamp lastOrderDate = null;
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setInt(1, supplierID);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        lastOrderDate = rs.getTimestamp("lastOrderDate");
                    }
                }
            }
            
            // Calculate average order value
            double avgOrderValue = totalOrders > 0 ? totalPurchaseAmount / totalOrders : 0.0;
            
            result.put("success", true);
            result.put("supplier", supplier);
            result.put("totalOrders", totalOrders);
            result.put("totalPurchaseAmount", totalPurchaseAmount);
            result.put("averageOrderValue", avgOrderValue);
            result.put("ordersByStatus", ordersByStatus);
            result.put("lastOrderDate", lastOrderDate);
            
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
     * Get all suppliers
     */
    public Map<String, Object> getAllSuppliers(boolean activeOnly) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            List<Supplier> suppliers;
            
            if (activeOnly) {
                suppliers = Supplier.findAllActive(conn);
            } else {
                suppliers = Supplier.findAll(conn);
            }
            
            result.put("success", true);
            result.put("suppliers", suppliers);
            result.put("count", suppliers.size());
            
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
     * Get suppliers by minimum rating
     */
    public Map<String, Object> getSuppliersByRating(double minRating) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (!validateRating(minRating)) {
                result.put("success", false);
                result.put("message", "Invalid rating. Must be between 0.0 and 5.0.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            List<Supplier> suppliers = Supplier.findByRating(conn, minRating);
            
            result.put("success", true);
            result.put("suppliers", suppliers);
            result.put("count", suppliers.size());
            result.put("minRating", minRating);
            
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
     * Search suppliers by name
     */
    public Map<String, Object> searchSuppliers(String searchTerm) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (searchTerm == null || searchTerm.trim().isEmpty()) {
                result.put("success", false);
                result.put("message", "Search term cannot be empty.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            String sql = "SELECT * FROM Supplier WHERE supplierName ILIKE ? AND isActive=true ORDER BY supplierName";
            List<Supplier> suppliers = new java.util.ArrayList<>();
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setString(1, "%" + searchTerm.trim() + "%");
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Supplier supplier = new Supplier();
                        supplier.setSupplierID(rs.getInt("supplierID"));
                        supplier.setSupplierName(rs.getString("supplierName"));
                        supplier.setContactPerson(rs.getString("contactPerson"));
                        supplier.setEmail(rs.getString("email"));
                        supplier.setPhone(rs.getString("phone"));
                        supplier.setAddress(rs.getString("address"));
                        supplier.setLeadTimeDays(rs.getInt("leadTimeDays"));
                        supplier.setRating(rs.getDouble("rating"));
                        supplier.setPaymentTerms(rs.getString("paymentTerms"));
                        supplier.setActive(rs.getBoolean("isActive"));
                        supplier.setCreatedDate(rs.getTimestamp("createdDate"));
                        suppliers.add(supplier);
                    }
                }
            }
            
            result.put("success", true);
            result.put("suppliers", suppliers);
            result.put("count", suppliers.size());
            result.put("searchTerm", searchTerm);
            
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
     * Update supplier rating
     */
    public Map<String, Object> updateSupplierRating(int supplierID, double newRating) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (!validateSupplier(supplierID)) {
                result.put("success", false);
                result.put("message", "Supplier not found or inactive.");
                return result;
            }
            
            if (!validateRating(newRating)) {
                result.put("success", false);
                result.put("message", "Invalid rating. Must be between 0.0 and 5.0.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            Supplier supplier = Supplier.findById(conn, supplierID);
            supplier.setRating(newRating);
            
            if (supplier.update(conn)) {
                result.put("success", true);
                result.put("message", "Supplier rating updated successfully.");
                result.put("newRating", newRating);
            } else {
                result.put("success", false);
                result.put("message", "Failed to update supplier rating.");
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
     * Get supplier performance summary
     */
    public Map<String, Object> getSupplierPerformanceSummary(Date startDate, Date endDate) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT s.supplierID, s.supplierName, s.rating, " +
                        "COUNT(po.orderID) as orderCount, " +
                        "SUM(po.totalAmount) as totalAmount, " +
                        "AVG(po.totalAmount) as avgOrderValue " +
                        "FROM Supplier s " +
                        "LEFT JOIN PurchaseOrder po ON s.supplierID = po.supplierID " +
                        "WHERE s.isActive=true " +
                        "AND (po.orderDate BETWEEN ? AND ? OR po.orderDate IS NULL) " +
                        "GROUP BY s.supplierID, s.supplierName, s.rating " +
                        "ORDER BY totalAmount DESC";
            
            List<Map<String, Object>> supplierStats = new java.util.ArrayList<>();
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> stat = new HashMap<>();
                        stat.put("supplierID", rs.getInt("supplierID"));
                        stat.put("supplierName", rs.getString("supplierName"));
                        stat.put("rating", rs.getDouble("rating"));
                        stat.put("orderCount", rs.getInt("orderCount"));
                        stat.put("totalAmount", rs.getDouble("totalAmount"));
                        stat.put("avgOrderValue", rs.getDouble("avgOrderValue"));
                        supplierStats.add(stat);
                    }
                }
            }
            
            result.put("success", true);
            result.put("supplierStats", supplierStats);
            result.put("count", supplierStats.size());
            result.put("startDate", startDate);
            result.put("endDate", endDate);
            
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
     * Get top suppliers by purchase amount
     */
    public Map<String, Object> getTopSuppliers(int limit, Date startDate, Date endDate) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (limit <= 0) {
                result.put("success", false);
                result.put("message", "Limit must be greater than 0.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT s.supplierID, s.supplierName, s.contactPerson, s.rating, " +
                        "COUNT(po.orderID) as orderCount, " +
                        "SUM(po.totalAmount) as totalPurchase " +
                        "FROM Supplier s " +
                        "JOIN PurchaseOrder po ON s.supplierID = po.supplierID " +
                        "WHERE po.orderDate BETWEEN ? AND ? " +
                        "AND po.status IN ('Approved', 'Received') " +
                        "GROUP BY s.supplierID, s.supplierName, s.contactPerson, s.rating " +
                        "ORDER BY totalPurchase DESC " +
                        "LIMIT ?";
            
            List<Map<String, Object>> topSuppliers = new java.util.ArrayList<>();
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                pstmt.setInt(3, limit);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> supplier = new HashMap<>();
                        supplier.put("supplierID", rs.getInt("supplierID"));
                        supplier.put("supplierName", rs.getString("supplierName"));
                        supplier.put("contactPerson", rs.getString("contactPerson"));
                        supplier.put("rating", rs.getDouble("rating"));
                        supplier.put("orderCount", rs.getInt("orderCount"));
                        supplier.put("totalPurchase", rs.getDouble("totalPurchase"));
                        topSuppliers.add(supplier);
                    }
                }
            }
            
            result.put("success", true);
            result.put("topSuppliers", topSuppliers);
            result.put("count", topSuppliers.size());
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
}
