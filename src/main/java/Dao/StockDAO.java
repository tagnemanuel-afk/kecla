package Dao;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import Utils.DatabaseConnection;
import model.*;
/**
 * DAO for handling all stock-related operations
 * Manages Stock, StockEntry, StockDispatch, StockMovement, and StockAdjustment
 */
public class StockDAO {
    
    /**
     * Validate item exists and is active
     */
    public boolean validateItem(int itemID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Item item = Item.findById(conn, itemID);
            return item != null && item.isActive();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Validate batch exists and belongs to item
     */
    public boolean validateBatch(int batchID, int itemID) throws SQLException {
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
     * Validate location exists and is active
     */
    public boolean validateLocation(int locationID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Location location = Location.findById(conn, locationID);
            return location != null && location.isActive();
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
     * Check if sufficient stock is available
     */
    public boolean checkStockAvailability(int itemID, int batchID, int locationID, int requiredQty) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Stock.checkAvailability(conn, itemID, batchID, locationID, requiredQty);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get available quantity for item at location
     */
    public int getAvailableQuantity(int itemID, int batchID, int locationID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Stock stock = Stock.findByItemBatchLocation(conn, itemID, batchID, locationID);
            return stock != null ? stock.getQuantity() : 0;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get total available quantity for item across all locations
     */
    public int getTotalAvailableQuantity(int itemID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Stock.getTotalQuantityByItem(conn, itemID);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Validate quantity is positive
     */
    public boolean validateQuantity(int quantity) {
        return quantity > 0;
    }
    
    /**
     * Validate price is positive
     */
    public boolean validatePrice(double price) {
        return price > 0;
    }
    
    // ==================== STOCK ENTRY OPERATIONS ====================
    
    /**
     * Process stock entry (receiving stock from supplier)
     */
    public Map<String, Object> processStockEntry(int supplierID, int itemID, int batchID, 
                                                   int locationID, int quantity, double unitPrice, 
                                                   String receivedBy, String notes) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateQuantity(quantity)) {
                result.put("success", false);
                result.put("message", "Invalid quantity. Quantity must be greater than 0.");
                return result;
            }
            
            if (!validatePrice(unitPrice)) {
                result.put("success", false);
                result.put("message", "Invalid unit price. Price must be greater than 0.");
                return result;
            }
            
            if (!validateItem(itemID)) {
                result.put("success", false);
                result.put("message", "Invalid or inactive item.");
                return result;
            }
            
            if (!validateBatch(batchID, itemID)) {
                result.put("success", false);
                result.put("message", "Invalid batch or batch does not belong to this item.");
                return result;
            }
            
            if (!validateLocation(locationID)) {
                result.put("success", false);
                result.put("message", "Invalid or inactive location.");
                return result;
            }
            
            if (isBatchExpired(batchID)) {
                result.put("success", false);
                result.put("message", "Cannot receive expired batch.");
                return result;
            }
            
            // Create stock entry
            conn = DatabaseConnection.getConnection();
            StockEntry entry = new StockEntry(supplierID, itemID, batchID, locationID, 
                                             quantity, unitPrice, receivedBy);
            entry.setNotes(notes);
            
            if (entry.create(conn)) {
                result.put("success", true);
                result.put("message", "Stock received successfully.");
                result.put("entryID", entry.getEntryID());
                result.put("totalAmount", entry.getTotalAmount());
                
                // Check if item is now above reorder level
                checkAndClearLowStockAlert(itemID);
            } else {
                result.put("success", false);
                result.put("message", "Failed to process stock entry.");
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
     * Get stock entry details
     */
    public Map<String, Object> getStockEntry(int entryID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            StockEntry entry = StockEntry.findById(conn, entryID);
            
            if (entry != null) {
                result.put("success", true);
                result.put("entry", entry);
            } else {
                result.put("success", false);
                result.put("message", "Stock entry not found.");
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
     * Get stock entries by date range
     */
    public List<StockEntry> getStockEntriesByDateRange(Date startDate, Date endDate) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return StockEntry.findByDateRange(conn, startDate, endDate);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== STOCK DISPATCH OPERATIONS ====================
    
    /**
     * Process stock dispatch (sending stock out)
     */
    public Map<String, Object> processStockDispatch(int itemID, int batchID, int locationID, 
                                                      int quantity, String dispatchedBy, 
                                                      String destination, String notes) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateQuantity(quantity)) {
                result.put("success", false);
                result.put("message", "Invalid quantity. Quantity must be greater than 0.");
                return result;
            }
            
            if (!validateItem(itemID)) {
                result.put("success", false);
                result.put("message", "Invalid or inactive item.");
                return result;
            }
            
            if (!validateBatch(batchID, itemID)) {
                result.put("success", false);
                result.put("message", "Invalid batch or batch does not belong to this item.");
                return result;
            }
            
            if (!validateLocation(locationID)) {
                result.put("success", false);
                result.put("message", "Invalid or inactive location.");
                return result;
            }
            
          /*  if (!checkStockAvailability(itemID, batchID, locationID, quantity)) {
                int available = getAvailableQuantity(itemID, batchID, locationID);
                result.put("success", false);
                result.put("message", "Insufficient stock. Available: " + available + ", Required: " + quantity);
                return result;
            }*/
            
            // Create stock dispatch
            conn = DatabaseConnection.getConnection();
            StockDispatch dispatch = new StockDispatch(itemID, batchID, locationID, 
                                                       quantity, dispatchedBy, destination);
            dispatch.setNotes(notes);
            
            if (dispatch.create(conn)) {
                result.put("success", true);
                result.put("message", "Stock dispatched successfully.");
                result.put("dispatchID", dispatch.getDispatchID());
                
                // Check if item is now below reorder level
                checkAndGenerateLowStockAlert(itemID);
            } else {
            	
                result.put("success", false);
                result.put("message", "Failed to process stock dispatch.");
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
     * Cancel stock dispatch
     */
    public Map<String, Object> cancelStockDispatch(int dispatchID, String reason) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            StockDispatch dispatch = StockDispatch.findById(conn, dispatchID);
            
            if (dispatch == null) {
                result.put("success", false);
                result.put("message", "Stock dispatch not found.");
                return result;
            }
            
            if ("Cancelled".equals(dispatch.getStatus())) {
                result.put("success", false);
                result.put("message", "Stock dispatch already cancelled.");
                return result;
            }
            
            if (dispatch.cancel(conn)) {
                result.put("success", true);
                result.put("message", "Stock dispatch cancelled successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to cancel stock dispatch.");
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
    
    // ==================== STOCK MOVEMENT OPERATIONS ====================
    
    /**
     * Process stock movement between locations
     */
    public Map<String, Object> processStockMovement(int itemID, int batchID, int fromLocationID, 
                                                      int toLocationID, int quantity, String movedBy, 
                                                      String reason) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateQuantity(quantity)) {
                result.put("success", false);
                result.put("message", "Invalid quantity. Quantity must be greater than 0.");
                return result;
            }
            
            if (fromLocationID == toLocationID) {
                result.put("success", false);
                result.put("message", "Source and destination locations cannot be the same.");
                return result;
            }
            
            if (!validateItem(itemID)) {
                result.put("success", false);
                result.put("message", "Invalid or inactive item.");
                return result;
            }
            
            if (!validateBatch(batchID, itemID)) {
                result.put("success", false);
                result.put("message", "Invalid batch or batch does not belong to this item.");
                return result;
            }
            
            if (!validateLocation(fromLocationID) || !validateLocation(toLocationID)) {
                result.put("success", false);
                result.put("message", "Invalid or inactive location.");
                return result;
            }
            
       /*     if (!checkStockAvailability(itemID, batchID, fromLocationID, quantity)) {
                int available = getAvailableQuantity(itemID, batchID, fromLocationID);
                result.put("success", false);
                result.put("message", "Insufficient stock at source location. Available: " + available + ", Required: " + quantity);
                return result;
            }*/
            
            // Create stock movement
            conn = DatabaseConnection.getConnection();
            StockMovement movement = new StockMovement(itemID, batchID, fromLocationID, 
                                                       toLocationID, quantity, movedBy, reason);
            
            if (movement.create(conn)) {
                result.put("success", true);
                result.put("message", "Stock moved successfully.");
                result.put("movementID", movement.getMovementID());
            } else {
                result.put("success", false);
                result.put("message", "Failed to process stock movement.");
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
     * Cancel stock movement
     */
    public Map<String, Object> cancelStockMovement(int movementID, String reason) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            StockMovement movement = StockMovement.findById(conn, movementID);
            
            if (movement == null) {
                result.put("success", false);
                result.put("message", "Stock movement not found.");
                return result;
            }
            
            if ("Cancelled".equals(movement.getStatus())) {
                result.put("success", false);
                result.put("message", "Stock movement already cancelled.");
                return result;
            }
            
            if (movement.cancel(conn)) {
                result.put("success", true);
                result.put("message", "Stock movement cancelled successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to cancel stock movement.");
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
    
    // ==================== STOCK ADJUSTMENT OPERATIONS ====================
    
    /**
     * Create stock adjustment (requires approval)
     */
    public Map<String, Object> createStockAdjustment(int itemID, int batchID, int locationID, 
                                                       int quantityChange, String adjustmentType, 
                                                       String reason, String adjustedBy) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (quantityChange == 0) {
                result.put("success", false);
                result.put("message", "Quantity change cannot be zero.");
                return result;
            }
            
            if (!validateItem(itemID)) {
                result.put("success", false);
                result.put("message", "Invalid or inactive item.");
                return result;
            }
            
            if (!validateBatch(batchID, itemID)) {
                result.put("success", false);
                result.put("message", "Invalid batch or batch does not belong to this item.");
                return result;
            }
            
            if (!validateLocation(locationID)) {
                result.put("success", false);
                result.put("message", "Invalid or inactive location.");
                return result;
            }
            
            // Check if adjustment would result in negative stock
            if (quantityChange < 0) {
                int currentQty = getAvailableQuantity(itemID, batchID, locationID);
                if (currentQty + quantityChange < 0) {
                    result.put("success", false);
                    result.put("message", "Adjustment would result in negative stock. Current: " + currentQty);
                    return result;
                }
            }
            
            // Create stock adjustment
            conn = DatabaseConnection.getConnection();
            StockAdjustment adjustment = new StockAdjustment(itemID, batchID, locationID, 
                                                            quantityChange, adjustmentType, 
                                                            reason, adjustedBy);
            
            if (adjustment.create(conn)) {
                result.put("success", true);
                result.put("message", "Stock adjustment created. Pending approval.");
                result.put("adjustmentID", adjustment.getAdjustmentID());
            } else {
                result.put("success", false);
                result.put("message", "Failed to create stock adjustment.");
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
     * Approve stock adjustment
     */
    public Map<String, Object> approveStockAdjustment(int adjustmentID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            StockAdjustment adjustment = StockAdjustment.findById(conn, adjustmentID);
            
            if (adjustment == null) {
                result.put("success", false);
                result.put("message", "Stock adjustment not found.");
                return result;
            }
            
            if (!"Pending".equals(adjustment.getStatus())) {
                result.put("success", false);
                result.put("message", "Only pending adjustments can be approved.");
                return result;
            }
            
            if (adjustment.approve(conn)) {
                result.put("success", true);
                result.put("message", "Stock adjustment approved and applied.");
                
                // Check alerts
                if (adjustment.getQuantityChange() > 0) {
                    checkAndClearLowStockAlert(adjustment.getItemID());
                } else {
                    checkAndGenerateLowStockAlert(adjustment.getItemID());
                }
            } else {
                result.put("success", false);
                result.put("message", "Failed to approve stock adjustment.");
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
     * Get pending stock adjustments
     */
    public List<StockAdjustment> getPendingAdjustments() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return StockAdjustment.findPending(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== STOCK QUERY OPERATIONS ====================
    
    /**
     * Get stock level details for an item
     */
    public Map<String, Object> getStockDetails(int itemID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            Item item = Item.findById(conn, itemID);
            if (item == null) {
                result.put("success", false);
                result.put("message", "Item not found.");
                return result;
            }
            
            int totalStock = Stock.getTotalQuantityByItem(conn, itemID);
            List<Stock> stockByLocation = Stock.findByItem(conn, itemID);
            
            result.put("success", true);
            result.put("item", item);
            result.put("totalStock", totalStock);
            result.put("reorderLevel", item.getReorderLevel());
            result.put("isBelowReorderLevel", totalStock <= item.getReorderLevel());
            result.put("stockByLocation", stockByLocation);
            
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
     * Get stock at a specific location
     */
    public List<Stock> getStockByLocation(int locationID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Stock.findByLocation(conn, locationID);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get items below reorder level
     */
    public List<Item> getItemsBelowReorderLevel() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Item.findItemsBelowReorderLevel(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get batches expiring soon
     */
    public List<Batch> getBatchesExpiringSoon(int daysAhead) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Batch.findExpiringSoon(conn, daysAhead);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get expired batches
     */
    public List<Batch> getExpiredBatches() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Batch.findExpired(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== ALERT MANAGEMENT ====================
    
    /**
     * Check and generate low stock alert if needed
     */
    private void checkAndGenerateLowStockAlert(int itemID) {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Item item = Item.findById(conn, itemID);
            if (item != null) {
                int currentStock = Stock.getTotalQuantityByItem(conn, itemID);
                if (currentStock <= item.getReorderLevel()) {
                    Alert.generateLowStockAlerts(conn);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Check and clear low stock alert if stock is now sufficient
     */
    private void checkAndClearLowStockAlert(int itemID) {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Item item = Item.findById(conn, itemID);
            if (item != null) {
                int currentStock = Stock.getTotalQuantityByItem(conn, itemID);
                if (currentStock > item.getReorderLevel()) {
                    // Mark low stock alerts as read for this item
                    String sql = "UPDATE Alert SET isRead=true WHERE itemID=? AND alertType='LOW_STOCK' AND isRead=false";
                    try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                        pstmt.setInt(1, itemID);
                        pstmt.executeUpdate();
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Generate all system alerts
     */
    public void generateSystemAlerts(int expirationDaysAhead) {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Alert.generateLowStockAlerts(conn);
            Alert.generateExpirationAlerts(conn, expirationDaysAhead);
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== STOCK VALUATION ====================
    
    /**
     * Calculate total stock value
     */
    public Map<String, Object> calculateStockValuation() {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT " +
                        "SUM(s.quantity * b.purchasePrice) as totalValue, " +
                        "COUNT(DISTINCT s.itemID) as uniqueItems, " +
                        "SUM(s.quantity) as totalUnits " +
                        "FROM Stock s " +
                        "JOIN Batch b ON s.batchID = b.batchID";
            
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(sql)) {
                if (rs.next()) {
                    result.put("success", true);
                    result.put("totalValue", rs.getDouble("totalValue"));
                    result.put("uniqueItems", rs.getInt("uniqueItems"));
                    result.put("totalUnits", rs.getInt("totalUnits"));
                }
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

}
