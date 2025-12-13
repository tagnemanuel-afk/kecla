package model;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class StockAdjustment {
	  private int adjustmentID;
	    private int itemID;
	    private int batchID;
	    private int locationID;
	    private int quantityChange;
	    private String adjustmentType;
	    private String reason;
	    private Timestamp adjustmentDate;
	    private String adjustedBy;
	    private String status;

	    // Constructors
	    public StockAdjustment() {}

	    public StockAdjustment(int itemID, int batchID, int locationID, int quantityChange, 
	                          String adjustmentType, String reason, String adjustedBy) {
	        this.itemID = itemID;
	        this.batchID = batchID;
	        this.locationID = locationID;
	        this.quantityChange = quantityChange;
	        this.adjustmentType = adjustmentType;
	        this.reason = reason;
	        this.adjustedBy = adjustedBy;
	        this.status = "Pending";
	    }

	    // Getters and Setters
	    public int getAdjustmentID() { return adjustmentID; }
	    public void setAdjustmentID(int adjustmentID) { this.adjustmentID = adjustmentID; }

	    public int getItemID() { return itemID; }
	    public void setItemID(int itemID) { this.itemID = itemID; }

	    public int getBatchID() { return batchID; }
	    public void setBatchID(int batchID) { this.batchID = batchID; }

	    public int getLocationID() { return locationID; }
	    public void setLocationID(int locationID) { this.locationID = locationID; }

	    public int getQuantityChange() { return quantityChange; }
	    public void setQuantityChange(int quantityChange) { this.quantityChange = quantityChange; }

	    public String getAdjustmentType() { return adjustmentType; }
	    public void setAdjustmentType(String adjustmentType) { this.adjustmentType = adjustmentType; }

	    public String getReason() { return reason; }
	    public void setReason(String reason) { this.reason = reason; }

	    public Timestamp getAdjustmentDate() { return adjustmentDate; }
	    public void setAdjustmentDate(Timestamp adjustmentDate) { this.adjustmentDate = adjustmentDate; }

	    public String getAdjustedBy() { return adjustedBy; }
	    public void setAdjustedBy(String adjustedBy) { this.adjustedBy = adjustedBy; }

	    public String getStatus() { return status; }
	    public void setStatus(String status) { this.status = status; }

	    // Database Operations
	    public boolean create(Connection conn) throws SQLException {
	        String sql = "INSERT INTO StockAdjustment (itemID, batchID, locationID, quantityChange, adjustmentType, reason, adjustedBy, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
	            pstmt.setInt(1, this.itemID);
	            pstmt.setInt(2, this.batchID);
	            pstmt.setInt(3, this.locationID);
	            pstmt.setInt(4, this.quantityChange);
	            pstmt.setString(5, this.adjustmentType);
	            pstmt.setString(6, this.reason);
	            pstmt.setString(7, this.adjustedBy);
	            pstmt.setString(8, this.status);
	            
	            int affectedRows = pstmt.executeUpdate();
	            if (affectedRows > 0) {
	                try (ResultSet rs = pstmt.getGeneratedKeys()) {
	                    if (rs.next()) {
	                        this.adjustmentID = rs.getInt(1);
	                        return true;
	                    }
	                }
	            }
	        }
	        return false;
	    }

	    public boolean approve(Connection conn) throws SQLException {
	        conn.setAutoCommit(false);
	        try {
	            String sql = "UPDATE StockAdjustment SET status='Approved' WHERE adjustmentID=?";
	            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	                pstmt.setInt(1, this.adjustmentID);
	                if (pstmt.executeUpdate() > 0) {
	                    // Update stock
	                    Stock stock = Stock.findByItemBatchLocation(conn, itemID, batchID, locationID);
	                    if (stock != null) {
	                        int newQuantity = stock.getQuantity() + quantityChange;
	                        if (newQuantity < 0) {
	                            conn.rollback();
	                            return false;
	                        }
	                        stock.updateQuantity(conn, newQuantity);
	                    }
	                    this.status = "Approved";
	                    conn.commit();
	                    return true;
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

	    public static StockAdjustment findById(Connection conn, int adjustmentID) throws SQLException {
	        String sql = "SELECT * FROM StockAdjustment WHERE adjustmentID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, adjustmentID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToStockAdjustment(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static List<StockAdjustment> findAll(Connection conn) throws SQLException {
	        List<StockAdjustment> adjustments = new ArrayList<>();
	        String sql = "SELECT * FROM StockAdjustment ORDER BY adjustmentDate DESC";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                adjustments.add(mapResultSetToStockAdjustment(rs));
	            }
	        }
	        return adjustments;
	    }

	    public static List<StockAdjustment> findPending(Connection conn) throws SQLException {
	        List<StockAdjustment> adjustments = new ArrayList<>();
	        String sql = "SELECT * FROM StockAdjustment WHERE status='Pending' ORDER BY adjustmentDate";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                adjustments.add(mapResultSetToStockAdjustment(rs));
	            }
	        }
	        return adjustments;
	    }

	    private static StockAdjustment mapResultSetToStockAdjustment(ResultSet rs) throws SQLException {
	        StockAdjustment adjustment = new StockAdjustment();
	        adjustment.setAdjustmentID(rs.getInt("adjustmentID"));
	        adjustment.setItemID(rs.getInt("itemID"));
	        adjustment.setBatchID(rs.getInt("batchID"));
	        adjustment.setLocationID(rs.getInt("locationID"));
	        adjustment.setQuantityChange(rs.getInt("quantityChange"));
	        adjustment.setAdjustmentType(rs.getString("adjustmentType"));
	        adjustment.setReason(rs.getString("reason"));
	        adjustment.setAdjustmentDate(rs.getTimestamp("adjustmentDate"));
	        adjustment.setAdjustedBy(rs.getString("adjustedBy"));
	        adjustment.setStatus(rs.getString("status"));
	        return adjustment;
	    }
}
