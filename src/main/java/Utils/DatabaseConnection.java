package Utils;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DatabaseConnection {
	 private static final String DB_URL = System.getenv("DB_URL") != null
	            ? System.getenv("DB_URL")
	            : "jdbc:mysql://localhost:3306/keclasarl_stock?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8";
	    private static final String DB_USER = System.getenv("DB_USER") != null ? System.getenv("DB_USER") : "root";
	    private static final String DB_PASSWORD = System.getenv("DB_PASSWORD") != null ? System.getenv("DB_PASSWORD") : "";
	    
	    // Database driver (MySQL)
	    private static final String DB_DRIVER = "com.mysql.cj.jdbc.Driver";
	    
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

	

