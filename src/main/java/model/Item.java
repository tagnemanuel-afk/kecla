package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class Item {
	 private int itemID;
	    private int categoryID;
	    private String itemName;
	    private String description;
	    private String barcode;
	    private double unitPrice;
	    private String unit;
	    private int reorderLevel;
	    private boolean isActive;
	    private Timestamp createdDate;

	    // Constructors
	    public Item() {}

	    public Item(int categoryID, String itemName, double unitPrice, String unit) {
	        this.categoryID = categoryID;
	        this.itemName = itemName;
	        this.unitPrice = unitPrice;
	        this.unit = unit;
	        this.isActive = true;
	    }

	    // Getters and Setters
	    public int getItemID() { return itemID; }
	    public void setItemID(int itemID) { this.itemID = itemID; }

	    public int getCategoryID() { return categoryID; }
	    public void setCategoryID(int categoryID) { this.categoryID = categoryID; }

	    public String getItemName() { return itemName; }
	    public void setItemName(String itemName) { this.itemName = itemName; }

	    public String getDescription() { return description; }
	    public void setDescription(String description) { this.description = description; }

	    public String getBarcode() { return barcode; }
	    public void setBarcode(String barcode) { this.barcode = barcode; }

	    public double getUnitPrice() { return unitPrice; }
	    public void setUnitPrice(double unitPrice) { this.unitPrice = unitPrice; }

	    public String getUnit() { return unit; }
	    public void setUnit(String unit) { this.unit = unit; }

	    public int getReorderLevel() { return reorderLevel; }
	    public void setReorderLevel(int reorderLevel) { this.reorderLevel = reorderLevel; }

	    public boolean isActive() { return isActive; }
	    public void setActive(boolean active) { isActive = active; }

	    public Timestamp getCreatedDate() { return createdDate; }
	    public void setCreatedDate(Timestamp createdDate) { this.createdDate = createdDate; }

	    // Database Operations
	    public boolean create(Connection conn) throws SQLException {
	        String sql = "INSERT INTO Item (categoryID, itemName, description, barcode, unitPrice, unit, reorderLevel, isActive) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
	            pstmt.setInt(1, this.categoryID);
	            pstmt.setString(2, this.itemName);
	            pstmt.setString(3, this.description);
	            pstmt.setString(4, this.barcode);
	            pstmt.setDouble(5, this.unitPrice);
	            pstmt.setString(6, this.unit);
	            pstmt.setInt(7, this.reorderLevel);
	            pstmt.setBoolean(8, this.isActive);
	            
	            int affectedRows = pstmt.executeUpdate();
	            if (affectedRows > 0) {
	                try (ResultSet rs = pstmt.getGeneratedKeys()) {
	                    if (rs.next()) {
	                        this.itemID = rs.getInt(1);
	                        return true;
	                    }
	                }
	            }
	        }
	        return false;
	    }

	    public boolean update(Connection conn) throws SQLException {
	        String sql = "UPDATE Item SET categoryID=?, itemName=?, description=?, barcode=?, unitPrice=?, unit=?, reorderLevel=?, isActive=? WHERE itemID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.categoryID);
	            pstmt.setString(2, this.itemName);
	            pstmt.setString(3, this.description);
	            pstmt.setString(4, this.barcode);
	            pstmt.setDouble(5, this.unitPrice);
	            pstmt.setString(6, this.unit);
	            pstmt.setInt(7, this.reorderLevel);
	            pstmt.setBoolean(8, this.isActive);
	            pstmt.setInt(9, this.itemID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public boolean delete(Connection conn) throws SQLException {
	        String sql = "UPDATE Item SET isActive=false WHERE itemID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.itemID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public static Item findById(Connection conn, int itemID) throws SQLException {
	        String sql = "SELECT * FROM Item WHERE itemID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, itemID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToItem(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static Item findByBarcode(Connection conn, String barcode) throws SQLException {
	        String sql = "SELECT * FROM Item WHERE barcode=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, barcode);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToItem(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static List<Item> findAll(Connection conn) throws SQLException {
	        List<Item> items = new ArrayList<>();
	        String sql = "SELECT * FROM Item ORDER BY itemName";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                items.add(mapResultSetToItem(rs));
	            }
	        }
	        return items;
	    }

	    public static List<Item> findAllActive(Connection conn) throws SQLException {
	        List<Item> items = new ArrayList<>();
	        String sql = "SELECT * FROM Item WHERE isActive=true ORDER BY itemName";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                items.add(mapResultSetToItem(rs));
	            }
	        }
	        return items;
	    }

	    public static List<Item> findByCategory(Connection conn, int categoryID) throws SQLException {
	        List<Item> items = new ArrayList<>();
	        String sql = "SELECT * FROM Item WHERE categoryID=? AND isActive=true ORDER BY itemName";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, categoryID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    items.add(mapResultSetToItem(rs));
	                }
	            }
	        }
	        return items;
	    }

	    public static List<Item> searchByName(Connection conn, String searchTerm) throws SQLException {
	        List<Item> items = new ArrayList<>();
	        String sql = "SELECT * FROM Item WHERE itemName ILIKE ? AND isActive=true ORDER BY itemName";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, "%" + searchTerm + "%");
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    items.add(mapResultSetToItem(rs));
	                }
	            }
	        }
	        return items;
	    }

	    public static List<Item> findItemsBelowReorderLevel(Connection conn) throws SQLException {
	        List<Item> items = new ArrayList<>();
	        String sql = "SELECT i.* FROM Item i " +
	                    "LEFT JOIN (SELECT itemID, SUM(quantity) as total FROM Stock GROUP BY itemID) s " +
	                    "ON i.itemID = s.itemID " +
	                    "WHERE i.isActive=true AND (s.total IS NULL OR s.total <= i.reorderLevel) " +
	                    "ORDER BY i.itemName";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                items.add(mapResultSetToItem(rs));
	            }
	        }
	        return items;
	    }

	    public int getCurrentStock(Connection conn) throws SQLException {
	        String sql = "SELECT COALESCE(SUM(quantity), 0) FROM Stock WHERE itemID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.itemID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return rs.getInt(1);
	                }
	            }
	        }
	        return 0;
	    }

	    public boolean barcodeExists(Connection conn, String barcode) throws SQLException {
	        String sql = "SELECT COUNT(*) FROM Item WHERE barcode=? AND itemID!=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, barcode);
	            pstmt.setInt(2, this.itemID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return rs.getInt(1) > 0;
	                }
	            }
	        }
	        return false;
	    }

	    private static Item mapResultSetToItem(ResultSet rs) throws SQLException {
	        Item item = new Item();
	        item.setItemID(rs.getInt("itemID"));
	        item.setCategoryID(rs.getInt("categoryID"));
	        item.setItemName(rs.getString("itemName"));
	        item.setDescription(rs.getString("description"));
	        item.setBarcode(rs.getString("barcode"));
	        item.setUnitPrice(rs.getDouble("unitPrice"));
	        item.setUnit(rs.getString("unit"));
	        item.setReorderLevel(rs.getInt("reorderLevel"));
	        item.setActive(rs.getBoolean("isActive"));
	        item.setCreatedDate(rs.getTimestamp("createdDate"));
	        return item;
	    }
}
