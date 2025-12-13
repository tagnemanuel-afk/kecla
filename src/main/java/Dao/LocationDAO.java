package Dao;
import model.*;
import Utils.DatabaseConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * DAO for handling all location-related operations
 * Manages warehouse locations, storage areas, and location-based inventory
 */
public class LocationDAO {
    
    // ==================== VALIDATION METHODS ====================
    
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
     * Validate location name format
     */
    public boolean validateLocationName(String name) {
        return name != null && !name.trim().isEmpty() && name.length() <= 100;
    }
    
    /**
     * Validate location type
     */
    public boolean validateLocationType(String type) {
        if (type == null || type.trim().isEmpty()) return false;
        
        // Define valid location types
        String[] validTypes = {
            "WAREHOUSE", "STORE", "PHARMACY", "DISTRIBUTION_CENTER",
            "COLD_STORAGE", "RETAIL_OUTLET", "BRANCH", "MAIN_OFFICE"
        };
        
        for (String validType : validTypes) {
            if (validType.equalsIgnoreCase(type)) {
                return true;
            }
        }
        return false;
    }
    
    /**
     * Validate phone format
     */
    public boolean validatePhone(String phone) {
        if (phone == null || phone.trim().isEmpty()) return true; // Optional
        return phone.length() >= 8 && phone.length() <= 20;
    }
    
    /**
     * Check if location name already exists
     */
    public boolean locationNameExists(String locationName) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Location.nameExists(conn, locationName);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Check if location name exists (excluding specific location ID)
     */
    public boolean locationNameExistsExcluding(String locationName, int excludeLocationID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            String sql = "SELECT COUNT(*) FROM Location WHERE locationName=? AND locationID!=?";
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setString(1, locationName);
                pstmt.setInt(2, excludeLocationID);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        return rs.getInt(1) > 0;
                    }
                }
            }
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        return false;
    }
    
    // ==================== LOCATION CRUD OPERATIONS ====================
    
    /**
     * Create new location
     */
    public Map<String, Object> createLocation(String locationName, String locationType,
                                              String address, String contactPerson,
                                              String phone) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateLocationName(locationName)) {
                result.put("success", false);
                result.put("message", "Invalid location name. Name is required and must be less than 100 characters.");
                return result;
            }
            
            if (!validateLocationType(locationType)) {
                result.put("success", false);
                result.put("message", "Invalid location type. Valid types: WAREHOUSE, STORE, PHARMACY, DISTRIBUTION_CENTER, COLD_STORAGE, RETAIL_OUTLET, BRANCH, MAIN_OFFICE");
                return result;
            }
            
            if (!validatePhone(phone)) {
                result.put("success", false);
                result.put("message", "Invalid phone format. Must be 8-20 characters.");
                return result;
            }
            
            if (locationNameExists(locationName)) {
                result.put("success", false);
                result.put("message", "Location with this name already exists.");
                return result;
            }
            
            // Create location
            conn = DatabaseConnection.getConnection();
            Location location = new Location(locationName, locationType);
            location.setAddress(address);
            location.setContactPerson(contactPerson);
            location.setPhone(phone);
            
            if (location.create(conn)) {
                result.put("success", true);
                result.put("message", "Location created successfully.");
                result.put("locationID", location.getLocationID());
            } else {
                result.put("success", false);
                result.put("message", "Failed to create location.");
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
     * Update location information
     */
    public Map<String, Object> updateLocation(int locationID, String locationName,
                                              String locationType, String address,
                                              String contactPerson, String phone) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateLocation(locationID)) {
                result.put("success", false);
                result.put("message", "Location not found or inactive.");
                return result;
            }
            
            if (!validateLocationName(locationName)) {
                result.put("success", false);
                result.put("message", "Invalid location name.");
                return result;
            }
            
            if (!validateLocationType(locationType)) {
                result.put("success", false);
                result.put("message", "Invalid location type.");
                return result;
            }
            
            if (!validatePhone(phone)) {
                result.put("success", false);
                result.put("message", "Invalid phone format.");
                return result;
            }
            
            if (locationNameExistsExcluding(locationName, locationID)) {
                result.put("success", false);
                result.put("message", "Another location with this name already exists.");
                return result;
            }
            
            // Update location
            conn = DatabaseConnection.getConnection();
            Location location = Location.findById(conn, locationID);
            
            location.setLocationName(locationName);
            location.setLocationType(locationType);
            location.setAddress(address);
            location.setContactPerson(contactPerson);
            location.setPhone(phone);
            
            if (location.update(conn)) {
                result.put("success", true);
                result.put("message", "Location updated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to update location.");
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
     * Deactivate location (soft delete)
     */
    public Map<String, Object> deactivateLocation(int locationID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (!validateLocation(locationID)) {
                result.put("success", false);
                result.put("message", "Location not found or already inactive.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            
            // Check if location has stock
            int stockCount = getStockItemCount(locationID);
            if (stockCount > 0) {
                result.put("success", false);
                result.put("message", "Cannot deactivate location with existing stock. Current stock items: " + stockCount);
                result.put("stockCount", stockCount);
                return result;
            }
            
            Location location = Location.findById(conn, locationID);
            
            if (location.delete(conn)) {
                result.put("success", true);
                result.put("message", "Location deactivated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to deactivate location.");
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
     * Reactivate location
     */
    public Map<String, Object> reactivateLocation(int locationID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Location location = Location.findById(conn, locationID);
            
            if (location == null) {
                result.put("success", false);
                result.put("message", "Location not found.");
                return result;
            }
            
            if (location.isActive()) {
                result.put("success", false);
                result.put("message", "Location is already active.");
                return result;
            }
            
            location.setActive(true);
            
            if (location.update(conn)) {
                result.put("success", true);
                result.put("message", "Location reactivated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to reactivate location.");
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
    
    // ==================== LOCATION QUERY OPERATIONS ====================
    
    /**
     * Get location with detailed information
     */
    public Map<String, Object> getLocationDetails(int locationID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Location location = Location.findById(conn, locationID);
            
            if (location == null) {
                result.put("success", false);
                result.put("message", "Location not found.");
                return result;
            }
            
            // Get stock information
            int totalStockItems = location.getTotalStockItems(conn);
            List<Stock> stockList = Stock.findByLocation(conn, locationID);
            
            // Calculate total stock value
            double totalValue = 0;
            int totalUnits = 0;
            for (Stock stock : stockList) {
                Batch batch = Batch.findById(conn, stock.getBatchID());
                if (batch != null) {
                    totalValue += stock.getQuantity() * batch.getPurchasePrice();
                    totalUnits += stock.getQuantity();
                }
            }
            
            result.put("success", true);
            result.put("location", location);
            result.put("totalStockItems", totalStockItems);
            result.put("totalUnits", totalUnits);
            result.put("totalValue", totalValue);
            result.put("stockList", stockList);
            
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
     * Get all active locations
     */
    public List<Location> getAllActiveLocations() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Location.findAllActive(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get all locations (including inactive)
     */
    public List<Location> getAllLocations() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Location.findAll(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get locations by type
     */
    public List<Location> getLocationsByType(String locationType) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Location.findByType(conn, locationType);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Search locations by name
     */
    public List<Location> searchLocations(String searchTerm) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            String sql = "SELECT * FROM Location WHERE locationName ILIKE ? ORDER BY locationName";
            List<Location> locations = new ArrayList<>();
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setString(1, "%" + searchTerm + "%");
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Location location = new Location();
                        location.setLocationID(rs.getInt("locationID"));
                        location.setLocationName(rs.getString("locationName"));
                        location.setLocationType(rs.getString("locationType"));
                        location.setAddress(rs.getString("address"));
                        location.setContactPerson(rs.getString("contactPerson"));
                        location.setPhone(rs.getString("phone"));
                        location.setActive(rs.getBoolean("isActive"));
                        location.setCreatedDate(rs.getTimestamp("createdDate"));
                        locations.add(location);
                    }
                }
            }
            return locations;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== STOCK-RELATED QUERIES ====================
    
    /**
     * Get stock count for location
     */
    public int getStockItemCount(int locationID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Location location = Location.findById(conn, locationID);
            return location != null ? location.getTotalStockItems(conn) : 0;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get detailed stock information for location
     */
    public Map<String, Object> getLocationStockSummary(int locationID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (!validateLocation(locationID)) {
                result.put("success", false);
                result.put("message", "Location not found or inactive.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT " +
                        "COUNT(DISTINCT s.itemID) as uniqueItems, " +
                        "SUM(s.quantity) as totalUnits, " +
                        "SUM(s.quantity * b.purchasePrice) as totalValue, " +
                        "COUNT(DISTINCT s.batchID) as totalBatches " +
                        "FROM Stock s " +
                        "JOIN Batch b ON s.batchID = b.batchID " +
                        "WHERE s.locationID = ?";
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setInt(1, locationID);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        result.put("success", true);
                        result.put("uniqueItems", rs.getInt("uniqueItems"));
                        result.put("totalUnits", rs.getInt("totalUnits"));
                        result.put("totalValue", rs.getDouble("totalValue"));
                        result.put("totalBatches", rs.getInt("totalBatches"));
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
     * Get items with low stock at specific location
     */
    public List<Map<String, Object>> getLowStockItemsAtLocation(int locationID) {
        List<Map<String, Object>> lowStockItems = new ArrayList<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT i.itemID, i.itemName, i.reorderLevel, " +
                        "COALESCE(SUM(s.quantity), 0) as currentStock " +
                        "FROM Item i " +
                        "LEFT JOIN Stock s ON i.itemID = s.itemID AND s.locationID = ? " +
                        "WHERE i.isActive = true " +
                        "GROUP BY i.itemID, i.itemName, i.reorderLevel " +
                        "HAVING COALESCE(SUM(s.quantity), 0) <= i.reorderLevel " +
                        "ORDER BY i.itemName";
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setInt(1, locationID);
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> item = new HashMap<>();
                        item.put("itemID", rs.getInt("itemID"));
                        item.put("itemName", rs.getString("itemName"));
                        item.put("reorderLevel", rs.getInt("reorderLevel"));
                        item.put("currentStock", rs.getInt("currentStock"));
                        lowStockItems.add(item);
                    }
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return lowStockItems;
    }
    
    /**
     * Get items expiring soon at location
     */
    public List<Map<String, Object>> getExpiringItemsAtLocation(int locationID, int daysAhead) {
        List<Map<String, Object>> expiringItems = new ArrayList<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT i.itemID, i.itemName, b.batchID, b.batchNumber, " +
                        "b.expirationDate, s.quantity " +
                        "FROM Stock s " +
                        "JOIN Item i ON s.itemID = i.itemID " +
                        "JOIN Batch b ON s.batchID = b.batchID " +
                        "WHERE s.locationID = ? " +
                        "AND b.expirationDate BETWEEN CURRENT_DATE AND CURRENT_DATE + ? " +
                        "ORDER BY b.expirationDate";
            
            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
                pstmt.setInt(1, locationID);
                pstmt.setInt(2, daysAhead);
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> item = new HashMap<>();
                        item.put("itemID", rs.getInt("itemID"));
                        item.put("itemName", rs.getString("itemName"));
                        item.put("batchID", rs.getInt("batchID"));
                        item.put("batchNumber", rs.getString("batchNumber"));
                        item.put("expirationDate", rs.getDate("expirationDate"));
                        item.put("quantity", rs.getInt("quantity"));
                        expiringItems.add(item);
                    }
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return expiringItems;
    }
    
    // ==================== LOCATION ANALYTICS ====================
    
    /**
     * Compare stock levels across all locations
     */
    public List<Map<String, Object>> compareLocationStockLevels() {
        List<Map<String, Object>> comparison = new ArrayList<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT l.locationID, l.locationName, l.locationType, " +
                        "COUNT(DISTINCT s.itemID) as uniqueItems, " +
                        "SUM(s.quantity) as totalUnits, " +
                        "SUM(s.quantity * b.purchasePrice) as totalValue " +
                        "FROM Location l " +
                        "LEFT JOIN Stock s ON l.locationID = s.locationID " +
                        "LEFT JOIN Batch b ON s.batchID = b.batchID " +
                        "WHERE l.isActive = true " +
                        "GROUP BY l.locationID, l.locationName, l.locationType " +
                        "ORDER BY totalValue DESC";
            
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(sql)) {
                while (rs.next()) {
                    Map<String, Object> location = new HashMap<>();
                    location.put("locationID", rs.getInt("locationID"));
                    location.put("locationName", rs.getString("locationName"));
                    location.put("locationType", rs.getString("locationType"));
                    location.put("uniqueItems", rs.getInt("uniqueItems"));
                    location.put("totalUnits", rs.getInt("totalUnits"));
                    location.put("totalValue", rs.getDouble("totalValue"));
                    comparison.add(location);
                }
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return comparison;
    }
    
    /**
     * Get location activity summary (movements in/out)
     */
    public Map<String, Object> getLocationActivitySummary(int locationID, Date startDate, Date endDate) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            // Stock entries
            String entrySql = "SELECT COUNT(*) as entryCount, COALESCE(SUM(quantity), 0) as entryQty " +
                            "FROM StockEntry WHERE locationID = ? AND entryDate BETWEEN ? AND ?";
            try (PreparedStatement pstmt = conn.prepareStatement(entrySql)) {
                pstmt.setInt(1, locationID);
                pstmt.setDate(2, startDate);
                pstmt.setDate(3, endDate);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        result.put("entriesCount", rs.getInt("entryCount"));
                        result.put("entriesQuantity", rs.getInt("entryQty"));
                    }
                }
            }
            
            // Stock dispatches
            String dispatchSql = "SELECT COUNT(*) as dispatchCount, COALESCE(SUM(quantity), 0) as dispatchQty " +
                               "FROM StockDispatch WHERE locationID = ? AND dispatchDate BETWEEN ? AND ?";
            try (PreparedStatement pstmt = conn.prepareStatement(dispatchSql)) {
                pstmt.setInt(1, locationID);
                pstmt.setDate(2, startDate);
                pstmt.setDate(3, endDate);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        result.put("dispatchesCount", rs.getInt("dispatchCount"));
                        result.put("dispatchesQuantity", rs.getInt("dispatchQty"));
                    }
                }
            }
            
            // Movements from location
            String movementFromSql = "SELECT COUNT(*) as moveFromCount, COALESCE(SUM(quantity), 0) as moveFromQty " +
                                    "FROM StockMovement WHERE fromLocationID = ? AND movementDate BETWEEN ? AND ?";
            try (PreparedStatement pstmt = conn.prepareStatement(movementFromSql)) {
                pstmt.setInt(1, locationID);
                pstmt.setDate(2, startDate);
                pstmt.setDate(3, endDate);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        result.put("movementsFromCount", rs.getInt("moveFromCount"));
                        result.put("movementsFromQuantity", rs.getInt("moveFromQty"));
                    }
                }
            }
            
            // Movements to location
            String movementToSql = "SELECT COUNT(*) as moveToCount, COALESCE(SUM(quantity), 0) as moveToQty " +
                                  "FROM StockMovement WHERE toLocationID = ? AND movementDate BETWEEN ? AND ?";
            try (PreparedStatement pstmt = conn.prepareStatement(movementToSql)) {
                pstmt.setInt(1, locationID);
                pstmt.setDate(2, startDate);
                pstmt.setDate(3, endDate);
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        result.put("movementsToCount", rs.getInt("moveToCount"));
                        result.put("movementsToQuantity", rs.getInt("moveToQty"));
                    }
                }
            }
            
            result.put("success", true);
            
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
     * Get location utilization (capacity vs current stock)
     */
    public Map<String, Object> getLocationUtilization(int locationID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Location location = Location.findById(conn, locationID);
            
            if (location == null) {
                result.put("success", false);
                result.put("message", "Location not found.");
                return result;
            }
            
            // Get current stock
            int totalItems = location.getTotalStockItems(conn);
            List<Stock> stockList = Stock.findByLocation(conn, locationID);
            int totalUnits = 0;
            
            for (Stock stock : stockList) {
                totalUnits += stock.getQuantity();
            }
            
            result.put("success", true);
            result.put("location", location);
            result.put("totalItems", totalItems);
            result.put("totalUnits", totalUnits);
            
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