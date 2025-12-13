package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class Alert {
	 private int alertID;
	    private String alertType;
	    private Integer itemID;
	    private String message;
	    private Timestamp createdDate;
	    private boolean isRead;
	    private String severity;

	    // Constructors
	    public Alert() {}

	    public Alert(String alertType, String message, String severity) {
	        this.alertType = alertType;
	        this.message = message;
	        this.severity = severity;
	        this.isRead = false;
	    }

	    public Alert(String alertType, Integer itemID, String message, String severity) {
	        this.alertType = alertType;
	        this.itemID = itemID;
	        this.message = message;
	        this.severity = severity;
	        this.isRead = false;
	    }

	    // Getters and Setters
	    public int getAlertID() { return alertID; }
	    public void setAlertID(int alertID) { this.alertID = alertID; }

	    public String getAlertType() { return alertType; }
	    public void setAlertType(String alertType) { this.alertType = alertType; }

	    public Integer getItemID() { return itemID; }
	    public void setItemID(Integer itemID) { this.itemID = itemID; }

	    public String getMessage() { return message; }
	    public void setMessage(String message) { this.message = message; }

	    public Timestamp getCreatedDate() { return createdDate; }
	    public void setCreatedDate(Timestamp createdDate) { this.createdDate = createdDate; }

	    public boolean isRead() { return isRead; }
	    public void setRead(boolean read) { isRead = read; }

	    public String getSeverity() { return severity; }
	    public void setSeverity(String severity) { this.severity = severity; }

	    // Database Operations
	    public boolean create(Connection conn) throws SQLException {
	        String sql = "INSERT INTO Alert (alertType, itemID, message, isRead, severity) VALUES (?, ?, ?, ?, ?)";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
	            pstmt.setString(1, this.alertType);
	            if (this.itemID != null) {
	                pstmt.setInt(2, this.itemID);
	            } else {
	                pstmt.setNull(2, Types.INTEGER);
	            }
	            pstmt.setString(3, this.message);
	            pstmt.setBoolean(4, this.isRead);
	            pstmt.setString(5, this.severity);
	            
	            int affectedRows = pstmt.executeUpdate();
	            if (affectedRows > 0) {
	                try (ResultSet rs = pstmt.getGeneratedKeys()) {
	                    if (rs.next()) {
	                        this.alertID = rs.getInt(1);
	                        return true;
	                    }
	                }
	            }
	        }
	        return false;
	    }

	    public boolean update(Connection conn) throws SQLException {
	        String sql = "UPDATE Alert SET alertType=?, itemID=?, message=?, isRead=?, severity=? WHERE alertID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, this.alertType);
	            if (this.itemID != null) {
	                pstmt.setInt(2, this.itemID);
	            } else {
	                pstmt.setNull(2, Types.INTEGER);
	            }
	            pstmt.setString(3, this.message);
	            pstmt.setBoolean(4, this.isRead);
	            pstmt.setString(5, this.severity);
	            pstmt.setInt(6, this.alertID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public boolean markAsRead(Connection conn) throws SQLException {
	        String sql = "UPDATE Alert SET isRead=true WHERE alertID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.alertID);
	            if (pstmt.executeUpdate() > 0) {
	                this.isRead = true;
	                return true;
	            }
	        }
	        return false;
	    }

	    public boolean dismiss(Connection conn) throws SQLException {
	        String sql = "DELETE FROM Alert WHERE alertID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.alertID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public static Alert findById(Connection conn, int alertID) throws SQLException {
	        String sql = "SELECT * FROM Alert WHERE alertID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, alertID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToAlert(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static List<Alert> findAll(Connection conn) throws SQLException {
	        List<Alert> alerts = new ArrayList<>();
	        String sql = "SELECT * FROM Alert ORDER BY createdDate DESC";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                alerts.add(mapResultSetToAlert(rs));
	            }
	        }
	        return alerts;
	    }

	    public static List<Alert> findUnread(Connection conn) throws SQLException {
	        List<Alert> alerts = new ArrayList<>();
	        String sql = "SELECT * FROM Alert WHERE isRead=false ORDER BY createdDate DESC";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                alerts.add(mapResultSetToAlert(rs));
	            }
	        }
	        return alerts;
	    }

	    public static List<Alert> findByType(Connection conn, String alertType) throws SQLException {
	        List<Alert> alerts = new ArrayList<>();
	        String sql = "SELECT * FROM Alert WHERE alertType=? ORDER BY createdDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, alertType);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    alerts.add(mapResultSetToAlert(rs));
	                }
	            }
	        }
	        return alerts;
	    }

	    public static List<Alert> findBySeverity(Connection conn, String severity) throws SQLException {
	        List<Alert> alerts = new ArrayList<>();
	        String sql = "SELECT * FROM Alert WHERE severity=? ORDER BY createdDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, severity);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    alerts.add(mapResultSetToAlert(rs));
	                }
	            }
	        }
	        return alerts;
	    }

	    public static List<Alert> findByItem(Connection conn, int itemID) throws SQLException {
	        List<Alert> alerts = new ArrayList<>();
	        String sql = "SELECT * FROM Alert WHERE itemID=? ORDER BY createdDate DESC";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, itemID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                while (rs.next()) {
	                    alerts.add(mapResultSetToAlert(rs));
	                }
	            }
	        }
	        return alerts;
	    }

	    public static int countUnread(Connection conn) throws SQLException {
	        String sql = "SELECT COUNT(*) FROM Alert WHERE isRead=false";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            if (rs.next()) {
	                return rs.getInt(1);
	            }
	        }
	        return 0;
	    }

	    public static int countBySeverity(Connection conn, String severity) throws SQLException {
	        String sql = "SELECT COUNT(*) FROM Alert WHERE severity=? AND isRead=false";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, severity);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return rs.getInt(1);
	                }
	            }
	        }
	        return 0;
	    }

	    public static boolean markAllAsRead(Connection conn) throws SQLException {
	        String sql = "UPDATE Alert SET isRead=true WHERE isRead=false";
	        try (Statement stmt = conn.createStatement()) {
	            return stmt.executeUpdate(sql) > 0;
	        }
	    }

	    public static boolean deleteOldAlerts(Connection conn, int daysOld) throws SQLException {
	        String sql = "DELETE FROM Alert WHERE createdDate < CURRENT_DATE - ?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, daysOld);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    // Helper method to generate low stock alerts
	    public static void generateLowStockAlerts(Connection conn) throws SQLException {
	        String sql = "INSERT INTO Alert (alertType, itemID, message, severity) " +
	                    "SELECT 'LOW_STOCK', i.itemID, " +
	                    "'Low stock for ' || i.itemName || '. Current: ' || COALESCE(s.total, 0) || ', Reorder level: ' || i.reorderLevel, " +
	                    "'High' " +
	                    "FROM Item i " +
	                    "LEFT JOIN (SELECT itemID, SUM(quantity) as total FROM Stock GROUP BY itemID) s ON i.itemID = s.itemID " +
	                    "WHERE i.isActive=true AND (s.total IS NULL OR s.total <= i.reorderLevel) " +
	                    "AND NOT EXISTS (SELECT 1 FROM Alert a WHERE a.itemID = i.itemID AND a.alertType='LOW_STOCK' AND a.isRead=false)";
	        try (Statement stmt = conn.createStatement()) {
	            stmt.executeUpdate(sql);
	        }
	    }

	    // Helper method to generate expiration alerts
	    public static void generateExpirationAlerts(Connection conn, int daysAhead) throws SQLException {
	        String sql = "INSERT INTO Alert (alertType, itemID, message, severity) " +
	                    "SELECT 'EXPIRING_SOON', b.itemID, " +
	                    "'Batch ' || b.batchNumber || ' for item ' || i.itemName || ' expires on ' || b.expirationDate, " +
	                    "CASE WHEN b.expirationDate <= CURRENT_DATE + 7 THEN 'Critical' " +
	                    "WHEN b.expirationDate <= CURRENT_DATE + 30 THEN 'High' " +
	                    "ELSE 'Medium' END " +
	                    "FROM Batch b " +
	                    "JOIN Item i ON b.itemID = i.itemID " +
	                    "WHERE b.expirationDate BETWEEN CURRENT_DATE AND CURRENT_DATE + ? " +
	                    "AND NOT EXISTS (SELECT 1 FROM Alert a WHERE a.itemID = b.itemID AND a.alertType='EXPIRING_SOON' " +
	                    "AND a.message LIKE '%' || b.batchNumber || '%' AND a.isRead=false)";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, daysAhead);
	            pstmt.executeUpdate();
	        }
	    }

	    private static Alert mapResultSetToAlert(ResultSet rs) throws SQLException {
	        Alert alert = new Alert();
	        alert.setAlertID(rs.getInt("alertID"));
	        alert.setAlertType(rs.getString("alertType"));
	        
	        int itemID = rs.getInt("itemID");
	        if (!rs.wasNull()) {
	            alert.setItemID(itemID);
	        }
	        
	        alert.setMessage(rs.getString("message"));
	        alert.setCreatedDate(rs.getTimestamp("createdDate"));
	        alert.setRead(rs.getBoolean("isRead"));
	        alert.setSeverity(rs.getString("severity"));
	        return alert;
	    }
}
