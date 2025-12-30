package Servlet;

import Dao.SalesDAO;
import Dao.BatchDAO;
import Dao.ItemDAO;
import Dao.StockDAO;
import model.*;
import java.io.IOException;
import java.sql.Date;
import java.text.SimpleDateFormat;
import java.util.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import com.google.gson.Gson;

/**
 * Consolidated Sales Servlet - Supermarket-style POS System
 * Handles all sales operations with modern, intuitive interface
 * 
 * Features:
 * - Real-time customer search with autocomplete
 * - Real-time item search with stock availability
 * - Shopping cart functionality
 * - Multiple items per transaction
 * - Credit limit validation
 * - Invoice generation
 * - Payment processing
 */
@WebServlet("/sales/*")
public class SalesServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private SalesDAO salesDAO;
    private ItemDAO itemDAO;
    private StockDAO stockDAO;
    private Gson gson;
    private BatchDAO batchDao;
    
    @Override
    public void init() throws ServletException {
        super.init();
        salesDAO = new SalesDAO();
        itemDAO = new ItemDAO();
        stockDAO = new StockDAO();
        gson = new Gson();
        batchDao= new BatchDAO();
    }
    
    // ==================== AUTHENTICATION ====================
    
    private boolean checkAuth(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminID") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }
        return true;
    }
    
    private String getLoggedInUser(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        return session != null && session.getAttribute("username") != null ? 
               (String) session.getAttribute("username") : "System";
    }
    
    // ==================== MAIN ROUTING ====================
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        if (!checkAuth(request, response)) return;
        
        String pathInfo = request.getPathInfo();
        
        if (pathInfo == null || pathInfo.equals("/")) {
            showPOS(request, response);
        } else if (pathInfo.startsWith("/customers")) {
            routeCustomers(request, response, pathInfo);
        } else if (pathInfo.startsWith("/orders")) {
            routeOrders(request, response, pathInfo);
        } else if (pathInfo.startsWith("/invoices")) {
            routeInvoices(request, response, pathInfo);
        } else if (pathInfo.startsWith("/api/")) {
            routeAPI(request, response, pathInfo);
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        if (!checkAuth(request, response)) return;
        
        String pathInfo = request.getPathInfo();
        String action = request.getParameter("action");
        
        if (pathInfo == null || pathInfo.equals("/") || pathInfo.equals("/order")) {
            createOrder(request, response);
        } else if (pathInfo.startsWith("/customers")) {
            handleCustomerActions(request, response, action);
        } else if (pathInfo.startsWith("/orders")) {
            handleOrderActions(request, response, action);
        } else if (pathInfo.startsWith("/invoices")) {
            handleInvoiceActions(request, response, action);
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
    
    // ==================== POS INTERFACE ====================
    
    private void showPOS(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            List<Customer> customers = salesDAO.getActiveCustomers();
            request.setAttribute("customers", customers);
            
            // Get customer types for filter
            Set<String> customerTypes = new HashSet<>();
            for (Customer c : customers) {
                if (c.getCustomerType() != null) {
                    customerTypes.add(c.getCustomerType());
                }
            }
            request.setAttribute("customerTypes", customerTypes);
            
            request.getRequestDispatcher("/WEB-INF/views/sales/pos.jsp")
                   .forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error loading POS: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/views/sales/pos.jsp")
                   .forward(request, response);
        }
    }
    
    private void createOrder(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int customerID = Integer.parseInt(request.getParameter("customerID"));
            String deliveryDateStr = request.getParameter("deliveryDate");
            Date deliveryDate = deliveryDateStr != null && !deliveryDateStr.isEmpty() ? 
                               Date.valueOf(deliveryDateStr) : null;
            
            double taxRate = Double.parseDouble(request.getParameter("taxRate"));
            double discountAmount = Double.parseDouble(request.getParameter("discountAmount"));
            String notes = request.getParameter("notes");
            String createdBy = getLoggedInUser(request);
            
            // Parse order items from JSON
            String itemsJson = request.getParameter("orderItems");
            List<Map<String, Object>> orderItems = parseOrderItems(itemsJson);
            
            // Create sales order
            Map<String, Object> result = salesDAO.createSalesOrder(
                customerID, deliveryDate, taxRate, discountAmount, 
                createdBy, notes, orderItems
            );
            
            if ((boolean) result.get("success")) {
                int salesOrderID = (int) result.get("salesOrderID");
                
                // Auto-approve if requested
                if ("true".equals(request.getParameter("autoApprove"))) {
                    salesDAO.updateSalesOrderStatus(salesOrderID, "APPROVE");
                }
                
                // Auto-generate invoice if requested
                if ("true".equals(request.getParameter("generateInvoice"))) {
                    int dueDays = Integer.parseInt(request.getParameter("dueDays"));
                    salesDAO.updateSalesOrderStatus(salesOrderID, "COMPLETE");
                    salesDAO.generateInvoice(salesOrderID, dueDays);
                }
                
                response.sendRedirect(request.getContextPath() + 
                    "/sales/orders/view?id=" + salesOrderID + "&success=created");
            } else {
                request.setAttribute("error", result.get("message"));
                request.setAttribute("customers", salesDAO.getActiveCustomers());
                request.getRequestDispatcher("/WEB-INF/views/sales/pos.jsp")
                       .forward(request, response);
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Failed to create order: " + e.getMessage());
            try {
                request.setAttribute("customers", salesDAO.getActiveCustomers());
            } catch (Exception ex) {}
            request.getRequestDispatcher("/WEB-INF/views/sales/pos.jsp")
                   .forward(request, response);
        }
    }
    
    private List<Map<String, Object>> parseOrderItems(String json) {
        List<Map<String, Object>> items = new ArrayList<>();
        List<Map> rawItems = gson.fromJson(json, List.class);
        
        for (Map rawItem : rawItems) {
            Map<String, Object> item = new HashMap<>();
            item.put("itemID", ((Double) rawItem.get("itemID")).intValue());
            item.put("batchID", ((Double) rawItem.get("batchID")).intValue());
            item.put("quantity", ((Double) rawItem.get("quantity")).intValue());
            item.put("unitPrice", (Double) rawItem.get("unitPrice"));
            item.put("discount", rawItem.containsKey("discount") ? 
                    (Double) rawItem.get("discount") : 0.0);
            items.add(item);
        }
        
        return items;
    }
    
    // ==================== CUSTOMER MANAGEMENT ====================
    
    private void routeCustomers(HttpServletRequest request, HttpServletResponse response,
                               String pathInfo) throws ServletException, IOException {
        if (pathInfo.equals("/customers") || pathInfo.equals("/customers/")) {
            listCustomers(request, response);
        } else if (pathInfo.equals("/customers/add")) {
            request.getRequestDispatcher("/WEB-INF/views/sales/customers/add.jsp")
                   .forward(request, response);
        } else if (pathInfo.equals("/customers/edit")) {
            showEditCustomer(request, response);
        } else if (pathInfo.equals("/customers/view")) {
            viewCustomer(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
    
    private void handleCustomerActions(HttpServletRequest request, HttpServletResponse response,
                                      String action) throws ServletException, IOException {
        if ("create".equals(action)) {
            createCustomer(request, response);
        } else if ("update".equals(action)) {
            updateCustomer(request, response);
        } else if ("delete".equals(action)) {
            deleteCustomer(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
    
    private void listCustomers(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String search = request.getParameter("search");
            String type = request.getParameter("type");
            String filter = request.getParameter("filter");
            
            List<Customer> customers;
            
            if (search != null && !search.trim().isEmpty()) {
                customers = salesDAO.searchCustomers(search);
            } else if (type != null && !type.trim().isEmpty()) {
                customers = salesDAO.getCustomersByType(type);
            } else if ("inactive".equals(filter)) {
                List<Customer> all = salesDAO.getAllCustomers();
                customers = new ArrayList<>();
                for (Customer c : all) {
                    if (!c.isActive()) customers.add(c);
                }
            } else {
                customers = salesDAO.getActiveCustomers();
            }
            
            request.setAttribute("customers", customers);
            request.setAttribute("search", search);
            request.setAttribute("type", type);
            request.setAttribute("filter", filter);
            
            request.getRequestDispatcher("/WEB-INF/views/sales/customers/list.jsp")
                   .forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error loading customers: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/views/sales/customers/list.jsp")
                   .forward(request, response);
        }
    }
    
    private void showEditCustomer(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int customerID = Integer.parseInt(request.getParameter("id"));
            Map<String, Object> result = salesDAO.getCustomerDetails(customerID);
            
            if ((boolean) result.get("success")) {
                request.setAttribute("customer", result.get("customer"));
                request.getRequestDispatcher("/WEB-INF/views/sales/customers/edit.jsp")
                       .forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + 
                    "/sales/customers?error=" + result.get("message"));
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + 
                "/sales/customers?error=Invalid customer ID");
        }
    }
    
    private void viewCustomer(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int customerID = Integer.parseInt(request.getParameter("id"));
            Map<String, Object> result = salesDAO.getCustomerDetails(customerID);
            
            if ((boolean) result.get("success")) {
                request.setAttribute("details", result);
                
                List<SalesOrder> orders = salesDAO.getSalesOrdersByCustomer(customerID);
                request.setAttribute("orders", orders);
                
                List<Invoice> invoices = salesDAO.getInvoicesByCustomer(customerID);
                request.setAttribute("invoices", invoices);
                
                request.getRequestDispatcher("/WEB-INF/views/sales/customers/view.jsp")
                       .forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + 
                    "/sales/customers?error=" + result.get("message"));
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + 
                "/sales/customers?error=Invalid customer ID");
        }
    }
    
    private void createCustomer(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            Map<String, Object> result = salesDAO.createCustomer(
                request.getParameter("customerName"),
                request.getParameter("contactPerson"),
                request.getParameter("email"),
                request.getParameter("phone"),
                request.getParameter("address"),
                request.getParameter("customerType"),
                Double.parseDouble(request.getParameter("creditLimit")),
                request.getParameter("paymentTerms")
            );
            
            if ((boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + 
                    "/sales/customers?success=Customer created successfully");
            } else {
                request.setAttribute("error", result.get("message"));
                request.getRequestDispatcher("/WEB-INF/views/sales/customers/add.jsp")
                       .forward(request, response);
            }
        } catch (Exception e) {
            request.setAttribute("error", "Error: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/views/sales/customers/add.jsp")
                   .forward(request, response);
        }
    }
    
    private void updateCustomer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            int customerID = Integer.parseInt(request.getParameter("customerID"));
            Map<String, Object> result = salesDAO.updateCustomer(
                customerID,
                request.getParameter("customerName"),
                request.getParameter("contactPerson"),
                request.getParameter("email"),
                request.getParameter("phone"),
                request.getParameter("address"),
                request.getParameter("customerType"),
                Double.parseDouble(request.getParameter("creditLimit")),
                request.getParameter("paymentTerms")
            );
            
            if ((boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + 
                    "/sales/customers/view?id=" + customerID + "&success=updated");
            } else {
                response.sendRedirect(request.getContextPath() + 
                    "/sales/customers/edit?id=" + customerID + "&error=" + result.get("message"));
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + 
                "/sales/customers?error=Update failed");
        }
    }
    
    private void deleteCustomer(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            int customerID = Integer.parseInt(request.getParameter("customerID"));
            Map<String, Object> result = salesDAO.deactivateCustomer(customerID);
            
            if ((boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + 
                    "/sales/customers?success=Customer deactivated");
            } else {
                response.sendRedirect(request.getContextPath() + 
                    "/sales/customers?error=" + result.get("message"));
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + 
                "/sales/customers?error=Delete failed");
        }
    }
    
    // ==================== ORDER MANAGEMENT ====================
    
    private void routeOrders(HttpServletRequest request, HttpServletResponse response,
                            String pathInfo) throws ServletException, IOException {
        if (pathInfo.equals("/orders") || pathInfo.equals("/orders/")) {
            listOrders(request, response);
        } else if (pathInfo.equals("/orders/view")) {
            viewOrder(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
    
    private void handleOrderActions(HttpServletRequest request, HttpServletResponse response,
                                   String action) throws IOException {
        try {
            int orderID = Integer.parseInt(request.getParameter("salesOrderID"));
            Map<String, Object> result;
            
            if ("approve".equals(action)) {
                result = salesDAO.updateSalesOrderStatus(orderID, "APPROVE");
            } else if ("cancel".equals(action)) {
                result = salesDAO.updateSalesOrderStatus(orderID, "CANCEL");
            } else if ("complete".equals(action)) {
                result = salesDAO.updateSalesOrderStatus(orderID, "COMPLETE");
            } else if ("fulfill".equals(action)) {
                int locationID = Integer.parseInt(request.getParameter("locationID"));
                String destination = request.getParameter("destination");
                result = salesDAO.fulfillSalesOrder(orderID, locationID, 
                    getLoggedInUser(request), destination);
            } else {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
                return;
            }
            
            String status = (boolean) result.get("success") ? "success" : "error";
            response.sendRedirect(request.getContextPath() + 
                "/sales/orders/view?id=" + orderID + "&" + status + "=" + 
                result.get("message"));
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + 
                "/sales/orders?error=Action failed");
        }
    }
    
    private void listOrders(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String status = request.getParameter("status");
            String customerIDStr = request.getParameter("customerID");
            
            List<SalesOrder> orders;
            
            if (status != null && !status.trim().isEmpty()) {
                orders = salesDAO.getSalesOrdersByStatus(status);
            } else if (customerIDStr != null && !customerIDStr.trim().isEmpty()) {
                orders = salesDAO.getSalesOrdersByCustomer(Integer.parseInt(customerIDStr));
            } else {
                orders = salesDAO.getAllSalesOrders();
            }
            
            request.setAttribute("orders", orders);
            request.setAttribute("filterStatus", status);
            
            request.getRequestDispatcher("/WEB-INF/views/sales/orders/list.jsp")
                   .forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error loading orders: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/views/sales/orders/list.jsp")
                   .forward(request, response);
        }
    }
    
    private void viewOrder(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int orderID = Integer.parseInt(request.getParameter("id"));
            Map<String, Object> result = salesDAO.getSalesOrderDetails(orderID);
            
            if ((boolean) result.get("success")) {
                request.setAttribute("details", result);
                request.getRequestDispatcher("/WEB-INF/views/sales/orders/view.jsp")
                       .forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + 
                    "/sales/orders?error=" + result.get("message"));
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + 
                "/sales/orders?error=Invalid order ID");
        }
    }
    
    // ==================== INVOICE MANAGEMENT ====================
    
    private void routeInvoices(HttpServletRequest request, HttpServletResponse response,
                              String pathInfo) throws ServletException, IOException {
        if (pathInfo.equals("/invoices") || pathInfo.equals("/invoices/")) {
            listInvoices(request, response);
        } else if (pathInfo.equals("/invoices/view")) {
            viewInvoice(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
    
    private void handleInvoiceActions(HttpServletRequest request, HttpServletResponse response,
                                     String action) throws IOException {
        try {
            if ("generate".equals(action)) {
                int orderID = Integer.parseInt(request.getParameter("salesOrderID"));
                int dueDays = Integer.parseInt(request.getParameter("dueDays"));
                Map<String, Object> result = salesDAO.generateInvoice(orderID, dueDays);
                
                if ((boolean) result.get("success")) {
                    int invoiceID = (int) result.get("invoiceID");
                    response.sendRedirect(request.getContextPath() + 
                        "/sales/invoices/view?id=" + invoiceID + "&success=generated");
                } else {
                    response.sendRedirect(request.getContextPath() + 
                        "/sales/orders/view?id=" + orderID + "&error=" + result.get("message"));
                }
            } else if ("payment".equals(action)) {
                int invoiceID = Integer.parseInt(request.getParameter("invoiceID"));
                double amount = Double.parseDouble(request.getParameter("amount"));
                Map<String, Object> result = salesDAO.processPayment(
                    invoiceID, amount, request.getParameter("paymentMethod"),
                    getLoggedInUser(request), request.getParameter("notes")
                );
                
                String status = (boolean) result.get("success") ? "success" : "error";
                response.sendRedirect(request.getContextPath() + 
                    "/sales/invoices/view?id=" + invoiceID + "&" + status + "=" + 
                    result.get("message"));
            } else if ("fullPayment".equals(action)) {
                int invoiceID = Integer.parseInt(request.getParameter("invoiceID"));
                Map<String, Object> result = salesDAO.processFullPayment(
                    invoiceID, request.getParameter("paymentMethod"),
                    getLoggedInUser(request), request.getParameter("notes")
                );
                
                String status = (boolean) result.get("success") ? "success" : "error";
                response.sendRedirect(request.getContextPath() + 
                    "/sales/invoices/view?id=" + invoiceID + "&" + status + "=" + 
                    result.get("message"));
            } else {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + 
                "/sales/invoices?error=Action failed");
        }
    }
    
    private void listInvoices(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String status = request.getParameter("status");
            String filter = request.getParameter("filter");
            
            List<Invoice> invoices;
            
            if ("overdue".equals(filter)) {
                invoices = salesDAO.getOverdueInvoices();
            } else if (status != null && !status.trim().isEmpty()) {
                invoices = salesDAO.getInvoicesByStatus(status);
            } else {
                invoices = salesDAO.getAllInvoices();
            }
            
            request.setAttribute("invoices", invoices);
            request.setAttribute("filterStatus", status);
            request.setAttribute("filter", filter);
            
            request.getRequestDispatcher("/WEB-INF/views/sales/invoices/list.jsp")
                   .forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Error loading invoices: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/views/sales/invoices/list.jsp")
                   .forward(request, response);
        }
    }
    
    private void viewInvoice(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int invoiceID = Integer.parseInt(request.getParameter("id"));
            Map<String, Object> result = salesDAO.getInvoiceDetails(invoiceID);
            
            if ((boolean) result.get("success")) {
                request.setAttribute("details", result);
                
                List<Payment> payments = salesDAO.getPaymentHistory(invoiceID);
                request.setAttribute("payments", payments);
                
                request.getRequestDispatcher("/WEB-INF/views/sales/invoices/view.jsp")
                       .forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + 
                    "/sales/invoices?error=" + result.get("message"));
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + 
                "/sales/invoices?error=Invalid invoice ID");
        }
    }
    
    // ==================== JSON API ENDPOINTS ====================
    
    private void routeAPI(HttpServletRequest request, HttpServletResponse response,
                         String pathInfo) throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        try {
            if (pathInfo.equals("/api/customers")) {
                apiSearchCustomers(request, response);
            } else if (pathInfo.equals("/api/items")) {
                apiSearchItems(request, response);
            } else if (pathInfo.equals("/api/batches")) {
                apiGetBatches(request, response);
            } else if (pathInfo.equals("/api/credit-check")) {
                apiCheckCredit(request, response);
            } else {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            response.getWriter().write("{\"error\":\"" + e.getMessage() + "\"}");
        }
    }
    
    private void apiSearchCustomers(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        String query = request.getParameter("q");
        List<Customer> customers;
        
        if (query != null && !query.trim().isEmpty()) {
            customers = salesDAO.searchCustomers(query);
        } else {
            customers = salesDAO.getActiveCustomers();
        }
        
        if (customers.size() > 20) {
            customers = customers.subList(0, 20);
        }
        
        response.getWriter().write(gson.toJson(customers));
    }
    
    private void apiSearchItems(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        String query = request.getParameter("q");
        List<Item> items = itemDAO.searchItems(query);
        
        if (items.size() > 20) {
            items = items.subList(0, 20);
        }
        
        response.getWriter().write(gson.toJson(items));
    }
    
    private void apiGetBatches(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        int itemID = Integer.parseInt(request.getParameter("itemID"));
        List<Map<String, Object>> batches = (List<Map<String, Object>>) batchDao.getBatchesByItem(itemID);
        response.getWriter().write(gson.toJson(batches));
    }
    
    private void apiCheckCredit(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        int customerID = Integer.parseInt(request.getParameter("customerID"));
        double amount = Double.parseDouble(request.getParameter("amount"));
        Map<String, Object> result = salesDAO.validateCustomerCredit(customerID, amount);
        response.getWriter().write(gson.toJson(result));
    }
}