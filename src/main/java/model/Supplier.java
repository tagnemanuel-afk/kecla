package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class Supplier {
	private int supplierID;
    private String supplierName;
    private String contactPerson;
    private String email;
    private String phone;
    private String address;
    private int leadTimeDays;
    private double rating;
    private String paymentTerms;
    private boolean isActive;
    private Timestamp createdDate;

    // Constructors
    public Supplier() {}

    public Supplier(String supplierName, String contactPerson, String phone) {
        this.supplierName = supplierName;
        this.contactPerson = contactPerson;
        this.phone = phone;
        this.isActive = true;
        this.rating = 0.0;
    }

    // Getters and Setters
    public int getSupplierID() { return supplierID; }
    public void setSupplierID(int supplierID) { this.supplierID = supplierID; }

    public String getSupplierName() { return supplierName; }
    public void setSupplierName(String supplierName) { this.supplierName = supplierName; }

    public String getContactPerson() { return contactPerson; }
    public void setContactPerson(String contactPerson) { this.contactPerson = contactPerson; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public int getLeadTimeDays() { return leadTimeDays; }
    public void setLeadTimeDays(int leadTimeDays) { this.leadTimeDays = leadTimeDays; }

    public double getRating() { return rating; }
    public void setRating(double rating) { this.rating = rating; }

    public String getPaymentTerms() { return paymentTerms; }
    public void setPaymentTerms(String paymentTerms) { this.paymentTerms = paymentTerms; }

    public boolean isActive() { return isActive; }
    public void setActive(boolean active) { isActive = active; }

    public Timestamp getCreatedDate() { return createdDate; }
    public void setCreatedDate(Timestamp createdDate) { this.createdDate = createdDate; }

    // Database Operations
    public boolean create(Connection conn) throws SQLException {
        String sql = "INSERT INTO Supplier (supplierName, contactPerson, email, phone, address, leadTimeDays, rating, paymentTerms, isActive) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            pstmt.setString(1, this.supplierName);
            pstmt.setString(2, this.contactPerson);
            pstmt.setString(3, this.email);
            pstmt.setString(4, this.phone);
            pstmt.setString(5, this.address);
            pstmt.setInt(6, this.leadTimeDays);
            pstmt.setDouble(7, this.rating);
            pstmt.setString(8, this.paymentTerms);
            pstmt.setBoolean(9, this.isActive);
            
            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        this.supplierID = rs.getInt(1);
                        return true;
                    }
                }
            }
        }
        return false;
    }

    public boolean update(Connection conn) throws SQLException {
        String sql = "UPDATE Supplier SET supplierName=?, contactPerson=?, email=?, phone=?, address=?, leadTimeDays=?, rating=?, paymentTerms=?, isActive=? WHERE supplierID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, this.supplierName);
            pstmt.setString(2, this.contactPerson);
            pstmt.setString(3, this.email);
            pstmt.setString(4, this.phone);
            pstmt.setString(5, this.address);
            pstmt.setInt(6, this.leadTimeDays);
            pstmt.setDouble(7, this.rating);
            pstmt.setString(8, this.paymentTerms);
            pstmt.setBoolean(9, this.isActive);
            pstmt.setInt(10, this.supplierID);
            return pstmt.executeUpdate() > 0;
        }
    }

    public boolean delete(Connection conn) throws SQLException {
        String sql = "UPDATE Supplier SET isActive=false WHERE supplierID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.supplierID);
            return pstmt.executeUpdate() > 0;
        }
    }

    public static Supplier findById(Connection conn, int supplierID) throws SQLException {
        String sql = "SELECT * FROM Supplier WHERE supplierID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, supplierID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToSupplier(rs);
                }
            }
        }
        return null;
    }

    public static Supplier findByName(Connection conn, String supplierName) throws SQLException {
        String sql = "SELECT * FROM Supplier WHERE supplierName=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, supplierName);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToSupplier(rs);
                }
            }
        }
        return null;
    }

    public static List<Supplier> findAll(Connection conn) throws SQLException {
        List<Supplier> suppliers = new ArrayList<>();
        String sql = "SELECT * FROM Supplier ORDER BY supplierName";
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                suppliers.add(mapResultSetToSupplier(rs));
            }
        }
        return suppliers;
    }

    public static List<Supplier> findAllActive(Connection conn) throws SQLException {
        List<Supplier> suppliers = new ArrayList<>();
        String sql = "SELECT * FROM Supplier WHERE isActive=true ORDER BY supplierName";
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                suppliers.add(mapResultSetToSupplier(rs));
            }
        }
        return suppliers;
    }

    public static List<Supplier> findByRating(Connection conn, double minRating) throws SQLException {
        List<Supplier> suppliers = new ArrayList<>();
        String sql = "SELECT * FROM Supplier WHERE rating >= ? AND isActive=true ORDER BY rating DESC";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setDouble(1, minRating);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    suppliers.add(mapResultSetToSupplier(rs));
                }
            }
        }
        return suppliers;
    }

    public int getTotalPurchaseOrders(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM PurchaseOrder WHERE supplierID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.supplierID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    public double getTotalPurchaseAmount(Connection conn) throws SQLException {
        String sql = "SELECT COALESCE(SUM(totalAmount), 0) FROM PurchaseOrder WHERE supplierID=? AND status='Completed'";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.supplierID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble(1);
                }
            }
        }
        return 0.0;
    }

    public static boolean nameExists(Connection conn, String supplierName) throws SQLException {
        String sql = "SELECT COUNT(*) FROM Supplier WHERE supplierName=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, supplierName);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }

    private static Supplier mapResultSetToSupplier(ResultSet rs) throws SQLException {
        Supplier supplier = new Supplier();
        supplier.setSupplierID(rs.getInt("supplierID"));
        supplier.setSupplierName(rs.getString("supplierName"));
        supplier.setContactPerson(rs.getString("contactPerson"));
        supplier.setEmail(rs.getString("email"));
        supplier.setPhone(rs.getString("phone"));
        supplier.setAddress(rs.getString("address"));
        supplier.setLeadTimeDays(rs.getInt("leadTimeDays"));
        supplier.setRating(rs.getDouble("rating"));
        supplier.setPaymentTerms(rs.getString("paymentTerms"));
        supplier.setActive(rs.getBoolean("isActive"));
        supplier.setCreatedDate(rs.getTimestamp("createdDate"));
        return supplier;
    }
}
