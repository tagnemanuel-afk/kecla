package Servlet;

import Dao.SalesDAO;
import Dao.CustomerDAO;
import Dao.StockDAO;
import model.*;
import Utils.*;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.sql.*;
import java.sql.Date;
import java.util.*;
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import com.google.gson.JsonArray;
import com.google.gson.JsonObject;
import com.google.gson.JsonElement;

@WebServlet("/sales/*")
@MultipartConfig
public class SalesServlet extends HttpServlet {
    private SalesDAO salesDAO;
    private CustomerDAO customerDAO;
    private StockDAO stockDAO;
    private Gson gson;
    
    @Override
    public void init() {
        salesDAO = new SalesDAO();
        customerDAO = new CustomerDAO();
        stockDAO = new StockDAO();
        gson = new GsonBuilder().setDateFormat("yyyy-MM-dd").create();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getPathInfo();
        if (action == null) action = "";
        
        try {
            switch (action) {
                case "/api/customers":
                    searchCustomersAPI(request, response);
                    break;
                case "/api/items":
                    searchItemsAPI(request, response);
                    break;
                case "/api/batches":
                    getItemBatchesAPI(request, response);
                    break;
                case "/order/view":
                    viewSalesOrder(request, response);
                    break;
                case "/receipt":
                    generateReceipt(request, response);
                    break;
                case "/list":
                    listSalesOrders(request, response);
                    break;
                case "/invoice":
                    generateInvoice(request, response);
                    break;
                default:
                    // Always render pos.jsp
                    renderPOSPage(request, response);
                    break;
            }
        } catch (Exception ex) {
            handleError(response, ex);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = request.getPathInfo();
        if (action == null) action = "";
        
        try {
            switch (action) {
                case "/order":
                    createSalesOrderAPI(request, response);
                    break;
                case "/order/fulfill":
                    fulfillOrder(request, response);
                    break;
                case "/payment":
                    processPayment(request, response);
                    break;
                case "/order/status":
                    updateOrderStatus(request, response);
                    break;
                default:
                    response.sendRedirect(request.getContextPath() + "/sales");
                    break;
            }
        } catch (Exception ex) {
            handleError(response, ex);
        }
    }
    
    // ==================== API ENDPOINTS ====================
    
    private void searchCustomersAPI(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String searchTerm = request.getParameter("q");
        List<Customer> customers;
        
        if (searchTerm != null && !searchTerm.trim().isEmpty()) {
            customers = customerDAO.searchCustomersByName(searchTerm);
        } else {
            customers = customerDAO.getAllActiveCustomers();
            if (customers.size() > 10) {
                customers = customers.subList(0, 10);
            }
        }
        
        // Convert to simple map for JSON
        List<Map<String, Object>> customerList = new ArrayList<>();
        for (Customer customer : customers) {
            Map<String, Object> customerMap = new HashMap<>();
            customerMap.put("customerID", customer.getCustomerID());
            customerMap.put("customerName", customer.getCustomerName());
            customerMap.put("customerType", customer.getCustomerType());
            customerMap.put("phone", customer.getPhone());
            customerMap.put("email", customer.getEmail());
            customerMap.put("address", customer.getAddress());
            customerMap.put("creditLimit", customer.getCreditLimit());
            customerMap.put("paymentTerms", customer.getPaymentTerms());
            customerMap.put("active", customer.isActive());
            customerMap.put("createdDate", customer.getCreatedDate());
            
            // Get outstanding balance
            Connection conn = null;
            try {
                conn = DatabaseConnection.getConnection();
                double outstanding = customer.getOutstandingBalance(conn);
                double availableCredit = customer.getCreditLimit() - outstanding;
                customerMap.put("outstandingBalance", outstanding);
                customerMap.put("availableCredit", availableCredit);
            } finally {
                DatabaseConnection.closeConnection(conn);
            }
            
            customerList.add(customerMap);
        }
        
        sendJsonResponse(response, customerList);
    }
    
    private void searchItemsAPI(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String searchTerm = request.getParameter("q");
        List<Map<String, Object>> items = searchItemsWithStock(searchTerm);
        
        sendJsonResponse(response, items);
    }
    
    private void getItemBatchesAPI(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String itemIdStr = request.getParameter("itemID");
        if (itemIdStr == null || itemIdStr.isEmpty()) {
            sendErrorResponse(response, "Item ID is required", 400);
            return;
        }
        
        int itemId = Integer.parseInt(itemIdStr);
        List<Map<String, Object>> batches = getItemBatches(itemId);
        
        sendJsonResponse(response, batches);
    }
    
    private void createSalesOrderAPI(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        Map<String, Object> result = new HashMap<>();
        
        try {
            // Parse customer ID or resolve/create by customerName
            String customerIdStr = request.getParameter("customerID");
            String customerNameParam = request.getParameter("customerName");
            int customerId = 0;
            if (customerIdStr != null && !customerIdStr.trim().isEmpty() && !"0".equals(customerIdStr.trim())) {
                customerId = Integer.parseInt(customerIdStr.trim());
            } else if (customerNameParam != null && !customerNameParam.trim().isEmpty()) {
                String cleanName = customerNameParam.trim();
                List<Customer> found = customerDAO.searchCustomersByName(cleanName);
                for (Customer c : found) {
                    if (c.getCustomerName() != null && c.getCustomerName().equalsIgnoreCase(cleanName)) {
                        customerId = c.getCustomerID();
                        break;
                    }
                }
                if (customerId == 0) {
                    Map<String, Object> created = customerDAO.createCustomer(
                        cleanName, cleanName, "client@keclasarl.cm", "600000000",
                        "Yaoundé, Jouvence", "Individual", 0.0, "Comptant"
                    );
                    if (Boolean.TRUE.equals(created.get("success")) && created.get("customerID") != null) {
                        customerId = ((Number) created.get("customerID")).intValue();
                    }
                }
            }
            if (customerId <= 0) {
                result.put("success", false);
                result.put("message", "Veuillez sélectionner ou saisir le nom du client.");
                sendJsonResponse(response, result);
                return;
            }
            
            // Parse delivery date
            Date deliveryDate = null;
            String deliveryDateStr = request.getParameter("deliveryDate");
            if (deliveryDateStr != null && !deliveryDateStr.isEmpty()) {
                deliveryDate = java.sql.Date.valueOf(deliveryDateStr);
            }
            
            // Parse tax rate and discount
            double taxRate = 0.0;
            String taxRateStr = request.getParameter("taxRate");
            if (taxRateStr != null && !taxRateStr.isEmpty()) {
                taxRate = Double.parseDouble(taxRateStr) / 100.0; // Convert percentage to decimal
            }
            
            double discountAmount = 0.0;
            String discountStr = request.getParameter("discountAmount");
            if (discountStr != null && !discountStr.isEmpty()) {
                discountAmount = Double.parseDouble(discountStr);
            }
            
            String notes = request.getParameter("notes");
            String createdBy = (String) request.getSession().getAttribute("name");
            if (createdBy == null) createdBy = (String) request.getSession().getAttribute("username");
            if (createdBy == null) createdBy = "KeclaSARL";
            
            // Parse order items from JSON
            String orderItemsJson = request.getParameter("orderItems");
            if (orderItemsJson == null || orderItemsJson.isEmpty()) {
                result.put("success", false);
                result.put("message", "No items in cart");
                sendJsonResponse(response, result);
                return;
            }
            
            // Parse JSON and convert to proper types
            JsonArray jsonArray = gson.fromJson(orderItemsJson, JsonArray.class);
            List<Map<String, Object>> orderItems = new ArrayList<>();
            
            for (JsonElement element : jsonArray) {
                JsonObject obj = element.getAsJsonObject();
                Map<String, Object> itemMap = new HashMap<>();
                
                // Handle different number types properly
                itemMap.put("itemID", obj.get("itemID").getAsInt());
                itemMap.put("batchID", obj.get("batchID").getAsInt());
                itemMap.put("quantity", obj.get("quantity").getAsInt());
                
                // Handle unit price (might be Double or Integer in JSON)
                JsonElement priceElement = obj.get("unitPrice");
                if (priceElement.isJsonPrimitive()) {
                    if (priceElement.getAsJsonPrimitive().isNumber()) {
                        itemMap.put("unitPrice", priceElement.getAsDouble());
                    } else {
                        itemMap.put("unitPrice", 0.0);
                    }
                } else {
                    itemMap.put("unitPrice", 0.0);
                }
                
                // Handle discount (optional, default to 0)
                JsonElement discountElement = obj.get("discount");
                if (discountElement != null && !discountElement.isJsonNull()) {
                    if (discountElement.isJsonPrimitive() && discountElement.getAsJsonPrimitive().isNumber()) {
                        itemMap.put("discount", discountElement.getAsDouble());
                    } else {
                        itemMap.put("discount", 0.0);
                    }
                } else {
                    itemMap.put("discount", 0.0);
                }
                
                orderItems.add(itemMap);
            }
            
            if (orderItems.isEmpty()) {
                result.put("success", false);
                result.put("message", "No valid items in cart");
                sendJsonResponse(response, result);
                return;
            }
            
            // Validate stock availability
            for (Map<String, Object> item : orderItems) {
                int itemId = (int) item.get("itemID");
                int batchId = (int) item.get("batchID");
                int quantity = (int) item.get("quantity");
                
                // Get available stock for this item+batch
                Connection conn = DatabaseConnection.getConnection();
                try {
                    String sql = "SELECT COALESCE(SUM(quantity), 0) as available " +
                                "FROM Stock WHERE itemID = ? AND batchID = ?";
                    PreparedStatement pstmt = conn.prepareStatement(sql);
                    pstmt.setInt(1, itemId);
                    pstmt.setInt(2, batchId);
                    ResultSet rs = pstmt.executeQuery();
                    
                    if (rs.next()) {
                        int available = rs.getInt("available");
                        if (quantity > available) {
                            // Get item name for error message
                            String itemName = getItemName(itemId);
                            result.put("success", false);
                            result.put("message", "Insufficient stock for " + itemName + 
                                      ". Available: " + available + ", Requested: " + quantity);
                            sendJsonResponse(response, result);
                            return;
                        }
                    }
                } finally {
                    DatabaseConnection.closeConnection(conn);
                }
            }
            
            // Check customer credit limit (will be checked again in createSalesOrder)
            Map<String, Object> creditCheck = customerDAO.validateCustomerCredit(customerId, 0);
            if (!(boolean) creditCheck.get("valid")) {
                result.put("success", false);
                result.put("message", "Customer credit issue: " + creditCheck.get("message"));
                sendJsonResponse(response, result);
                return;
            }
            
            // Create sales order
            Map<String, Object> orderResult = salesDAO.createSalesOrder(
                customerId, deliveryDate, taxRate, discountAmount, createdBy, notes, orderItems
            );
            
            if ((boolean) orderResult.get("success")) {
                int orderId = (int) orderResult.get("salesOrderID");
                
                // Auto-approve if requested
                String autoApprove = request.getParameter("autoApprove");
                if ("true".equals(autoApprove)) {
                    salesDAO.updateSalesOrderStatus(orderId, "APPROVE");
                }
                
                result.put("success", true);
                result.put("message", "Sales order created successfully!");
                result.put("orderID", orderId);
                result.put("totalAmount", orderResult.get("totalAmount"));
                
                // Clear session cart if exists
                request.getSession().removeAttribute("saleCart");
                
            } else {
                result.put("success", false);
                result.put("message", orderResult.get("message"));
            }
            
        } catch (NumberFormatException e) {
            result.put("success", false);
            result.put("message", "Invalid input format: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "Error creating order: " + e.getMessage());
            e.printStackTrace();
        }
        
        sendJsonResponse(response, result);
    }
    
    // ==================== PAGE RENDERING ====================
    
    private void renderPOSPage(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Clear any existing cart from session for fresh start
        HttpSession session = request.getSession();
        session.removeAttribute("saleCart");
        
        // Forward to the single POS page
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/sales/pos.jsp");
        dispatcher.forward(request, response);
    }
    
    private void viewSalesOrder(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String orderIdStr = request.getParameter("id");
        if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
            // Redirect to list if no ID provided
            response.sendRedirect(request.getContextPath() + "/sales/list");
            return;
        }
        
        try {
            int orderId = Integer.parseInt(orderIdStr);
            Map<String, Object> orderDetails = salesDAO.getSalesOrderDetails(orderId);
            
            if (orderDetails == null || !(boolean) orderDetails.get("success")) {
                request.setAttribute("error", "Order not found");
                response.sendRedirect(request.getContextPath() + "/sales/list");
                return;
            }
            
            // Get invoice if exists
            Connection conn = null;
            Invoice invoice = null;
            try {
                conn = DatabaseConnection.getConnection();
                invoice = Invoice.findBySalesOrder(conn, orderId);
            } finally {
                DatabaseConnection.closeConnection(conn);
            }
            
            request.setAttribute("orderDetails", orderDetails);
            request.setAttribute("invoice", invoice);
            request.setAttribute("stockDAO", stockDAO);
            
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/sales/order_details.jsp");
            dispatcher.forward(request, response);
            
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid order ID format");
            response.sendRedirect(request.getContextPath() + "/sales/list");
        }
    }
    
    private void listSalesOrders(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        try {
            String status = request.getParameter("status");
            String customerId = request.getParameter("customerId");
            String startDate = request.getParameter("startDate");
            String endDate = request.getParameter("endDate");
            
            List<SalesOrder> orders = new ArrayList<>();
            
            // Get customers for filter dropdown
            List<Customer> customers = customerDAO.getAllActiveCustomers();
            request.setAttribute("customers", customers);
            
            Connection conn = null;
            try {
                conn = DatabaseConnection.getConnection();
                
                // Build SQL query based on filters
                StringBuilder sql = new StringBuilder(
                    "SELECT so.*, c.customerName, c.customerType " +
                    "FROM SalesOrder so " +
                    "JOIN Customer c ON so.customerID = c.customerID " +
                    "WHERE 1=1 "
                );
                
                List<Object> params = new ArrayList<>();
                
                if (status != null && !status.trim().isEmpty()) {
                    sql.append("AND so.status = ? ");
                    params.add(status);
                }
                
                if (customerId != null && !customerId.trim().isEmpty()) {
                    sql.append("AND so.customerID = ? ");
                    params.add(Integer.parseInt(customerId));
                }
                
                if (startDate != null && !startDate.trim().isEmpty() && 
                    endDate != null && !endDate.trim().isEmpty()) {
                    sql.append("AND so.orderDate BETWEEN ? AND ? ");
                    params.add(java.sql.Date.valueOf(startDate));
                    params.add(java.sql.Date.valueOf(endDate));
                }
                
                sql.append("ORDER BY so.orderDate DESC");
                
                PreparedStatement pstmt = conn.prepareStatement(sql.toString());
                
                // Set parameters
                for (int i = 0; i < params.size(); i++) {
                    pstmt.setObject(i + 1, params.get(i));
                }
                
                ResultSet rs = pstmt.executeQuery();
                
                while (rs.next()) {
                    SalesOrder order = new SalesOrder();
                    order.setSalesOrderID(rs.getInt("salesOrderID"));
                    order.setCustomerID(rs.getInt("customerID"));
                    order.setOrderDate(rs.getTimestamp("orderDate"));
                    order.setDeliveryDate(rs.getDate("deliveryDate"));
                    order.setSubtotal(rs.getDouble("subtotal"));
                    order.setTax(rs.getDouble("tax"));
                    order.setDiscount(rs.getDouble("discount"));
                    order.setTotalAmount(rs.getDouble("totalAmount"));
                    order.setStatus(rs.getString("status"));
                    order.setCreatedBy(rs.getString("createdBy"));
                    order.setNotes(rs.getString("notes"));
                    
                    orders.add(order);
                }
                
            } finally {
                DatabaseConnection.closeConnection(conn);
            }
            
            // Map customer IDs to names for the order list
            Map<Integer, String> customerNames = new HashMap<>();
            if (customers != null) {
                for (Customer customer : customers) {
                    customerNames.put(customer.getCustomerID(), customer.getCustomerName());
                }
            }
            request.setAttribute("customerNames", customerNames);
            
            // Get item counts for each order
            Map<Integer, Integer> itemCounts = new HashMap<>();
            try {
                conn = DatabaseConnection.getConnection();
                for (SalesOrder order : orders) {
                    String countSql = "SELECT COUNT(*) as itemCount FROM SalesOrderItem WHERE salesOrderID = ?";
                    PreparedStatement pstmt = conn.prepareStatement(countSql);
                    pstmt.setInt(1, order.getSalesOrderID());
                    ResultSet rs = pstmt.executeQuery();
                    if (rs.next()) {
                        itemCounts.put(order.getSalesOrderID(), rs.getInt("itemCount"));
                    }
                }
            } finally {
                DatabaseConnection.closeConnection(conn);
            }
            
            request.setAttribute("orders", orders);
            request.setAttribute("itemCounts", itemCounts);
            
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/sales/order_list.jsp");
            dispatcher.forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error loading orders: " + e.getMessage());
            
            // Still show the page with empty orders
            request.setAttribute("orders", new ArrayList<SalesOrder>());
            request.setAttribute("customers", new ArrayList<Customer>());
            
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/sales/order_list.jsp");
            dispatcher.forward(request, response);
        }
    }
    
    private void generateInvoice(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String orderIdStr = request.getParameter("orderId");
        if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/sales/list");
            return;
        }
        
        try {
            int orderId = Integer.parseInt(orderIdStr);
            Map<String, Object> invoiceResult = salesDAO.generateInvoice(orderId, 30);
            
            HttpSession session = request.getSession();
            if ((boolean) invoiceResult.get("success")) {
                session.setAttribute("success", "Invoice generated successfully!");
            } else {
                session.setAttribute("error", invoiceResult.get("message"));
            }
            
            response.sendRedirect(request.getContextPath() + "/sales/order/view?id=" + orderId);
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/sales/list");
        }
    }
    
    private void generateReceipt(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String orderIdStr = request.getParameter("orderId");
        if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/sales/list");
            return;
        }
        
        try {
            int orderId = Integer.parseInt(orderIdStr);
            Map<String, Object> orderDetails = salesDAO.getSalesOrderDetails(orderId);
            
            if (orderDetails == null || !(boolean) orderDetails.get("success")) {
                response.sendRedirect(request.getContextPath() + "/sales/list");
                return;
            }
            
            request.setAttribute("orderDetails", orderDetails);
            
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/sales/receipt.jsp");
            dispatcher.forward(request, response);
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/sales/list");
        }
    }
    
    private void fulfillOrder(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String orderIdStr = request.getParameter("orderId");
        String locationIdStr = request.getParameter("locationId");
        
        if (orderIdStr == null || orderIdStr.trim().isEmpty() || 
            locationIdStr == null || locationIdStr.trim().isEmpty()) {
            sendErrorResponse(response, "Missing required parameters", 400);
            return;
        }
        
        try {
            int orderId = Integer.parseInt(orderIdStr);
            int locationId = Integer.parseInt(locationIdStr);
            
            String dispatchedBy = request.getParameter("dispatchedBy");
            String destination = request.getParameter("destination");
            
            if (dispatchedBy == null || dispatchedBy.isEmpty()) {
                dispatchedBy = (String) request.getSession().getAttribute("username");
                if (dispatchedBy == null) dispatchedBy = "System";
            }
            
            Map<String, Object> result = salesDAO.fulfillSalesOrder(orderId, locationId, dispatchedBy, destination);
            
            Map<String, Object> responseData = new HashMap<>();
            responseData.put("success", result.get("success"));
            responseData.put("message", result.get("message"));
            
            sendJsonResponse(response, responseData);
            
        } catch (NumberFormatException e) {
            sendErrorResponse(response, "Invalid parameter format", 400);
        }
    }
    
    private void processPayment(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String invoiceIdStr = request.getParameter("invoiceId");
        String amountStr = request.getParameter("amount");
        String paymentMethod = request.getParameter("paymentMethod");
        
        if (invoiceIdStr == null || invoiceIdStr.trim().isEmpty() || 
            amountStr == null || amountStr.trim().isEmpty() ||
            paymentMethod == null || paymentMethod.trim().isEmpty()) {
            sendErrorResponse(response, "Missing required parameters", 400);
            return;
        }
        
        try {
            int invoiceId = Integer.parseInt(invoiceIdStr);
            double amount = Double.parseDouble(amountStr);
            
            String processedBy = (String) request.getSession().getAttribute("username");
            String notes = request.getParameter("notes");
            
            if (processedBy == null) processedBy = "System";
            
            Map<String, Object> result = salesDAO.processPayment(invoiceId, amount, paymentMethod, processedBy, notes);
            
            Map<String, Object> responseData = new HashMap<>();
            responseData.put("success", result.get("success"));
            responseData.put("message", result.get("message"));
            
            sendJsonResponse(response, responseData);
            
        } catch (NumberFormatException e) {
            sendErrorResponse(response, "Invalid parameter format", 400);
        }
    }
    
    private void updateOrderStatus(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String orderIdStr = request.getParameter("orderId");
        String action = request.getParameter("action");
        
        if (orderIdStr == null || orderIdStr.trim().isEmpty() || 
            action == null || action.trim().isEmpty()) {
            sendErrorResponse(response, "Missing required parameters", 400);
            return;
        }
        
        try {
            int orderId = Integer.parseInt(orderIdStr);
            
            Map<String, Object> result = salesDAO.updateSalesOrderStatus(orderId, action);
            
            Map<String, Object> responseData = new HashMap<>();
            responseData.put("success", result.get("success"));
            responseData.put("message", result.get("message"));
            
            sendJsonResponse(response, responseData);
            
        } catch (NumberFormatException e) {
            sendErrorResponse(response, "Invalid parameter format", 400);
        }
    }
    
    // ==================== HELPER METHODS ====================
    
    private List<Map<String, Object>> searchItemsWithStock(String searchTerm) throws SQLException {
        List<Map<String, Object>> items = new ArrayList<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            String sql = "SELECT DISTINCT ON (i.itemID) i.itemID, i.itemName, i.barcode, " +
                        "i.unitPrice, i.unit, c.categoryName, " +
                        "(SELECT COALESCE(SUM(s.quantity), 0) " +
                        " FROM Stock s " +
                        " WHERE s.itemID = i.itemID) as totalStock " +
                        "FROM Item i " +
                        "JOIN Category c ON i.categoryID = c.categoryID " +
                        "WHERE i.isActive = true ";
            
            if (searchTerm != null && !searchTerm.trim().isEmpty()) {
                sql += "AND (i.itemName LIKE ? OR i.barcode LIKE ?) ";
            }
            
            sql += "ORDER BY i.itemID, i.itemName " +
                  "LIMIT 20";
            
            PreparedStatement pstmt = conn.prepareStatement(sql);
            if (searchTerm != null && !searchTerm.trim().isEmpty()) {
                pstmt.setString(1, "%" + searchTerm + "%");
                pstmt.setString(2, "%" + searchTerm + "%");
            }
            
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                Map<String, Object> item = new HashMap<>();
                item.put("itemID", rs.getInt("itemID"));
                item.put("itemName", rs.getString("itemName"));
                item.put("barcode", rs.getString("barcode"));
                item.put("unitPrice", rs.getDouble("unitPrice"));
                item.put("unit", rs.getString("unit"));
                item.put("categoryName", rs.getString("categoryName"));
                item.put("totalStock", rs.getInt("totalStock"));
                items.add(item);
            }
            
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return items;
    }
    
    private List<Map<String, Object>> getItemBatches(int itemId) throws SQLException {
        List<Map<String, Object>> batches = new ArrayList<>();
        Connection conn = null;
        
        try {
            conn = DatabaseConnection.getConnection();
            
            // Get batches with available stock across all locations
            String sql = "SELECT b.batchID, b.batchNumber, b.expirationDate, " +
                        "COALESCE(SUM(s.quantity), 0) as availableQuantity " +
                        "FROM Batch b " +
                        "LEFT JOIN Stock s ON b.batchID = s.batchID " +
                        "WHERE b.itemID = ? AND b.expirationDate > CURRENT_DATE " +
                        "GROUP BY b.batchID, b.batchNumber, b.expirationDate " +
                        "HAVING COALESCE(SUM(s.quantity), 0) > 0 " +
                        "ORDER BY b.expirationDate ASC";
            
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, itemId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                Map<String, Object> batch = new HashMap<>();
                batch.put("batchID", rs.getInt("batchID"));
                batch.put("batchNumber", rs.getString("batchNumber"));
                batch.put("expiryDate", rs.getDate("expirationDate"));
                batch.put("quantity", rs.getInt("availableQuantity"));
                batches.add(batch);
            }
            
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        
        return batches;
    }
    
    private String getItemName(int itemId) throws SQLException {
        Connection conn = null;
        try {
            conn = DatabaseConnection.getConnection();
            String sql = "SELECT itemName FROM Item WHERE itemID = ?";
            PreparedStatement pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, itemId);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return rs.getString("itemName");
            }
        } finally {
            DatabaseConnection.closeConnection(conn);
        }
        return "Unknown Item";
    }
    
    private void sendJsonResponse(HttpServletResponse response, Object data) throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        response.getWriter().write(gson.toJson(data));
    }
    
    private void sendErrorResponse(HttpServletResponse response, String message, int statusCode) throws IOException {
        response.setStatus(statusCode);
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        Map<String, Object> error = new HashMap<>();
        error.put("error", message);
        error.put("status", statusCode);
        
        response.getWriter().write(gson.toJson(error));
    }
    
    private void handleError(HttpServletResponse response, Exception ex) throws IOException {
        ex.printStackTrace();
        sendErrorResponse(response, "Internal server error: " + ex.getMessage(), 500);
    }
}