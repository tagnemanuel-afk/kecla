package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class SalesOrderItem {
	 private int salesOrderItemID;
	    private int salesOrderID;
	    private int itemID;
	    private int batchID;
	    private int quantity;
	    private double unitPrice;
	    private double discount;
	    private double totalPrice;

	    // Constructors
	    public SalesOrderItem() {}

	    public SalesOrderItem(int salesOrderID, int itemID, int batchID, int quantity, double unitPrice) {
	        this.salesOrderID = salesOrderID;
	        this.itemID = itemID;
	        this.batchID = batchID;
	        this.quantity = quantity;
	        this.unitPrice = unitPrice;
	        this.discount = 0.0;
	        this.totalPrice = quantity * unitPrice;
	    }

	    // Getters and Setters
	    public int getSalesOrderItemID() { return salesOrderItemID; }
	    public void setSalesOrderItemID(int salesOrderItemID) { this.salesOrderItemID = salesOrderItemID; }

	    public int getSalesOrderID() { return salesOrderID; }
	    public void setSalesOrderID(int salesOrderID) { this.salesOrderID = salesOrderID; }

	    public int getItemID() { return itemID; }
	    public void setItemID(int itemID) { this.itemID = itemID; }

	    public int getBatchID() { return batchID; }
	    public void setBatchID(int batchID) { this.batchID = batchID; }

	    public int getQuantity() { return quantity; }
	    public void setQuantity(int quantity) { this.quantity = quantity; }

	    public double getUnitPrice() { return unitPrice; }
	    public void setUnitPrice(double unitPrice) { this.unitPrice = unitPrice; }

	    public double getDiscount() { return discount; }
	    public void setDiscount(double discount) { this.discount = discount; }

	    public double getTotalPrice() { return totalPrice; }
	    public void setTotalPrice(double totalPrice) { this.totalPrice = totalPrice; }

	    // Database Operations
	    public boolean create(Connection conn) throws SQLException {
	        String sql = "INSERT INTO SalesOrderItem (salesOrderID, itemID, batchID, quantity, unitPrice, discount, totalPrice) VALUES (?, ?, ?, ?, ?, ?, ?)";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
	            pstmt.setInt(1, this.salesOrderID);
	            pstmt.setInt(2, this.itemID);
	            pstmt.setInt(3, this.batchID);
	            pstmt.setInt(4, this.quantity);
	            pstmt.setDouble(5, this.unitPrice);
	            pstmt.setDouble(6, this.discount);
	            pstmt.setDouble(7, this.totalPrice);
	            
	            int affectedRows = pstmt.executeUpdate();
	            if (affectedRows > 0) {
	                try (ResultSet rs = pstmt.getGeneratedKeys()) {
	                    if (rs.next()) {
	                        this.salesOrderItemID = rs.getInt(1);
	                        return true;
	                    }
	                }
	            }
	        }
	        return false;
	    }

	    public boolean update(Connection conn) throws SQLException {
	        String sql = "UPDATE SalesOrderItem SET itemID=?, batchID=?, quantity=?, unitPrice=?, discount=?, totalPrice=? WHERE salesOrderItemID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.itemID);
	            pstmt.setInt(2, this.batchID);
	            pstmt.setInt(3, this.quantity);
	            pstmt.setDouble(4, this.unitPrice);
	            pstmt.setDouble(5, this.discount);
	            pstmt.setDouble(6, this.totalPrice);
	            pstmt.setInt(7, this.salesOrderItemID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public boolean delete(Connection conn) throws SQLException {
	        String sql = "DELETE FROM SalesOrderItem WHERE salesOrderItemID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.salesOrderItemID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public static SalesOrderItem findById(Connection conn, int salesOrderItemID) throws SQLException {
	        String sql = "SELECT * FROM SalesOrderItem WHERE salesOrderItemID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, salesOrderItemID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToSalesOrderItem(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static List<SalesOrderItem> findBySalesOrder(Connection conn, int salesOrderID) throws SQLException {
	        List<SalesOrderItem> items = new ArrayList<>();
	        String sql = "SELECT * FROM SalesOrderItem WHERE salesOrderID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, salesOrderID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    items.add(mapResultSetToSalesOrderItem(rs));
	                }
	            }
	        }
	        return items;
	    }

	    public static double calculateOrderSubtotal(Connection conn, int salesOrderID) throws SQLException {
	        String sql = "SELECT COALESCE(SUM(totalPrice), 0) FROM SalesOrderItem WHERE salesOrderID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, salesOrderID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return rs.getDouble(1);
	                }
	            }
	        }
	        return 0.0;
	    }

	    private static SalesOrderItem mapResultSetToSalesOrderItem(ResultSet rs) throws SQLException {
	        SalesOrderItem item = new SalesOrderItem();
	        item.setSalesOrderItemID(rs.getInt("salesOrderItemID"));
	        item.setSalesOrderID(rs.getInt("salesOrderID"));
	        item.setItemID(rs.getInt("itemID"));
	        item.setBatchID(rs.getInt("batchID"));
	        item.setQuantity(rs.getInt("quantity"));
	        item.setUnitPrice(rs.getDouble("unitPrice"));
	        item.setDiscount(rs.getDouble("discount"));
	        item.setTotalPrice(rs.getDouble("totalPrice"));
	        return item;
	    }
}
