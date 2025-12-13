package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class Invoice {
	 private int invoiceID;
	    private int salesOrderID;
	    private int customerID;
	    private Timestamp invoiceDate;
	    private Date dueDate;
	    private double subtotal;
	    private double tax;
	    private double totalAmount;
	    private double amountPaid;
	    private double balance;
	    private String status;

	    // Constructors
	    public Invoice() {}

	    public Invoice(int salesOrderID, int customerID, Date dueDate, double subtotal, double tax) {
	        this.salesOrderID = salesOrderID;
	        this.customerID = customerID;
	        this.dueDate = dueDate;
	        this.subtotal = subtotal;
	        this.tax = tax;
	        this.totalAmount = subtotal + tax;
	        this.amountPaid = 0.0;
	        this.balance = this.totalAmount;
	        this.status = "Unpaid";
	    }

	    // Getters and Setters
	    public int getInvoiceID() { return invoiceID; }
	    public void setInvoiceID(int invoiceID) { this.invoiceID = invoiceID; }

	    public int getSalesOrderID() { return salesOrderID; }
	    public void setSalesOrderID(int salesOrderID) { this.salesOrderID = salesOrderID; }

	    public int getCustomerID() { return customerID; }
	    public void setCustomerID(int customerID) { this.customerID = customerID; }

	    public Timestamp getInvoiceDate() { return invoiceDate; }
	    public void setInvoiceDate(Timestamp invoiceDate) { this.invoiceDate = invoiceDate; }

	    public Date getDueDate() { return dueDate; }
	    public void setDueDate(Date dueDate) { this.dueDate = dueDate; }

	    public double getSubtotal() { return subtotal; }
	    public void setSubtotal(double subtotal) { this.subtotal = subtotal; }

	    public double getTax() { return tax; }
	    public void setTax(double tax) { this.tax = tax; }

	    public double getTotalAmount() { return totalAmount; }
	    public void setTotalAmount(double totalAmount) { this.totalAmount = totalAmount; }

	    public double getAmountPaid() { return amountPaid; }
	    public void setAmountPaid(double amountPaid) { this.amountPaid = amountPaid; }

	    public double getBalance() { return balance; }
	    public void setBalance(double balance) { this.balance = balance; }

	    public String getStatus() { return status; }
	    public void setStatus(String status) { this.status = status; }

	    // Database Operations
	    public boolean create(Connection conn) throws SQLException {
	        String sql = "INSERT INTO Invoice (salesOrderID, customerID, dueDate, subtotal, tax, totalAmount, amountPaid, balance, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
	            pstmt.setInt(1, this.salesOrderID);
	            pstmt.setInt(2, this.customerID);
	            pstmt.setDate(3, this.dueDate);
	            pstmt.setDouble(4, this.subtotal);
	            pstmt.setDouble(5, this.tax);
	            pstmt.setDouble(6, this.totalAmount);
	            pstmt.setDouble(7, this.amountPaid);
	            pstmt.setDouble(8, this.balance);
	            pstmt.setString(9, this.status);
	            
	            int affectedRows = pstmt.executeUpdate();
	            if (affectedRows > 0) {
	                try (ResultSet rs = pstmt.getGeneratedKeys()) {
	                    if (rs.next()) {
	                        this.invoiceID = rs.getInt(1);
	                        return true;
	                    }
	                }
	            }
	        }
	        return false;
	    }

	    public boolean update(Connection conn) throws SQLException {
	        String sql = "UPDATE Invoice SET salesOrderID=?, customerID=?, dueDate=?, subtotal=?, tax=?, totalAmount=?, amountPaid=?, balance=?, status=? WHERE invoiceID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.salesOrderID);
	            pstmt.setInt(2, this.customerID);
	            pstmt.setDate(3, this.dueDate);
	            pstmt.setDouble(4, this.subtotal);
	            pstmt.setDouble(5, this.tax);
	            pstmt.setDouble(6, this.totalAmount);
	            pstmt.setDouble(7, this.amountPaid);
	            pstmt.setDouble(8, this.balance);
	            pstmt.setString(9, this.status);
	            pstmt.setInt(10, this.invoiceID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public boolean recordPayment(Connection conn, double paymentAmount) throws SQLException {
	        conn.setAutoCommit(false);
	        try {
	            this.amountPaid += paymentAmount;
	            this.balance = this.totalAmount - this.amountPaid;
	            
	            if (this.balance <= 0) {
	                this.balance = 0;
	                this.status = "Paid";
	            } else if (this.amountPaid > 0) {
	                this.status = "PartiallyPaid";
	            }
	            
	            String sql = "UPDATE Invoice SET amountPaid=?, balance=?, status=? WHERE invoiceID=?";
	            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	                pstmt.setDouble(1, this.amountPaid);
	                pstmt.setDouble(2, this.balance);
	                pstmt.setString(3, this.status);
	                pstmt.setInt(4, this.invoiceID);
	                
	                if (pstmt.executeUpdate() > 0) {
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

	    public boolean markAsPaid(Connection conn) throws SQLException {
	        String sql = "UPDATE Invoice SET amountPaid=totalAmount, balance=0, status='Paid' WHERE invoiceID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.invoiceID);
	            if (pstmt.executeUpdate() > 0) {
	                this.amountPaid = this.totalAmount;
	                this.balance = 0;
	                this.status = "Paid";
	                return true;
	            }
	        }
	        return false;
	    }

	    public static Invoice findById(Connection conn, int invoiceID) throws SQLException {
	        String sql = "SELECT * FROM Invoice WHERE invoiceID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, invoiceID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToInvoice(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static Invoice findBySalesOrder(Connection conn, int salesOrderID) throws SQLException {
	        String sql = "SELECT * FROM Invoice WHERE salesOrderID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, salesOrderID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToInvoice(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static List<Invoice> findAll(Connection conn) throws SQLException {
	        List<Invoice> invoices = new ArrayList<>();
	        String sql = "SELECT * FROM Invoice ORDER BY invoiceDate DESC";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                invoices.add(mapResultSetToInvoice(rs));
	            }
	        }
	        return invoices;
	    }

	    public static List<Invoice> findByCustomer(Connection conn, int customerID) throws SQLException {
	        List<Invoice> invoices = new ArrayList<>();
	        String sql = "SELECT * FROM Invoice WHERE customerID=? ORDER BY invoiceDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, customerID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    invoices.add(mapResultSetToInvoice(rs));
	                }
	            }
	        }
	        return invoices;
	    }

	    public static List<Invoice> findByStatus(Connection conn, String status) throws SQLException {
	        List<Invoice> invoices = new ArrayList<>();
	        String sql = "SELECT * FROM Invoice WHERE status=? ORDER BY invoiceDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, status);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    invoices.add(mapResultSetToInvoice(rs));
	                }
	            }
	        }
	        return invoices;
	    }

	    public static List<Invoice> findOverdue(Connection conn) throws SQLException {
	        List<Invoice> invoices = new ArrayList<>();
	        String sql = "SELECT * FROM Invoice WHERE status IN ('Unpaid', 'PartiallyPaid') AND dueDate < CURRENT_DATE ORDER BY dueDate";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                invoices.add(mapResultSetToInvoice(rs));
	            }
	        }
	        return invoices;
	    }

	    public static List<Invoice> findByDateRange(Connection conn, Date startDate, Date endDate) throws SQLException {
	        List<Invoice> invoices = new ArrayList<>();
	        String sql = "SELECT * FROM Invoice WHERE invoiceDate BETWEEN ? AND ? ORDER BY invoiceDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setDate(1, startDate);
	            pstmt.setDate(2, endDate);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    invoices.add(mapResultSetToInvoice(rs));
	                }
	            }
	        }
	        return invoices;
	    }

	    public static double getTotalUnpaidAmount(Connection conn) throws SQLException {
	        String sql = "SELECT COALESCE(SUM(balance), 0) FROM Invoice WHERE status IN ('Unpaid', 'PartiallyPaid')";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            if (rs.next()) {
	                return rs.getDouble(1);
	            }
	        }
	        return 0.0;
	    }

	    public static double getTotalRevenue(Connection conn, Date startDate, Date endDate) throws SQLException {
	        String sql = "SELECT COALESCE(SUM(amountPaid), 0) FROM Invoice WHERE invoiceDate BETWEEN ? AND ?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setDate(1, startDate);
	            pstmt.setDate(2, endDate);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return rs.getDouble(1);
	                }
	            }
	        }
	        return 0.0;
	    }

	    public boolean isOverdue() {
	        return this.dueDate != null && 
	               this.dueDate.before(new Date(System.currentTimeMillis())) &&
	               (this.status.equals("Unpaid") || this.status.equals("PartiallyPaid"));
	    }

	    public int getDaysOverdue() {
	        if (!isOverdue()) return 0;
	        long diff = System.currentTimeMillis() - this.dueDate.getTime();
	        return (int) (diff / (1000 * 60 * 60 * 24));
	    }

	    private static Invoice mapResultSetToInvoice(ResultSet rs) throws SQLException {
	        Invoice invoice = new Invoice();
	        invoice.setInvoiceID(rs.getInt("invoiceID"));
	        invoice.setSalesOrderID(rs.getInt("salesOrderID"));
	        invoice.setCustomerID(rs.getInt("customerID"));
	        invoice.setInvoiceDate(rs.getTimestamp("invoiceDate"));
	        invoice.setDueDate(rs.getDate("dueDate"));
	        invoice.setSubtotal(rs.getDouble("subtotal"));
	        invoice.setTax(rs.getDouble("tax"));
	        invoice.setTotalAmount(rs.getDouble("totalAmount"));
	        invoice.setAmountPaid(rs.getDouble("amountPaid"));
	        invoice.setBalance(rs.getDouble("balance"));
	        invoice.setStatus(rs.getString("status"));
	        return invoice;
	    }
}
