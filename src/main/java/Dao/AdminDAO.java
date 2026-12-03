package Dao;
import model.*;
import Utils.DatabaseConnection;

import java.sql.*;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.*;
import java.util.regex.Pattern;

/**
 * DAO for handling all admin-related operations
 * Includes authentication, authorization, and user management
 */
public class AdminDAO {
    
    // Password requirements
    private static final int MIN_PASSWORD_LENGTH = 8;
    private static final Pattern PASSWORD_PATTERN = Pattern.compile(
        "^(?=.*[0-9])(?=.*[a-z])(?=.*[A-Z])(?=.*[@#$%^&+=])(?=\\S+$).{8,}$"
    );
    
    // Valid roles
    private static final Set<String> VALID_ROLES = new HashSet<>(Arrays.asList(
        "SUPER_ADMIN", "ADMIN", "MANAGER", "PHARMACIST", "CASHIER", "INVENTORY_CLERK"
    ));
    
    
    /**
     * Validate admin exists and is active
     */
    public boolean validateAdmin(int adminID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Admin admin = Admin.findById(conn, adminID);
            return admin != null && admin.isActive();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Validate userID format (alphanumeric, underscore, 3-50 chars)
     */
    public boolean validateUserID(String userID) {
        if (userID == null || userID.trim().isEmpty()) return false;
        return userID.matches("^[a-zA-Z0-9_]{3,50}$");
    }
    
    /**
     * Validate name format
     */
    public boolean validateName(String name) {
        if (name == null || name.trim().isEmpty()) return false;
        return name.length() >= 2 && name.length() <= 100;
    }
    
    /**
     * Validate email format
     */
    public boolean validateEmail(String email) {
        if (email == null || email.trim().isEmpty()) return false;
        String emailRegex = "^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$";
        return email.matches(emailRegex);
    }
    
    /**
     * Validate password strength
     * Must contain: 1 digit, 1 lowercase, 1 uppercase, 1 special char, min 8 chars
     */
    public Map<String, Object> validatePassword(String password) {
        Map<String, Object> result = new HashMap<>();
        
        if (password == null || password.trim().isEmpty()) {
            result.put("valid", false);
            result.put("message", "Password is required.");
            return result;
        }
        
        if (password.length() < MIN_PASSWORD_LENGTH) {
            result.put("valid", false);
            result.put("message", "Password must be at least " + MIN_PASSWORD_LENGTH + " characters.");
            return result;
        }
        
        if (!PASSWORD_PATTERN.matcher(password).matches()) {
            result.put("valid", false);
            result.put("message", "Password must contain at least one digit, one lowercase, one uppercase, and one special character (@#$%^&+=).");
            return result;
        }
        
        result.put("valid", true);
        return result;
    }
    
    /**
     * Validate role
     */
    public boolean validateRole(String role) {
        return role != null && VALID_ROLES.contains(role.toUpperCase());
    }
    
    /**
     * Check if userID already exists
     */
    public boolean userIDExists(String userID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Admin.userIDExists(conn, userID);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Check if email already exists
     */
    public boolean emailExists(String email) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Admin.emailExists(conn, email);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Check if userID exists for another admin (for updates)
     */
    public boolean userIDExistsForOther(String userID, int currentAdminID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Admin admin = Admin.findByUserID(conn, userID);
            return admin != null && admin.getAdminID() != currentAdminID;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Check if email exists for another admin (for updates)
     */
    public boolean emailExistsForOther(String email, int currentAdminID) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Admin admin = Admin.findByEmail(conn, email);
            return admin != null && admin.getAdminID() != currentAdminID;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== PASSWORD HASHING ====================
    
    /**
     * Hash password using SHA-256 with salt
     */
    public String hashPassword(String password) {
        try {
            // Generate salt
            SecureRandom random = new SecureRandom();
            byte[] salt = new byte[16];
            random.nextBytes(salt);
            
            // Hash password with salt
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            md.update(salt);
            byte[] hashedPassword = md.digest(password.getBytes());
            
            // Combine salt and hash
            byte[] combined = new byte[salt.length + hashedPassword.length];
            System.arraycopy(salt, 0, combined, 0, salt.length);
            System.arraycopy(hashedPassword, 0, combined, salt.length, hashedPassword.length);
            
            // Convert to Base64
            return Base64.getEncoder().encodeToString(combined);
            
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("Error hashing password", e);
        }
    }
    
    /**
     * Verify password against hash
     */
    public boolean verifyPassword(String password, String storedHash) {
        try {
            // Decode stored hash
            byte[] combined = Base64.getDecoder().decode(storedHash);
            
            // Extract salt and hash
            byte[] salt = new byte[16];
            byte[] storedHashBytes = new byte[combined.length - 16];
            System.arraycopy(combined, 0, salt, 0, 16);
            System.arraycopy(combined, 16, storedHashBytes, 0, storedHashBytes.length);
            
            // Hash provided password with same salt
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            md.update(salt);
            byte[] hashedPassword = md.digest(password.getBytes());
            
            // Compare
            return MessageDigest.isEqual(hashedPassword, storedHashBytes);
            
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("Error verifying password", e);
        }
    }
    
    // ==================== AUTHENTICATION ====================
    
    /**
     * Authenticate admin user
     */
    public Map<String, Object> authenticateAdmin(String userID, String password) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
           
            if (password == null || password.isEmpty()) {
                result.put("success", false);
                result.put("message", "Password is required.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            Admin admin = Admin.findByEmail(conn, userID);
            
            if (admin == null) {
                result.put("success", false);
                result.put("message", "Invalid Email or password.");
                return result;
            }
            
            if (!admin.isActive()) {
                result.put("success", false);
                result.put("message", "Account is deactivated. Please contact administrator.");
                return result;
            }
            
            // Verify password
            if (!verifyPassword(password, admin.getPassword())) {
                result.put("success", false);
                result.put("message", "Invalid userID or password.");
                return result;
            }
            
            // Update last login
            admin.updateLastLogin(conn);
            
            result.put("success", true);
            result.put("message", "Login successful.");
            result.put("admin", admin);
            result.put("adminID", admin.getAdminID());
            result.put("name", admin.getName());
            result.put("role", admin.getRole());
            result.put("email", admin.getEmail());
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Check if admin has required role
     */
    public boolean hasRole(int adminID, String requiredRole) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Admin admin = Admin.findById(conn, adminID);
            return admin != null && admin.getRole().equals(requiredRole);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Check if admin has any of the required roles
     */
    public boolean hasAnyRole(int adminID, String... roles) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            Admin admin = Admin.findById(conn, adminID);
            if (admin == null) return false;
            
            for (String role : roles) {
                if (admin.getRole().equals(role)) {
                    return true;
                }
            }
            return false;
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    // ==================== ADMIN CRUD OPERATIONS ====================
    
    /**
     * Create new admin
     */
    public Map<String, Object> createAdmin(String userID, String password, String name, 
                                           String email, String role, int createdBy) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateUserID(userID)) {
                result.put("success", false);
                result.put("message", "Invalid userID. Must be 3-50 alphanumeric characters or underscore.");
                return result;
            }
            
            if (!validateName(name)) {
                result.put("success", false);
                result.put("message", "Invalid name. Must be 2-100 characters.");
                return result;
            }
            
            if (!validateEmail(email)) {
                result.put("success", false);
                result.put("message", "Invalid email format.");
                return result;
            }
            
            Map<String, Object> passwordValidation = validatePassword(password);
            if (!(boolean) passwordValidation.get("valid")) {
                result.put("success", false);
                result.put("message", passwordValidation.get("message"));
                return result;
            }
            
            if (!validateRole(role)) {
                result.put("success", false);
                result.put("message", "Invalid role. Valid roles: " + VALID_ROLES);
                return result;
            }
            
            if (userIDExists(userID)) {
                result.put("success", false);
                result.put("message", "UserID already exists.");
                return result;
            }
            
            if (emailExists(email)) {
                result.put("success", false);
                result.put("message", "Email already exists.");
                return result;
            }
            
            // Check permission - only SUPER_ADMIN and ADMIN can create users
            if (!hasAnyRole(createdBy, "SUPER_ADMIN", "ADMIN")) {
                result.put("success", false);
                result.put("message", "Insufficient permissions to create admin users.");
                return result;
            }
            
            // Hash password
            String hashedPassword = hashPassword(password);
            
            // Create admin
            conn = DatabaseConnection.getConnection();
            Admin admin = new Admin(userID, hashedPassword, name, email, role.toUpperCase());
            
            if (admin.create(conn)) {
                result.put("success", true);
                result.put("message", "Admin created successfully.");
                result.put("adminID", admin.getAdminID());
            } else {
                result.put("success", false);
                result.put("message", "Failed to create admin.");
            }
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }

    /**
     * Public self-registration for new accounts (including first admin account on empty DB)
     */
    public Map<String, Object> registerAccount(String userID, String password, String name, String email) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;

        try {
            if (!validateUserID(userID)) {
                result.put("success", false);
                result.put("message", "Identifiant invalide (3 à 50 caractères alphanumériques ou _).");
                return result;
            }
            if (!validateName(name)) {
                result.put("success", false);
                result.put("message", "Nom complet invalide (2 à 100 caractères).");
                return result;
            }
            if (!validateEmail(email)) {
                result.put("success", false);
                result.put("message", "Format d'email invalide.");
                return result;
            }
            if (password == null || password.length() < 6) {
                result.put("success", false);
                result.put("message", "Le mot de passe doit contenir au moins 6 caractères.");
                return result;
            }
            if (userIDExists(userID)) {
                result.put("success", false);
                result.put("message", "Cet identifiant est déjà utilisé.");
                return result;
            }
            if (emailExists(email)) {
                result.put("success", false);
                result.put("message", "Cet email est déjà utilisé.");
                return result;
            }

            conn = DatabaseConnection.getConnection();
            String hashedPassword = hashPassword(password);
            Admin admin = new Admin(userID.trim(), hashedPassword, name.trim(), email.trim(), "ADMIN");

            if (admin.create(conn)) {
                result.put("success", true);
                result.put("message", "Compte créé avec succès.");
                result.put("adminID", admin.getAdminID());
                result.put("role", "ADMIN");
            } else {
                result.put("success", false);
                result.put("message", "Impossible de créer le compte.");
            }
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Erreur base de données : " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }

        return result;
    }
    
    /**
     * Update admin information (except password)
     */
    public Map<String, Object> updateAdmin(int adminID, String userID, String name, 
                                           String email, String role, int updatedBy) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateAdmin(adminID)) {
                result.put("success", false);
                result.put("message", "Admin not found or inactive.");
                return result;
            }
            
            if (!validateUserID(userID)) {
                result.put("success", false);
                result.put("message", "Invalid userID format.");
                return result;
            }
            
            if (!validateName(name)) {
                result.put("success", false);
                result.put("message", "Invalid name format.");
                return result;
            }
            
            if (!validateEmail(email)) {
                result.put("success", false);
                result.put("message", "Invalid email format.");
                return result;
            }
            
            if (!validateRole(role)) {
                result.put("success", false);
                result.put("message", "Invalid role.");
                return result;
            }
            
            if (userIDExistsForOther(userID, adminID)) {
                result.put("success", false);
                result.put("message", "UserID already exists for another admin.");
                return result;
            }
            
            if (emailExistsForOther(email, adminID)) {
                result.put("success", false);
                result.put("message", "Email already exists for another admin.");
                return result;
            }
            
            // Check permission
            if (!hasAnyRole(updatedBy, "SUPER_ADMIN", "ADMIN")) {
                result.put("success", false);
                result.put("message", "Insufficient permissions to update admin users.");
                return result;
            }
            
            // Update admin
            conn = DatabaseConnection.getConnection();
            Admin admin = Admin.findById(conn, adminID);
            
            admin.setUserID(userID);
            admin.setName(name);
            admin.setEmail(email);
            admin.setRole(role.toUpperCase());
            
            if (admin.update(conn)) {
                result.put("success", true);
                result.put("message", "Admin updated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to update admin.");
            }
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Change admin password
     */
    public Map<String, Object> changePassword(int adminID, String currentPassword, 
                                              String newPassword, String confirmPassword) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateAdmin(adminID)) {
                result.put("success", false);
                result.put("message", "Admin not found or inactive.");
                return result;
            }
            
            if (!newPassword.equals(confirmPassword)) {
                result.put("success", false);
                result.put("message", "New password and confirmation do not match.");
                return result;
            }
            
            Map<String, Object> passwordValidation = validatePassword(newPassword);
            if (!(boolean) passwordValidation.get("valid")) {
                result.put("success", false);
                result.put("message", passwordValidation.get("message"));
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            Admin admin = Admin.findById(conn, adminID);
            
            // Verify current password
            if (!verifyPassword(currentPassword, admin.getPassword())) {
                result.put("success", false);
                result.put("message", "Current password is incorrect.");
                return result;
            }
            
            // Check if new password is same as current
            if (verifyPassword(newPassword, admin.getPassword())) {
                result.put("success", false);
                result.put("message", "New password must be different from current password.");
                return result;
            }
            
            // Hash and update password
            String hashedPassword = hashPassword(newPassword);
            
            if (admin.changePassword(conn, hashedPassword)) {
                result.put("success", true);
                result.put("message", "Password changed successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to change password.");
            }
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Reset admin password (by super admin)
     */
    public Map<String, Object> resetPassword(int adminID, String newPassword, int resetBy) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            // Validation
            if (!validateAdmin(adminID)) {
                result.put("success", false);
                result.put("message", "Admin not found or inactive.");
                return result;
            }
            
            // Only SUPER_ADMIN can reset passwords
            if (!hasRole(resetBy, "SUPER_ADMIN")) {
                result.put("success", false);
                result.put("message", "Only Super Admin can reset passwords.");
                return result;
            }
            
            Map<String, Object> passwordValidation = validatePassword(newPassword);
            if (!(boolean) passwordValidation.get("valid")) {
                result.put("success", false);
                result.put("message", passwordValidation.get("message"));
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            Admin admin = Admin.findById(conn, adminID);
            
            // Hash and update password
            String hashedPassword = hashPassword(newPassword);
            
            if (admin.changePassword(conn, hashedPassword)) {
                result.put("success", true);
                result.put("message", "Password reset successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to reset password.");
            }
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Deactivate admin
     */
    public Map<String, Object> deactivateAdmin(int adminID, int deactivatedBy) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            if (!validateAdmin(adminID)) {
                result.put("success", false);
                result.put("message", "Admin not found or already inactive.");
                return result;
            }
            
            // Cannot deactivate self
            if (adminID == deactivatedBy) {
                result.put("success", false);
                result.put("message", "Cannot deactivate your own account.");
                return result;
            }
            
            // Check permission
            if (!hasAnyRole(deactivatedBy, "SUPER_ADMIN", "ADMIN")) {
                result.put("success", false);
                result.put("message", "Insufficient permissions to deactivate admin users.");
                return result;
            }
            
            conn = DatabaseConnection.getConnection();
            Admin admin = Admin.findById(conn, adminID);
            
            if (admin.delete(conn)) {
                result.put("success", true);
                result.put("message", "Admin deactivated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to deactivate admin.");
            }
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Reactivate admin
     */
    public Map<String, Object> reactivateAdmin(int adminID, int reactivatedBy) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Admin admin = Admin.findById(conn, adminID);
            
            if (admin == null) {
                result.put("success", false);
                result.put("message", "Admin not found.");
                return result;
            }
            
            if (admin.isActive()) {
                result.put("success", false);
                result.put("message", "Admin is already active.");
                return result;
            }
            
            // Check permission
            if (!hasAnyRole(reactivatedBy, "SUPER_ADMIN", "ADMIN")) {
                result.put("success", false);
                result.put("message", "Insufficient permissions to reactivate admin users.");
                return result;
            }
            
            admin.setActive(true);
            
            if (admin.update(conn)) {
                result.put("success", true);
                result.put("message", "Admin reactivated successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to reactivate admin.");
            }
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    // ==================== QUERY OPERATIONS ====================
    
    /**
     * Get admin details
     */
    public Map<String, Object> getAdminDetails(int adminID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Admin admin = Admin.findById(conn, adminID);
            
            if (admin == null) {
                result.put("success", false);
                result.put("message", "Admin not found.");
                return result;
            }
            
            result.put("success", true);
            result.put("admin", admin);
            result.put("adminID", admin.getAdminID());
            result.put("userID", admin.getUserID());
            result.put("name", admin.getName());
            result.put("email", admin.getEmail());
            result.put("role", admin.getRole());
            result.put("isActive", admin.isActive());
            result.put("createdDate", admin.getCreatedDate());
            result.put("lastLogin", admin.getLastLogin());
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Get all admins
     */
    public List<Admin> getAllAdmins() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Admin.findAll(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get all active admins
     */
    public List<Admin> getActiveAdmins() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Admin.findAllActive(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get admins by role
     */
    public List<Admin> getAdminsByRole(String role) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Admin.findByRole(conn, role);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get admin statistics
     */
    public Map<String, Object> getAdminStatistics() {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            int totalAdmins = Admin.count(conn);
            int activeAdmins = Admin.countActive(conn);
            int inactiveAdmins = totalAdmins - activeAdmins;
            
            result.put("success", true);
            result.put("totalAdmins", totalAdmins);
            result.put("activeAdmins", activeAdmins);
            result.put("inactiveAdmins", inactiveAdmins);
            
            // Count by role
            Map<String, Integer> roleCount = new HashMap<>();
            for (String role : VALID_ROLES) {
                List<Admin> admins = Admin.findByRole(conn, role);
                roleCount.put(role, admins.size());
            }
            result.put("roleCount", roleCount);
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    /**
     * Get valid roles
     */
    public Set<String> getValidRoles() {
        return new HashSet<>(VALID_ROLES);
    }

}