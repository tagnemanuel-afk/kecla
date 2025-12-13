package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class SalesOrder {
	 private int salesOrderID;
	    private int customerID;
	    private Timestamp orderDate;
	    private Date deliveryDate;
	    private double subtotal;
	    private double tax;
	    private double discount;
	    private double totalAmount;
	    private String status;
	    private String createdBy;
	    private String notes;

	    // Constructors
	    public SalesOrder() {}

	    public SalesOrder(int customerID, String createdBy) {
	        this.customerID = customerID;
	        this.createdBy = createdBy;
	        this.status = "Pending";
	        this.subtotal = 0.0;
	        this.tax = 0.0;
	        this.discount = 0.0;
	        this.totalAmount = 0.0;
	    }

	    // Getters and Setters
	    public int getSalesOrderID() { return salesOrderID; }
	    public void setSalesOrderID(int salesOrderID) { this.salesOrderID = salesOrderID; }

	    public int getCustomerID() { return customerID; }
	    public void setCustomerID(int customerID) { this.customerID = customerID; }

	    public Timestamp getOrderDate() { return orderDate; }
	    public void setOrderDate(Timestamp orderDate) { this.orderDate = orderDate; }

	    public Date getDeliveryDate() { return deliveryDate; }
	    public void setDeliveryDate(Date deliveryDate) { this.deliveryDate = deliveryDate; }

	    public double getSubtotal() { return subtotal; }
	    public void setSubtotal(double subtotal) { this.subtotal = subtotal; }

	    public double getTax() { return tax; }
	    public void setTax(double tax) { this.tax = tax; }

	    public double getDiscount() { return discount; }
	    public void setDiscount(double discount) { this.discount = discount; }

	    public double getTotalAmount() { return totalAmount; }
	    public void setTotalAmount(double totalAmount) { this.totalAmount = totalAmount; }

	    public String getStatus() { return status; }
	    public void setStatus(String status) { this.status = status; }

	    public String getCreatedBy() { return createdBy; }
	    public void setCreatedBy(String createdBy) { this.createdBy = createdBy; }

	    public String getNotes() { return notes; }
	    public void setNotes(String notes) { this.notes = notes; }

	    // Database Operations
	    public boolean create(Connection conn) throws SQLException {
	        String sql = "INSERT INTO SalesOrder (customerID, deliveryDate, subtotal, tax, discount, totalAmount, status, createdBy, notes) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
	            pstmt.setInt(1, this.customerID);
	            pstmt.setDate(2, this.deliveryDate);
	            pstmt.setDouble(3, this.subtotal);
	            pstmt.setDouble(4, this.tax);
	            pstmt.setDouble(5, this.discount);
	            pstmt.setDouble(6, this.totalAmount);
	            pstmt.setString(7, this.status);
	            pstmt.setString(8, this.createdBy);
	            pstmt.setString(9, this.notes);
	            
	            int affectedRows = pstmt.executeUpdate();
	            if (affectedRows > 0) {
	                try (ResultSet rs = pstmt.getGeneratedKeys()) {
	                    if (rs.next()) {
	                        this.salesOrderID = rs.getInt(1);
	                        return true;
	                    }
	                }
	            }
	        }
	        return false;
	    }

	    public boolean update(Connection conn) throws SQLException {
	        String sql = "UPDATE SalesOrder SET customerID=?, deliveryDate=?, subtotal=?, tax=?, discount=?, totalAmount=?, status=?, notes=? WHERE salesOrderID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.customerID);
	            pstmt.setDate(2, this.deliveryDate);
	            pstmt.setDouble(3, this.subtotal);
	            pstmt.setDouble(4, this.tax);
	            pstmt.setDouble(5, this.discount);
	            pstmt.setDouble(6, this.totalAmount);
	            pstmt.setString(7, this.status);
	            pstmt.setString(8, this.notes);
	            pstmt.setInt(9, this.salesOrderID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public boolean approve(Connection conn) throws SQLException {
	        String sql = "UPDATE SalesOrder SET status='Approved' WHERE salesOrderID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.salesOrderID);
	            if (pstmt.executeUpdate() > 0) {
	                this.status = "Approved";
	                return true;
	            }
	        }
	        return false;
	    }

	    public boolean cancel(Connection conn) throws SQLException {
	        String sql = "UPDATE SalesOrder SET status='Cancelled' WHERE salesOrderID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.salesOrderID);
	            if (pstmt.executeUpdate() > 0) {
	                this.status = "Cancelled";
	                return true;
	            }
	        }
	        return false;
	    }

	    public boolean complete(Connection conn) throws SQLException {
	        String sql = "UPDATE SalesOrder SET status='Completed' WHERE salesOrderID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.salesOrderID);
	            if (pstmt.executeUpdate() > 0) {
	                this.status = "Completed";
	                return true;
	            }
	        }
	        return false;
	    }

	    public static SalesOrder findById(Connection conn, int salesOrderID) throws SQLException {
	        String sql = "SELECT * FROM SalesOrder WHERE salesOrderID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, salesOrderID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToSalesOrder(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static List<SalesOrder> findAll(Connection conn) throws SQLException {
	        List<SalesOrder> orders = new ArrayList<>();
	        String sql = "SELECT * FROM SalesOrder ORDER BY orderDate DESC";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                orders.add(mapResultSetToSalesOrder(rs));
	            }
	        }
	        return orders;
	    }

	    public static List<SalesOrder> findByCustomer(Connection conn, int customerID) throws SQLException {
	        List<SalesOrder> orders = new ArrayList<>();
	        String sql = "SELECT * FROM SalesOrder WHERE customerID=? ORDER BY orderDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, customerID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    orders.add(mapResultSetToSalesOrder(rs));
	                }
	            }
	        }
	        return orders;
	    }

	    public static List<SalesOrder> findByStatus(Connection conn, String status) throws SQLException {
	        List<SalesOrder> orders = new ArrayList<>();
	        String sql = "SELECT * FROM SalesOrder WHERE status=? ORDER BY orderDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, status);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    orders.add(mapResultSetToSalesOrder(rs));
	                }
	            }
	        }
	        return orders;
	    }

	    public static List<SalesOrder> findByDateRange(Connection conn, Date startDate, Date endDate) throws SQLException {
	        List<SalesOrder> orders = new ArrayList<>();
	        String sql = "SELECT * FROM SalesOrder WHERE orderDate BETWEEN ? AND ? ORDER BY orderDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setDate(1, startDate);
	            pstmt.setDate(2, endDate);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    orders.add(mapResultSetToSalesOrder(rs));
	                }
	            }
	        }
	        return orders;
	    }

	    private static SalesOrder mapResultSetToSalesOrder(ResultSet rs) throws SQLException {
	        SalesOrder order = new SalesOrder();
	        order.setSalesOrderID(rs.getInt("salesOrderID"));
	        order.setCustomerID(rs.getInt("customerID"));
	        order.setOrderDate(rs.getTimestamp("orderDate"));
	        order.setDeliveryDate(rs.getDate("deliveryDate"));
	        order.setSubtotal(rs.getDouble("subtotal"));
	        order.setTax(rs.getDouble("tax"));
	        order.setDiscount(rs.getDouble("discount"));
	        order.setTotalAmount(rs.getDouble("totalAmount"));
	        order.setStatus(rs.getString("status"));
	        order.setCreatedBy(rs.getString("createdBy"));
	        order.setNotes(rs.getString("notes"));
	        return order;
	    }
}
