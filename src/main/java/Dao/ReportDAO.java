package Dao;

import model.*;
import Utils.DatabaseConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.io.FileWriter;
import java.io.IOException;
import java.text.SimpleDateFormat;

/**
 * DAO for handling all reporting operations
 * Generates various reports for inventory, sales, purchases, and financials
 */
public class ReportDAO {
    
    private static final SimpleDateFormat DATE_FORMAT = new SimpleDateFormat("yyyy-MM-dd");
    private static final SimpleDateFormat DATETIME_FORMAT = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
    
    
    /**
     * Generate comprehensive inventory report
     */
    public Map<String, Object> generateInventoryReport(Date startDate, Date endDate, String generatedBy) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            // Create report record
            Report report = new Report("INVENTORY_REPORT", startDate, endDate, generatedBy, "PDF");
            if (!report.create(conn)) {
                result.put("success", false);
                result.put("message", "Failed to create report record.");
                return result;
            }
            
            // Get inventory data
            Map<String, Object> reportData = new HashMap<>();
            
            // 1. Current stock levels by category
            String stockSQL = "SELECT c.categoryName, i.itemName, i.barcode, i.unit, i.reorderLevel, " +
                            "COALESCE(SUM(s.quantity), 0) as currentStock, " +
                            "COALESCE(SUM(s.quantity * b.purchasePrice), 0) as stockValue, " +
                            "CASE WHEN COALESCE(SUM(s.quantity), 0) <= i.reorderLevel THEN 'Low Stock' " +
                            "WHEN COALESCE(SUM(s.quantity), 0) = 0 THEN 'Out of Stock' " +
                            "ELSE 'In Stock' END as stockStatus " +
                            "FROM Item i " +
                            "LEFT JOIN Category c ON i.categoryID = c.categoryID " +
                            "LEFT JOIN Stock s ON i.itemID = s.itemID " +
                            "LEFT JOIN Batch b ON s.batchID = b.batchID " +
                            "WHERE i.isActive = true " +
                            "GROUP BY c.categoryName, i.itemID, i.itemName, i.barcode, i.unit, i.reorderLevel " +
                            "ORDER BY c.categoryName, i.itemName";
            
            List<Map<String, Object>> stockLevels = new ArrayList<>();
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(stockSQL)) {
                while (rs.next()) {
                    Map<String, Object> item = new HashMap<>();
                    item.put("category", rs.getString("categoryName"));
                    item.put("itemName", rs.getString("itemName"));
                    item.put("barcode", rs.getString("barcode"));
                    item.put("unit", rs.getString("unit"));
                    item.put("reorderLevel", rs.getInt("reorderLevel"));
                    item.put("currentStock", rs.getInt("currentStock"));
                    item.put("stockValue", rs.getDouble("stockValue"));
                    item.put("status", rs.getString("stockStatus"));
                    stockLevels.add(item);
                }
            }
            reportData.put("stockLevels", stockLevels);
            
            // 2. Stock movements during period
            String movementSQL = "SELECT 'Entry' as movementType, se.entryDate as movementDate, " +
                                "i.itemName, se.quantity, l.locationName, s.supplierName, se.totalAmount " +
                                "FROM StockEntry se " +
                                "JOIN Item i ON se.itemID = i.itemID " +
                                "JOIN Location l ON se.locationID = l.locationID " +
                                "JOIN Supplier s ON se.supplierID = s.supplierID " +
                                "WHERE se.entryDate BETWEEN ? AND ? " +
                                "UNION ALL " +
                                "SELECT 'Dispatch' as movementType, sd.dispatchDate, " +
                                "i.itemName, sd.quantity, l.locationName, sd.destination, 0 " +
                                "FROM StockDispatch sd " +
                                "JOIN Item i ON sd.itemID = i.itemID " +
                                "JOIN Location l ON sd.locationID = l.locationID " +
                                "WHERE sd.dispatchDate BETWEEN ? AND ? " +
                                "ORDER BY movementDate DESC";
            
            List<Map<String, Object>> movements = new ArrayList<>();
            try (PreparedStatement pstmt = conn.prepareStatement(movementSQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                pstmt.setDate(3, startDate);
                pstmt.setDate(4, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> movement = new HashMap<>();
                        movement.put("type", rs.getString("movementType"));
                        movement.put("date", rs.getTimestamp("movementDate"));
                        movement.put("itemName", rs.getString("itemName"));
                        movement.put("quantity", rs.getInt("quantity"));
                        movement.put("location", rs.getString("locationName"));
                        movement.put("reference", rs.getString(6)); // supplier or destination
                        movement.put("amount", rs.getDouble("totalAmount"));
                        movements.add(movement);
                    }
                }
            }
            reportData.put("movements", movements);
            
            // 3. Summary statistics
            String summarySQL = "SELECT " +
                              "COUNT(DISTINCT i.itemID) as totalItems, " +
                              "COALESCE(SUM(s.quantity), 0) as totalUnits, " +
                              "COALESCE(SUM(s.quantity * b.purchasePrice), 0) as totalValue, " +
                              "COUNT(DISTINCT CASE WHEN s.quantity <= i.reorderLevel THEN i.itemID END) as lowStockItems, " +
                              "COUNT(DISTINCT CASE WHEN s.quantity = 0 OR s.quantity IS NULL THEN i.itemID END) as outOfStockItems " +
                              "FROM Item i " +
                              "LEFT JOIN Stock s ON i.itemID = s.itemID " +
                              "LEFT JOIN Batch b ON s.batchID = b.batchID " +
                              "WHERE i.isActive = true";
            
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(summarySQL)) {
                if (rs.next()) {
                    Map<String, Object> summary = new HashMap<>();
                    summary.put("totalItems", rs.getInt("totalItems"));
                    summary.put("totalUnits", rs.getInt("totalUnits"));
                    summary.put("totalValue", rs.getDouble("totalValue"));
                    summary.put("lowStockItems", rs.getInt("lowStockItems"));
                    summary.put("outOfStockItems", rs.getInt("outOfStockItems"));
                    reportData.put("summary", summary);
                }
            }
            
            result.put("success", true);
            result.put("message", "Inventory report generated successfully.");
            result.put("reportID", report.getReportID());
            result.put("reportData", reportData);
            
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
     * Generate sales report
     */
    public Map<String, Object> generateSalesReport(Date startDate, Date endDate, String generatedBy) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            // Create report record
            Report report = new Report("SALES_REPORT", startDate, endDate, generatedBy, "PDF");
            if (!report.create(conn)) {
                result.put("success", false);
                result.put("message", "Failed to create report record.");
                return result;
            }
            
            Map<String, Object> reportData = new HashMap<>();
            
            // 1. Sales summary
            String summarySQL = "SELECT " +
                              "COUNT(*) as totalOrders, " +
                              "SUM(CASE WHEN status='Completed' THEN 1 ELSE 0 END) as completedOrders, " +
                              "SUM(CASE WHEN status='Pending' THEN 1 ELSE 0 END) as pendingOrders, " +
                              "SUM(CASE WHEN status='Cancelled' THEN 1 ELSE 0 END) as cancelledOrders, " +
                              "COALESCE(SUM(CASE WHEN status='Completed' THEN totalAmount ELSE 0 END), 0) as totalRevenue, " +
                              "COALESCE(AVG(CASE WHEN status='Completed' THEN totalAmount END), 0) as averageOrderValue, " +
                              "COALESCE(SUM(CASE WHEN status='Completed' THEN tax ELSE 0 END), 0) as totalTax, " +
                              "COALESCE(SUM(CASE WHEN status='Completed' THEN discount ELSE 0 END), 0) as totalDiscount " +
                              "FROM SalesOrder " +
                              "WHERE orderDate BETWEEN ? AND ?";
            
            try (PreparedStatement pstmt = conn.prepareStatement(summarySQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        Map<String, Object> summary = new HashMap<>();
                        summary.put("totalOrders", rs.getInt("totalOrders"));
                        summary.put("completedOrders", rs.getInt("completedOrders"));
                        summary.put("pendingOrders", rs.getInt("pendingOrders"));
                        summary.put("cancelledOrders", rs.getInt("cancelledOrders"));
                        summary.put("totalRevenue", rs.getDouble("totalRevenue"));
                        summary.put("averageOrderValue", rs.getDouble("averageOrderValue"));
                        summary.put("totalTax", rs.getDouble("totalTax"));
                        summary.put("totalDiscount", rs.getDouble("totalDiscount"));
                        reportData.put("summary", summary);
                    }
                }
            }
            
            // 2. Sales by customer
            String customerSQL = "SELECT c.customerID, c.customerName, c.customerType, " +
                                "COUNT(so.salesOrderID) as orderCount, " +
                                "COALESCE(SUM(so.totalAmount), 0) as totalPurchase, " +
                                "COALESCE(AVG(so.totalAmount), 0) as avgOrderValue " +
                                "FROM Customer c " +
                                "JOIN SalesOrder so ON c.customerID = so.customerID " +
                                "WHERE so.orderDate BETWEEN ? AND ? AND so.status='Completed' " +
                                "GROUP BY c.customerID, c.customerName, c.customerType " +
                                "ORDER BY totalPurchase DESC " +
                                "LIMIT 20";
            
            List<Map<String, Object>> topCustomers = new ArrayList<>();
            try (PreparedStatement pstmt = conn.prepareStatement(customerSQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> customer = new HashMap<>();
                        customer.put("customerID", rs.getInt("customerID"));
                        customer.put("customerName", rs.getString("customerName"));
                        customer.put("customerType", rs.getString("customerType"));
                        customer.put("orderCount", rs.getInt("orderCount"));
                        customer.put("totalPurchase", rs.getDouble("totalPurchase"));
                        customer.put("avgOrderValue", rs.getDouble("avgOrderValue"));
                        topCustomers.add(customer);
                    }
                }
            }
            reportData.put("topCustomers", topCustomers);
            
            // 3. Sales by item
            String itemSQL = "SELECT i.itemID, i.itemName, c.categoryName, " +
                            "SUM(soi.quantity) as quantitySold, " +
                            "COALESCE(SUM(soi.totalPrice), 0) as revenue, " +
                            "COALESCE(AVG(soi.unitPrice), 0) as avgUnitPrice " +
                            "FROM Item i " +
                            "JOIN Category c ON i.categoryID = c.categoryID " +
                            "JOIN SalesOrderItem soi ON i.itemID = soi.itemID " +
                            "JOIN SalesOrder so ON soi.salesOrderID = so.salesOrderID " +
                            "WHERE so.orderDate BETWEEN ? AND ? AND so.status='Completed' " +
                            "GROUP BY i.itemID, i.itemName, c.categoryName " +
                            "ORDER BY revenue DESC " +
                            "LIMIT 20";
            
            List<Map<String, Object>> topItems = new ArrayList<>();
            try (PreparedStatement pstmt = conn.prepareStatement(itemSQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> item = new HashMap<>();
                        item.put("itemID", rs.getInt("itemID"));
                        item.put("itemName", rs.getString("itemName"));
                        item.put("category", rs.getString("categoryName"));
                        item.put("quantitySold", rs.getInt("quantitySold"));
                        item.put("revenue", rs.getDouble("revenue"));
                        item.put("avgUnitPrice", rs.getDouble("avgUnitPrice"));
                        topItems.add(item);
                    }
                }
            }
            reportData.put("topItems", topItems);
            
            // 4. Daily sales trend
            String trendSQL = "SELECT DATE(orderDate) as saleDate, " +
                             "COUNT(*) as orderCount, " +
                             "COALESCE(SUM(totalAmount), 0) as dailyRevenue " +
                             "FROM SalesOrder " +
                             "WHERE orderDate BETWEEN ? AND ? AND status='Completed' " +
                             "GROUP BY DATE(orderDate) " +
                             "ORDER BY saleDate";
            
            List<Map<String, Object>> dailyTrend = new ArrayList<>();
            try (PreparedStatement pstmt = conn.prepareStatement(trendSQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> day = new HashMap<>();
                        day.put("date", rs.getDate("saleDate"));
                        day.put("orderCount", rs.getInt("orderCount"));
                        day.put("revenue", rs.getDouble("dailyRevenue"));
                        dailyTrend.add(day);
                    }
                }
            }
            reportData.put("dailyTrend", dailyTrend);
            
            result.put("success", true);
            result.put("message", "Sales report generated successfully.");
            result.put("reportID", report.getReportID());
            result.put("reportData", reportData);
            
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
     * Generate purchase report
     */
    public Map<String, Object> generatePurchaseReport(Date startDate, Date endDate, String generatedBy) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            // Create report record
            Report report = new Report("PURCHASE_REPORT", startDate, endDate, generatedBy, "PDF");
            if (!report.create(conn)) {
                result.put("success", false);
                result.put("message", "Failed to create report record.");
                return result;
            }
            
            Map<String, Object> reportData = new HashMap<>();
            
            // 1. Purchase summary
            String summarySQL = "SELECT " +
                              "COUNT(*) as totalOrders, " +
                              "SUM(CASE WHEN status='Received' THEN 1 ELSE 0 END) as receivedOrders, " +
                              "SUM(CASE WHEN status='Pending' THEN 1 ELSE 0 END) as pendingOrders, " +
                              "SUM(CASE WHEN status='Cancelled' THEN 1 ELSE 0 END) as cancelledOrders, " +
                              "COALESCE(SUM(CASE WHEN status='Received' THEN totalAmount ELSE 0 END), 0) as totalPurchaseValue, " +
                              "COALESCE(AVG(CASE WHEN status='Received' THEN totalAmount END), 0) as avgOrderValue " +
                              "FROM PurchaseOrder " +
                              "WHERE orderDate BETWEEN ? AND ?";
            
            try (PreparedStatement pstmt = conn.prepareStatement(summarySQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        Map<String, Object> summary = new HashMap<>();
                        summary.put("totalOrders", rs.getInt("totalOrders"));
                        summary.put("receivedOrders", rs.getInt("receivedOrders"));
                        summary.put("pendingOrders", rs.getInt("pendingOrders"));
                        summary.put("cancelledOrders", rs.getInt("cancelledOrders"));
                        summary.put("totalPurchaseValue", rs.getDouble("totalPurchaseValue"));
                        summary.put("avgOrderValue", rs.getDouble("avgOrderValue"));
                        reportData.put("summary", summary);
                    }
                }
            }
            
            // 2. Purchases by supplier
            String supplierSQL = "SELECT s.supplierID, s.supplierName, s.rating, s.leadTimeDays, " +
                                "COUNT(po.orderID) as orderCount, " +
                                "COALESCE(SUM(po.totalAmount), 0) as totalPurchase, " +
                                "COALESCE(AVG(po.totalAmount), 0) as avgOrderValue " +
                                "FROM Supplier s " +
                                "JOIN PurchaseOrder po ON s.supplierID = po.supplierID " +
                                "WHERE po.orderDate BETWEEN ? AND ? AND po.status='Received' " +
                                "GROUP BY s.supplierID, s.supplierName, s.rating, s.leadTimeDays " +
                                "ORDER BY totalPurchase DESC";
            
            List<Map<String, Object>> supplierPerformance = new ArrayList<>();
            try (PreparedStatement pstmt = conn.prepareStatement(supplierSQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> supplier = new HashMap<>();
                        supplier.put("supplierID", rs.getInt("supplierID"));
                        supplier.put("supplierName", rs.getString("supplierName"));
                        supplier.put("rating", rs.getDouble("rating"));
                        supplier.put("leadTimeDays", rs.getInt("leadTimeDays"));
                        supplier.put("orderCount", rs.getInt("orderCount"));
                        supplier.put("totalPurchase", rs.getDouble("totalPurchase"));
                        supplier.put("avgOrderValue", rs.getDouble("avgOrderValue"));
                        supplierPerformance.add(supplier);
                    }
                }
            }
            reportData.put("supplierPerformance", supplierPerformance);
            
            // 3. Most purchased items
            String itemSQL = "SELECT i.itemID, i.itemName, c.categoryName, " +
                            "SUM(poi.quantity) as totalQuantity, " +
                            "COALESCE(SUM(poi.totalPrice), 0) as totalCost, " +
                            "COALESCE(AVG(poi.unitPrice), 0) as avgUnitPrice " +
                            "FROM Item i " +
                            "JOIN Category c ON i.categoryID = c.categoryID " +
                            "JOIN PurchaseOrderItem poi ON i.itemID = poi.itemID " +
                            "JOIN PurchaseOrder po ON poi.orderID = po.orderID " +
                            "WHERE po.orderDate BETWEEN ? AND ? AND po.status='Received' " +
                            "GROUP BY i.itemID, i.itemName, c.categoryName " +
                            "ORDER BY totalCost DESC " +
                            "LIMIT 20";
            
            List<Map<String, Object>> topPurchasedItems = new ArrayList<>();
            try (PreparedStatement pstmt = conn.prepareStatement(itemSQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> item = new HashMap<>();
                        item.put("itemID", rs.getInt("itemID"));
                        item.put("itemName", rs.getString("itemName"));
                        item.put("category", rs.getString("categoryName"));
                        item.put("totalQuantity", rs.getInt("totalQuantity"));
                        item.put("totalCost", rs.getDouble("totalCost"));
                        item.put("avgUnitPrice", rs.getDouble("avgUnitPrice"));
                        topPurchasedItems.add(item);
                    }
                }
            }
            reportData.put("topPurchasedItems", topPurchasedItems);
            
            result.put("success", true);
            result.put("message", "Purchase report generated successfully.");
            result.put("reportID", report.getReportID());
            result.put("reportData", reportData);
            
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
     * Generate expiration report
     */
    public Map<String, Object> generateExpirationReport(Date startDate, Date endDate, String generatedBy) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            // Create report record
            Report report = new Report("EXPIRATION_REPORT", startDate, endDate, generatedBy, "PDF");
            if (!report.create(conn)) {
                result.put("success", false);
                result.put("message", "Failed to create report record.");
                return result;
            }
            
            Map<String, Object> reportData = new HashMap<>();
            
            // 1. Expired batches
            String expiredSQL = "SELECT b.batchID, b.batchNumber, i.itemName, c.categoryName, " +
                              "b.manufacturingDate, b.expirationDate, " +
                              "COALESCE(SUM(s.quantity), 0) as remainingQuantity, " +
                              "COALESCE(SUM(s.quantity * b.purchasePrice), 0) as lossValue, " +
                              "CURRENT_DATE - b.expirationDate as daysExpired " +
                              "FROM Batch b " +
                              "JOIN Item i ON b.itemID = i.itemID " +
                              "JOIN Category c ON i.categoryID = c.categoryID " +
                              "LEFT JOIN Stock s ON b.batchID = s.batchID " +
                              "WHERE b.expirationDate < CURRENT_DATE " +
                              "GROUP BY b.batchID, b.batchNumber, i.itemName, c.categoryName, " +
                              "b.manufacturingDate, b.expirationDate " +
                              "HAVING COALESCE(SUM(s.quantity), 0) > 0 " +
                              "ORDER BY b.expirationDate DESC";
            
            List<Map<String, Object>> expiredBatches = new ArrayList<>();
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(expiredSQL)) {
                while (rs.next()) {
                    Map<String, Object> batch = new HashMap<>();
                    batch.put("batchID", rs.getInt("batchID"));
                    batch.put("batchNumber", rs.getString("batchNumber"));
                    batch.put("itemName", rs.getString("itemName"));
                    batch.put("category", rs.getString("categoryName"));
                    batch.put("manufacturingDate", rs.getDate("manufacturingDate"));
                    batch.put("expirationDate", rs.getDate("expirationDate"));
                    batch.put("remainingQuantity", rs.getInt("remainingQuantity"));
                    batch.put("lossValue", rs.getDouble("lossValue"));
                    batch.put("daysExpired", rs.getInt("daysExpired"));
                    expiredBatches.add(batch);
                }
            }
            reportData.put("expiredBatches", expiredBatches);
            
            // 2. Batches expiring soon (next 30, 60, 90 days)
            String expiringSoonSQL = "SELECT b.batchID, b.batchNumber, i.itemName, c.categoryName, " +
                                    "b.manufacturingDate, b.expirationDate, " +
                                    "COALESCE(SUM(s.quantity), 0) as currentQuantity, " +
                                    "COALESCE(SUM(s.quantity * b.purchasePrice), 0) as stockValue, " +
                                    "b.expirationDate - CURRENT_DATE as daysUntilExpiry, " +
                                    "CASE " +
                                    "  WHEN b.expirationDate - CURRENT_DATE <= 30 THEN 'Critical' " +
                                    "  WHEN b.expirationDate - CURRENT_DATE <= 60 THEN 'High' " +
                                    "  WHEN b.expirationDate - CURRENT_DATE <= 90 THEN 'Medium' " +
                                    "  ELSE 'Low' " +
                                    "END as priority " +
                                    "FROM Batch b " +
                                    "JOIN Item i ON b.itemID = i.itemID " +
                                    "JOIN Category c ON i.categoryID = c.categoryID " +
                                    "LEFT JOIN Stock s ON b.batchID = s.batchID " +
                                    "WHERE b.expirationDate BETWEEN CURRENT_DATE AND CURRENT_DATE + 90 " +
                                    "GROUP BY b.batchID, b.batchNumber, i.itemName, c.categoryName, " +
                                    "b.manufacturingDate, b.expirationDate " +
                                    "HAVING COALESCE(SUM(s.quantity), 0) > 0 " +
                                    "ORDER BY b.expirationDate";
            
            List<Map<String, Object>> expiringSoon = new ArrayList<>();
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(expiringSoonSQL)) {
                while (rs.next()) {
                    Map<String, Object> batch = new HashMap<>();
                    batch.put("batchID", rs.getInt("batchID"));
                    batch.put("batchNumber", rs.getString("batchNumber"));
                    batch.put("itemName", rs.getString("itemName"));
                    batch.put("category", rs.getString("categoryName"));
                    batch.put("manufacturingDate", rs.getDate("manufacturingDate"));
                    batch.put("expirationDate", rs.getDate("expirationDate"));
                    batch.put("currentQuantity", rs.getInt("currentQuantity"));
                    batch.put("stockValue", rs.getDouble("stockValue"));
                    batch.put("daysUntilExpiry", rs.getInt("daysUntilExpiry"));
                    batch.put("priority", rs.getString("priority"));
                    expiringSoon.add(batch);
                }
            }
            reportData.put("expiringSoon", expiringSoon);
            
            // 3. Summary statistics
            String summarySQL = "SELECT " +
                              "COUNT(DISTINCT CASE WHEN b.expirationDate < CURRENT_DATE THEN b.batchID END) as expiredBatches, " +
                              "COUNT(DISTINCT CASE WHEN b.expirationDate BETWEEN CURRENT_DATE AND CURRENT_DATE + 30 THEN b.batchID END) as expiring30Days, " +
                              "COUNT(DISTINCT CASE WHEN b.expirationDate BETWEEN CURRENT_DATE + 31 AND CURRENT_DATE + 60 THEN b.batchID END) as expiring60Days, " +
                              "COUNT(DISTINCT CASE WHEN b.expirationDate BETWEEN CURRENT_DATE + 61 AND CURRENT_DATE + 90 THEN b.batchID END) as expiring90Days, " +
                              "COALESCE(SUM(CASE WHEN b.expirationDate < CURRENT_DATE THEN s.quantity * b.purchasePrice ELSE 0 END), 0) as totalExpiredValue, " +
                              "COALESCE(SUM(CASE WHEN b.expirationDate BETWEEN CURRENT_DATE AND CURRENT_DATE + 90 THEN s.quantity * b.purchasePrice ELSE 0 END), 0) as atRiskValue " +
                              "FROM Batch b " +
                              "LEFT JOIN Stock s ON b.batchID = s.batchID";
            
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(summarySQL)) {
                if (rs.next()) {
                    Map<String, Object> summary = new HashMap<>();
                    summary.put("expiredBatches", rs.getInt("expiredBatches"));
                    summary.put("expiring30Days", rs.getInt("expiring30Days"));
                    summary.put("expiring60Days", rs.getInt("expiring60Days"));
                    summary.put("expiring90Days", rs.getInt("expiring90Days"));
                    summary.put("totalExpiredValue", rs.getDouble("totalExpiredValue"));
                    summary.put("atRiskValue", rs.getDouble("atRiskValue"));
                    reportData.put("summary", summary);
                }
            }
            
            result.put("success", true);
            result.put("message", "Expiration report generated successfully.");
            result.put("reportID", report.getReportID());
            result.put("reportData", reportData);
            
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
     * Generate financial report
     */
    public Map<String, Object> generateFinancialReport(Date startDate, Date endDate, String generatedBy) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            // Create report record
            Report report = new Report("FINANCIAL_REPORT", startDate, endDate, generatedBy, "PDF");
            if (!report.create(conn)) {
                result.put("success", false);
                result.put("message", "Failed to create report record.");
                return result;
            }
            
            Map<String, Object> reportData = new HashMap<>();
            
            // 1. Revenue summary
            String revenueSQL = "SELECT " +
                              "COALESCE(SUM(so.subtotal), 0) as totalSales, " +
                              "COALESCE(SUM(so.tax), 0) as totalTax, " +
                              "COALESCE(SUM(so.discount), 0) as totalDiscount, " +
                              "COALESCE(SUM(so.totalAmount), 0) as totalRevenue " +
                              "FROM SalesOrder so " +
                              "WHERE so.orderDate BETWEEN ? AND ? AND so.status='Completed'";
            
            try (PreparedStatement pstmt = conn.prepareStatement(revenueSQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        Map<String, Object> revenue = new HashMap<>();
                        revenue.put("totalSales", rs.getDouble("totalSales"));
                        revenue.put("totalTax", rs.getDouble("totalTax"));
                        revenue.put("totalDiscount", rs.getDouble("totalDiscount"));
                        revenue.put("totalRevenue", rs.getDouble("totalRevenue"));
                        reportData.put("revenue", revenue);
                    }
                }
            }
            
            // 2. Expenses (purchases)
            String expenseSQL = "SELECT " +
                              "COALESCE(SUM(po.totalAmount), 0) as totalPurchases, " +
                              "COUNT(*) as purchaseOrderCount " +
                              "FROM PurchaseOrder po " +
                              "WHERE po.orderDate BETWEEN ? AND ? AND po.status='Received'";
            
            try (PreparedStatement pstmt = conn.prepareStatement(expenseSQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        Map<String, Object> expenses = new HashMap<>();
                        expenses.put("totalPurchases", rs.getDouble("totalPurchases"));
                        expenses.put("purchaseOrderCount", rs.getInt("purchaseOrderCount"));
                        reportData.put("expenses", expenses);
                    }
                }
            }
            
            // 3. Payment collection
            String paymentsSQL = "SELECT " +
                                "COUNT(*) as totalPayments, " +
                                "COALESCE(SUM(amount), 0) as totalCollected, " +
                                "COALESCE(AVG(amount), 0) as avgPaymentAmount, " +
                                "COUNT(DISTINCT CASE WHEN paymentMethod='Cash' THEN paymentID END) as cashPayments, " +
                                "COUNT(DISTINCT CASE WHEN paymentMethod='Card' THEN paymentID END) as cardPayments, " +
                                "COUNT(DISTINCT CASE WHEN paymentMethod='Check' THEN paymentID END) as checkPayments, " +
                                "COUNT(DISTINCT CASE WHEN paymentMethod='Transfer' THEN paymentID END) as transferPayments " +
                                "FROM Payment " +
                                "WHERE paymentDate BETWEEN ? AND ? AND status='Completed' AND paymentType='Invoice'";
            
            try (PreparedStatement pstmt = conn.prepareStatement(paymentsSQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        Map<String, Object> payments = new HashMap<>();
                        payments.put("totalPayments", rs.getInt("totalPayments"));
                        payments.put("totalCollected", rs.getDouble("totalCollected"));
                        payments.put("avgPaymentAmount", rs.getDouble("avgPaymentAmount"));
                        payments.put("cashPayments", rs.getInt("cashPayments"));
                        payments.put("cardPayments", rs.getInt("cardPayments"));
                        payments.put("checkPayments", rs.getInt("checkPayments"));
                        payments.put("transferPayments", rs.getInt("transferPayments"));
                        reportData.put("payments", payments);
                    }
                }
            }
            
            // 4. Outstanding invoices
            String outstandingSQL = "SELECT " +
                                   "COUNT(*) as unpaidInvoices, " +
                                   "COALESCE(SUM(balance), 0) as totalOutstanding, " +
                                   "COUNT(CASE WHEN dueDate < CURRENT_DATE THEN 1 END) as overdueInvoices, " +
                                   "COALESCE(SUM(CASE WHEN dueDate < CURRENT_DATE THEN balance ELSE 0 END), 0) as overdueAmount " +
                                   "FROM Invoice " +
                                   "WHERE status IN ('Unpaid', 'PartiallyPaid')";
            
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(outstandingSQL)) {
                if (rs.next()) {
                    Map<String, Object> outstanding = new HashMap<>();
                    outstanding.put("unpaidInvoices", rs.getInt("unpaidInvoices"));
                    outstanding.put("totalOutstanding", rs.getDouble("totalOutstanding"));
                    outstanding.put("overdueInvoices", rs.getInt("overdueInvoices"));
                    outstanding.put("overdueAmount", rs.getDouble("overdueAmount"));
                    reportData.put("outstanding", outstanding);
                }
            }
            
            // 5. Calculate profit/loss
            double totalRevenue = 0;
            double totalPurchases = 0;
            
            if (reportData.containsKey("revenue")) {
                Map<String, Object> revenue = (Map<String, Object>) reportData.get("revenue");
                totalRevenue = (double) revenue.get("totalRevenue");
            }
            
            if (reportData.containsKey("expenses")) {
                Map<String, Object> expenses = (Map<String, Object>) reportData.get("expenses");
                totalPurchases = (double) expenses.get("totalPurchases");
            }
            
            Map<String, Object> profitLoss = new HashMap<>();
            profitLoss.put("grossProfit", totalRevenue - totalPurchases);
            profitLoss.put("profitMargin", totalRevenue > 0 ? ((totalRevenue - totalPurchases) / totalRevenue * 100) : 0);
            reportData.put("profitLoss", profitLoss);
            
            // 6. Daily financial breakdown
            String dailySQL = "SELECT DATE(orderDate) as transactionDate, " +
                             "COALESCE(SUM(totalAmount), 0) as dailyRevenue, " +
                             "COUNT(*) as orderCount " +
                             "FROM SalesOrder " +
                             "WHERE orderDate BETWEEN ? AND ? AND status='Completed' " +
                             "GROUP BY DATE(orderDate) " +
                             "ORDER BY transactionDate";
            
            List<Map<String, Object>> dailyBreakdown = new ArrayList<>();
            try (PreparedStatement pstmt = conn.prepareStatement(dailySQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> day = new HashMap<>();
                        day.put("date", rs.getDate("transactionDate"));
                        day.put("revenue", rs.getDouble("dailyRevenue"));
                        day.put("orderCount", rs.getInt("orderCount"));
                        dailyBreakdown.add(day);
                    }
                }
            }
            reportData.put("dailyBreakdown", dailyBreakdown);
            
            result.put("success", true);
            result.put("message", "Financial report generated successfully.");
            result.put("reportID", report.getReportID());
            result.put("reportData", reportData);
            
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
     * Generate customer report
     */
    public Map<String, Object> generateCustomerReport(Date startDate, Date endDate, String generatedBy) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            // Create report record
            Report report = new Report("CUSTOMER_REPORT", startDate, endDate, generatedBy, "PDF");
            if (!report.create(conn)) {
                result.put("success", false);
                result.put("message", "Failed to create report record.");
                return result;
            }
            
            Map<String, Object> reportData = new HashMap<>();
            
            // 1. Customer summary
            String summarySQL = "SELECT " +
                              "COUNT(DISTINCT c.customerID) as totalCustomers, " +
                              "COUNT(DISTINCT CASE WHEN c.isActive=true THEN c.customerID END) as activeCustomers, " +
                              "COUNT(DISTINCT CASE WHEN EXISTS(SELECT 1 FROM SalesOrder so WHERE so.customerID=c.customerID AND so.orderDate BETWEEN ? AND ?) THEN c.customerID END) as customersWithOrders, " +
                              "COALESCE(AVG(c.creditLimit), 0) as avgCreditLimit " +
                              "FROM Customer c";
            
            try (PreparedStatement pstmt = conn.prepareStatement(summarySQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        Map<String, Object> summary = new HashMap<>();
                        summary.put("totalCustomers", rs.getInt("totalCustomers"));
                        summary.put("activeCustomers", rs.getInt("activeCustomers"));
                        summary.put("customersWithOrders", rs.getInt("customersWithOrders"));
                        summary.put("avgCreditLimit", rs.getDouble("avgCreditLimit"));
                        reportData.put("summary", summary);
                    }
                }
            }
            
            // 2. Customer details with purchases
            String customerSQL = "SELECT c.customerID, c.customerName, c.customerType, c.email, c.phone, " +
                                "c.creditLimit, " +
                                "COUNT(so.salesOrderID) as orderCount, " +
                                "COALESCE(SUM(so.totalAmount), 0) as totalPurchase, " +
                                "COALESCE(AVG(so.totalAmount), 0) as avgOrderValue, " +
                                "MAX(so.orderDate) as lastOrderDate, " +
                                "COALESCE((SELECT SUM(balance) FROM Invoice WHERE customerID=c.customerID AND status IN ('Unpaid','PartiallyPaid')), 0) as outstandingBalance " +
                                "FROM Customer c " +
                                "LEFT JOIN SalesOrder so ON c.customerID = so.customerID AND so.orderDate BETWEEN ? AND ? " +
                                "WHERE c.isActive=true " +
                                "GROUP BY c.customerID, c.customerName, c.customerType, c.email, c.phone, c.creditLimit " +
                                "ORDER BY totalPurchase DESC";
            
            List<Map<String, Object>> customerDetails = new ArrayList<>();
            try (PreparedStatement pstmt = conn.prepareStatement(customerSQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> customer = new HashMap<>();
                        customer.put("customerID", rs.getInt("customerID"));
                        customer.put("customerName", rs.getString("customerName"));
                        customer.put("customerType", rs.getString("customerType"));
                        customer.put("email", rs.getString("email"));
                        customer.put("phone", rs.getString("phone"));
                        customer.put("creditLimit", rs.getDouble("creditLimit"));
                        customer.put("orderCount", rs.getInt("orderCount"));
                        customer.put("totalPurchase", rs.getDouble("totalPurchase"));
                        customer.put("avgOrderValue", rs.getDouble("avgOrderValue"));
                        customer.put("lastOrderDate", rs.getDate("lastOrderDate"));
                        customer.put("outstandingBalance", rs.getDouble("outstandingBalance"));
                        customerDetails.add(customer);
                    }
                }
            }
            reportData.put("customerDetails", customerDetails);
            
            // 3. Customer segmentation by purchase amount
            String segmentSQL = "SELECT " +
                               "CASE " +
                               "  WHEN total >= 10000 THEN 'Premium' " +
                               "  WHEN total >= 5000 THEN 'Gold' " +
                               "  WHEN total >= 1000 THEN 'Silver' " +
                               "  ELSE 'Bronze' " +
                               "END as segment, " +
                               "COUNT(*) as customerCount, " +
                               "COALESCE(SUM(total), 0) as segmentRevenue " +
                               "FROM ( " +
                               "  SELECT c.customerID, COALESCE(SUM(so.totalAmount), 0) as total " +
                               "  FROM Customer c " +
                               "  LEFT JOIN SalesOrder so ON c.customerID = so.customerID " +
                               "  WHERE so.orderDate BETWEEN ? AND ? AND so.status='Completed' " +
                               "  GROUP BY c.customerID " +
                               ") subquery " +
                               "GROUP BY segment " +
                               "ORDER BY segmentRevenue DESC";
            
            List<Map<String, Object>> segmentation = new ArrayList<>();
            try (PreparedStatement pstmt = conn.prepareStatement(segmentSQL)) {
                pstmt.setDate(1, startDate);
                pstmt.setDate(2, endDate);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    while (rs.next()) {
                        Map<String, Object> segment = new HashMap<>();
                        segment.put("segment", rs.getString("segment"));
                        segment.put("customerCount", rs.getInt("customerCount"));
                        segment.put("revenue", rs.getDouble("segmentRevenue"));
                        segmentation.add(segment);
                    }
                }
            }
            reportData.put("segmentation", segmentation);
            
            result.put("success", true);
            result.put("message", "Customer report generated successfully.");
            result.put("reportID", report.getReportID());
            result.put("reportData", reportData);
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
    
    // ==================== REPORT QUERY METHODS ====================
    
    /**
     * Get all reports
     */
    public List<Report> getAllReports() throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Report.findAll(conn);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get reports by type
     */
    public List<Report> getReportsByType(String reportType) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Report.findByType(conn, reportType);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get reports by date range
     */
    public List<Report> getReportsByDateRange(Date startDate, Date endDate) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Report.findByDateRange(conn, startDate, endDate);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Get reports by user
     */
    public List<Report> getReportsByUser(String generatedBy) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            return Report.findByUser(conn, generatedBy);
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
    }
    
    /**
     * Delete report
     */
    public Map<String, Object> deleteReport(int reportID) {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            Report report = Report.findById(conn, reportID);
            
            if (report == null) {
                result.put("success", false);
                result.put("message", "Report not found.");
                return result;
            }
            
            if (report.delete(conn)) {
                result.put("success", true);
                result.put("message", "Report deleted successfully.");
            } else {
                result.put("success", false);
                result.put("message", "Failed to delete report.");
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
    
    // ==================== EXPORT METHODS ====================
    
    /**
     * Export report data to CSV format
     */
    public Map<String, Object> exportToCSV(Map<String, Object> reportData, String filename) {
        Map<String, Object> result = new HashMap<>();
        
        try {
            FileWriter writer = new FileWriter(filename);
            
            // This is a simplified CSV export
            // You would need to customize based on the specific report type
            
            if (reportData.containsKey("stockLevels")) {
                List<Map<String, Object>> stockLevels = (List<Map<String, Object>>) reportData.get("stockLevels");
                
                // Write header
                writer.append("Category,Item Name,Barcode,Unit,Reorder Level,Current Stock,Stock Value,Status\n");
                
                // Write data
                for (Map<String, Object> item : stockLevels) {
                    writer.append(String.valueOf(item.get("category"))).append(",");
                    writer.append(String.valueOf(item.get("itemName"))).append(",");
                    writer.append(String.valueOf(item.get("barcode"))).append(",");
                    writer.append(String.valueOf(item.get("unit"))).append(",");
                    writer.append(String.valueOf(item.get("reorderLevel"))).append(",");
                    writer.append(String.valueOf(item.get("currentStock"))).append(",");
                    writer.append(String.valueOf(item.get("stockValue"))).append(",");
                    writer.append(String.valueOf(item.get("status"))).append("\n");
                }
            }
            
            writer.flush();
            writer.close();
            
            result.put("success", true);
            result.put("message", "Report exported to CSV successfully.");
            result.put("filename", filename);
            
        } catch (IOException e) {
            result.put("success", false);
            result.put("message", "Export error: " + e.getMessage());
            e.printStackTrace();
        }
        
        return result;
    }
    
    /**
     * Get low stock items report (quick report without saving to database)
     */
    public Map<String, Object> getLowStockReport() {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT i.itemID, i.itemName, c.categoryName, i.reorderLevel, " +
                        "COALESCE(SUM(s.quantity), 0) as currentStock, " +
                        "COALESCE(SUM(s.quantity * b.purchasePrice), 0) as stockValue " +
                        "FROM Item i " +
                        "JOIN Category c ON i.categoryID = c.categoryID " +
                        "LEFT JOIN Stock s ON i.itemID = s.itemID " +
                        "LEFT JOIN Batch b ON s.batchID = b.batchID " +
                        "WHERE i.isActive = true " +
                        "GROUP BY i.itemID, i.itemName, c.categoryName, i.reorderLevel " +
                        "HAVING COALESCE(SUM(s.quantity), 0) <= i.reorderLevel " +
                        "ORDER BY currentStock";
            
            List<Map<String, Object>> lowStockItems = new ArrayList<>();
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(sql)) {
                while (rs.next()) {
                    Map<String, Object> item = new HashMap<>();
                    item.put("itemID", rs.getInt("itemID"));
                    item.put("itemName", rs.getString("itemName"));
                    item.put("category", rs.getString("categoryName"));
                    item.put("reorderLevel", rs.getInt("reorderLevel"));
                    item.put("currentStock", rs.getInt("currentStock"));
                    item.put("stockValue", rs.getDouble("stockValue"));
                    lowStockItems.add(item);
                }
            }
            
            result.put("success", true);
            result.put("lowStockItems", lowStockItems);
            result.put("count", lowStockItems.size());
            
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
     * Get out of stock items report (quick report)
     */
    public Map<String, Object> getOutOfStockReport() {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT i.itemID, i.itemName, c.categoryName, i.reorderLevel " +
                        "FROM Item i " +
                        "JOIN Category c ON i.categoryID = c.categoryID " +
                        "LEFT JOIN Stock s ON i.itemID = s.itemID " +
                        "WHERE i.isActive = true " +
                        "GROUP BY i.itemID, i.itemName, c.categoryName, i.reorderLevel " +
                        "HAVING COALESCE(SUM(s.quantity), 0) = 0 " +
                        "ORDER BY i.itemName";
            
            List<Map<String, Object>> outOfStockItems = new ArrayList<>();
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(sql)) {
                while (rs.next()) {
                    Map<String, Object> item = new HashMap<>();
                    item.put("itemID", rs.getInt("itemID"));
                    item.put("itemName", rs.getString("itemName"));
                    item.put("category", rs.getString("categoryName"));
                    item.put("reorderLevel", rs.getInt("reorderLevel"));
                    outOfStockItems.add(item);
                }
            }
            
            result.put("success", true);
            result.put("outOfStockItems", outOfStockItems);
            result.put("count", outOfStockItems.size());
            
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
     * Get overdue invoices report (quick report)
     */
    public Map<String, Object> getOverdueInvoicesReport() {
        Map<String, Object> result = new HashMap<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT i.invoiceID, i.invoiceDate, i.dueDate, i.totalAmount, i.balance, " +
                        "c.customerName, c.phone, c.email, " +
                        "CURRENT_DATE - i.dueDate as daysOverdue " +
                        "FROM Invoice i " +
                        "JOIN Customer c ON i.customerID = c.customerID " +
                        "WHERE i.status IN ('Unpaid', 'PartiallyPaid') AND i.dueDate < CURRENT_DATE " +
                        "ORDER BY daysOverdue DESC";
            
            List<Map<String, Object>> overdueInvoices = new ArrayList<>();
            double totalOverdue = 0;
            
            try (Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(sql)) {
                while (rs.next()) {
                    Map<String, Object> invoice = new HashMap<>();
                    invoice.put("invoiceID", rs.getInt("invoiceID"));
                    invoice.put("invoiceDate", rs.getDate("invoiceDate"));
                    invoice.put("dueDate", rs.getDate("dueDate"));
                    invoice.put("totalAmount", rs.getDouble("totalAmount"));
                    invoice.put("balance", rs.getDouble("balance"));
                    invoice.put("customerName", rs.getString("customerName"));
                    invoice.put("phone", rs.getString("phone"));
                    invoice.put("email", rs.getString("email"));
                    invoice.put("daysOverdue", rs.getInt("daysOverdue"));
                    overdueInvoices.add(invoice);
                    
                    totalOverdue += rs.getDouble("balance");
                }
            }
            
            result.put("success", true);
            result.put("overdueInvoices", overdueInvoices);
            result.put("count", overdueInvoices.size());
            result.put("totalOverdueAmount", totalOverdue);
            
        } catch (SQLException e) {
            result.put("success", false);
            result.put("message", "Database error: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return result;
    }
}