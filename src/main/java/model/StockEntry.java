package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class StockEntry {
	 private int entryID;
	    private int supplierID;
	    private int itemID;
	    private int batchID;
	    private int locationID;
	    private int quantity;
	    private double unitPrice;
	    private double totalAmount;
	    private Timestamp entryDate;
	    private String receivedBy;
	    private String status;
	    private String notes;

	    // Constructors
	    public StockEntry() {}

	    public StockEntry(int supplierID, int itemID, int batchID, int locationID, 
	                     int quantity, double unitPrice, String receivedBy) {
	        this.supplierID = supplierID;
	        this.itemID = itemID;
	        this.batchID = batchID;
	        this.locationID = locationID;
	        this.quantity = quantity;
	        this.unitPrice = unitPrice;
	        this.totalAmount = quantity * unitPrice;
	        this.receivedBy = receivedBy;
	        this.status = "Completed";
	    }

	    // Getters and Setters
	    public int getEntryID() { return entryID; }
	    public void setEntryID(int entryID) { this.entryID = entryID; }

	    public int getSupplierID() { return supplierID; }
	    public void setSupplierID(int supplierID) { this.supplierID = supplierID; }

	    public int getItemID() { return itemID; }
	    public void setItemID(int itemID) { this.itemID = itemID; }

	    public int getBatchID() { return batchID; }
	    public void setBatchID(int batchID) { this.batchID = batchID; }

	    public int getLocationID() { return locationID; }
	    public void setLocationID(int locationID) { this.locationID = locationID; }

	    public int getQuantity() { return quantity; }
	    public void setQuantity(int quantity) { this.quantity = quantity; }

	    public double getUnitPrice() { return unitPrice; }
	    public void setUnitPrice(double unitPrice) { this.unitPrice = unitPrice; }

	    public double getTotalAmount() { return totalAmount; }
	    public void setTotalAmount(double totalAmount) { this.totalAmount = totalAmount; }

	    public Timestamp getEntryDate() { return entryDate; }
	    public void setEntryDate(Timestamp entryDate) { this.entryDate = entryDate; }

	    public String getReceivedBy() { return receivedBy; }
	    public void setReceivedBy(String receivedBy) { this.receivedBy = receivedBy; }

	    public String getStatus() { return status; }
	    public void setStatus(String status) { this.status = status; }

	    public String getNotes() { return notes; }
	    public void setNotes(String notes) { this.notes = notes; }

	    // Database Operations
	    public boolean create(Connection conn) throws SQLException {
	        conn.setAutoCommit(false);
	        try {
	            String sql = "INSERT INTO StockEntry (supplierID, itemID, batchID, locationID, quantity, unitPrice, totalAmount, receivedBy, status, notes) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
	            try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
	                pstmt.setInt(1, this.supplierID);
	                pstmt.setInt(2, this.itemID);
	                pstmt.setInt(3, this.batchID);
	                pstmt.setInt(4, this.locationID);
	                pstmt.setInt(5, this.quantity);
	                pstmt.setDouble(6, this.unitPrice);
	                pstmt.setDouble(7, this.totalAmount);
	                pstmt.setString(8, this.receivedBy);
	                pstmt.setString(9, this.status);
	                pstmt.setString(10, this.notes);
	                
	                int affectedRows = pstmt.executeUpdate();
	                if (affectedRows > 0) {
	                    try (ResultSet rs = pstmt.getGeneratedKeys()) {
	                        if (rs.next()) {
	                            this.entryID = rs.getInt(1);
	                            
	                            // Update stock
	                            Stock stock = Stock.findByItemBatchLocation(conn, itemID, batchID, locationID);
	                            if (stock != null) {
	                                stock.updateQuantity(conn, stock.getQuantity() + quantity);
	                            } else {
	                                stock = new Stock(itemID, batchID, locationID, quantity);
	                                stock.create(conn);
	                            }
	                            
	                            conn.commit();
	                            return true;
	                        }
	                    }
	                }
	            }
	            conn.rollback();
	        } catch (SQLException e) {
	            conn.rollback();
	            throw e;
	        } finally {
	            conn.setAutoCommit(true);
	        }
	        return false;
	    }

	    public boolean update(Connection conn) throws SQLException {
	        String sql = "UPDATE StockEntry SET supplierID=?, itemID=?, batchID=?, locationID=?, quantity=?, unitPrice=?, totalAmount=?, receivedBy=?, status=?, notes=? WHERE entryID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.supplierID);
	            pstmt.setInt(2, this.itemID);
	            pstmt.setInt(3, this.batchID);
	            pstmt.setInt(4, this.locationID);
	            pstmt.setInt(5, this.quantity);
	            pstmt.setDouble(6, this.unitPrice);
	            pstmt.setDouble(7, this.totalAmount);
	            pstmt.setString(8, this.receivedBy);
	            pstmt.setString(9, this.status);
	            pstmt.setString(10, this.notes);
	            pstmt.setInt(11, this.entryID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public boolean cancel(Connection conn) throws SQLException {
	        String sql = "UPDATE StockEntry SET status='Cancelled' WHERE entryID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.entryID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public static StockEntry findById(Connection conn, int entryID) throws SQLException {
	        String sql = "SELECT * FROM StockEntry WHERE entryID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, entryID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToStockEntry(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static List<StockEntry> findAll(Connection conn) throws SQLException {
	        List<StockEntry> entries = new ArrayList<>();
	        String sql = "SELECT * FROM StockEntry ORDER BY entryDate DESC";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                entries.add(mapResultSetToStockEntry(rs));
	            }
	        }
	        return entries;
	    }

	    public static List<StockEntry> findBySupplier(Connection conn, int supplierID) throws SQLException {
	        List<StockEntry> entries = new ArrayList<>();
	        String sql = "SELECT * FROM StockEntry WHERE supplierID=? ORDER BY entryDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, supplierID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    entries.add(mapResultSetToStockEntry(rs));
	                }
	            }
	        }
	        return entries;
	    }

	    public static List<StockEntry> findByDateRange(Connection conn, Date startDate, Date endDate) throws SQLException {
	        List<StockEntry> entries = new ArrayList<>();
	        String sql = "SELECT * FROM StockEntry WHERE entryDate BETWEEN ? AND ? ORDER BY entryDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setDate(1, startDate);
	            pstmt.setDate(2, endDate);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    entries.add(mapResultSetToStockEntry(rs));
	                }
	            }
	        }
	        return entries;
	    }

	    private static StockEntry mapResultSetToStockEntry(ResultSet rs) throws SQLException {
	        StockEntry entry = new StockEntry();
	        entry.setEntryID(rs.getInt("entryID"));
	        entry.setSupplierID(rs.getInt("supplierID"));
	        entry.setItemID(rs.getInt("itemID"));
	        entry.setBatchID(rs.getInt("batchID"));
	        entry.setLocationID(rs.getInt("locationID"));
	        entry.setQuantity(rs.getInt("quantity"));
	        entry.setUnitPrice(rs.getDouble("unitPrice"));
	        entry.setTotalAmount(rs.getDouble("totalAmount"));
	        entry.setEntryDate(rs.getTimestamp("entryDate"));
	        entry.setReceivedBy(rs.getString("receivedBy"));
	        entry.setStatus(rs.getString("status"));
	        entry.setNotes(rs.getString("notes"));
	        return entry;
	    }
}
