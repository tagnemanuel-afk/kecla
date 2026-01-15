package Servlet;

import Dao.ItemDAO;
import Dao.LocationDAO;
import Dao.PurchaseOrderDAO;
import Dao.SupplierDAO;
import Dao.StockDAO;
import model.*;
import Utils.DatabaseConnection;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.sql.*;
import java.sql.Date;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.*;

@WebServlet(name = "PurchaseOrderServlet", urlPatterns = {
    "/purchase-orders",
    "/purchase-orders/create",
    "/purchase-orders/view",
    "/purchase-orders/edit",
    "/purchase-orders/update",
    "/purchase-orders/approve",
    "/purchase-orders/receive",
    "/purchase-orders/cancel",
    "/purchase-orders/add-item",
    "/purchase-orders/remove-item",
    "/purchase-orders/delete"
})
public class PurchaseOrderServlet extends HttpServlet {
    
    private PurchaseOrderDAO purchaseOrderDAO;
    private SupplierDAO supplierDAO;
    private StockDAO stockDAO;
    private SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    
    @Override
    public void init() throws ServletException {
        super.init();
        purchaseOrderDAO = new PurchaseOrderDAO();
        supplierDAO = new SupplierDAO();
        stockDAO = new StockDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = getAction(request);
        
        try {
            switch (action) {
                case "create":
                    showCreateForm(request, response);
                    break;
                case "view":
                    showPurchaseOrderDetails(request, response);
                    break;
                case "edit":
                    showEditForm(request, response);
                    break;
                case "receive":
                    showReceiveForm(request, response);
                    break;
                default:
                    listPurchaseOrders(request, response);
                    break;
            }
        } catch (Exception e) {
            handleError(request, response, e, "Error processing request");
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = getAction(request);
        
        try {
            switch (action) {
                case "create":
                    createPurchaseOrder(request, response);
                    break;
                case "update":
                    updatePurchaseOrder(request, response);
                    break;
                case "approve":
                    approvePurchaseOrder(request, response);
                    break;
                case "receive":
                    receivePurchaseOrder(request, response);
                    break;
                case "cancel":
                    cancelPurchaseOrder(request, response);
                    break;
                case "add-item":
                    addItemToOrder(request, response);
                    break;
                case "remove-item":
                    removeItemFromOrder(request, response);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid action");
                    break;
            }
        } catch (Exception e) {
            handleError(request, response, e, "Error processing request");
        }
    }
    
    private String getAction(HttpServletRequest request) {
        String path = request.getServletPath();
        
        if (path.contains("/create")) return "create";
        if (path.contains("/view")) return "view";
        if (path.contains("/edit")) return "edit";
        if (path.contains("/update")) return "update";
        if (path.contains("/approve")) return "approve";
        if (path.contains("/receive")) return "receive";
        if (path.contains("/cancel")) return "cancel";
        if (path.contains("/add-item")) return "add-item";
        if (path.contains("/remove-item")) return "remove-item";
        if (path.contains("/delete")) return "delete";
        
        return "list";
    }
    
    // ==================== GET HANDLERS ====================
    
    private void listPurchaseOrders(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String status = request.getParameter("status");
        String supplierId = request.getParameter("supplier");
        String startDateParam = request.getParameter("startDate");
        String endDateParam = request.getParameter("endDate");
        
        Map<String, Object> result;
        
        try {
            if (status != null && !status.isEmpty()) {
                result = purchaseOrderDAO.getPurchaseOrdersByStatus(status);
            } else if (supplierId != null && !supplierId.isEmpty()) {
                int supplierID = Integer.parseInt(supplierId);
                result = purchaseOrderDAO.getPurchaseOrdersBySupplier(supplierID);
            } else if (startDateParam != null && endDateParam != null) {
                Date startDate = (Date) dateFormat.parse(startDateParam);
                Date endDate = (Date) dateFormat.parse(endDateParam);
                result = purchaseOrderDAO.getPurchaseOrdersByDateRange(startDate, endDate);
            } else {
                result = purchaseOrderDAO.getAllPurchaseOrders();
            }
            
            if ((Boolean) result.get("success")) {
                Object orders = result.get("orders");
                request.setAttribute("purchaseOrders", orders);
                request.setAttribute("filterStatus", status);
                request.setAttribute("filterSupplier", supplierId);
                request.setAttribute("startDate", startDateParam);
                request.setAttribute("endDate", endDateParam);
            } else {
                request.setAttribute("error", result.get("message"));
            }
            
            // Get suppliers for filter dropdown
            Object suppliers =   supplierDAO.getAllSuppliers(true);
            request.setAttribute("suppliers", suppliers);
            
        } catch (ParseException e) {
            request.setAttribute("error", "Error loading purchase orders: " + e.getMessage());
        }
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/purchase/list.jsp");
        dispatcher.forward(request, response);
    }
    
    private void showCreateForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            // Get active suppliers
        	Map<String, Object> suppliers =  supplierDAO.getAllSuppliers(false);
            request.setAttribute("suppliers", suppliers);
            
            // Get active items for quick selection
            List<Item> activeItems = new ItemDAO().getAllActiveItems();
            request.setAttribute("items", activeItems);
            
        } catch (SQLException e) {
            request.setAttribute("error", "Error loading form data: " + e.getMessage());
        }
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/purchase/form.jsp");
        dispatcher.forward(request, response);
    }
    
    private void showPurchaseOrderDetails(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/purchase-orders?error=Invalid order ID");
            return;
        }
        
        try {
            int orderID = Integer.parseInt(idParam);
            Map<String, Object> result = purchaseOrderDAO.getPurchaseOrderDetails(orderID);
            
            if ((Boolean) result.get("success")) {
                request.setAttribute("orderData", result);
                
                // Get additional data for receive form if order is approved
                PurchaseOrder order = (PurchaseOrder) result.get("order");
                if ("Approved".equals(order.getStatus())) {
                    List<Location> locations = new LocationDAO().getAllActiveLocations();
                    request.setAttribute("locations", locations);
                }
                
                RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/purchase/view.jsp");
                dispatcher.forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/purchase-orders?error=" + result.get("message"));
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/purchase-orders?error=Invalid order ID format");
        } catch (SQLException e) {
            response.sendRedirect(request.getContextPath() + "/purchase-orders?error=Error loading order details");
        }
    }
    
    private void showEditForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/purchase-orders?error=Invalid order ID");
            return;
        }
        
        try {
            int orderID = Integer.parseInt(idParam);
            Map<String, Object> result = purchaseOrderDAO.getPurchaseOrderDetails(orderID);
            
            if ((Boolean) result.get("success")) {
                PurchaseOrder order = (PurchaseOrder) result.get("order");
                
                // Only allow editing of pending orders
                if (!"Pending".equals(order.getStatus())) {
                    response.sendRedirect(request.getContextPath() + "/purchase-orders/view?id=" + orderID + "&error=Only pending orders can be edited");
                    return;
                }
                
                // Get active suppliers
                List<Supplier> suppliers = (List<Supplier>) supplierDAO.getAllSuppliers(true);
                
                request.setAttribute("order", order);
                request.setAttribute("suppliers", suppliers);
                request.setAttribute("orderItems", result.get("items"));
                
                RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/purchase/edit.jsp");
                dispatcher.forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/purchase-orders?error=" + result.get("message"));
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/purchase-orders?error=Invalid order ID format");
        }
    }
    
    private void showReceiveForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/purchase-orders?error=Invalid order ID");
            return;
        }
        
        try {
            int orderID = Integer.parseInt(idParam);
            Map<String, Object> result = purchaseOrderDAO.getPurchaseOrderDetails(orderID);
            
            if ((Boolean) result.get("success")) {
                PurchaseOrder order = (PurchaseOrder) result.get("order");
                
                // Only show receive form for approved orders
                if (!"Approved".equals(order.getStatus())) {
                    response.sendRedirect(request.getContextPath() + "/purchase-orders/view?id=" + orderID + "&error=Only approved orders can be received");
                    return;
                }
                
                // Get active locations
                List<Location> locations = null;
				try {
					locations =new  LocationDAO().getAllActiveLocations();
				} catch (Exception e) {
					// TODO Auto-generated catch block
					e.printStackTrace();
				}
                
                request.setAttribute("orderData", result);
                request.setAttribute("locations", locations);
                
                RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/purchase/receive.jsp");
                dispatcher.forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/purchase-orders?error=" + result.get("message"));
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/purchase-orders?error=Invalid order ID format");
        }
    }
    
    // ==================== POST HANDLERS ====================
    private List<Map<String, Object>> parseOrderItemsFromJson(String orderItemsJson) {
        List<Map<String, Object>> orderItems = new ArrayList<>();
        
        if (orderItemsJson == null || orderItemsJson.trim().isEmpty()) {
            return orderItems;
        }
        
        try {
            // Parse JSON using Gson
            com.google.gson.Gson gson = new com.google.gson.Gson();
            com.google.gson.JsonArray jsonArray = gson.fromJson(orderItemsJson, com.google.gson.JsonArray.class);
            
            for (com.google.gson.JsonElement element : jsonArray) {
                com.google.gson.JsonObject jsonObject = element.getAsJsonObject();
                
                Map<String, Object> item = new HashMap<>();
                
                // Get values from JSON object
                if (jsonObject.has("itemID") && !jsonObject.get("itemID").isJsonNull()) {
                    item.put("itemID", jsonObject.get("itemID").getAsInt());
                }
                
                if (jsonObject.has("quantity") && !jsonObject.get("quantity").isJsonNull()) {
                    item.put("quantity", jsonObject.get("quantity").getAsInt());
                }
                
                if (jsonObject.has("unitPrice") && !jsonObject.get("unitPrice").isJsonNull()) {
                    item.put("unitPrice", jsonObject.get("unitPrice").getAsDouble());
                }
                
                // Only add if all required fields are present
                if (item.containsKey("itemID") && item.containsKey("quantity") && item.containsKey("unitPrice")) {
                    orderItems.add(item);
                }
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            // Return empty list on parse error
        }
        
        return orderItems;
    }
private void createPurchaseOrder(HttpServletRequest request, HttpServletResponse response) 
        throws ServletException, IOException {
    
    try {
        int supplierID = Integer.parseInt(request.getParameter("supplierID"));
        String expectedDeliveryDateStr = request.getParameter("expectedDeliveryDate");
        String createdBy = "An Admin";
        String notes = request.getParameter("notes");
        
        // Parse order items from JSON
        String orderItemsJson = request.getParameter("orderItemsJson");
        List<Map<String, Object>> orderItems = parseOrderItemsFromJson(orderItemsJson);
        
        if (orderItems.isEmpty()) {
            request.setAttribute("error", "Order must have at least one item.");
            request.setAttribute("formData", request.getParameterMap());
            showCreateForm(request, response);
            return;
        }
        
        Date expectedDeliveryDate = null;
        if (expectedDeliveryDateStr != null && !expectedDeliveryDateStr.isEmpty()) {
            try {
                expectedDeliveryDate = Date.valueOf(expectedDeliveryDateStr);
            } catch (IllegalArgumentException e) {
                // Handle invalid date format
                request.setAttribute("error", "Invalid date format. Use YYYY-MM-DD.");
                request.setAttribute("formData", request.getParameterMap());
                showCreateForm(request, response);
                return;
            }
        }
        
        Map<String, Object> result = purchaseOrderDAO.createPurchaseOrder(
            supplierID, expectedDeliveryDate, createdBy, notes, orderItems
        );
        
        if ((Boolean) result.get("success")) {
            int orderID = (Integer) result.get("orderID");
            response.sendRedirect(request.getContextPath() + 
                "/purchase-orders/view?id=" + orderID + "&success=created");
        } else {
            request.setAttribute("error", result.get("message"));
            request.setAttribute("formData", request.getParameterMap());
            showCreateForm(request, response);
        }
    } catch (NumberFormatException e) {
        request.setAttribute("error", "Invalid supplier ID format.");
        request.setAttribute("formData", request.getParameterMap());
        showCreateForm(request, response);
    } catch (Exception e) {
        request.setAttribute("error", "Error creating purchase order: " + e.getMessage());
        showCreateForm(request, response);
    }
}
    
    private void updatePurchaseOrder(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            int orderID = Integer.parseInt(request.getParameter("orderID"));
            String expectedDeliveryDateStr = request.getParameter("expectedDeliveryDate");
            String notes = request.getParameter("notes");
            
            Date expectedDeliveryDate = null;
            if (expectedDeliveryDateStr != null && !expectedDeliveryDateStr.isEmpty()) {
                expectedDeliveryDate = (Date) dateFormat.parse(expectedDeliveryDateStr);
            }
            
            Map<String, Object> result = purchaseOrderDAO.updatePurchaseOrder(
                orderID, expectedDeliveryDate, notes
            );
            
            if ((Boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + 
                    "/purchase-orders/view?id=" + orderID + "&success=updated");
            } else {
                response.sendRedirect(request.getContextPath() + 
                    "/purchase-orders/view?id=" + orderID + "&error=" + result.get("message"));
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + 
                "/purchase-orders?error=Error updating order: " + e.getMessage());
        }
    }
    
    private void approvePurchaseOrder(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            int orderID = Integer.parseInt(request.getParameter("id"));
            String approvedBy = (String) request.getSession().getAttribute("name");
            
            Map<String, Object> result = purchaseOrderDAO.approvePurchaseOrder(orderID, approvedBy);
            
            if ((Boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + 
                    "/purchase-orders/view?id=" + orderID + "&success=approved");
            } else {
                response.sendRedirect(request.getContextPath() + 
                    "/purchase-orders/view?id=" + orderID + "&error=" + result.get("message"));
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + 
                "/purchase-orders?error=Error approving order: " + e.getMessage());
        }
    }
    
    private void receivePurchaseOrder(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            int orderID = Integer.parseInt(request.getParameter("orderID"));
            int locationID = Integer.parseInt(request.getParameter("locationID"));
            String receivedBy = (String) request.getSession().getAttribute("name");
            
            // Parse batch information for each item
            Map<Integer, Map<String, Object>> itemBatchInfo = parseBatchInfo(request);
            
            Map<String, Object> result = purchaseOrderDAO.receivePurchaseOrder(
                orderID, locationID, receivedBy, itemBatchInfo
            );
            
            if ((Boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + 
                    "/purchase-orders/view?id=" + orderID + "&success=received");
            } else {
                response.sendRedirect(request.getContextPath() + 
                    "/purchase-orders/receive?id=" + orderID + "&error=" + result.get("message"));
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + 
                "/purchase-orders?error=Error receiving order: " + e.getMessage());
        }
    }
    
    private void cancelPurchaseOrder(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            int orderID = Integer.parseInt(request.getParameter("id"));
            String cancelledBy = (String) request.getSession().getAttribute("name");
            String reason = request.getParameter("reason");
            
            Map<String, Object> result = purchaseOrderDAO.cancelPurchaseOrder(
                orderID, cancelledBy, reason
            );
            
            if ((Boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + 
                    "/purchase-orders/view?id=" + orderID + "&success=cancelled");
            } else {
                response.sendRedirect(request.getContextPath() + 
                    "/purchase-orders/view?id=" + orderID + "&error=" + result.get("message"));
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + 
                "/purchase-orders?error=Error cancelling order: " + e.getMessage());
        }
    }
    
    private void addItemToOrder(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            int orderID = Integer.parseInt(request.getParameter("orderID"));
            int itemID = Integer.parseInt(request.getParameter("itemID"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            double unitPrice = Double.parseDouble(request.getParameter("unitPrice"));
            
            Map<String, Object> result = purchaseOrderDAO.addItemToOrder(
                orderID, itemID, quantity, unitPrice
            );
            
            if ((Boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + 
                    "/purchase-orders/view?id=" + orderID + "&success=item_added");
            } else {
                response.sendRedirect(request.getContextPath() + 
                    "/purchase-orders/view?id=" + orderID + "&error=" + result.get("message"));
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + 
                "/purchase-orders?error=Error adding item: " + e.getMessage());
        }
    }
    
    private void removeItemFromOrder(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            int orderItemID = Integer.parseInt(request.getParameter("orderItemID"));
            
            Map<String, Object> result = purchaseOrderDAO.removeItemFromOrder(orderItemID);
            
            if ((Boolean) result.get("success")) {
                int orderID = Integer.parseInt(request.getParameter("orderID"));
                response.sendRedirect(request.getContextPath() + 
                    "/purchase-orders/view?id=" + orderID + "&success=item_removed");
            } else {
                int orderID = Integer.parseInt(request.getParameter("orderID"));
                response.sendRedirect(request.getContextPath() + 
                    "/purchase-orders/view?id=" + orderID + "&error=" + result.get("message"));
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + 
                "/purchase-orders?error=Error removing item: " + e.getMessage());
        }
    }
    
    // ==================== HELPER METHODS ====================
    
    private List<Map<String, Object>> parseOrderItems(HttpServletRequest request) {
        List<Map<String, Object>> orderItems = new ArrayList<>();
        
        String[] itemIDs = request.getParameterValues("itemID");
        String[] quantities = request.getParameterValues("quantity");
        String[] unitPrices = request.getParameterValues("unitPrice");
        
        if (itemIDs != null && quantities != null && unitPrices != null) {
            for (int i = 0; i < itemIDs.length; i++) {
                if (itemIDs[i] != null && !itemIDs[i].isEmpty() &&
                    quantities[i] != null && !quantities[i].isEmpty() &&
                    unitPrices[i] != null && !unitPrices[i].isEmpty()) {
                    
                    try {
                        Map<String, Object> item = new HashMap<>();
                        item.put("itemID", Integer.parseInt(itemIDs[i]));
                        item.put("quantity", Integer.parseInt(quantities[i]));
                        item.put("unitPrice", Double.parseDouble(unitPrices[i]));
                        orderItems.add(item);
                    } catch (NumberFormatException e) {
                        // Skip invalid items
                    }
                }
            }
        }
        
        return orderItems;
    }
    
    private Map<Integer, Map<String, Object>> parseBatchInfo(HttpServletRequest request) 
            throws ParseException {
        
        Map<Integer, Map<String, Object>> batchInfo = new HashMap<>();
        
        String[] itemIDs = request.getParameterValues("itemID");
        
        if (itemIDs != null) {
            for (String itemIDStr : itemIDs) {
                int itemID = Integer.parseInt(itemIDStr);
                Map<String, Object> info = new HashMap<>();
                
                String batchNumber = request.getParameter("batchNumber_" + itemID);
                String mfgDateStr = request.getParameter("manufacturingDate_" + itemID);
                String expDateStr = request.getParameter("expirationDate_" + itemID);
                String storageConditions = request.getParameter("storageConditions_" + itemID);
                
                if (batchNumber != null && !batchNumber.trim().isEmpty()) {
                    info.put("batchNumber", batchNumber.trim());
                    
                    if (mfgDateStr != null && !mfgDateStr.isEmpty()) {
                        info.put("manufacturingDate", dateFormat.parse(mfgDateStr));
                    }
                    
                    if (expDateStr != null && !expDateStr.isEmpty()) {
                        info.put("expirationDate", dateFormat.parse(expDateStr));
                    }
                    
                    if (storageConditions != null && !storageConditions.trim().isEmpty()) {
                        info.put("storageConditions", storageConditions.trim());
                    }
                    
                    batchInfo.put(itemID, info);
                }
            }
        }
        
        return batchInfo;
    }
    
    private void handleError(HttpServletRequest request, HttpServletResponse response, 
                            Exception e, String message) throws ServletException, IOException {
        e.printStackTrace();
        request.setAttribute("error", message + ": " + e.getMessage());
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/error.jsp");
        dispatcher.forward(request, response);
    }
}