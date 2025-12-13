package Dao;

import model.*;
import Utils.DatabaseConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Calendar;

/**
 * DAO for handling all batch-related operations
 * Manages Batch lifecycle, expiration tracking, and batch analytics
 */
public class BatchDAO {
    
    private StockDAO stockDAO = new StockDAO();
    
    
    /**
     * Validate batch number format (alphanumeric, dashes allowed)
     */
    public boolean validateBatchNumber(String batchNumber) {
        if (batchNumber == null || batchNumber.trim().isEmpty()) {
            return false;
        }
        // Allow alphanumeric and dashes, 3-100 characters
        return batchNumber.matches("^[A-Za-z0-9-]{3,100}$");
    }
    
    /**
     * Validate dates (manufacturing must be before expiration)
     */
    public boolean validateDates(Date manufacturingDate, Date expirationDate) {
        if (manufacturingDate == null || expirationDate == null) {
            return false;
        }
        return manufacturingDate.before(expirationDate);
    }
    
    /**
     * Check if batch number already exists
     */
    public boolean batchNumberExists(String batchNumber) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Batch.batchNumberExists(conn, batchNumber);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Validate batch belongs to item
     */
    public boolean validateBatchOwnership(int batchID, int itemID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Batch batch = Batch.findById(conn, batchID);
            return batch != null && batch.getItemID() == itemID;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Check if batch is expired
     */
    public boolean isBatchExpired(int batchID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Batch batch = Batch.findById(conn, batchID);
            return batch != null && batch.isExpired();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Validate price is positive
     */
    public boolean validatePrice(double price) {
        return price > 0;
    }
    
    /**
     * Validate quantity is positive
     */
    public boolean validateQuantity(int quantity) {
        return quantity > 0;
    }
    
    // ==================== BATCH CRUD OPERATIONS ====================
    
    /**
     * Create new batch
     */
    public Map<String, Object> createBatch(int itemID, String batchNumber,
                                           Date manufacturingDate, Date expirationDate,
                                           int initialQuantity, double purchasePrice,
                                           String storageConditions) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!stockDAO.validateItem(itemID)) {
                result.put("success", false);
                result.put("message", "Invalid or inactive item.");
                return result;
            }
            
            if (!validateBatchNumber(batchNumber)) {
                result.put("success", false);
                result.put("message", "Invalid batch number. Use 3-100 alphanumeric characters and dashes only.");
                return result;
            }
            
            if (batchNumberExists(batchNumber)) {
                result.put("success", false);
                result.put("message", "Batch number already exists.");
                return result;
            }
            
            if (!validateDates(manufacturingDate, expirationDate)) {
                result.put("success", false);
                result.put("message", "Invalid dates. Manufacturing date must be before expiration date.");
                return result;
            }
            
            if (!validateQuantity(initialQuantity)) {
                result.put("success", false);
                result.put("message", "Initial quantity must be greater than 0.");
                return result;
            }
            
            if (!validatePrice(purchasePrice)) {
                result.put("success", false);
                result.put("message", "Purchase price must be greater than 0.");
                return result;
            }
            
            // Check if expiration date is in the past
            Date today = new Date(System.currentTimeMillis());
            if (expirationDate.before(today)) {
                result.put("success", false);
                result.put("message", "Cannot create batch with expiration date in the past.");
                return result;
            }
            
            // Create batch
            conn = DatabaseConnection.getConnection();
            Batch batch = new Batch(itemID, batchNumber, manufacturingDate, 
                                   expirationDate, initialQuantity, purchasePrice);
            batch.setStorageConditions(storageConditions);
            
            if (batch.create(conn)) {
                result.put("success", true);
                result.put("message", "Batch created successfully.");
                result.put("batchID", batch.getBatchID());
                result.put("batchNumber", batch.getBatchNumber());
                result.put("daysUntilExpiration", batch.getDaysUntilExpiration());
                
                // Generate alert if expiring soon
                if (batch.getDaysUntilExpiration() <= 90) {
                    stockDAO.generateSystemAlerts(90);
                }
            } else {
                result.put("success", false);
                result.put("message", "Failed to create batch.");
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
     * Update batch information
     */
    public Map<String, Object> updateBatch(int batchID, String batchNumber,
                                          Date manufacturingDate, Date expirationDate,
                                          int quantity, double purchasePrice,
                                          String storageConditions) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Batch batch = Batch.findById(conn, batchID);
            
            if (batch == null) {
                result.put("success", false);
                result.put("message", "Batch not found.");
                return result;
            }
            
            // Validate batch number if changed
            if (!batch.getBatchNumber().equals(batchNumber)) {
                if (!validateBatchNumber(batchNumber)) {
                    result.put("success", false);
                    result.put("message", "Invalid batch number format.");
                    return result;
                }
                
                if (batchNumberExists(batchNumber)) {
                    result.put("success", false);
                    result.put("message", "Batch number already exists.");
                    return result;
                }
            }
            
            if (!validateDates(manufacturingDate, expirationDate)) {
                result.put("success", false);
                result.put("message", "Invalid dates.");
                return result;
            }
            
            if (!validateQuantity(quantity)) {
                result.put("success", false);
                result.put("message", "Quantity must be greater than 0.");
                return result;
            }
            
            if (!validatePrice(purchasePrice)) {
                result.put("success", false);
                result.put("message", "Purchase price must be greater than 0.");
                return result;
            }
            
            // Update batch
            batch.setBatchNumber(batchNumber);
            batch.setManufacturingDate(manufacturingDate);
            batch.setExpirationDate(expirationDate);
            batch.setQuantity(quantity);
            batch.setPurchasePrice(purchasePrice);
            batch.setStorageConditions(storageConditions);
            
            if (batch.update(conn)) {
                result.put("success", true);
                result.put("message", "Batch updated successfully.");
                result.put("daysUntilExpiration", batch.getDaysUntilExpiration());
                result.put("isExpired", batch.isExpired());
            } else {
                result.put("success", false);
                result.put("message", "Failed to update batch.");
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
     * Delete batch (only if no stock exists)
     */
    public Map<String, Object> deleteBatch(int batchID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Batch batch = Batch.findById(conn, batchID);
            
            if (batch == null) {
                result.put("success", false);
                result.put("message", "Batch not found.");
                return result;
            }
            
            // Check if batch has stock
            int currentStock = batch.getCurrentStockQuantity(conn);
            if (currentStock > 0) {
                result.put("success", false);
                result.put("message", "Cannot delete batch with existing stock. Current stock: " + currentStock);
                return result;
            }
            
            if (batch.delete(conn)) {
                result.put("success", true);
                result.put("message", "Batch deleted successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to delete batch.");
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
    
    // ==================== BATCH QUERY OPERATIONS ====================
    
    /**
     * Get batch details with stock information
     */
    public Map<String, Object> getBatchDetails(int batchID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Batch batch = Batch.findById(conn, batchID);
            
            if (batch == null) {
                result.put("success", false);
                result.put("message", "Batch not found.");
                return result;
            }
            
            Item item = Item.findById(conn, batch.getItemID());
            int currentStock = batch.getCurrentStockQuantity(conn);
            List<Stock> stockLocations = Stock.findByBatch(conn, batchID);
            
            result.put("success", true);
            result.put("batch", batch);
            result.put("item", item);
            result.put("currentStock", currentStock);
            result.put("stockLocations", stockLocations);
            result.put("isExpired", batch.isExpired());
            result.put("daysUntilExpiration", batch.getDaysUntilExpiration());
            result.put("expirationStatus", getExpirationStatus(batch));
            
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
     * Get batches by item
     */
    public Map<String, Object> getBatchesByItem(int itemID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (!stockDAO.validateItem(itemID)) {
                result.put("success", false);
                result.put("message", "Invalid or inactive item.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            List<Batch> batches = Batch.findByItem(conn, itemID);
            Item item = Item.findById(conn, itemID);
            
            // Add stock info to each batch
            List<Map<String, Object>> batchesWithStock = new ArrayList<>();
            for (Batch batch : batches) {
                Map<String, Object> batchInfo = new HashMap<>();
                batchInfo.put("batch", batch);
                batchInfo.put("currentStock", batch.getCurrentStockQuantity(conn));
                batchInfo.put("isExpired", batch.isExpired());
                batchInfo.put("daysUntilExpiration", batch.getDaysUntilExpiration());
                batchInfo.put("expirationStatus", getExpirationStatus(batch));
                batchesWithStock.add(batchInfo);
            }
            
            result.put("success", true);
            result.put("item", item);
            result.put("batches", batchesWithStock);
            result.put("totalBatches", batches.size());
            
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
     * Get all batches with pagination
     */
    public Map<String, Object> getAllBatches(int page, int pageSize) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            // Get total count
            String countSql = "SELECT COUNT(*) FROM Batch";
            int totalBatches = 0;
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(countSql)) {
                if (rs.next()) {
                    totalBatches = rs.getInt(1);
                }
            }
            
            // Get paginated batches
            int offset = (page - 1) * pageSize;
            String sql = "SELECT * FROM Batch ORDER BY expirationDate LIMIT ? OFFSET ?";
            List<Map<String, Object>> batchesWithInfo = new ArrayList<>();
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setInt(1, pageSize);
                pstmt.setInt(2, offset);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Batch batch = mapResultSetToBatch(rs);
                        Map<String, Object> batchInfo = new HashMap<>();
                        batchInfo.put("batch", batch);
                        batchInfo.put("currentStock", batch.getCurrentStockQuantity(conn));
                        batchInfo.put("isExpired", batch.isExpired());
                        batchInfo.put("daysUntilExpiration", batch.getDaysUntilExpiration());
                        batchInfo.put("expirationStatus", getExpirationStatus(batch));
                        batchesWithInfo.add(batchInfo);
                    }
                }
            }
            
            int totalPages = (int) Math.ceil((double) totalBatches / pageSize);
            
            result.put("success", true);
            result.put("batches", batchesWithInfo);
            result.put("currentPage", page);
            result.put("pageSize", pageSize);
            result.put("totalBatches", totalBatches);
            result.put("totalPages", totalPages);
            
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
     * Get batches expiring soon
     */
    public Map<String, Object> getBatchesExpiringSoon(int daysAhead) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            List<Batch> batches = Batch.findExpiringSoon(conn, daysAhead);
            
            List<Map<String, Object>> batchesWithInfo = new ArrayList<>();
            for (Batch batch : batches) {
                Map<String, Object> batchInfo = new HashMap<>();
                batchInfo.put("batch", batch);
                batchInfo.put("item", Item.findById(conn, batch.getItemID()));
                batchInfo.put("currentStock", batch.getCurrentStockQuantity(conn));
                batchInfo.put("daysUntilExpiration", batch.getDaysUntilExpiration());
                batchInfo.put("expirationStatus", getExpirationStatus(batch));
                batchesWithInfo.add(batchInfo);
            }
            
            result.put("success", true);
            result.put("batches", batchesWithInfo);
            result.put("totalBatches", batches.size());
            result.put("daysAhead", daysAhead);
            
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
     * Get expired batches
     */
    public Map<String, Object> getExpiredBatches() {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            List<Batch> batches = Batch.findExpired(conn);
            
            List<Map<String, Object>> batchesWithInfo = new ArrayList<>();
            double totalExpiredValue = 0;
            int totalExpiredStock = 0;
            
            for (Batch batch : batches) {
                int currentStock = batch.getCurrentStockQuantity(conn);
                double batchValue = currentStock * batch.getPurchasePrice();
                
                Map<String, Object> batchInfo = new HashMap<>();
                batchInfo.put("batch", batch);
                batchInfo.put("item", Item.findById(conn, batch.getItemID()));
                batchInfo.put("currentStock", currentStock);
                batchInfo.put("batchValue", batchValue);
                batchInfo.put("daysOverdue", -batch.getDaysUntilExpiration());
                batchesWithInfo.add(batchInfo);
                
                totalExpiredValue += batchValue;
                totalExpiredStock += currentStock;
            }
            
            result.put("success", true);
            result.put("batches", batchesWithInfo);
            result.put("totalBatches", batches.size());
            result.put("totalExpiredStock", totalExpiredStock);
            result.put("totalExpiredValue", totalExpiredValue);
            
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
     * Search batches by batch number
     */
    public Map<String, Object> searchBatches(String searchTerm) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT * FROM Batch WHERE batchNumber ILIKE ? ORDER BY expirationDate";
            List<Map<String, Object>> batchesWithInfo = new ArrayList<>();
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setString(1, "%" + searchTerm + "%");
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Batch batch = mapResultSetToBatch(rs);
                        Map<String, Object> batchInfo = new HashMap<>();
                        batchInfo.put("batch", batch);
                        batchInfo.put("item", Item.findById(conn, batch.getItemID()));
                        batchInfo.put("currentStock", batch.getCurrentStockQuantity(conn));
                        batchInfo.put("isExpired", batch.isExpired());
                        batchInfo.put("daysUntilExpiration", batch.getDaysUntilExpiration());
                        batchesWithInfo.add(batchInfo);
                    }
                }
            }
            
            result.put("success", true);
            result.put("batches", batchesWithInfo);
            result.put("totalResults", batchesWithInfo.size());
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
    
    // ==================== BATCH ANALYTICS ====================
    
    /**
     * Get batch expiration summary
     */
    public Map<String, Object> getExpirationSummary() {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT " +
                        "COUNT(*) as totalBatches, " +
                        "SUM(CASE WHEN expirationDate < CURRENT_DATE THEN 1 ELSE 0 END) as expired, " +
                        "SUM(CASE WHEN expirationDate BETWEEN CURRENT_DATE AND CURRENT_DATE + 7 THEN 1 ELSE 0 END) as expiring7Days, " +
                        "SUM(CASE WHEN expirationDate BETWEEN CURRENT_DATE AND CURRENT_DATE + 30 THEN 1 ELSE 0 END) as expiring30Days, " +
                        "SUM(CASE WHEN expirationDate BETWEEN CURRENT_DATE AND CURRENT_DATE + 90 THEN 1 ELSE 0 END) as expiring90Days " +
                        "FROM Batch";
            
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(sql)) {
                if (rs.next()) {
                    result.put("success", true);
                    result.put("totalBatches", rs.getInt("totalBatches"));
                    result.put("expired", rs.getInt("expired"));
                    result.put("expiring7Days", rs.getInt("expiring7Days"));
                    result.put("expiring30Days", rs.getInt("expiring30Days"));
                    result.put("expiring90Days", rs.getInt("expiring90Days"));
                }
            }
            
            // Calculate expired stock value
            List<Batch> expiredBatches = Batch.findExpired(conn);
            double expiredValue = 0;
            for (Batch batch : expiredBatches) {
                int stock = batch.getCurrentStockQuantity(conn);
                expiredValue += stock * batch.getPurchasePrice();
            }
            result.put("expiredStockValue", expiredValue);
            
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
     * Get batch statistics by item
     */
    public Map<String, Object> getBatchStatsByItem(int itemID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            List<Batch> batches = Batch.findByItem(conn, itemID);
            
            int totalBatches = batches.size();
            int activeBatches = 0;
            int expiredBatches = 0;
            int totalStock = 0;
            double avgDaysToExpiry = 0;
            
            for (Batch batch : batches) {
                int stock = batch.getCurrentStockQuantity(conn);
                totalStock += stock;
                
                if (batch.isExpired()) {
                    expiredBatches++;
                } else {
                    activeBatches++;
                    avgDaysToExpiry += batch.getDaysUntilExpiration();
                }
            }
            
            if (activeBatches > 0) {
                avgDaysToExpiry = avgDaysToExpiry / activeBatches;
            }
            
            result.put("success", true);
            result.put("itemID", itemID);
            result.put("totalBatches", totalBatches);
            result.put("activeBatches", activeBatches);
            result.put("expiredBatches", expiredBatches);
            result.put("totalStock", totalStock);
            result.put("avgDaysToExpiry", (int) avgDaysToExpiry);
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    // ==================== HELPER METHODS ====================
    
    /**
     * Get expiration status text
     */
    private String getExpirationStatus(Batch batch) {
        if (batch.isExpired()) {
            return "EXPIRED";
        }
        
        int days = batch.getDaysUntilExpiration();
        if (days <= 7) {
            return "CRITICAL - Expires in " + days + " days";
        } else if (days <= 30) {
            return "WARNING - Expires in " + days + " days";
        } else if (days <= 90) {
            return "ATTENTION - Expires in " + days + " days";
        } else {
            return "GOOD - Expires in " + days + " days";
        }
    }
    
    /**
     * Map ResultSet to Batch object
     */
    private Batch mapResultSetToBatch(ResultSet rs) throws SQLException {
        Batch batch = new Batch();
        batch.setBatchID(rs.getInt("batchID"));
        batch.setItemID(rs.getInt("itemID"));
        batch.setBatchNumber(rs.getString("batchNumber"));
        batch.setManufacturingDate(rs.getDate("manufacturingDate"));
        batch.setExpirationDate(rs.getDate("expirationDate"));
        batch.setQuantity(rs.getInt("quantity"));
        batch.setPurchasePrice(rs.getDouble("purchasePrice"));
        batch.setStorageConditions(rs.getString("storageConditions"));
        batch.setCreatedDate(rs.getTimestamp("createdDate"));
        return batch;
    }
}