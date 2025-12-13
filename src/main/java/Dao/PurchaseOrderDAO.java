package Dao;

import model.*;
import Utils.DatabaseConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class PurchaseOrderDAO {
	  private SupplierDAO supplierDAO = new SupplierDAO();
	    private StockDAO stockDAO = new StockDAO();
	    
	    
	    /**
	     * Validate purchase order exists
	     */
	    public boolean validatePurchaseOrder(int orderID) {
	        Connection conn = null;
	        try {
	            conn = DatabaseConnection.getConnection();
	            PurchaseOrder order = PurchaseOrder.findById(conn, orderID);
	            return order != null;
	        } catch (SQLException e) {
	            e.printStackTrace();
	            return false;
	        } finally {
	            DatabaseConnection.closeConnection(conn);
	        }
	    }
	    
	    /**
	     * Validate order items list
	     */
	    public Map<String, Object> validateOrderItems(List<Map<String, Object>> orderItems) {
	        Map<String, Object> result = new HashMap<>();
	        
	        if (orderItems == null || orderItems.isEmpty()) {
	            result.put("valid", false);
	            result.put("message", "Order must have at least one item.");
	            return result;
	        }
	        
	        for (int i = 0; i < orderItems.size(); i++) {
	            Map<String, Object> item = orderItems.get(i);
	            
	            if (!item.containsKey("itemID") || !item.containsKey("quantity") || !item.containsKey("unitPrice")) {
	                result.put("valid", false);
	                result.put("message", "Item " + (i + 1) + " is missing required fields (itemID, quantity, unitPrice).");
	                return result;
	            }
	            
	            try {
	                int itemID = (int) item.get("itemID");
	                int quantity = (int) item.get("quantity");
	                double unitPrice = (double) item.get("unitPrice");
	                
	                if (!stockDAO.validateItem(itemID)) {
	                    result.put("valid", false);
	                    result.put("message", "Item " + (i + 1) + " with ID " + itemID + " is invalid or inactive.");
	                    return result;
	                }
	                
	                if (!stockDAO.validateQuantity(quantity)) {
	                    result.put("valid", false);
	                    result.put("message", "Item " + (i + 1) + " has invalid quantity. Must be greater than 0.");
	                    return result;
	                }
	                
	                if (!stockDAO.validatePrice(unitPrice)) {
	                    result.put("valid", false);
	                    result.put("message", "Item " + (i + 1) + " has invalid price. Must be greater than 0.");
	                    return result;
	                }
	            } catch (Exception e) {
	                result.put("valid", false);
	                result.put("message", "Item " + (i + 1) + " has invalid data format.");
	                return result;
	            }
	        }
	        
	        result.put("valid", true);
	        return result;
	    }
	    
	    /**
	     * Validate expected delivery date
	     */
	    public boolean validateDeliveryDate(Date deliveryDate) {
	        if (deliveryDate == null) {
	            return true; // Optional
	        }
	        // Delivery date should not be in the past
	        Date today = new Date(System.currentTimeMillis());
	        return !deliveryDate.before(today);
	    }
	    
	    /**
	     * Validate batch numbers for receiving
	     */
	    public Map<String, Object> validateBatchNumbers(int orderID, Map<Integer, Map<String, Object>> itemBatchInfo) {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            conn = DatabaseConnection.getConnection();
	            List<PurchaseOrderItem> orderItems = PurchaseOrderItem.findByOrder(conn, orderID);
	            
	            if (orderItems.isEmpty()) {
	                result.put("valid", false);
	                result.put("message", "No items found in purchase order.");
	                return result;
	            }
	            
	            // Check all order items have batch info
	            for (PurchaseOrderItem orderItem : orderItems) {
	                if (!itemBatchInfo.containsKey(orderItem.getItemID())) {
	                    result.put("valid", false);
	                    result.put("message", "Batch information missing for item ID: " + orderItem.getItemID());
	                    return result;
	                }
	                
	                Map<String, Object> batchInfo = itemBatchInfo.get(orderItem.getItemID());
	                
	                if (!batchInfo.containsKey("batchNumber") || 
	                    batchInfo.get("batchNumber") == null || 
	                    batchInfo.get("batchNumber").toString().trim().isEmpty()) {
	                    result.put("valid", false);
	                    result.put("message", "Batch number required for item ID: " + orderItem.getItemID());
	                    return result;
	                }
	                
	                // Validate manufacturing and expiration dates if provided
	                if (batchInfo.containsKey("manufacturingDate") && batchInfo.get("manufacturingDate") != null) {
	                    Date mfgDate = (Date) batchInfo.get("manufacturingDate");
	                    Date today = new Date(System.currentTimeMillis());
	                    
	                    if (mfgDate.after(today)) {
	                        result.put("valid", false);
	                        result.put("message", "Manufacturing date for item ID " + orderItem.getItemID() + " cannot be in the future.");
	                        return result;
	                    }
	                }
	                
	                if (batchInfo.containsKey("expirationDate") && batchInfo.get("expirationDate") != null) {
	                    Date expDate = (Date) batchInfo.get("expirationDate");
	                    Date mfgDate = batchInfo.containsKey("manufacturingDate") ? 
	                                  (Date) batchInfo.get("manufacturingDate") : 
	                                  new Date(System.currentTimeMillis());
	                    
	                    if (expDate.before(mfgDate)) {
	                        result.put("valid", false);
	                        result.put("message", "Expiration date for item ID " + orderItem.getItemID() + " cannot be before manufacturing date.");
	                        return result;
	                    }
	                }
	            }
	            
	            result.put("valid", true);
	            
	        } catch (SQLException e) {
	            result.put("valid", false);
	            result.put("message", "Database error: " + e.getMessage());
	            e.printStackTrace();
	        } finally {
	            DatabaseConnection.closeConnection(conn);
	        }
	        
	        return result;
	    }
	    
	    
	    /**
	     * Create new purchase order with items
	     */
	    public Map<String, Object> createPurchaseOrder(int supplierID, Date expectedDeliveryDate,
	                                                    String createdBy, String notes,
	                                                    List<Map<String, Object>> orderItems) {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            // Validation
	            if (!supplierDAO.validateSupplier(supplierID)) {
	                result.put("success", false);
	                result.put("message", "Invalid or inactive supplier.");
	                return result;
	            }
	            
	            if (createdBy == null || createdBy.trim().isEmpty()) {
	                result.put("success", false);
	                result.put("message", "Created by field is required.");
	                return result;
	            }
	            
	            if (!validateDeliveryDate(expectedDeliveryDate)) {
	                result.put("success", false);
	                result.put("message", "Expected delivery date cannot be in the past.");
	                return result;
	            }
	            
	            Map<String, Object> itemsValidation = validateOrderItems(orderItems);
	            if (!(boolean) itemsValidation.get("valid")) {
	                result.put("success", false);
	                result.put("message", itemsValidation.get("message"));
	                return result;
	            }
	            
	            conn = DatabaseConnection.getConnection();
	            conn.setAutoCommit(false);
	            
	            // Create purchase order
	            PurchaseOrder order = new PurchaseOrder(supplierID, createdBy.trim());
	            order.setExpectedDeliveryDate(expectedDeliveryDate);
	            order.setNotes(notes != null ? notes.trim() : null);
	            order.setStatus("Pending");
	            
	            if (!order.create(conn)) {
	                conn.rollback();
	                result.put("success", false);
	                result.put("message", "Failed to create purchase order.");
	                return result;
	            }
	            
	            // Add order items and calculate total
	            double totalAmount = 0;
	            List<Map<String, Object>> createdItems = new ArrayList<>();
	            
	            for (Map<String, Object> itemData : orderItems) {
	                int itemID = (int) itemData.get("itemID");
	                int quantity = (int) itemData.get("quantity");
	                double unitPrice = (double) itemData.get("unitPrice");
	                
	                PurchaseOrderItem orderItem = new PurchaseOrderItem(
	                    order.getOrderID(), itemID, quantity, unitPrice
	                );
	                
	                if (orderItem.create(conn)) {
	                    totalAmount += orderItem.getTotalPrice();
	                    
	                    Map<String, Object> itemInfo = new HashMap<>();
	                    itemInfo.put("orderItemID", orderItem.getOrderItemID());
	                    itemInfo.put("itemID", itemID);
	                    itemInfo.put("quantity", quantity);
	                    itemInfo.put("unitPrice", unitPrice);
	                    itemInfo.put("totalPrice", orderItem.getTotalPrice());
	                    createdItems.add(itemInfo);
	                } else {
	                    conn.rollback();
	                    result.put("success", false);
	                    result.put("message", "Failed to add item to purchase order.");
	                    return result;
	                }
	            }
	            
	            // Update order total
	            order.setTotalAmount(totalAmount);
	            if (!order.update(conn)) {
	                conn.rollback();
	                result.put("success", false);
	                result.put("message", "Failed to update order total.");
	                return result;
	            }
	            
	            conn.commit();
	            
	            result.put("success", true);
	            result.put("message", "Purchase order created successfully.");
	            result.put("orderID", order.getOrderID());
	            result.put("totalAmount", totalAmount);
	            result.put("itemCount", createdItems.size());
	            result.put("items", createdItems);
	            result.put("status", order.getStatus());
	            
	        } catch (SQLException e) {
	            if (conn != null) {
	                try {
	                    conn.rollback();
	                } catch (SQLException ex) {
	                    ex.printStackTrace();
	                }
	            }
	            result.put("success", false);
	            result.put("message", "Database error: " + e.getMessage());
	            e.printStackTrace();
	        } finally {
	            if (conn != null) {
	                try {
	                    conn.setAutoCommit(true);
	                } catch (SQLException e) {
	                    e.printStackTrace();
	                }
	            }
	            DatabaseConnection.closeConnection(conn);
	        }
	        
	        return result;
	    }
	    
	    // ==================== UPDATE OPERATIONS ====================
	    
	    /**
	     * Update purchase order details (only for pending orders)
	     */
	    public Map<String, Object> updatePurchaseOrder(int orderID, Date expectedDeliveryDate, String notes) {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            if (!validatePurchaseOrder(orderID)) {
	                result.put("success", false);
	                result.put("message", "Purchase order not found.");
	                return result;
	            }
	            
	            if (!validateDeliveryDate(expectedDeliveryDate)) {
	                result.put("success", false);
	                result.put("message", "Expected delivery date cannot be in the past.");
	                return result;
	            }
	            
	            conn = DatabaseConnection.getConnection();
	            PurchaseOrder order = PurchaseOrder.findById(conn, orderID);
	            
	            if (!"Pending".equals(order.getStatus())) {
	                result.put("success", false);
	                result.put("message", "Only pending orders can be updated.");
	                return result;
	            }
	            
	            order.setExpectedDeliveryDate(expectedDeliveryDate);
	            order.setNotes(notes != null ? notes.trim() : null);
	            
	            if (order.update(conn)) {
	                result.put("success", true);
	                result.put("message", "Purchase order updated successfully.");
	            } else {
	                result.put("success", false);
	                result.put("message", "Failed to update purchase order.");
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
	     * Add item to purchase order (only for pending orders)
	     */
	    public Map<String, Object> addItemToOrder(int orderID, int itemID, int quantity, double unitPrice) {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            if (!validatePurchaseOrder(orderID)) {
	                result.put("success", false);
	                result.put("message", "Purchase order not found.");
	                return result;
	            }
	            
	            if (!stockDAO.validateItem(itemID)) {
	                result.put("success", false);
	                result.put("message", "Invalid or inactive item.");
	                return result;
	            }
	            
	            if (!stockDAO.validateQuantity(quantity) || !stockDAO.validatePrice(unitPrice)) {
	                result.put("success", false);
	                result.put("message", "Invalid quantity or price.");
	                return result;
	            }
	            
	            conn = DatabaseConnection.getConnection();
	            conn.setAutoCommit(false);
	            
	            PurchaseOrder order = PurchaseOrder.findById(conn, orderID);
	            
	            if (!"Pending".equals(order.getStatus())) {
	                conn.rollback();
	                result.put("success", false);
	                result.put("message", "Can only add items to pending orders.");
	                return result;
	            }
	            
	            // Create order item
	            PurchaseOrderItem orderItem = new PurchaseOrderItem(orderID, itemID, quantity, unitPrice);
	            
	            if (orderItem.create(conn)) {
	                // Update order total
	                double newTotal = PurchaseOrderItem.calculateOrderTotal(conn, orderID);
	                order.setTotalAmount(newTotal);
	                order.update(conn);
	                
	                conn.commit();
	                
	                result.put("success", true);
	                result.put("message", "Item added to purchase order successfully.");
	                result.put("orderItemID", orderItem.getOrderItemID());
	                result.put("newTotal", newTotal);
	            } else {
	                conn.rollback();
	                result.put("success", false);
	                result.put("message", "Failed to add item to order.");
	            }
	            
	        } catch (SQLException e) {
	            if (conn != null) {
	                try {
	                    conn.rollback();
	                } catch (SQLException ex) {
	                    ex.printStackTrace();
	                }
	            }
	            result.put("success", false);
	            result.put("message", "Database error: " + e.getMessage());
	            e.printStackTrace();
	        } finally {
	            if (conn != null) {
	                try {
	                    conn.setAutoCommit(true);
	                } catch (SQLException e) {
	                    e.printStackTrace();
	                }
	            }
	            DatabaseConnection.closeConnection(conn);
	        }
	        
	        return result;
	    }
	    
	    /**
	     * Remove item from purchase order (only for pending orders)
	     */
	    public Map<String, Object> removeItemFromOrder(int orderItemID) {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            conn = DatabaseConnection.getConnection();
	            conn.setAutoCommit(false);
	            
	            PurchaseOrderItem orderItem = PurchaseOrderItem.findById(conn, orderItemID);
	            
	            if (orderItem == null) {
	                conn.rollback();
	                result.put("success", false);
	                result.put("message", "Order item not found.");
	                return result;
	            }
	            
	            int orderID = orderItem.getOrderID();
	            PurchaseOrder order = PurchaseOrder.findById(conn, orderID);
	            
	            if (!"Pending".equals(order.getStatus())) {
	                conn.rollback();
	                result.put("success", false);
	                result.put("message", "Can only remove items from pending orders.");
	                return result;
	            }
	            
	            // Check if this is the last item
	            List<PurchaseOrderItem> items = PurchaseOrderItem.findByOrder(conn, orderID);
	            if (items.size() <= 1) {
	                conn.rollback();
	                result.put("success", false);
	                result.put("message", "Cannot remove last item. Delete the order instead.");
	                return result;
	            }
	            
	            if (orderItem.delete(conn)) {
	                // Update order total
	                double newTotal = PurchaseOrderItem.calculateOrderTotal(conn, orderID);
	                order.setTotalAmount(newTotal);
	                order.update(conn);
	                
	                conn.commit();
	                
	                result.put("success", true);
	                result.put("message", "Item removed from purchase order successfully.");
	                result.put("newTotal", newTotal);
	            } else {
	                conn.rollback();
	                result.put("success", false);
	                result.put("message", "Failed to remove item from order.");
	            }
	            
	        } catch (SQLException e) {
	            if (conn != null) {
	                try {
	                    conn.rollback();
	                } catch (SQLException ex) {
	                    ex.printStackTrace();
	                }
	            }
	            result.put("success", false);
	            result.put("message", "Database error: " + e.getMessage());
	            e.printStackTrace();
	        } finally {
	            if (conn != null) {
	                try {
	                    conn.setAutoCommit(true);
	                } catch (SQLException e) {
	                    e.printStackTrace();
	                }
	            }
	            DatabaseConnection.closeConnection(conn);
	        }
	        
	        return result;
	    }
	    
	    // ==================== STATUS MANAGEMENT ====================
	    
	    /**
	     * Approve purchase order
	     */
	    public Map<String, Object> approvePurchaseOrder(int orderID, String approvedBy) {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            if (!validatePurchaseOrder(orderID)) {
	                result.put("success", false);
	                result.put("message", "Purchase order not found.");
	                return result;
	            }
	            
	            if (approvedBy == null || approvedBy.trim().isEmpty()) {
	                result.put("success", false);
	                result.put("message", "Approved by field is required.");
	                return result;
	            }
	            
	            conn = DatabaseConnection.getConnection();
	            PurchaseOrder order = PurchaseOrder.findById(conn, orderID);
	            
	            if (!"Pending".equals(order.getStatus())) {
	                result.put("success", false);
	                result.put("message", "Only pending orders can be approved. Current status: " + order.getStatus());
	                return result;
	            }
	            
	            if (order.approve(conn)) {
	                result.put("success", true);
	                result.put("message", "Purchase order approved successfully.");
	                result.put("status", "Approved");
	                result.put("approvedBy", approvedBy.trim());
	            } else {
	                result.put("success", false);
	                result.put("message", "Failed to approve purchase order.");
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
	     * Cancel purchase order
	     */
	    public Map<String, Object> cancelPurchaseOrder(int orderID, String cancelledBy, String reason) {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            if (!validatePurchaseOrder(orderID)) {
	                result.put("success", false);
	                result.put("message", "Purchase order not found.");
	                return result;
	            }
	            
	            if (cancelledBy == null || cancelledBy.trim().isEmpty()) {
	                result.put("success", false);
	                result.put("message", "Cancelled by field is required.");
	                return result;
	            }
	            
	            conn = DatabaseConnection.getConnection();
	            PurchaseOrder order = PurchaseOrder.findById(conn, orderID);
	            
	            if ("Received".equals(order.getStatus())) {
	                result.put("success", false);
	                result.put("message", "Cannot cancel a received order.");
	                return result;
	            }
	            
	            if ("Cancelled".equals(order.getStatus())) {
	                result.put("success", false);
	                result.put("message", "Order is already cancelled.");
	                return result;
	            }
	            
	            if (order.cancel(conn)) {
	                // Update notes with cancellation reason
	                String updatedNotes = order.getNotes() != null ? order.getNotes() : "";
	                updatedNotes += "\n[Cancelled by " + cancelledBy.trim() + "] " + 
	                              (reason != null ? reason.trim() : "No reason provided");
	                order.setNotes(updatedNotes);
	                order.update(conn);
	                
	                result.put("success", true);
	                result.put("message", "Purchase order cancelled successfully.");
	                result.put("status", "Cancelled");
	                result.put("cancelledBy", cancelledBy.trim());
	            } else {
	                result.put("success", false);
	                result.put("message", "Failed to cancel purchase order.");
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
	     * Receive purchase order and create stock entries
	     */
	    public Map<String, Object> receivePurchaseOrder(int orderID, int locationID, String receivedBy,
	                                                     Map<Integer, Map<String, Object>> itemBatchInfo) {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            // Validation
	            if (!validatePurchaseOrder(orderID)) {
	                result.put("success", false);
	                result.put("message", "Purchase order not found.");
	                return result;
	            }
	            
	            if (!stockDAO.validateLocation(locationID)) {
	                result.put("success", false);
	                result.put("message", "Invalid or inactive location.");
	                return result;
	            }
	            
	            if (receivedBy == null || receivedBy.trim().isEmpty()) {
	                result.put("success", false);
	                result.put("message", "Received by field is required.");
	                return result;
	            }
	            
	            Map<String, Object> batchValidation = validateBatchNumbers(orderID, itemBatchInfo);
	            if (!(boolean) batchValidation.get("valid")) {
	                result.put("success", false);
	                result.put("message", batchValidation.get("message"));
	                return result;
	            }
	            
	            conn = DatabaseConnection.getConnection();
	            conn.setAutoCommit(false);
	            
	            PurchaseOrder order = PurchaseOrder.findById(conn, orderID);
	            
	            if (!"Approved".equals(order.getStatus())) {
	                conn.rollback();
	                result.put("success", false);
	                result.put("message", "Only approved orders can be received. Current status: " + order.getStatus());
	                return result;
	            }
	            
	            // Get order items
	            List<PurchaseOrderItem> orderItems = PurchaseOrderItem.findByOrder(conn, orderID);
	            List<Map<String, Object>> stockEntries = new ArrayList<>();
	            
	            for (PurchaseOrderItem orderItem : orderItems) {
	                Map<String, Object> batchInfo = itemBatchInfo.get(orderItem.getItemID());
	                String batchNumber = batchInfo.get("batchNumber").toString().trim();
	                
	                // Get or create batch
	                Batch batch = Batch.findByBatchNumber(conn, batchNumber);
	                
	                if (batch == null) {
	                    // Create new batch
	                    Date mfgDate = batchInfo.containsKey("manufacturingDate") && batchInfo.get("manufacturingDate") != null ?
	                                  (Date) batchInfo.get("manufacturingDate") : 
	                                  new Date(System.currentTimeMillis());
	                    
	                    Date expDate;
	                    if (batchInfo.containsKey("expirationDate") && batchInfo.get("expirationDate") != null) {
	                        expDate = (Date) batchInfo.get("expirationDate");
	                    } else {
	                        // Default: 2 years from manufacturing date
	                        Calendar cal = Calendar.getInstance();
	                        cal.setTime(mfgDate);
	                        cal.add(Calendar.YEAR, 2);
	                        expDate = new Date(cal.getTimeInMillis());
	                    }
	                    
	                    String storageConditions = batchInfo.containsKey("storageConditions") ?
	                                              (String) batchInfo.get("storageConditions") : null;
	                    
	                    batch = new Batch(orderItem.getItemID(), batchNumber, mfgDate, expDate,
	                                     orderItem.getQuantity(), orderItem.getUnitPrice());
	                    batch.setStorageConditions(storageConditions);
	                    
	                    if (!batch.create(conn)) {
	                        conn.rollback();
	                        result.put("success", false);
	                        result.put("message", "Failed to create batch for item ID: " + orderItem.getItemID());
	                        return result;
	                    }
	                } else {
	                    // Update existing batch quantity
	                    batch.setQuantity(batch.getQuantity() + orderItem.getQuantity());
	                    batch.update(conn);
	                }
	                
	                // Create stock entry (this automatically updates Stock table)
	                StockEntry entry = new StockEntry(
	                    order.getSupplierID(),
	                    orderItem.getItemID(),
	                    batch.getBatchID(),
	                    locationID,
	                    orderItem.getQuantity(),
	                    orderItem.getUnitPrice(),
	                    receivedBy.trim()
	                );
	                entry.setNotes("Purchase Order #" + orderID);
	                
	                if (entry.create(conn)) {
	                    Map<String, Object> entryInfo = new HashMap<>();
	                    entryInfo.put("entryID", entry.getEntryID());
	                    entryInfo.put("itemID", orderItem.getItemID());
	                    entryInfo.put("batchID", batch.getBatchID());
	                    entryInfo.put("batchNumber", batchNumber);
	                    entryInfo.put("quantity", orderItem.getQuantity());
	                    entryInfo.put("unitPrice", orderItem.getUnitPrice());
	                    entryInfo.put("totalAmount", entry.getTotalAmount());
	                    stockEntries.add(entryInfo);
	                } else {
	                    conn.rollback();
	                    result.put("success", false);
	                    result.put("message", "Failed to create stock entry for item ID: " + orderItem.getItemID());
	                    return result;
	                }
	            }
	            
	            // Mark order as received
	            if (!order.markAsReceived(conn)) {
	                conn.rollback();
	                result.put("success", false);
	                result.put("message", "Failed to mark order as received.");
	                return result;
	            }
	            
	            conn.commit();
	            
	            result.put("success", true);
	            result.put("message", "Purchase order received successfully. Stock entries created.");
	            result.put("orderID", orderID);
	            result.put("status", "Received");
	            result.put("entriesCreated", stockEntries.size());
	            result.put("stockEntries", stockEntries);
	            result.put("receivedBy", receivedBy.trim());
	            result.put("receivedDate", new Timestamp(System.currentTimeMillis()));
	            
	        } catch (SQLException e) {
	            if (conn != null) {
	                try {
	                    conn.rollback();
	                } catch (SQLException ex) {
	                    ex.printStackTrace();
	                }
	            }
	            result.put("success", false);
	            result.put("message", "Database error: " + e.getMessage());
	            e.printStackTrace();
	        } finally {
	            if (conn != null) {
	                try {
	                    conn.setAutoCommit(true);
	                } catch (SQLException e) {
	                    e.printStackTrace();
	                }
	            }
	            DatabaseConnection.closeConnection(conn);
	        }
	        
	        return result;
	    }
	    
	    // ==================== QUERY OPERATIONS ====================
	    
	    /**
	     * Get purchase order details with items
	     */
	    public Map<String, Object> getPurchaseOrderDetails(int orderID) {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            conn = DatabaseConnection.getConnection();
	            PurchaseOrder order = PurchaseOrder.findById(conn, orderID);
	            
	            if (order == null) {
	                result.put("success", false);
	                result.put("message", "Purchase order not found.");
	                return result;
	            }
	            
	            List<PurchaseOrderItem> items = PurchaseOrderItem.findByOrder(conn, orderID);
	            Supplier supplier = Supplier.findById(conn, order.getSupplierID());
	            
	            // Get item details for each order item
	            List<Map<String, Object>> itemDetails = new ArrayList<>();
	            for (PurchaseOrderItem poi : items) {
	                Item item = Item.findById(conn, poi.getItemID());
	                Map<String, Object> detail = new HashMap<>();
	                detail.put("orderItemID", poi.getOrderItemID());
	                detail.put("itemID", poi.getItemID());
	                detail.put("itemName", item != null ? item.getItemName() : "Unknown");
	                detail.put("quantity", poi.getQuantity());
	                detail.put("unitPrice", poi.getUnitPrice());
	                detail.put("totalPrice", poi.getTotalPrice());
	                itemDetails.add(detail);
	            }
	            
	            result.put("success", true);
	            result.put("order", order);
	            result.put("supplier", supplier);
	            result.put("items", items);
	            result.put("itemDetails", itemDetails);
	            result.put("itemCount", items.size());
	            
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
	     * Get all purchase orders
	     */
	    public Map<String, Object> getAllPurchaseOrders() {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            conn = DatabaseConnection.getConnection();
	            List<PurchaseOrder> orders = PurchaseOrder.findAll(conn);
	            
	            result.put("success", true);
	            result.put("orders", orders);
	            result.put("count", orders.size());
	            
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
	     * Get purchase orders by status
	     */
	    public Map<String, Object> getPurchaseOrdersByStatus(String status) {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            if (status == null || status.trim().isEmpty()) {
	                result.put("success", false);
	                result.put("message", "Status is required.");
	                return result;
	            }
	            
	            conn = DatabaseConnection.getConnection();
	            List<PurchaseOrder> orders = PurchaseOrder.findByStatus(conn, status.trim());
	            
	            result.put("success", true);
	            result.put("orders", orders);
	            result.put("count", orders.size());
	            result.put("status", status.trim());
	            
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
	     * Get purchase orders by supplier
	     */
	    public Map<String, Object> getPurchaseOrdersBySupplier(int supplierID) {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            if (!supplierDAO.validateSupplier(supplierID)) {
	                result.put("success", false);
	                result.put("message", "Invalid or inactive supplier.");
	                return result;
	            }
	            
	            conn = DatabaseConnection.getConnection();
	            List<PurchaseOrder> orders = PurchaseOrder.findBySupplier(conn, supplierID);
	            Supplier supplier = Supplier.findById(conn, supplierID);
	            
	            result.put("success", true);
	            result.put("orders", orders);
	            result.put("count", orders.size());
	            result.put("supplier", supplier);
	            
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
	     * Get purchase orders by date range
	     */
	    public Map<String, Object> getPurchaseOrdersByDateRange(Date startDate, Date endDate) {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            if (startDate == null || endDate == null) {
	                result.put("success", false);
	                result.put("message", "Start date and end date are required.");
	                return result;
	            }
	            
	            if (startDate.after(endDate)) {
	                result.put("success", false);
	                result.put("message", "Start date cannot be after end date.");
	                return result;
	            }
	            
	            conn = DatabaseConnection.getConnection();
	            List<PurchaseOrder> orders = PurchaseOrder.findByDateRange(conn, startDate, endDate);
	            
	            result.put("success", true);
	            result.put("orders", orders);
	            result.put("count", orders.size());
	            result.put("startDate", startDate);
	            result.put("endDate", endDate);
	            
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
	     * Get pending purchase orders (awaiting approval)
	     */
	    public Map<String, Object> getPendingOrders() {
	        return getPurchaseOrdersByStatus("Pending");
	    }
	    
	    /**
	     * Get approved purchase orders (ready to receive)
	     */
	    public Map<String, Object> getApprovedOrders() {
	        return getPurchaseOrdersByStatus("Approved");
	    }
	    
	    // ==================== ANALYTICS ====================
	    
	    /**
	     * Get purchase summary by date range
	     */
	    public Map<String, Object> getPurchaseSummary(Date startDate, Date endDate) {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            if (startDate == null || endDate == null) {
	                result.put("success", false);
	                result.put("message", "Start date and end date are required.");
	                return result;
	            }
	            
	            conn = DatabaseConnection.getConnection();
	            
	            String sql = "SELECT " +
	                        "COUNT(*) as totalOrders, " +
	                        "SUM(totalAmount) as totalPurchaseAmount, " +
	                        "AVG(totalAmount) as averageOrderValue, " +
	                        "SUM(CASE WHEN status='Pending' THEN 1 ELSE 0 END) as pendingOrders, " +
	                        "SUM(CASE WHEN status='Approved' THEN 1 ELSE 0 END) as approvedOrders, " +
	                        "SUM(CASE WHEN status='Received' THEN 1 ELSE 0 END) as receivedOrders, " +
	                        "SUM(CASE WHEN status='Cancelled' THEN 1 ELSE 0 END) as cancelledOrders " +
	                        "FROM PurchaseOrder " +
	                        "WHERE orderDate BETWEEN ? AND ?";
	            
	            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	                pstmt.setDate(1, startDate);
	                pstmt.setDate(2, endDate);
	                
	                try (ResultSet rs = pstmt.executeQuery()) {
	                    if (rs.next()) {
	                        result.put("success", true);
	                        result.put("totalOrders", rs.getInt("totalOrders"));
	                        result.put("totalPurchaseAmount", rs.getDouble("totalPurchaseAmount"));
	                        result.put("averageOrderValue", rs.getDouble("averageOrderValue"));
	                        result.put("pendingOrders", rs.getInt("pendingOrders"));
	                        result.put("approvedOrders", rs.getInt("approvedOrders"));
	                        result.put("receivedOrders", rs.getInt("receivedOrders"));
	                        result.put("cancelledOrders", rs.getInt("cancelledOrders"));
	                        result.put("startDate", startDate);
	                        result.put("endDate", endDate);
	                    }
	                }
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
	     * Get most purchased items
	     */
	    public Map<String, Object> getMostPurchasedItems(int limit, Date startDate, Date endDate) {
	        Map<String, Object> result = new HashMap<>();
	        Connection conn = null;
	        
	        try {
	            if (limit <= 0) {
	                result.put("success", false);
	                result.put("message", "Limit must be greater than 0.");
	                return result;
	            }
	            
	            conn = DatabaseConnection.getConnection();
	            
	            String sql = "SELECT i.itemID, i.itemName, c.categoryName, " +
	                        "SUM(poi.quantity) as totalQuantity, " +
	                        "SUM(poi.totalPrice) as totalAmount, " +
	                        "COUNT(DISTINCT po.orderID) as orderCount " +
	                        "FROM Item i " +
	                        "JOIN Category c ON i.categoryID = c.categoryID " +
	                        "JOIN PurchaseOrderItem poi ON i.itemID = poi.itemID " +
	                        "JOIN PurchaseOrder po ON poi.orderID = po.orderID " +
	                        "WHERE po.orderDate BETWEEN ? AND ? " +
	                        "AND po.status IN ('Approved', 'Received') " +
	                        "GROUP BY i.itemID, i.itemName, c.categoryName " +
	                        "ORDER BY totalQuantity DESC " +
	                        "LIMIT ?";
	            
	            List<Map<String, Object>> items = new ArrayList<>();
	            
	            try (PreparedStatement pstmt = conn.prepareStatement(sql)) {
	                pstmt.setDate(1, startDate);
	                pstmt.setDate(2, endDate);
	                pstmt.setInt(3, limit);
	                
	                try (ResultSet rs = pstmt.executeQuery()) {
	                    while (rs.next()) {
	                        Map<String, Object> item = new HashMap<>();
	                        item.put("itemID", rs.getInt("itemID"));
	                        item.put("itemName", rs.getString("itemName"));
	                        item.put("categoryName", rs.getString("categoryName"));
	                        item.put("totalQuantity", rs.getInt("totalQuantity"));
	                        item.put("totalAmount", rs.getDouble("totalAmount"));
	                        item.put("orderCount", rs.getInt("orderCount"));
	                        items.add(item);
	                    }
	                }
	            }
	            
	            result.put("success", true);
	            result.put("items", items);
	            result.put("count", items.size());
	            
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

