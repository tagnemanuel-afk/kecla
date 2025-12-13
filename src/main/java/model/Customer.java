package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class Customer {
    private int customerID;
    private String customerName;
    private String contactPerson;
    private String email;
    private String phone;
    private String address;
    private String customerType;
    private double creditLimit;
    private String paymentTerms;
    private boolean isActive;
    private Timestamp createdDate;

    // Constructors
    public Customer() {}

    public Customer(String customerName, String phone, String customerType) {
        this.customerName = customerName;
        this.phone = phone;
        this.customerType = customerType;
        this.isActive = true;
        this.creditLimit = 0.0;
    }

    // Getters and Setters
    public int getCustomerID() { return customerID; }
    public void setCustomerID(int customerID) { this.customerID = customerID; }

    public String getCustomerName() { return customerName; }
    public void setCustomerName(String customerName) { this.customerName = customerName; }

    public String getContactPerson() { return contactPerson; }
    public void setContactPerson(String contactPerson) { this.contactPerson = contactPerson; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public String getCustomerType() { return customerType; }
    public void setCustomerType(String customerType) { this.customerType = customerType; }

    public double getCreditLimit() { return creditLimit; }
    public void setCreditLimit(double creditLimit) { this.creditLimit = creditLimit; }

    public String getPaymentTerms() { return paymentTerms; }
    public void setPaymentTerms(String paymentTerms) { this.paymentTerms = paymentTerms; }

    public boolean isActive() { return isActive; }
    public void setActive(boolean active) { isActive = active; }

    public Timestamp getCreatedDate() { return createdDate; }
    public void setCreatedDate(Timestamp createdDate) { this.createdDate = createdDate; }

    // Database Operations
    public boolean create(Connection conn) throws SQLException {
        String sql = "INSERT INTO Customer (customerName, contactPerson, email, phone, address, customerType, creditLimit, paymentTerms, isActive) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            pstmt.setString(1, this.customerName);
            pstmt.setString(2, this.contactPerson);
            pstmt.setString(3, this.email);
            pstmt.setString(4, this.phone);
            pstmt.setString(5, this.address);
            pstmt.setString(6, this.customerType);
            pstmt.setDouble(7, this.creditLimit);
            pstmt.setString(8, this.paymentTerms);
            pstmt.setBoolean(9, this.isActive);
            
            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        this.customerID = rs.getInt(1);
                        return true;
                    }
                }
            }
        }
        return false;
    }

    public boolean update(Connection conn) throws SQLException {
        String sql = "UPDATE Customer SET customerName=?, contactPerson=?, email=?, phone=?, address=?, customerType=?, creditLimit=?, paymentTerms=?, isActive=? WHERE customerID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, this.customerName);
            pstmt.setString(2, this.contactPerson);
            pstmt.setString(3, this.email);
            pstmt.setString(4, this.phone);
            pstmt.setString(5, this.address);
            pstmt.setString(6, this.customerType);
            pstmt.setDouble(7, this.creditLimit);
            pstmt.setString(8, this.paymentTerms);
            pstmt.setBoolean(9, this.isActive);
            pstmt.setInt(10, this.customerID);
            return pstmt.executeUpdate() > 0;
        }
    }

    public boolean delete(Connection conn) throws SQLException {
        String sql = "UPDATE Customer SET isActive=false WHERE customerID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.customerID);
            return pstmt.executeUpdate() > 0;
        }
    }

    public static Customer findById(Connection conn, int customerID) throws SQLException {
        String sql = "SELECT * FROM Customer WHERE customerID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, customerID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToCustomer(rs);
                }
            }
        }
        return null;
    }

    public static Customer findByName(Connection conn, String customerName) throws SQLException {
        String sql = "SELECT * FROM Customer WHERE customerName=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, customerName);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToCustomer(rs);
                }
            }
        }
        return null;
    }

    public static List<Customer> findAll(Connection conn) throws SQLException {
        List<Customer> customers = new ArrayList<>();
        String sql = "SELECT * FROM Customer ORDER BY customerName";
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                customers.add(mapResultSetToCustomer(rs));
            }
        }
        return customers;
    }

    public static List<Customer> findAllActive(Connection conn) throws SQLException {
        List<Customer> customers = new ArrayList<>();
        String sql = "SELECT * FROM Customer WHERE isActive=true ORDER BY customerName";
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                customers.add(mapResultSetToCustomer(rs));
            }
        }
        return customers;
    }

    public static List<Customer> findByType(Connection conn, String customerType) throws SQLException {
        List<Customer> customers = new ArrayList<>();
        String sql = "SELECT * FROM Customer WHERE customerType=? AND isActive=true ORDER BY customerName";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, customerType);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    customers.add(mapResultSetToCustomer(rs));
                }
            }
        }
        return customers;
    }

    public static List<Customer> searchByName(Connection conn, String searchTerm) throws SQLException {
        List<Customer> customers = new ArrayList<>();
        String sql = "SELECT * FROM Customer WHERE customerName ILIKE ? AND isActive=true ORDER BY customerName";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, "%" + searchTerm + "%");
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    customers.add(mapResultSetToCustomer(rs));
                }
            }
        }
        return customers;
    }

    public int getTotalOrders(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM SalesOrder WHERE customerID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.customerID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    public double getTotalPurchaseAmount(Connection conn) throws SQLException {
        String sql = "SELECT COALESCE(SUM(totalAmount), 0) FROM SalesOrder WHERE customerID=? AND status='Completed'";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.customerID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble(1);
                }
            }
        }
        return 0.0;
    }

    public double getOutstandingBalance(Connection conn) throws SQLException {
        String sql = "SELECT COALESCE(SUM(balance), 0) FROM Invoice WHERE customerID=? AND status IN ('Unpaid', 'PartiallyPaid')";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.customerID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getDouble(1);
                }
            }
        }
        return 0.0;
    }

    public static boolean nameExists(Connection conn, String customerName) throws SQLException {
        String sql = "SELECT COUNT(*) FROM Customer WHERE customerName=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, customerName);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }

    private static Customer mapResultSetToCustomer(ResultSet rs) throws SQLException {
        Customer customer = new Customer();
        customer.setCustomerID(rs.getInt("customerID"));
        customer.setCustomerName(rs.getString("customerName"));
        customer.setContactPerson(rs.getString("contactPerson"));
        customer.setEmail(rs.getString("email"));
        customer.setPhone(rs.getString("phone"));
        customer.setAddress(rs.getString("address"));
        customer.setCustomerType(rs.getString("customerType"));
        customer.setCreditLimit(rs.getDouble("creditLimit"));
        customer.setPaymentTerms(rs.getString("paymentTerms"));
        customer.setActive(rs.getBoolean("isActive"));
        customer.setCreatedDate(rs.getTimestamp("createdDate"));
        return customer;
    }
}
