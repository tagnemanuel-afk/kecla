package Dao;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import Utils.*;
import model.Category;
import model.*;

/**
 * DAO for handling Item and Category operations
 * Manages product catalog, categories, barcodes, and item-related queries
 */
public class ItemDAO {
    
    
    /**
     * Validate category name format
     */
    public boolean validateCategoryName(String categoryName) {
        return categoryName != null && !categoryName.trim().isEmpty() && categoryName.length() <= 100;
    }
    
    /**
     * Validate category exists and is active
     */
    public boolean validateCategory(int categoryID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Category category = Category.findById(conn, categoryID);
            return category != null && category.isActive();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Check if category name already exists
     */
    public boolean categoryNameExists(String categoryName) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Category.nameExists(conn, categoryName);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Check if category name exists (excluding specific category ID)
     */
    public boolean categoryNameExistsExcluding(String categoryName, int excludeCategoryID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Category existingCategory = Category.findByName(conn, categoryName);
            return existingCategory != null && existingCategory.getCategoryID() != excludeCategoryID;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== CATEGORY OPERATIONS ====================
    
    /**
     * Create new category
     */
    public Map<String, Object> createCategory(String categoryName, String description) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateCategoryName(categoryName)) {
                result.put("success", false);
                result.put("message", "Invalid category name. Name is required and must be less than 100 characters.");
                return result;
            }
            
            if (categoryNameExists(categoryName)) {
                result.put("success", false);
                result.put("message", "Category with this name already exists.");
                return result;
            }
            
            // Create category
            conn = DatabaseConnection.getConnection();
            Category category = new Category(categoryName, description);
            
            if (category.create(conn)) {
                result.put("success", true);
                result.put("message", "Category created successfully.");
                result.put("categoryID", category.getCategoryID());
            } else {
                result.put("success", false);
                result.put("message", "Failed to create category.");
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
     * Update category
     */
    public Map<String, Object> updateCategory(int categoryID, String categoryName, String description) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateCategory(categoryID)) {
                result.put("success", false);
                result.put("message", "Category not found or inactive.");
                return result;
            }
            
            if (!validateCategoryName(categoryName)) {
                result.put("success", false);
                result.put("message", "Invalid category name.");
                return result;
            }
            
            if (categoryNameExistsExcluding(categoryName, categoryID)) {
                result.put("success", false);
                result.put("message", "Category with this name already exists.");
                return result;
            }
            
            // Update category
            conn = DatabaseConnection.getConnection();
            Category category = Category.findById(conn, categoryID);
            
            category.setCategoryName(categoryName);
            category.setDescription(description);
            
            if (category.update(conn)) {
                result.put("success", true);
                result.put("message", "Category updated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to update category.");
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
     * Deactivate category (soft delete)
     */
    public Map<String, Object> deactivateCategory(int categoryID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Category category = Category.findById(conn, categoryID);
            
            if (category == null) {
                result.put("success", false);
                result.put("message", "Category not found.");
                return result;
            }
            
            // Check if category has items
            int itemCount = category.getItemCount(conn);
            if (itemCount > 0) {
                result.put("success", false);
                result.put("message", "Cannot deactivate category. It has " + itemCount + " items.");
                return result;
            }
            
            if (category.delete(conn)) {
                result.put("success", true);
                result.put("message", "Category deactivated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to deactivate category.");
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
     * Get category with item count
     */
    public Map<String, Object> getCategoryDetails(int categoryID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Category category = Category.findById(conn, categoryID);
            
            if (category == null) {
                result.put("success", false);
                result.put("message", "Category not found.");
                return result;
            }
            
            int itemCount = category.getItemCount(conn);
            
            result.put("success", true);
            result.put("category", category);
            result.put("itemCount", itemCount);
            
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
     * Get all active categories
     */
    public List<Category> getAllActiveCategories() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Category.findAllActive(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get all categories
     */
    public List<Category> getAllCategories() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Category.findAll(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== ITEM VALIDATION METHODS ====================
    
    /**
     * Validate item name format
     */
    public boolean validateItemName(String itemName) {
        return itemName != null && !itemName.trim().isEmpty() && itemName.length() <= 200;
    }
    
    /**
     * Validate barcode format
     */
    public boolean validateBarcode(String barcode) {
        if (barcode == null || barcode.trim().isEmpty()) return true; // Optional
        // Standard barcode lengths: UPC (12), EAN-13 (13), EAN-8 (8)
        return barcode.matches("^[0-9]{8,13}$");
    }
    
    /**
     * Validate unit price
     */
    public boolean validateUnitPrice(double unitPrice) {
        return unitPrice > 0 && unitPrice < 1000000; // Reasonable upper limit
    }
    
    /**
     * Validate unit format
     */
    public boolean validateUnit(String unit) {
        return unit != null && !unit.trim().isEmpty() && unit.length() <= 50;
    }
    
    /**
     * Validate reorder level
     */
    public boolean validateReorderLevel(int reorderLevel) {
        return reorderLevel >= 0 && reorderLevel < 1000000;
    }
    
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
     * Check if barcode already exists
     */
    public boolean barcodeExists(String barcode) throws SQLException {
        if (barcode == null || barcode.trim().isEmpty()) return false;
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Item item = Item.findByBarcode(conn, barcode);
            return item != null;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Check if barcode exists (excluding specific item ID)
     */
    public boolean barcodeExistsExcluding(String barcode, int excludeItemID) throws SQLException {
        if (barcode == null || barcode.trim().isEmpty()) return false;
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Item existingItem = Item.findByBarcode(conn, barcode);
            return existingItem != null && existingItem.getItemID() != excludeItemID;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== ITEM OPERATIONS ====================
    
    /**
     * Create new item
     */
    public Map<String, Object> createItem(int categoryID, String itemName, String description,
                                          String barcode, double unitPrice, String unit,
                                          int reorderLevel) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateCategory(categoryID)) {
                result.put("success", false);
                result.put("message", "Invalid or inactive category.");
                return result;
            }
            
            if (!validateItemName(itemName)) {
                result.put("success", false);
                result.put("message", "Invalid item name. Name is required and must be less than 200 characters.");
                return result;
            }
            
            if (!validateBarcode(barcode)) {
                result.put("success", false);
                result.put("message", "Invalid barcode format. Must be 8-13 digits.");
                return result;
            }
            
            if (barcode != null && !barcode.trim().isEmpty() && barcodeExists(barcode)) {
                result.put("success", false);
                result.put("message", "Item with this barcode already exists.");
                return result;
            }
            
            if (!validateUnitPrice(unitPrice)) {
                result.put("success", false);
                result.put("message", "Invalid unit price. Must be greater than 0.");
                return result;
            }
            
            if (!validateUnit(unit)) {
                result.put("success", false);
                result.put("message", "Invalid unit. Unit is required.");
                return result;
            }
            
            if (!validateReorderLevel(reorderLevel)) {
                result.put("success", false);
                result.put("message", "Invalid reorder level. Must be 0 or greater.");
                return result;
            }
            
            // Create item
            conn = DatabaseConnection.getConnection();
            Item item = new Item(categoryID, itemName, unitPrice, unit);
            item.setDescription(description);
            item.setBarcode(barcode);
            item.setReorderLevel(reorderLevel);
            
            if (item.create(conn)) {
                result.put("success", true);
                result.put("message", "Item created successfully.");
                result.put("itemID", item.getItemID());
            } else {
                result.put("success", false);
                result.put("message", "Failed to create item.");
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
     * Update item
     */
    public Map<String, Object> updateItem(int itemID, int categoryID, String itemName,
                                          String description, String barcode, double unitPrice,
                                          String unit, int reorderLevel) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateItem(itemID)) {
                result.put("success", false);
                result.put("message", "Item not found or inactive.");
                return result;
            }
            
            if (!validateCategory(categoryID)) {
                result.put("success", false);
                result.put("message", "Invalid or inactive category.");
                return result;
            }
            
            if (!validateItemName(itemName)) {
                result.put("success", false);
                result.put("message", "Invalid item name.");
                return result;
            }
            
            if (!validateBarcode(barcode)) {
                result.put("success", false);
                result.put("message", "Invalid barcode format. Must be 8-13 digits.");
                return result;
            }
            
            if (barcode != null && !barcode.trim().isEmpty() && barcodeExistsExcluding(barcode, itemID)) {
                result.put("success", false);
                result.put("message", "Item with this barcode already exists.");
                return result;
            }
            
            if (!validateUnitPrice(unitPrice)) {
                result.put("success", false);
                result.put("message", "Invalid unit price. Must be greater than 0.");
                return result;
            }
            
            if (!validateUnit(unit)) {
                result.put("success", false);
                result.put("message", "Invalid unit. Unit is required.");
                return result;
            }
            
            if (!validateReorderLevel(reorderLevel)) {
                result.put("success", false);
                result.put("message", "Invalid reorder level. Must be 0 or greater.");
                return result;
            }
            
            // Update item
            conn = DatabaseConnection.getConnection();
            Item item = Item.findById(conn, itemID);
            
            item.setCategoryID(categoryID);
            item.setItemName(itemName);
            item.setDescription(description);
            item.setBarcode(barcode);
            item.setUnitPrice(unitPrice);
            item.setUnit(unit);
            item.setReorderLevel(reorderLevel);
            
            if (item.update(conn)) {
                result.put("success", true);
                result.put("message", "Item updated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to update item.");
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
     * Deactivate item (soft delete)
     */
    public Map<String, Object> deactivateItem(int itemID) {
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
            
            // Check if item has stock
            int currentStock = item.getCurrentStock(conn);
            if (currentStock > 0) {
                result.put("success", false);
                result.put("message", "Cannot deactivate item. Current stock: " + currentStock + " units.");
                result.put("currentStock", currentStock);
                return result;
            }
            
            if (item.delete(conn)) {
                result.put("success", true);
                result.put("message", "Item deactivated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to deactivate item.");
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
     * Get item with stock details
     */
    public Map<String, Object> getItemDetails(int itemID) {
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
            
            Category category = Category.findById(conn, item.getCategoryID());
            int currentStock = item.getCurrentStock(conn);
            boolean isBelowReorder = currentStock <= item.getReorderLevel();
            
            result.put("success", true);
            result.put("item", item);
            result.put("category", category);
            result.put("currentStock", currentStock);
            result.put("reorderLevel", item.getReorderLevel());
            result.put("isBelowReorderLevel", isBelowReorder);
            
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
     * Get all active items
     */
    public List<Item> getAllActiveItems() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Item.findAllActive(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get all items
     */
    public List<Item> getAllItems() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Item.findAll(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get items by category
     */
    public List<Item> getItemsByCategory(int categoryID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Item.findByCategory(conn, categoryID);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Search items by name
     */
    public List<Item> searchItems(String searchTerm) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Item.searchByName(conn, searchTerm);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Find item by barcode
     */
    public Map<String, Object> findItemByBarcode(String barcode) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (barcode == null || barcode.trim().isEmpty()) {
                result.put("success", false);
                result.put("message", "Barcode is required.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            Item item = Item.findByBarcode(conn, barcode);
            
            if (item == null) {
                result.put("success", false);
                result.put("message", "Item not found with barcode: " + barcode);
                return result;
            }
            
            Category category = Category.findById(conn, item.getCategoryID());
            int currentStock = item.getCurrentStock(conn);
            
            result.put("success", true);
            result.put("item", item);
            result.put("category", category);
            result.put("currentStock", currentStock);
            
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
     * Get items with stock status
     */
    public List<Map<String, Object>> getItemsWithStockStatus() {
        List<Map<String, Object>> items = new ArrayList<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            List<Item> allItems = Item.findAllActive(conn);
            
            for (Item item : allItems) {
                Map<String, Object> itemData = new HashMap<>();
                int currentStock = item.getCurrentStock(conn);
                
                itemData.put("item", item);
                itemData.put("currentStock", currentStock);
                itemData.put("reorderLevel", item.getReorderLevel());
                itemData.put("isBelowReorder", currentStock <= item.getReorderLevel());
                
                // Determine stock status
                String status;
                if (currentStock == 0) {
                    status = "OUT_OF_STOCK";
                } else if (currentStock <= item.getReorderLevel()) {
                    status = "LOW_STOCK";
                } else if (currentStock <= item.getReorderLevel() * 2) {
                    status = "ADEQUATE";
                } else {
                    status = "SUFFICIENT";
                }
                itemData.put("stockStatus", status);
                
                items.add(itemData);
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return items;
    }
    
    /**
     * Generate barcode for item (simple implementation)
     */
    public String generateBarcode() {
        // Generate EAN-13 barcode (13 digits)
        // In production, use a proper barcode generation library
        long timestamp = System.currentTimeMillis();
        String barcode = String.format("%013d", timestamp % 10000000000000L);
        return barcode;
    }
    
    /**
     * Bulk update item prices (percentage increase/decrease)
     */
    public Map<String, Object> bulkUpdatePrices(int categoryID, double percentageChange) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (percentageChange < -100 || percentageChange > 1000) {
                result.put("success", false);
                result.put("message", "Invalid percentage. Must be between -100 and 1000.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            conn.setAutoCommit(false);
            
            List<Item> items;
            if (categoryID > 0) {
                if (!validateCategory(categoryID)) {
                    result.put("success", false);
                    result.put("message", "Invalid category.");
                    return result;
                }
                items = Item.findByCategory(conn, categoryID);
            } else {
                items = Item.findAllActive(conn);
            }
            
            int updatedCount = 0;
            for (Item item : items) {
                double currentPrice = item.getUnitPrice();
                double newPrice = currentPrice * (1 + percentageChange / 100.0);
                
                // Round to 2 decimal places
                newPrice = Math.round(newPrice * 100.0) / 100.0;
                
                if (newPrice > 0) {
                    item.setUnitPrice(newPrice);
                    if (item.update(conn)) {
                        updatedCount++;
                    }
                }
            }
            
            conn.commit();
            
            result.put("success", true);
            result.put("message", "Prices updated successfully.");
            result.put("updatedCount", updatedCount);
            result.put("percentageChange", percentageChange);
            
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
     * Get category statistics
     */
    public Map<String, Object> getCategoryStatistics(int categoryID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Category category = Category.findById(conn, categoryID);
            
            if (category == null) {
                result.put("success", false);
                result.put("message", "Category not found.");
                return result;
            }
            
            String sql = "SELECT " +
                        "COUNT(*) as itemCount, " +
                        "AVG(i.unitPrice) as avgPrice, " +
                        "MIN(i.unitPrice) as minPrice, " +
                        "MAX(i.unitPrice) as maxPrice, " +
                        "SUM(COALESCE(s.totalStock, 0)) as totalStock " +
                        "FROM Item i " +
                        "LEFT JOIN (SELECT itemID, SUM(quantity) as totalStock FROM Stock GROUP BY itemID) s " +
                        "ON i.itemID = s.itemID " +
                        "WHERE i.categoryID = ? AND i.isActive = true";
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setInt(1, categoryID);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        result.put("success", true);
                        result.put("category", category);
                        result.put("itemCount", rs.getInt("itemCount"));
                        result.put("averagePrice", rs.getDouble("avgPrice"));
                        result.put("minPrice", rs.getDouble("minPrice"));
                        result.put("maxPrice", rs.getDouble("maxPrice"));
                        result.put("totalStock", rs.getInt("totalStock"));
                    }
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
    
    /**
     * Get inventory summary
     */
    public Map<String, Object> getInventorySummary() {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT " +
                        "COUNT(DISTINCT i.itemID) as totalItems, " +
                        "COUNT(DISTINCT i.categoryID) as totalCategories, " +
                        "SUM(COALESCE(s.totalStock, 0)) as totalUnits, " +
                        "SUM(COALESCE(s.totalStock, 0) * i.unitPrice) as totalValue, " +
                        "COUNT(CASE WHEN COALESCE(s.totalStock, 0) <= i.reorderLevel THEN 1 END) as lowStockItems, " +
                        "COUNT(CASE WHEN COALESCE(s.totalStock, 0) = 0 THEN 1 END) as outOfStockItems " +
                        "FROM Item i " +
                        "LEFT JOIN (SELECT itemID, SUM(quantity) as totalStock FROM Stock GROUP BY itemID) s " +
                        "ON i.itemID = s.itemID " +
                        "WHERE i.isActive = true";
            
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(sql)) {
                if (rs.next()) {
                    result.put("success", true);
                    result.put("totalItems", rs.getInt("totalItems"));
                    result.put("totalCategories", rs.getInt("totalCategories"));
                    result.put("totalUnits", rs.getInt("totalUnits"));
                    result.put("totalValue", rs.getDouble("totalValue"));
                    result.put("lowStockItems", rs.getInt("lowStockItems"));
                    result.put("outOfStockItems", rs.getInt("outOfStockItems"));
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