package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class StockDispatch {
	 	private int dispatchID;
	    private int itemID;
	    private int batchID;
	    private int locationID;
	    private int quantity;
	    private Timestamp dispatchDate;
	    private String dispatchedBy;
	    private String destination;
	    private String status;
	    private String notes;

	    // Constructors
	    public StockDispatch() {}

	    public StockDispatch(int itemID, int batchID, int locationID, int quantity, 
	                        String dispatchedBy, String destination) {
	        this.itemID = itemID;
	        this.batchID = batchID;
	        this.locationID = locationID;
	        this.quantity = quantity;
	        this.dispatchedBy = dispatchedBy;
	        this.destination = destination;
	        this.status = "Completed";
	    }

	    // Getters and Setters
	    public int getDispatchID() { return dispatchID; }
	    public void setDispatchID(int dispatchID) { this.dispatchID = dispatchID; }

	    public int getItemID() { return itemID; }
	    public void setItemID(int itemID) { this.itemID = itemID; }

	    public int getBatchID() { return batchID; }
	    public void setBatchID(int batchID) { this.batchID = batchID; }

	    public int getLocationID() { return locationID; }
	    public void setLocationID(int locationID) { this.locationID = locationID; }

	    public int getQuantity() { return quantity; }
	    public void setQuantity(int quantity) { this.quantity = quantity; }

	    public Timestamp getDispatchDate() { return dispatchDate; }
	    public void setDispatchDate(Timestamp dispatchDate) { this.dispatchDate = dispatchDate; }

	    public String getDispatchedBy() { return dispatchedBy; }
	    public void setDispatchedBy(String dispatchedBy) { this.dispatchedBy = dispatchedBy; }

	    public String getDestination() { return destination; }
	    public void setDestination(String destination) { this.destination = destination; }

	    public String getStatus() { return status; }
	    public void setStatus(String status) { this.status = status; }

	    public String getNotes() { return notes; }
	    public void setNotes(String notes) { this.notes = notes; }

	    // Database Operations
	    public boolean create(Connection conn) throws SQLException {
	        conn.setAutoCommit(false);
	        try {
	            // Check stock availability
	          //  if (!Stock.checkAvailability(conn, itemID, batchID, locationID, quantity)) {
	            //    conn.rollback();
	             //   return false;
	            //}

	            String sql = "INSERT INTO StockDispatch (itemID, batchID, locationID, quantity, dispatchedBy, destination, status, notes) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
	            try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
	                pstmt.setInt(1, this.itemID);
	                pstmt.setInt(2, this.batchID);
	                pstmt.setInt(3, this.locationID);
	                pstmt.setInt(4, this.quantity);
	                pstmt.setString(5, this.dispatchedBy);
	                pstmt.setString(6, this.destination);
	                pstmt.setString(7, this.status);
	                pstmt.setString(8, this.notes);
	                
	                int affectedRows = pstmt.executeUpdate();
	                if (affectedRows > 0) {
	                    try (ResultSet rs = pstmt.getGeneratedKeys()) {
	                        if (rs.next()) {
	                            this.dispatchID = rs.getInt(1);
	                            
	                            // Update stock
	                            Stock stock = Stock.findByItemBatchLocation(conn, itemID, batchID, locationID);
	                            if (stock != null) {
	                                stock.updateQuantity(conn, stock.getQuantity() - quantity);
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
	        String sql = "UPDATE StockDispatch SET itemID=?, batchID=?, locationID=?, quantity=?, dispatchedBy=?, destination=?, status=?, notes=? WHERE dispatchID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.itemID);
	            pstmt.setInt(2, this.batchID);
	            pstmt.setInt(3, this.locationID);
	            pstmt.setInt(4, this.quantity);
	            pstmt.setString(5, this.dispatchedBy);
	            pstmt.setString(6, this.destination);
	            pstmt.setString(7, this.status);
	            pstmt.setString(8, this.notes);
	            pstmt.setInt(9, this.dispatchID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public boolean cancel(Connection conn) throws SQLException {
	        String sql = "UPDATE StockDispatch SET status='Cancelled' WHERE dispatchID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.dispatchID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public static StockDispatch findById(Connection conn, int dispatchID) throws SQLException {
	        String sql = "SELECT * FROM StockDispatch WHERE dispatchID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, dispatchID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToStockDispatch(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static List<StockDispatch> findAll(Connection conn) throws SQLException {
	        List<StockDispatch> dispatches = new ArrayList<>();
	        String sql = "SELECT * FROM StockDispatch ORDER BY dispatchDate DESC";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                dispatches.add(mapResultSetToStockDispatch(rs));
	            }
	        }
	        return dispatches;
	    }

	    public static List<StockDispatch> findByDateRange(Connection conn, Date startDate, Date endDate) throws SQLException {
	        List<StockDispatch> dispatches = new ArrayList<>();
	        String sql = "SELECT * FROM StockDispatch WHERE dispatchDate BETWEEN ? AND ? ORDER BY dispatchDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setDate(1, startDate);
	            pstmt.setDate(2, endDate);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    dispatches.add(mapResultSetToStockDispatch(rs));
	                }
	            }
	        }
	        return dispatches;
	    }

	    public static List<StockDispatch> findByLocation(Connection conn, int locationID) throws SQLException {
	        List<StockDispatch> dispatches = new ArrayList<>();
	        String sql = "SELECT * FROM StockDispatch WHERE locationID=? ORDER BY dispatchDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, locationID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    dispatches.add(mapResultSetToStockDispatch(rs));
	                }
	            }
	        }
	        return dispatches;
	    }

	    private static StockDispatch mapResultSetToStockDispatch(ResultSet rs) throws SQLException {
	        StockDispatch dispatch = new StockDispatch();
	        dispatch.setDispatchID(rs.getInt("dispatchID"));
	        dispatch.setItemID(rs.getInt("itemID"));
	        dispatch.setBatchID(rs.getInt("batchID"));
	        dispatch.setLocationID(rs.getInt("locationID"));
	        dispatch.setQuantity(rs.getInt("quantity"));
	        dispatch.setDispatchDate(rs.getTimestamp("dispatchDate"));
	        dispatch.setDispatchedBy(rs.getString("dispatchedBy"));
	        dispatch.setDestination(rs.getString("destination"));
	        dispatch.setStatus(rs.getString("status"));
	        dispatch.setNotes(rs.getString("notes"));
	        return dispatch;
	    }
}
