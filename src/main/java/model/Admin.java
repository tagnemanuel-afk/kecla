package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class Admin {
	private int adminID;
    private String userID;
    private String password;
    private String name;
    private String email;
    private String role;
    private Timestamp createdDate;
    private Timestamp lastLogin;
    private boolean isActive;

    // Constructors
    public Admin() {}

    public Admin(String userID, String password, String name, String email, String role) {
        this.userID = userID;
        this.password = password;
        this.name = name;
        this.email = email;
        this.role = role;
        this.isActive = true;
    }

    // Getters and Setters
    public int getAdminID() { return adminID; }
    public void setAdminID(int adminID) { this.adminID = adminID; }

    public String getUserID() { return userID; }
    public void setUserID(String userID) { this.userID = userID; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public Timestamp getCreatedDate() { return createdDate; }
    public void setCreatedDate(Timestamp createdDate) { this.createdDate = createdDate; }

    public Timestamp getLastLogin() { return lastLogin; }
    public void setLastLogin(Timestamp lastLogin) { this.lastLogin = lastLogin; }

    public boolean isActive() { return isActive; }
    public void setActive(boolean active) { isActive = active; }

    // Database Operations
    
    /**
     * Create a new admin in the database
     */
    public boolean create(Connection conn) throws SQLException {
        String sql = "INSERT INTO Admin (userID, password, name, email, role, isActive) VALUES (?, ?, ?, ?, ?, ?)";
        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            pstmt.setString(1, this.userID);
            pstmt.setString(2, this.password);
            pstmt.setString(3, this.name);
            pstmt.setString(4, this.email);
            pstmt.setString(5, this.role);
            pstmt.setBoolean(6, this.isActive);
            
            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        this.adminID = rs.getInt(1);
                        return true;
                    }
                }
            }
        }
        return false;
    }

    /**
     * Update admin information
     */
    public boolean update(Connection conn) throws SQLException {
        String sql = "UPDATE Admin SET userID=?, password=?, name=?, email=?, role=?, isActive=? WHERE adminID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, this.userID);
            pstmt.setString(2, this.password);
            pstmt.setString(3, this.name);
            pstmt.setString(4, this.email);
            pstmt.setString(5, this.role);
            pstmt.setBoolean(6, this.isActive);
            pstmt.setInt(7, this.adminID);
            
            return pstmt.executeUpdate() > 0;
        }
    }

    /**
     * Delete admin (soft delete by setting isActive to false)
     */
    public boolean delete(Connection conn) throws SQLException {
        String sql = "UPDATE Admin SET isActive=false WHERE adminID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.adminID);
            return pstmt.executeUpdate() > 0;
        }
    }

    /**
     * Hard delete admin from database
     */
    public boolean hardDelete(Connection conn) throws SQLException {
        String sql = "DELETE FROM Admin WHERE adminID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.adminID);
            return pstmt.executeUpdate() > 0;
        }
    }

    /**
     * Find admin by ID
     */
    public static Admin findById(Connection conn, int adminID) throws SQLException {
        String sql = "SELECT * FROM Admin WHERE adminID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, adminID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToAdmin(rs);
                }
            }
        }
        return null;
    }

    /**
     * Find admin by userID
     */
    public static Admin findByUserID(Connection conn, String userID) throws SQLException {
        String sql = "SELECT * FROM Admin WHERE userID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, userID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToAdmin(rs);
                }
            }
        }
        return null;
    }

    /**
     * Find admin by email
     */
    public static Admin findByEmail(Connection conn, String email) throws SQLException {
        String sql = "SELECT * FROM Admin WHERE email=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, email);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToAdmin(rs);
                }
            }
        }
        return null;
    }

    /**
     * Get all admins
     */
    public static List<Admin> findAll(Connection conn) throws SQLException {
        List<Admin> admins = new ArrayList<>();
        String sql = "SELECT * FROM Admin ORDER BY name";
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                admins.add(mapResultSetToAdmin(rs));
            }
        }
        return admins;
    }

    /**
     * Get all active admins
     */
    public static List<Admin> findAllActive(Connection conn) throws SQLException {
        List<Admin> admins = new ArrayList<>();
        String sql = "SELECT * FROM Admin WHERE isActive=true ORDER BY name";
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                admins.add(mapResultSetToAdmin(rs));
            }
        }
        return admins;
    }

    /**
     * Get admins by role
     */
    public static List<Admin> findByRole(Connection conn, String role) throws SQLException {
        List<Admin> admins = new ArrayList<>();
        String sql = "SELECT * FROM Admin WHERE role=? AND isActive=true ORDER BY name";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, role);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    admins.add(mapResultSetToAdmin(rs));
                }
            }
        }
        return admins;
    }

    /**
     * Authenticate admin
     */
    public static Admin authenticate(Connection conn, String userID, String password) throws SQLException {
        String sql = "SELECT * FROM Admin WHERE userID=? AND password=? AND isActive=true";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, userID);
            pstmt.setString(2, password);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToAdmin(rs);
                }
            }
        }
        return null;
    }

    /**
     * Update last login time
     */
    public boolean updateLastLogin(Connection conn) throws SQLException {
        String sql = "UPDATE Admin SET lastLogin=CURRENT_TIMESTAMP WHERE adminID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.adminID);
            return pstmt.executeUpdate() > 0;
        }
    }

    /**
     * Change password
     */
    public boolean changePassword(Connection conn, String newPassword) throws SQLException {
        String sql = "UPDATE Admin SET password=? WHERE adminID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, newPassword);
            pstmt.setInt(2, this.adminID);
            if (pstmt.executeUpdate() > 0) {
                this.password = newPassword;
                return true;
            }
        }
        return false;
    }

    /**
     * Check if userID exists
     */
    public static boolean userIDExists(Connection conn, String userID) throws SQLException {
        String sql = "SELECT COUNT(*) FROM Admin WHERE userID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, userID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }

    /**
     * Check if email exists
     */
    public static boolean emailExists(Connection conn, String email) throws SQLException {
        String sql = "SELECT COUNT(*) FROM Admin WHERE email=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, email);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }

    /**
     * Count total admins
     */
    public static int count(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM Admin";
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }

    /**
     * Count active admins
     */
    public static int countActive(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(*) FROM Admin WHERE isActive=true";
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        }
        return 0;
    }

    /**
     * Helper method to map ResultSet to Admin object
     */
    private static Admin mapResultSetToAdmin(ResultSet rs) throws SQLException {
        Admin admin = new Admin();
        admin.setAdminID(rs.getInt("adminID"));
        admin.setUserID(rs.getString("userID"));
        admin.setPassword(rs.getString("password"));
        admin.setName(rs.getString("name"));
        admin.setEmail(rs.getString("email"));
        admin.setRole(rs.getString("role"));
        admin.setCreatedDate(rs.getTimestamp("createdDate"));
        admin.setLastLogin(rs.getTimestamp("lastLogin"));
        admin.setActive(rs.getBoolean("isActive"));
        return admin;
    }
}
