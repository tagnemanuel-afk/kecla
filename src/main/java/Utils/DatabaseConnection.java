package Utils;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DatabaseConnection {
	 private static final String DB_URL = "jdbc:postgresql://localhost:5432/OopStock";
	    private static final String DB_USER = "admin2";
	    private static final String DB_PASSWORD = "admin";
	    
	    // Database driver
	    private static final String DB_DRIVER = "org.postgresql.Driver";
	    
	    // Single instance of connection (optional - for singleton pattern)
	    private static Connection connection = null;
	    
	    /**
	     * Load the PostgreSQL JDBC driver
	     */
	    static {
	        try {
	            Class.forName(DB_DRIVER);
	            System.out.println("PostgreSQL JDBC Driver loaded successfully.");
	        } catch (ClassNotFoundException e) {
	            System.err.println("PostgreSQL JDBC Driver not found.");
	            e.printStackTrace();
	        }
	    }
	    
	    /**
	     * Get a new database connection
	     * @return Connection object
	     * @throws SQLException if connection fails
	     */
	    public static Connection getConnection() throws SQLException {
	        try {
	            Connection conn = DriverManager.getConnection(DB_URL, DB_USER, DB_PASSWORD);
	            System.out.println("Database connection established successfully.");
	            return conn;
	        } catch (SQLException e) {
	            System.err.println("Failed to establish database connection.");
	            throw e;
	        }
	    }
	    
	    /**
	     * Get a singleton database connection (reuses same connection)
	     * @return Connection object
	     * @throws SQLException if connection fails
	     */
	    public static Connection getSingletonConnection() throws SQLException {
	        if (connection == null || connection.isClosed()) {
	            connection = getConnection();
	        }
	        return connection;
	    }
	    
	    /**
	     * Close the database connection
	     * @param conn Connection to close
	     */
	    public static void closeConnection(Connection conn) {
	        if (conn != null) {
	            try {
	                conn.close();
	                System.out.println("Database connection closed successfully.");
	            } catch (SQLException e) {
	                System.err.println("Error closing database connection.");
	                e.printStackTrace();
	            }
	        }
	    }
	    
	    /**
	     * Close the singleton connection
	     */
	    public static void closeSingletonConnection() {
	        closeConnection(connection);
	        connection = null;
	    }
	    
	    /**
	     * Test the database connection
	     * @return true if connection is successful, false otherwise
	     */
	    public static boolean testConnection() {
	        Connection conn = null;
	        try {
	            conn = getConnection();
	            return conn != null && !conn.isClosed();
	        } catch (SQLException e) {
	            System.err.println("Database connection test failed.");
	            e.printStackTrace();
	            return false;
	        } finally {
	            closeConnection(conn);
	        }
	    }
	    
	    /**
	     * Get database URL
	     * @return Database URL
	     */
	    public static String getDbUrl() {
	        return DB_URL;
	    }
	    
	    /**
	     * Get database user
	     * @return Database username
	     */
	    public static String getDbUser() {
	        return DB_USER;
	    }
	}

	/**
	 * Example usage in your servlets:
	 * 
	 * // Method 1: Get new connection each time (recommended for servlets)
	 * Connection conn = null;
	 * try {
	 *     conn = DatabaseConnection.getConnection();
	 *     
	 *     // Use the connection
	 *     Admin admin = new Admin("user123", "password", "John Doe", "john@example.com", "Manager");
	 *     admin.create(conn);
	 *     
	 * } catch (SQLException e) {
	 *     e.printStackTrace();
	 * } finally {
	 *     DatabaseConnection.closeConnection(conn);
	 * }
	 * 
	 * // Method 2: Use singleton connection (for desktop apps)
	 * try {
	 *     Connection conn = DatabaseConnection.getSingletonConnection();
	 *     
	 *     // Use the connection
	 *     Admin admin = Admin.findById(conn, 1);
	 *     
	 * } catch (SQLException e) {
	 *     e.printStackTrace();
	 * }
	 * // Don't close singleton connection until application ends
	 */

