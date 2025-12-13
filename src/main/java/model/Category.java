package model;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
public class Category {
	   private int categoryID;
	    private String categoryName;
	    private String description;
	    private boolean isActive;
	    private Timestamp createdDate;

	    // Constructors
	    public Category() {}

	    public Category(String categoryName, String description) {
	        this.categoryName = categoryName;
	        this.description = description;
	        this.isActive = true;
	    }

	    // Getters and Setters
	    public int getCategoryID() { return categoryID; }
	    public void setCategoryID(int categoryID) { this.categoryID = categoryID; }

	    public String getCategoryName() { return categoryName; }
	    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }

	    public String getDescription() { return description; }
	    public void setDescription(String description) { this.description = description; }

	    public boolean isActive() { return isActive; }
	    public void setActive(boolean active) { isActive = active; }

	    public Timestamp getCreatedDate() { return createdDate; }
	    public void setCreatedDate(Timestamp createdDate) { this.createdDate = createdDate; }

	    // Database Operations
	    public boolean create(Connection conn) throws SQLException {
	        String sql = "INSERT INTO Category (categoryName, description, isActive) VALUES (?, ?, ?)";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
	            pstmt.setString(1, this.categoryName);
	            pstmt.setString(2, this.description);
	            pstmt.setBoolean(3, this.isActive);
	            
	            int affectedRows = pstmt.executeUpdate();
	            if (affectedRows > 0) {
	                try (ResultSet rs = pstmt.getGeneratedKeys()) {
	                    if (rs.next()) {
	                        this.categoryID = rs.getInt(1);
	                        return true;
	                    }
	                }
	            }
	        }
	        return false;
	    }

	    public boolean update(Connection conn) throws SQLException {
	        String sql = "UPDATE Category SET categoryName=?, description=?, isActive=? WHERE categoryID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, this.categoryName);
	            pstmt.setString(2, this.description);
	            pstmt.setBoolean(3, this.isActive);
	            pstmt.setInt(4, this.categoryID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public boolean delete(Connection conn) throws SQLException {
	        String sql = "UPDATE Category SET isActive=false WHERE categoryID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.categoryID);
	            return pstmt.executeUpdate() > 0;
	        }
	    }

	    public static Category findById(Connection conn, int categoryID) throws SQLException {
	        String sql = "SELECT * FROM Category WHERE categoryID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, categoryID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToCategory(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static Category findByName(Connection conn, String categoryName) throws SQLException {
	        String sql = "SELECT * FROM Category WHERE categoryName=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, categoryName);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return mapResultSetToCategory(rs);
	                }
	            }
	        }
	        return null;
	    }

	    public static List<Category> findAll(Connection conn) throws SQLException {
	        List<Category> categories = new ArrayList<>();
	        String sql = "SELECT * FROM Category ORDER BY categoryName";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                categories.add(mapResultSetToCategory(rs));
	            }
	        }
	        return categories;
	    }

	    public static List<Category> findAllActive(Connection conn) throws SQLException {
	        List<Category> categories = new ArrayList<>();
	        String sql = "SELECT * FROM Category WHERE isActive=true ORDER BY categoryName";
	        try (Statement stmt = conn.createStatement();
	             ResultSet rs = stmt.executeQuery(sql)) {
	            while (rs.next()) {
	                categories.add(mapResultSetToCategory(rs));
	            }
	        }
	        return categories;
	    }

	    public static boolean nameExists(Connection conn, String categoryName) throws SQLException {
	        String sql = "SELECT COUNT(*) FROM Category WHERE categoryName=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setString(1, categoryName);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return rs.getInt(1) > 0;
	                }
	            }
	        }
	        return false;
	    }

	    public int getItemCount(Connection conn) throws SQLException {
	        String sql = "SELECT COUNT(*) FROM Item WHERE categoryID=?";
	        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	            pstmt.setInt(1, this.categoryID);
	            try (ResultSet rs = pstmt.executeQuery()) {
	                if (rs.next()) {
	                    return rs.getInt(1);
	                }
	            }
	        }
	        return 0;
	    }

	    private static Category mapResultSetToCategory(ResultSet rs) throws SQLException {
	        Category category = new Category();
	        category.setCategoryID(rs.getInt("categoryID"));
	        category.setCategoryName(rs.getString("categoryName"));
	        category.setDescription(rs.getString("description"));
	        category.setActive(rs.getBoolean("isActive"));
	        category.setCreatedDate(rs.getTimestamp("createdDate"));
	        return category;
	    }
}
