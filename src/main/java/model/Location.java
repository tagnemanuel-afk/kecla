package model;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class Location {
	private int locationID;
    private String locationName;
    private String locationType;
    private String address;
    private String contactPerson;
    private String phone;
    private boolean isActive;
    private Timestamp createdDate;

    // Constructors
    public Location() {}

    public Location(String locationName, String locationType) {
        this.locationName = locationName;
        this.locationType = locationType;
        this.isActive = true;
    }

    // Getters and Setters
    public int getLocationID() { return locationID; }
    public void setLocationID(int locationID) { this.locationID = locationID; }

    public String getLocationName() { return locationName; }
    public void setLocationName(String locationName) { this.locationName = locationName; }

    public String getLocationType() { return locationType; }
    public void setLocationType(String locationType) { this.locationType = locationType; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public String getContactPerson() { return contactPerson; }
    public void setContactPerson(String contactPerson) { this.contactPerson = contactPerson; }

    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }

    public boolean isActive() { return isActive; }
    public void setActive(boolean active) { isActive = active; }

    public Timestamp getCreatedDate() { return createdDate; }
    public void setCreatedDate(Timestamp createdDate) { this.createdDate = createdDate; }

    // Database Operations
    public boolean create(Connection conn) throws SQLException {
        String sql = "INSERT INTO Location (locationName, locationType, address, contactPerson, phone, isActive) VALUES (?, ?, ?, ?, ?, ?)";
        try (PreparedStatement pstmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            pstmt.setString(1, this.locationName);
            pstmt.setString(2, this.locationType);
            pstmt.setString(3, this.address);
            pstmt.setString(4, this.contactPerson);
            pstmt.setString(5, this.phone);
            pstmt.setBoolean(6, this.isActive);
            
            int affectedRows = pstmt.executeUpdate();
            if (affectedRows > 0) {
                try (ResultSet rs = pstmt.getGeneratedKeys()) {
                    if (rs.next()) {
                        this.locationID = rs.getInt(1);
                        return true;
                    }
                }
            }
        }
        return false;
    }

    public boolean update(Connection conn) throws SQLException {
        String sql = "UPDATE Location SET locationName=?, locationType=?, address=?, contactPerson=?, phone=?, isActive=? WHERE locationID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, this.locationName);
            pstmt.setString(2, this.locationType);
            pstmt.setString(3, this.address);
            pstmt.setString(4, this.contactPerson);
            pstmt.setString(5, this.phone);
            pstmt.setBoolean(6, this.isActive);
            pstmt.setInt(7, this.locationID);
            return pstmt.executeUpdate() > 0;
        }
    }

    public boolean delete(Connection conn) throws SQLException {
        String sql = "UPDATE Location SET isActive=false WHERE locationID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.locationID);
            return pstmt.executeUpdate() > 0;
        }
    }

    public static Location findById(Connection conn, int locationID) throws SQLException {
        String sql = "SELECT * FROM Location WHERE locationID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, locationID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToLocation(rs);
                }
            }
        }
        return null;
    }

    public static Location findByName(Connection conn, String locationName) throws SQLException {
        String sql = "SELECT * FROM Location WHERE locationName=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, locationName);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToLocation(rs);
                }
            }
        }
        return null;
    }

    public static List<Location> findAll(Connection conn) throws SQLException {
        List<Location> locations = new ArrayList<>();
        String sql = "SELECT * FROM Location ORDER BY locationName";
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                locations.add(mapResultSetToLocation(rs));
            }
        }
        return locations;
    }

    public static List<Location> findAllActive(Connection conn) throws SQLException {
        List<Location> locations = new ArrayList<>();
        String sql = "SELECT * FROM Location WHERE isActive=true ORDER BY locationName";
        try (Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                locations.add(mapResultSetToLocation(rs));
            }
        }
        return locations;
    }

    public static List<Location> findByType(Connection conn, String locationType) throws SQLException {
        List<Location> locations = new ArrayList<>();
        String sql = "SELECT * FROM Location WHERE locationType=? AND isActive=true ORDER BY locationName";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, locationType);
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    locations.add(mapResultSetToLocation(rs));
                }
            }
        }
        return locations;
    }

    public int getTotalStockItems(Connection conn) throws SQLException {
        String sql = "SELECT COUNT(DISTINCT itemID) FROM Stock WHERE locationID=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setInt(1, this.locationID);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }
        return 0;
    }

    public static boolean nameExists(Connection conn, String locationName) throws SQLException {
        String sql = "SELECT COUNT(*) FROM Location WHERE locationName=?";
        try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, locationName);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }

    private static Location mapResultSetToLocation(ResultSet rs) throws SQLException {
        Location location = new Location();
        location.setLocationID(rs.getInt("locationID"));
        location.setLocationName(rs.getString("locationName"));
        location.setLocationType(rs.getString("locationType"));
        location.setAddress(rs.getString("address"));
        location.setContactPerson(rs.getString("contactPerson"));
        location.setPhone(rs.getString("phone"));
        location.setActive(rs.getBoolean("isActive"));
        location.setCreatedDate(rs.getTimestamp("createdDate"));
        return location;
    }
}
