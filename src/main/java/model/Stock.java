package model;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class Stock {
	private int stockID;
    private int itemID;
    private int batchID;
    private int locationID;
    private int quantity;
    private Timestamp lastUpdated;
    private String status;
private String locationName;
    // Constructors
    public Stock() {}

    public Stock(int itemID, int batchID, int locationID, int quantity) {
        this.itemID = itemID;
        this.batchID = batchID;
        this.locationID = locationID;
        this.quantity = quantity;
        this.status = "Available";
    }
    public void setLocationName(String loc) {
    	this.locationName= loc;
    }
    public int getLocationName() {
    	return this.locationID;
    }
    // Getters and Setters
    public int getStockID() { return stockID; }
    public void setStockID(int stockID) { this.stockID = stockID; }

    public int getItemID() { return itemID; }
    public void setItemID(int itemID) { this.itemID = itemID; }

    public int getBatchID() { return batchID; }
    public void setBatchID(int batchID) { this.batchID = batchID; }

    public int getLocationID() { return locationID; }
    public void setLocationID(int locationID) { this.locationID = locationID; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }

    public Timestamp getLastUpdated() { return lastUpdated; }
    public void setLastUpdated(Timestamp lastUpdated) { this.lastUpdated = lastUpdated; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    // Database Operations
    public boolean create(Connection conn) throws SQLException {
        String sql = "INSERT INTO Stock (itemID, batchID, locationID, quantity, status) VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            pstmt.setInt(1, this.itemID);
            pstmt.setInt(2, this.batchID);
            pstmt.setInt(3, this.locationID);
            pstmt.setInt(4, this.quantity);
            pstmt.setString(5, this.status);
            
            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        this.stockID = rs.getInt(1);
                        return true;
                    }
                }
            }
        }
        return false;
    }

    public boolean update(Connection conn) throws SQLException {
        String sql = "UPDATE Stock SET itemID=?, batchID=?, locationID=?, quantity=?, status=?, lastUpdated=CURRENT_TIMESTAMP WHERE stockID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.itemID);
            pstmt.setInt(2, this.batchID);
            pstmt.setInt(3, this.locationID);
            pstmt.setInt(4, this.quantity);
            pstmt.setString(5, this.status);
            pstmt.setInt(6, this.stockID);
            return pstmt.executeUpdate() > 0;
        }
    }

    public boolean updateQuantity(Connection conn, int newQuantity) throws SQLException {
        String sql = "UPDATE Stock SET quantity=?, lastUpdated=CURRENT_TIMESTAMP WHERE stockID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, newQuantity);
            pstmt.setInt(2, this.stockID);
            if (pstmt.executeUpdate() > 0) {
                this.quantity = newQuantity;
                return true;
            }
        }
        return false;
    }

    public boolean delete(Connection conn) throws SQLException {
        String sql = "DELETE FROM Stock WHERE stockID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.stockID);
            return pstmt.executeUpdate() > 0;
        }
    }

    public static Stock findById(Connection conn, int stockID) throws SQLException {
        String sql = "SELECT * FROM Stock WHERE stockID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, stockID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToStock(rs);
                }
            }
        }
        return null;
    }

    public static Stock findByItemBatchLocation(Connection conn, int itemID, int batchID, int locationID) throws SQLException {
        String sql = "SELECT * FROM Stock WHERE itemID=? AND batchID=? AND locationID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, itemID);
            pstmt.setInt(2, batchID);
            pstmt.setInt(3, locationID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToStock(rs);
                }
            }
        }
        return null;
    }

    public static List<Stock> findByItem(Connection conn, int itemID) throws SQLException {
        List<Stock> stocks = new ArrayList<>();
        String sql = "SELECT * FROM Stock WHERE itemID=? ORDER BY locationID";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, itemID);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    stocks.add(mapResultSetToStock(rs));
                }
            }
        }
        return stocks;
    }

    public static List<Stock> findByLocation(Connection conn, int locationID) throws SQLException {
        List<Stock> stocks = new ArrayList<>();
        String sql = "SELECT * FROM Stock WHERE locationID=? ORDER BY itemID";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, locationID);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    stocks.add(mapResultSetToStock(rs));
                }
            }
        }
        return stocks;
    }

    public static List<Stock> findByBatch(Connection conn, int batchID) throws SQLException {
        List<Stock> stocks = new ArrayList<>();
        String sql = "SELECT * FROM Stock left join location on location.locationID = stock.locationID WHERE  batchID=? ";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, batchID);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    stocks.add(mapResultSetToStock(rs));
                }
            }
        }
        return stocks;
    }

    public static List<Stock> findAll(Connection conn) throws SQLException {
        List<Stock> stocks = new ArrayList<>();
        String sql = "SELECT * FROM Stock ORDER BY itemID, locationID";
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                stocks.add(mapResultSetToStock(rs));
            }
        }
        return stocks;
    }

    public static int getTotalQuantityByItem(Connection conn, int itemID) throws SQLException {
        String sql = "SELECT COALESCE(SUM(quantity), 0) FROM Stock WHERE itemID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, itemID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    public static boolean checkAvailability(Connection conn, int itemID, int batchID, int locationID, int requiredQty) throws SQLException {
        String sql = "SELECT quantity FROM Stock WHERE itemID=? AND batchID=? AND locationID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, itemID);
            pstmt.setInt(2, batchID);
            pstmt.setInt(3, locationID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("quantity") >= requiredQty;
                }
            }
        }
        return false;
    }

    private static Stock mapResultSetToStock(ResultSet rs) throws SQLException {
        Stock stock = new Stock();
        stock.setStockID(rs.getInt("stockID"));
        stock.setItemID(rs.getInt("itemID"));
        stock.setBatchID(rs.getInt("batchID"));
        //stock.setLocationName(rs.getString("locationName") != null?rs.getString("locationName"):"");
        stock.setQuantity(rs.getInt("quantity"));
        stock.setLastUpdated(rs.getTimestamp("lastUpdated"));
        stock.setStatus(rs.getString("status"));
        return stock;
    }
}
