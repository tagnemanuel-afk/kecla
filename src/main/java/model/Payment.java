package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class Payment {
	 private int paymentID;
	    private String paymentType;
	    private int referenceID;
	    private double amount;
	    private Timestamp paymentDate;
	    private String paymentMethod;
	    private String status;
	    private String processedBy;
	    private String notes;

	    // Constructors
	    public Payment() {}

	    public Payment(String paymentType, int referenceID, double amount, String paymentMethod, String processedBy) {
	        this.paymentType = paymentType;
	        this.referenceID = referenceID;
	        this.amount = amount;
	        this.paymentMethod = paymentMethod;
	        this.processedBy = processedBy;
	        this.status = "Completed";
	    }

	    // Getters and Setters
	    public int getPaymentID() { return paymentID; }
	    public void setPaymentID(int paymentID) { this.paymentID = paymentID; }

	    public String getPaymentType() { return paymentType; }
	    public void setPaymentType(String paymentType) { this.paymentType = paymentType; }

	    public int getReferenceID() { return referenceID; }
	    public void setReferenceID(int referenceID) { this.referenceID = referenceID; }

	    public double getAmount() { return amount; }
	    public void setAmount(double amount) { this.amount = amount; }

	    public Timestamp getPaymentDate() { return paymentDate; }
	    public void setPaymentDate(Timestamp paymentDate) { this.paymentDate = paymentDate; }

	    public String getPaymentMethod() { return paymentMethod; }
	    public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }

	    public String getStatus() { return status; }
	    public void setStatus(String status) { this.status = status; }

	    public String getProcessedBy() { return processedBy; }
	    public void setProcessedBy(String processedBy) { this.processedBy = processedBy; }

	    public String getNotes() { return notes; }
	    public void setNotes(String notes) { this.notes = notes; }

	    // Database Operations
	    public boolean create(Connection conn) throws SQLException {
	        conn.setAutoCommit(false);
	        try {
	            String sql = "INSERT INTO Payment (paymentType, referenceID, amount, paymentMethod, status, processedBy, notes) VALUES (?, ?, ?, ?, ?, ?, ?)";
	            try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
	                pstmt.setString(1, this.paymentType);
	                pstmt.setInt(2, this.referenceID);
	                pstmt.setDouble(3, this.amount);
	                pstmt.setString(4, this.paymentMethod);
	                pstmt.setString(5, this.status);
	                pstmt.setString(6, this.processedBy);
	                pstmt.setString(7, this.notes);
	                
	                int affectedRows = pstmt.executeUpdate();
	                if (affectedRows > 0) {
	                    try (ResultSet rs = pstmt.getGeneratedKeys()) {
	                        if (rs.next()) {
	                            this.paymentID = rs.getInt(1);
	                            
	                            // Update invoice if payment type is Invoice
	                            if ("Invoice".equalsIgnoreCase(this.paymentType)) {
	                                Invoice invoice = Invoice.findById(conn, this.referenceID);
	                                if (invoice != null) {
	                                    invoice.recordPayment(conn, this.amount);
	                                }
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
	        String sql = "UPDATE Payment SET paymentType=?, referenceID=?, amount=?, paymentMethod=?, status=?, processedBy=?, notes=? WHERE paymentID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, this.paymentType);
	            pstmt.setInt(2, this.referenceID);
	            pstmt.setDouble(3, this.amount);
	            pstmt.setString(4, this.paymentMethod);
	            pstmt.setString(5, this.status);
	            pstmt.setString(6, this.processedBy);
	            pstmt.setString(7, this.notes);
	            pstmt.setInt(8, this.paymentID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public static Payment findById(Connection conn, int paymentID) throws SQLException {
	        String sql = "SELECT * FROM Payment WHERE paymentID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, paymentID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToPayment(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static List<Payment> findAll(Connection conn) throws SQLException {
	        List<Payment> payments = new ArrayList<>();
	        String sql = "SELECT * FROM Payment ORDER BY paymentDate DESC";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                payments.add(mapResultSetToPayment(rs));
	            }
	        }
	        return payments;
	    }

	    public static List<Payment> findByType(Connection conn, String paymentType) throws SQLException {
	        List<Payment> payments = new ArrayList<>();
	        String sql = "SELECT * FROM Payment WHERE paymentType=? ORDER BY paymentDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, paymentType);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    payments.add(mapResultSetToPayment(rs));
	                }
	            }
	        }
	        return payments;
	    }

	    public static List<Payment> findByReference(Connection conn, String paymentType, int referenceID) throws SQLException {
	        List<Payment> payments = new ArrayList<>();
	        String sql = "SELECT * FROM Payment WHERE paymentType=? AND referenceID=? ORDER BY paymentDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, paymentType);
	            pstmt.setInt(2, referenceID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    payments.add(mapResultSetToPayment(rs));
	                }
	            }
	        }
	        return payments;
	    }

	    public static List<Payment> findByDateRange(Connection conn, Date startDate, Date endDate) throws SQLException {
	        List<Payment> payments = new ArrayList<>();
	        String sql = "SELECT * FROM Payment WHERE paymentDate BETWEEN ? AND ? ORDER BY paymentDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setDate(1, startDate);
	            pstmt.setDate(2, endDate);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    payments.add(mapResultSetToPayment(rs));
	                }
	            }
	        }
	        return payments;
	    }

	    public static List<Payment> findByMethod(Connection conn, String paymentMethod) throws SQLException {
	        List<Payment> payments = new ArrayList<>();
	        String sql = "SELECT * FROM Payment WHERE paymentMethod=? ORDER BY paymentDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, paymentMethod);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    payments.add(mapResultSetToPayment(rs));
	                }
	            }
	        }
	        return payments;
	    }

	    public static double getTotalPaymentsByType(Connection conn, String paymentType, Date startDate, Date endDate) throws SQLException {
	        String sql = "SELECT COALESCE(SUM(amount), 0) FROM Payment WHERE paymentType=? AND paymentDate BETWEEN ? AND ? AND status='Completed'";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, paymentType);
	            pstmt.setDate(2, startDate);
	            pstmt.setDate(3, endDate);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return rs.getDouble(1);
	                }
	            }
	        }
	        return 0.0;
	    }

	    public static double getTotalPaymentsByMethod(Connection conn, String paymentMethod, Date startDate, Date endDate) throws SQLException {
	        String sql = "SELECT COALESCE(SUM(amount), 0) FROM Payment WHERE paymentMethod=? AND paymentDate BETWEEN ? AND ? AND status='Completed'";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, paymentMethod);
	            pstmt.setDate(2, startDate);
	            pstmt.setDate(3, endDate);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return rs.getDouble(1);
	                }
	            }
	        }
	        return 0.0;
	    }

	    private static Payment mapResultSetToPayment(ResultSet rs) throws SQLException {
	        Payment payment = new Payment();
	        payment.setPaymentID(rs.getInt("paymentID"));
	        payment.setPaymentType(rs.getString("paymentType"));
	        payment.setReferenceID(rs.getInt("referenceID"));
	        payment.setAmount(rs.getDouble("amount"));
	        payment.setPaymentDate(rs.getTimestamp("paymentDate"));
	        payment.setPaymentMethod(rs.getString("paymentMethod"));
	        payment.setStatus(rs.getString("status"));
	        payment.setProcessedBy(rs.getString("processedBy"));
	        payment.setNotes(rs.getString("notes"));
	        return payment;
	    }
}
