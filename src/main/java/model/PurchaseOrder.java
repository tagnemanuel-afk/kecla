package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class PurchaseOrder {
	private int orderID;
    private int supplierID;
    private Timestamp orderDate;
    private Date expectedDeliveryDate;
    private double totalAmount;
    private String status;
    private String createdBy;
    private String notes;

    // Constructors
    public PurchaseOrder() {}

    public PurchaseOrder(int supplierID, String createdBy) {
        this.supplierID = supplierID;
        this.createdBy = createdBy;
        this.status = "Pending";
        this.totalAmount = 0.0;
    }

    // Getters and Setters
    public int getOrderID() { return orderID; }
    public void setOrderID(int orderID) { this.orderID = orderID; }

    public int getSupplierID() { return supplierID; }
    public void setSupplierID(int supplierID) { this.supplierID = supplierID; }

    public Timestamp getOrderDate() { return orderDate; }
    public void setOrderDate(Timestamp orderDate) { this.orderDate = orderDate; }

    public Date getExpectedDeliveryDate() { return expectedDeliveryDate; }
    public void setExpectedDeliveryDate(Date expectedDeliveryDate) { this.expectedDeliveryDate = expectedDeliveryDate; }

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
        String sql = "INSERT INTO PurchaseOrder (supplierID, expectedDeliveryDate, totalAmount, status, createdBy, notes) VALUES (?, ?, ?, ?, ?, ?)";
        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            pstmt.setInt(1, this.supplierID);
            pstmt.setDate(2, this.expectedDeliveryDate);
            pstmt.setDouble(3, this.totalAmount);
            pstmt.setString(4, this.status);
            pstmt.setString(5, this.createdBy);
            pstmt.setString(6, this.notes);
            
            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        this.orderID = rs.getInt(1);
                        return true;
                    }
                }
            }
        }
        return false;
    }

    public boolean update(Connection conn) throws SQLException {
        String sql = "UPDATE PurchaseOrder SET supplierID=?, expectedDeliveryDate=?, totalAmount=?, status=?, notes=? WHERE orderID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.supplierID);
            pstmt.setDate(2, this.expectedDeliveryDate);
            pstmt.setDouble(3, this.totalAmount);
            pstmt.setString(4, this.status);
            pstmt.setString(5, this.notes);
            pstmt.setInt(6, this.orderID);
            return pstmt.executeUpdate() > 0;
        }
    }

    public boolean approve(Connection conn) throws SQLException {
        String sql = "UPDATE PurchaseOrder SET status='Approved' WHERE orderID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.orderID);
            if (pstmt.executeUpdate() > 0) {
                this.status = "Approved";
                return true;
            }
        }
        return false;
    }

    public boolean cancel(Connection conn) throws SQLException {
        String sql = "UPDATE PurchaseOrder SET status='Cancelled' WHERE orderID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.orderID);
            if (pstmt.executeUpdate() > 0) {
                this.status = "Cancelled";
                return true;
            }
        }
        return false;
    }

    public boolean markAsReceived(Connection conn) throws SQLException {
        String sql = "UPDATE PurchaseOrder SET status='Received' WHERE orderID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.orderID);
            if (pstmt.executeUpdate() > 0) {
                this.status = "Received";
                return true;
            }
        }
        return false;
    }

    public static PurchaseOrder findById(Connection conn, int orderID) throws SQLException {
        String sql = "SELECT * FROM PurchaseOrder WHERE orderID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, orderID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToPurchaseOrder(rs);
                }
            }
        }
        return null;
    }

    public static List<PurchaseOrder> findAll(Connection conn) throws SQLException {
        List<PurchaseOrder> orders = new ArrayList<>();
        String sql = "SELECT * FROM PurchaseOrder ORDER BY orderDate DESC";
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                orders.add(mapResultSetToPurchaseOrder(rs));
            }
        }
        return orders;
    }

    public static List<PurchaseOrder> findBySupplier(Connection conn, int supplierID) throws SQLException {
        List<PurchaseOrder> orders = new ArrayList<>();
        String sql = "SELECT * FROM PurchaseOrder WHERE supplierID=? ORDER BY orderDate DESC";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, supplierID);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orders.add(mapResultSetToPurchaseOrder(rs));
                }
            }
        }
        return orders;
    }

    public static List<PurchaseOrder> findByStatus(Connection conn, String status) throws SQLException {
        List<PurchaseOrder> orders = new ArrayList<>();
        String sql = "SELECT * FROM PurchaseOrder WHERE status=? ORDER BY orderDate DESC";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, status);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orders.add(mapResultSetToPurchaseOrder(rs));
                }
            }
        }
        return orders;
    }

    public static List<PurchaseOrder> findByDateRange(Connection conn, Date startDate, Date endDate) throws SQLException {
        List<PurchaseOrder> orders = new ArrayList<>();
        String sql = "SELECT * FROM PurchaseOrder WHERE orderDate BETWEEN ? AND ? ORDER BY orderDate DESC";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setDate(1, startDate);
            pstmt.setDate(2, endDate);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    orders.add(mapResultSetToPurchaseOrder(rs));
                }
            }
        }
        return orders;
    }

    private static PurchaseOrder mapResultSetToPurchaseOrder(ResultSet rs) throws SQLException {
        PurchaseOrder order = new PurchaseOrder();
        order.setOrderID(rs.getInt("orderID"));
        order.setSupplierID(rs.getInt("supplierID"));
        order.setOrderDate(rs.getTimestamp("orderDate"));
        order.setExpectedDeliveryDate(rs.getDate("expectedDeliveryDate"));
        order.setTotalAmount(rs.getDouble("totalAmount"));
        order.setStatus(rs.getString("status"));
        order.setCreatedBy(rs.getString("createdBy"));
        order.setNotes(rs.getString("notes"));
        return order;
    }
}
