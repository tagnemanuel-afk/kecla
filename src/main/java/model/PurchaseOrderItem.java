package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class PurchaseOrderItem {
	 private int orderItemID;
	    private int orderID;
	    private int itemID;
	    private int quantity;
	    private double unitPrice;
	    private double totalPrice;

	    // Constructors
	    public PurchaseOrderItem() {}

	    public PurchaseOrderItem(int orderID, int itemID, int quantity, double unitPrice) {
	        this.orderID = orderID;
	        this.itemID = itemID;
	        this.quantity = quantity;
	        this.unitPrice = unitPrice;
	        this.totalPrice = quantity * unitPrice;
	    }

	    // Getters and Setters
	    public int getOrderItemID() { return orderItemID; }
	    public void setOrderItemID(int orderItemID) { this.orderItemID = orderItemID; }

	    public int getOrderID() { return orderID; }
	    public void setOrderID(int orderID) { this.orderID = orderID; }

	    public int getItemID() { return itemID; }
	    public void setItemID(int itemID) { this.itemID = itemID; }

	    public int getQuantity() { return quantity; }
	    public void setQuantity(int quantity) { this.quantity = quantity; }

	    public double getUnitPrice() { return unitPrice; }
	    public void setUnitPrice(double unitPrice) { this.unitPrice = unitPrice; }

	    public double getTotalPrice() { return totalPrice; }
	    public void setTotalPrice(double totalPrice) { this.totalPrice = totalPrice; }

	    // Database Operations
	    public boolean create(Connection conn) throws SQLException {
	        String sql = "INSERT INTO PurchaseOrderItem (orderID, itemID, quantity, unitPrice, totalPrice) VALUES (?, ?, ?, ?, ?)";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
	            pstmt.setInt(1, this.orderID);
	            pstmt.setInt(2, this.itemID);
	            pstmt.setInt(3, this.quantity);
	            pstmt.setDouble(4, this.unitPrice);
	            pstmt.setDouble(5, this.totalPrice);
	            
	            int affectedRows = pstmt.executeUpdate();
	            if (affectedRows > 0) {
	                try (ResultSet rs = pstmt.getGeneratedKeys()) {
	                    if (rs.next()) {
	                        this.orderItemID = rs.getInt(1);
	                        return true;
	                    }
	                }
	            }
	        }
	        return false;
	    }

	    public boolean update(Connection conn) throws SQLException {
	        String sql = "UPDATE PurchaseOrderItem SET itemID=?, quantity=?, unitPrice=?, totalPrice=? WHERE orderItemID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.itemID);
	            pstmt.setInt(2, this.quantity);
	            pstmt.setDouble(3, this.unitPrice);
	            pstmt.setDouble(4, this.totalPrice);
	            pstmt.setInt(5, this.orderItemID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public boolean delete(Connection conn) throws SQLException {
	        String sql = "DELETE FROM PurchaseOrderItem WHERE orderItemID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.orderItemID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public static PurchaseOrderItem findById(Connection conn, int orderItemID) throws SQLException {
	        String sql = "SELECT * FROM PurchaseOrderItem WHERE orderItemID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, orderItemID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToPurchaseOrderItem(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static List<PurchaseOrderItem> findByOrder(Connection conn, int orderID) throws SQLException {
	        List<PurchaseOrderItem> items = new ArrayList<>();
	        String sql = "SELECT * FROM PurchaseOrderItem WHERE orderID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, orderID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    items.add(mapResultSetToPurchaseOrderItem(rs));
	                }
	            }
	        }
	        return items;
	    }

	    public static double calculateOrderTotal(Connection conn, int orderID) throws SQLException {
	        String sql = "SELECT COALESCE(SUM(totalPrice), 0) FROM PurchaseOrderItem WHERE orderID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, orderID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return rs.getDouble(1);
	                }
	            }
	        }
	        return 0.0;
	    }

	    private static PurchaseOrderItem mapResultSetToPurchaseOrderItem(ResultSet rs) throws SQLException {
	        PurchaseOrderItem item = new PurchaseOrderItem();
	        item.setOrderItemID(rs.getInt("orderItemID"));
	        item.setOrderID(rs.getInt("orderID"));
	        item.setItemID(rs.getInt("itemID"));
	        item.setQuantity(rs.getInt("quantity"));
	        item.setUnitPrice(rs.getDouble("unitPrice"));
	        item.setTotalPrice(rs.getDouble("totalPrice"));
	        return item;
	    }
}
