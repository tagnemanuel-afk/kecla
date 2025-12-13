package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class Report {
	private int reportID;
    private String reportType;
    private Date startDate;
    private Date endDate;
    private String generatedBy;
    private Timestamp generatedDate;
    private String format;
    private String filePath;

    // Constructors
    public Report() {}

    public Report(String reportType, Date startDate, Date endDate, String generatedBy, String format) {
        this.reportType = reportType;
        this.startDate = startDate;
        this.endDate = endDate;
        this.generatedBy = generatedBy;
        this.format = format;
    }

    // Getters and Setters
    public int getReportID() { return reportID; }
    public void setReportID(int reportID) { this.reportID = reportID; }

    public String getReportType() { return reportType; }
    public void setReportType(String reportType) { this.reportType = reportType; }

    public Date getStartDate() { return startDate; }
    public void setStartDate(Date startDate) { this.startDate = startDate; }

    public Date getEndDate() { return endDate; }
    public void setEndDate(Date endDate) { this.endDate = endDate; }

    public String getGeneratedBy() { return generatedBy; }
    public void setGeneratedBy(String generatedBy) { this.generatedBy = generatedBy; }

    public Timestamp getGeneratedDate() { return generatedDate; }
    public void setGeneratedDate(Timestamp generatedDate) { this.generatedDate = generatedDate; }

    public String getFormat() { return format; }
    public void setFormat(String format) { this.format = format; }

    public String getFilePath() { return filePath; }
    public void setFilePath(String filePath) { this.filePath = filePath; }

    // Database Operations
    public boolean create(Connection conn) throws SQLException {
        String sql = "INSERT INTO Report (reportType, startDate, endDate, generatedBy, format, filePath) VALUES (?, ?, ?, ?, ?, ?)";
        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            pstmt.setString(1, this.reportType);
            pstmt.setDate(2, this.startDate);
            pstmt.setDate(3, this.endDate);
            pstmt.setString(4, this.generatedBy);
            pstmt.setString(5, this.format);
            pstmt.setString(6, this.filePath);
            
            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        this.reportID = rs.getInt(1);
                        return true;
                    }
                }
            }
        }
        return false;
    }

    public boolean update(Connection conn) throws SQLException {
        String sql = "UPDATE Report SET reportType=?, startDate=?, endDate=?, format=?, filePath=? WHERE reportID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, this.reportType);
            pstmt.setDate(2, this.startDate);
            pstmt.setDate(3, this.endDate);
            pstmt.setString(4, this.format);
            pstmt.setString(5, this.filePath);
            pstmt.setInt(6, this.reportID);
            return pstmt.executeUpdate() > 0;
        }
    }

    public boolean delete(Connection conn) throws SQLException {
        String sql = "DELETE FROM Report WHERE reportID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.reportID);
            return pstmt.executeUpdate() > 0;
        }
    }

    public static Report findById(Connection conn, int reportID) throws SQLException {
        String sql = "SELECT * FROM Report WHERE reportID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, reportID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToReport(rs);
                }
            }
        }
        return null;
    }

    public static List<Report> findAll(Connection conn) throws SQLException {
        List<Report> reports = new ArrayList<>();
        String sql = "SELECT * FROM Report ORDER BY generatedDate DESC";
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                reports.add(mapResultSetToReport(rs));
            }
        }
        return reports;
    }

    public static List<Report> findByType(Connection conn, String reportType) throws SQLException {
        List<Report> reports = new ArrayList<>();
        String sql = "SELECT * FROM Report WHERE reportType=? ORDER BY generatedDate DESC";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, reportType);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    reports.add(mapResultSetToReport(rs));
                }
            }
        }
        return reports;
    }

    public static List<Report> findByDateRange(Connection conn, Date startDate, Date endDate) throws SQLException {
        List<Report> reports = new ArrayList<>();
        String sql = "SELECT * FROM Report WHERE generatedDate BETWEEN ? AND ? ORDER BY generatedDate DESC";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setDate(1, startDate);
            pstmt.setDate(2, endDate);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    reports.add(mapResultSetToReport(rs));
                }
            }
        }
        return reports;
    }

    public static List<Report> findByUser(Connection conn, String generatedBy) throws SQLException {
        List<Report> reports = new ArrayList<>();
        String sql = "SELECT * FROM Report WHERE generatedBy=? ORDER BY generatedDate DESC";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, generatedBy);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    reports.add(mapResultSetToReport(rs));
                }
            }
        }
        return reports;
    }

    // Report generation methods (would typically contain business logic to generate actual reports)
    
    public static Report generatePurchaseReport(Connection conn, Date startDate, Date endDate, String generatedBy) throws SQLException {
        Report report = new Report("PURCHASE_REPORT", startDate, endDate, generatedBy, "PDF");
        if (report.create(conn)) {
            return report;
        }
        return null;
    }

    public static Report generateSalesReport(Connection conn, Date startDate, Date endDate, String generatedBy) throws SQLException {
        Report report = new Report("SALES_REPORT", startDate, endDate, generatedBy, "PDF");
        if (report.create(conn)) {
            return report;
        }
        return null;
    }

    public static Report generateInventoryReport(Connection conn, Date startDate, Date endDate, String generatedBy) throws SQLException {
        Report report = new Report("INVENTORY_REPORT", startDate, endDate, generatedBy, "PDF");
        if (report.create(conn)) {
            return report;
        }
        return null;
    }

    public static Report generateExpirationReport(Connection conn, Date startDate, Date endDate, String generatedBy) throws SQLException {
        Report report = new Report("EXPIRATION_REPORT", startDate, endDate, generatedBy, "PDF");
        if (report.create(conn)) {
            return report;
        }
        return null;
    }

    public static Report generateCustomerReport(Connection conn, Date startDate, Date endDate, String generatedBy) throws SQLException {
        Report report = new Report("CUSTOMER_REPORT", startDate, endDate, generatedBy, "PDF");
        if (report.create(conn)) {
            return report;
        }
        return null;
    }

    private static Report mapResultSetToReport(ResultSet rs) throws SQLException {
        Report report = new Report();
        report.setReportID(rs.getInt("reportID"));
        report.setReportType(rs.getString("reportType"));
        report.setStartDate(rs.getDate("startDate"));
        report.setEndDate(rs.getDate("endDate"));
        report.setGeneratedBy(rs.getString("generatedBy"));
        report.setGeneratedDate(rs.getTimestamp("generatedDate"));
        report.setFormat(rs.getString("format"));
        report.setFilePath(rs.getString("filePath"));
        return report;
    }
}
