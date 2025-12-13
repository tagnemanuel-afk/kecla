package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class Batch {
	 private int batchID;
	    private int itemID;
	    private String batchNumber;
	    private Date manufacturingDate;
	    private Date expirationDate;
	    private int quantity;
	    private double purchasePrice;
	    private String storageConditions;
	    private Timestamp createdDate;

	    // Constructors
	    public Batch() {}

	    public Batch(int itemID, String batchNumber, Date manufacturingDate, Date expirationDate, 
	                 int quantity, double purchasePrice) {
	        this.itemID = itemID;
	        this.batchNumber = batchNumber;
	        this.manufacturingDate = manufacturingDate;
	        this.expirationDate = expirationDate;
	        this.quantity = quantity;
	        this.purchasePrice = purchasePrice;
	    }

	    // Getters and Setters
	    public int getBatchID() { return batchID; }
	    public void setBatchID(int batchID) { this.batchID = batchID; }

	    public int getItemID() { return itemID; }
	    public void setItemID(int itemID) { this.itemID = itemID; }

	    public String getBatchNumber() { return batchNumber; }
	    public void setBatchNumber(String batchNumber) { this.batchNumber = batchNumber; }

	    public Date getManufacturingDate() { return manufacturingDate; }
	    public void setManufacturingDate(Date manufacturingDate) { this.manufacturingDate = manufacturingDate; }

	    public Date getExpirationDate() { return expirationDate; }
	    public void setExpirationDate(Date expirationDate) { this.expirationDate = expirationDate; }

	    public int getQuantity() { return quantity; }
	    public void setQuantity(int quantity) { this.quantity = quantity; }

	    public double getPurchasePrice() { return purchasePrice; }
	    public void setPurchasePrice(double purchasePrice) { this.purchasePrice = purchasePrice; }

	    public String getStorageConditions() { return storageConditions; }
	    public void setStorageConditions(String storageConditions) { this.storageConditions = storageConditions; }

	    public Timestamp getCreatedDate() { return createdDate; }
	    public void setCreatedDate(Timestamp createdDate) { this.createdDate = createdDate; }

	    // Database Operations
	    public boolean create(Connection conn) throws SQLException {
	        String sql = "INSERT INTO Batch (itemID, batchNumber, manufacturingDate, expirationDate, quantity, purchasePrice, storageConditions) VALUES (?, ?, ?, ?, ?, ?, ?)";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
	            pstmt.setInt(1, this.itemID);
	            pstmt.setString(2, this.batchNumber);
	            pstmt.setDate(3, this.manufacturingDate);
	            pstmt.setDate(4, this.expirationDate);
	            pstmt.setInt(5, this.quantity);
	            pstmt.setDouble(6, this.purchasePrice);
	            pstmt.setString(7, this.storageConditions);
	            
	            int affectedRows = pstmt.executeUpdate();
	            if (affectedRows > 0) {
	                try (ResultSet rs = pstmt.getGeneratedKeys()) {
	                    if (rs.next()) {
	                        this.batchID = rs.getInt(1);
	                        return true;
	                    }
	                }
	            }
	        }
	        return false;
	    }

	    public boolean update(Connection conn) throws SQLException {
	        String sql = "UPDATE Batch SET itemID=?, batchNumber=?, manufacturingDate=?, expirationDate=?, quantity=?, purchasePrice=?, storageConditions=? WHERE batchID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.itemID);
	            pstmt.setString(2, this.batchNumber);
	            pstmt.setDate(3, this.manufacturingDate);
	            pstmt.setDate(4, this.expirationDate);
	            pstmt.setInt(5, this.quantity);
	            pstmt.setDouble(6, this.purchasePrice);
	            pstmt.setString(7, this.storageConditions);
	            pstmt.setInt(8, this.batchID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public boolean delete(Connection conn) throws SQLException {
	        String sql = "DELETE FROM Batch WHERE batchID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.batchID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public static Batch findById(Connection conn, int batchID) throws SQLException {
	        String sql = "SELECT * FROM Batch WHERE batchID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, batchID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToBatch(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static Batch findByBatchNumber(Connection conn, String batchNumber) throws SQLException {
	        String sql = "SELECT * FROM Batch WHERE batchNumber=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, batchNumber);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToBatch(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static List<Batch> findAll(Connection conn) throws SQLException {
	        List<Batch> batches = new ArrayList<>();
	        String sql = "SELECT * FROM Batch ORDER BY expirationDate";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                batches.add(mapResultSetToBatch(rs));
	            }
	        }
	        return batches;
	    }

	    public static List<Batch> findByItem(Connection conn, int itemID) throws SQLException {
	        List<Batch> batches = new ArrayList<>();
	        String sql = "SELECT * FROM Batch WHERE itemID=? ORDER BY expirationDate";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, itemID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    batches.add(mapResultSetToBatch(rs));
	                }
	            }
	        }
	        return batches;
	    }

	    public static List<Batch> findExpiringSoon(Connection conn, int daysAhead) throws SQLException {
	        List<Batch> batches = new ArrayList<>();
	        String sql = "SELECT * FROM Batch WHERE expirationDate BETWEEN CURRENT_DATE AND CURRENT_DATE + ? ORDER BY expirationDate";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, daysAhead);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    batches.add(mapResultSetToBatch(rs));
	                }
	            }
	        }
	        return batches;
	    }

	    public static List<Batch> findExpired(Connection conn) throws SQLException {
	        List<Batch> batches = new ArrayList<>();
	        String sql = "SELECT * FROM Batch WHERE expirationDate < CURRENT_DATE ORDER BY expirationDate DESC";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                batches.add(mapResultSetToBatch(rs));
	            }
	        }
	        return batches;
	    }

	    public boolean isExpired() {
	        return this.expirationDate != null && this.expirationDate.before(new Date(System.currentTimeMillis()));
	    }

	    public int getDaysUntilExpiration() {
	        if (this.expirationDate == null) return -1;
	        long diff = this.expirationDate.getTime() - System.currentTimeMillis();
	        return (int) (diff / (1000 * 60 * 60 * 24));
	    }

	    public int getCurrentStockQuantity(Connection conn) throws SQLException {
	        String sql = "SELECT COALESCE(SUM(quantity), 0) FROM Stock WHERE batchID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.batchID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return rs.getInt(1);
	                }
	            }
	        }
	        return 0;
	    }

	    public static boolean batchNumberExists(Connection conn, String batchNumber) throws SQLException {
	        String sql = "SELECT COUNT(*) FROM Batch WHERE batchNumber=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, batchNumber);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return rs.getInt(1) > 0;
	                }
	            }
	        }
	        return false;
	    }

	    private static Batch mapResultSetToBatch(ResultSet rs) throws SQLException {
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
