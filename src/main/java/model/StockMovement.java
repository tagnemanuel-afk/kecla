package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class StockMovement {
	 private int movementID;
	    private int itemID;
	    private int batchID;
	    private int fromLocationID;
	    private int toLocationID;
	    private int quantity;
	    private Timestamp movementDate;
	    private String movedBy;
	    private String reason;
	    private String status;

	    // Constructors
	    public StockMovement() {}

	    public StockMovement(int itemID, int batchID, int fromLocationID, int toLocationID, 
	                        int quantity, String movedBy, String reason) {
	        this.itemID = itemID;
	        this.batchID = batchID;
	        this.fromLocationID = fromLocationID;
	        this.toLocationID = toLocationID;
	        this.quantity = quantity;
	        this.movedBy = movedBy;
	        this.reason = reason;
	        this.status = "Completed";
	    }

	    // Getters and Setters
	    public int getMovementID() { return movementID; }
	    public void setMovementID(int movementID) { this.movementID = movementID; }

	    public int getItemID() { return itemID; }
	    public void setItemID(int itemID) { this.itemID = itemID; }

	    public int getBatchID() { return batchID; }
	    public void setBatchID(int batchID) { this.batchID = batchID; }

	    public int getFromLocationID() { return fromLocationID; }
	    public void setFromLocationID(int fromLocationID) { this.fromLocationID = fromLocationID; }

	    public int getToLocationID() { return toLocationID; }
	    public void setToLocationID(int toLocationID) { this.toLocationID = toLocationID; }

	    public int getQuantity() { return quantity; }
	    public void setQuantity(int quantity) { this.quantity = quantity; }

	    public Timestamp getMovementDate() { return movementDate; }
	    public void setMovementDate(Timestamp movementDate) { this.movementDate = movementDate; }

	    public String getMovedBy() { return movedBy; }
	    public void setMovedBy(String movedBy) { this.movedBy = movedBy; }

	    public String getReason() { return reason; }
	    public void setReason(String reason) { this.reason = reason; }

	    public String getStatus() { return status; }
	    public void setStatus(String status) { this.status = status; }

	    // Database Operations
	    public boolean create(Connection conn) throws SQLException {
	        conn.setAutoCommit(false);
	        try {
	            // Check stock availability at source location
	            if (!Stock.checkAvailability(conn, itemID, batchID, fromLocationID, quantity)) {
	                conn.rollback();
	                return false;
	            }

	            String sql = "INSERT INTO StockMovement (itemID, batchID, fromLocationID, toLocationID, quantity, movedBy, reason, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
	            try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
	                pstmt.setInt(1, this.itemID);
	                pstmt.setInt(2, this.batchID);
	                pstmt.setInt(3, this.fromLocationID);
	                pstmt.setInt(4, this.toLocationID);
	                pstmt.setInt(5, this.quantity);
	                pstmt.setString(6, this.movedBy);
	                pstmt.setString(7, this.reason);
	                pstmt.setString(8, this.status);
	                
	                int affectedRows = pstmt.executeUpdate();
	                if (affectedRows > 0) {
	                    try (ResultSet rs = pstmt.getGeneratedKeys()) {
	                        if (rs.next()) {
	                            this.movementID = rs.getInt(1);
	                            
	                            // Update stock at source location
	                            Stock fromStock = Stock.findByItemBatchLocation(conn, itemID, batchID, fromLocationID);
	                            if (fromStock != null) {
	                                fromStock.updateQuantity(conn, fromStock.getQuantity() - quantity);
	                            }
	                            
	                            // Update stock at destination location
	                            Stock toStock = Stock.findByItemBatchLocation(conn, itemID, batchID, toLocationID);
	                            if (toStock != null) {
	                                toStock.updateQuantity(conn, toStock.getQuantity() + quantity);
	                            } else {
	                                toStock = new Stock(itemID, batchID, toLocationID, quantity);
	                                toStock.create(conn);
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
	        String sql = "UPDATE StockMovement SET itemID=?, batchID=?, fromLocationID=?, toLocationID=?, quantity=?, movedBy=?, reason=?, status=? WHERE movementID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.itemID);
	            pstmt.setInt(2, this.batchID);
	            pstmt.setInt(3, this.fromLocationID);
	            pstmt.setInt(4, this.toLocationID);
	            pstmt.setInt(5, this.quantity);
	            pstmt.setString(6, this.movedBy);
	            pstmt.setString(7, this.reason);
	            pstmt.setString(8, this.status);
	            pstmt.setInt(9, this.movementID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public boolean cancel(Connection conn) throws SQLException {
	        String sql = "UPDATE StockMovement SET status='Cancelled' WHERE movementID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.movementID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public static StockMovement findById(Connection conn, int movementID) throws SQLException {
	        String sql = "SELECT * FROM StockMovement WHERE movementID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, movementID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToStockMovement(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static List<StockMovement> findAll(Connection conn) throws SQLException {
	        List<StockMovement> movements = new ArrayList<>();
	        String sql = "SELECT * FROM StockMovement ORDER BY movementDate DESC";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                movements.add(mapResultSetToStockMovement(rs));
	            }
	        }
	        return movements;
	    }

	    public static List<StockMovement> findByDateRange(Connection conn, Date startDate, Date endDate) throws SQLException {
	        List<StockMovement> movements = new ArrayList<>();
	        String sql = "SELECT * FROM StockMovement WHERE movementDate BETWEEN ? AND ? ORDER BY movementDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setDate(1, startDate);
	            pstmt.setDate(2, endDate);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    movements.add(mapResultSetToStockMovement(rs));
	                }
	            }
	        }
	        return movements;
	    }

	    private static StockMovement mapResultSetToStockMovement(ResultSet rs) throws SQLException {
	        StockMovement movement = new StockMovement();
	        movement.setMovementID(rs.getInt("movementID"));
	        movement.setItemID(rs.getInt("itemID"));
	        movement.setBatchID(rs.getInt("batchID"));
	        movement.setFromLocationID(rs.getInt("fromLocationID"));
	        movement.setToLocationID(rs.getInt("toLocationID"));
	        movement.setQuantity(rs.getInt("quantity"));
	        movement.setMovementDate(rs.getTimestamp("movementDate"));
	        movement.setMovedBy(rs.getString("movedBy"));
	        movement.setReason(rs.getString("reason"));
	        movement.setStatus(rs.getString("status"));
	        return movement;
	    }
	}

	
	  
