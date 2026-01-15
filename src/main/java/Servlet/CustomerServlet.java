package Servlet;

import Dao.CustomerDAO;
import model.Customer;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.sql.SQLException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet(name = "CustomerServlet", urlPatterns = {
    "/customers",
    "/customers/manage",
    "/customers/view",
    "/customers/create",
    "/customers/update",
    "/customers/delete",
    "/customers/reactivate",
    "/customers/credit-limit",
    "/customers/search",
    "/customers/analytics",
    "/customers/outstanding",
    "/customers/over-limit"
})
public class CustomerServlet extends HttpServlet {
    
    private CustomerDAO customerDAO;
    private SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    
    @Override
    public void init() throws ServletException {
        super.init();
        customerDAO = new CustomerDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = extractAction(request);
        
        try {
            switch (action) {
                case "manage":
                    showManagePage(request, response);
                    break;
                case "view":
                    showCustomerDetails(request, response);
                    break;
                case "create":
                    showCreateForm(request, response);
                    break;
                case "edit":
                    showEditForm(request, response);
                    break;
                case "search":
                    handleSearch(request, response);
                    break;
                case "analytics":
                    showAnalytics(request, response);
                    break;
                case "outstanding":
                    showOutstandingCustomers(request, response);
                    break;
                case "over-limit":
                    showOverLimitCustomers(request, response);
                    break;
                default:
                    showAllCustomers(request, response);
                    break;
            }
        } catch (Exception e) {
            handleError(request, response, e, "Error processing request");
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String action = extractAction(request);
        
        try {
            switch (action) {
                case "create":
                    handleCreateCustomer(request, response);
                    break;
                case "update":
                    handleUpdateCustomer(request, response);
                    break;
                case "delete":
                    handleDeactivateCustomer(request, response);
                    break;
                case "reactivate":
                    handleReactivateCustomer(request, response);
                    break;
                case "credit-limit":
                    handleUpdateCreditLimit(request, response);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid action");
                    break;
            }
        } catch (Exception e) {
            handleError(request, response, e, "Error processing request");
        }
    }
    
    private String extractAction(HttpServletRequest request) {
        String pathInfo = request.getPathInfo();
        String servletPath = request.getServletPath();
        String action = request.getParameter("action");
        
        if (action != null && !action.isEmpty()) {
            return action;
        }
        
        if (servletPath != null) {
            if (servletPath.contains("/manage")) return "manage";
            if (servletPath.contains("/view")) return "view";
            if (servletPath.contains("/create")) return "create";
            if (servletPath.contains("/search")) return "search";
            if (servletPath.contains("/analytics")) return "analytics";
            if (servletPath.contains("/outstanding")) return "outstanding";
            if (servletPath.contains("/over-limit")) return "over-limit";
        }
        
        return "list";
    }
    
    // ==================== GET HANDLERS ====================
    
    private void showAllCustomers(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String filter = request.getParameter("filter");
        String type = request.getParameter("type");
        String status = request.getParameter("status");
        
        List<Customer> customers;
        
        if (filter != null && !filter.isEmpty()) {
            customers = customerDAO.searchCustomersByName(filter);
        } else if (type != null && !type.isEmpty()) {
            customers = customerDAO.getCustomersByType(type);
        } else if ("inactive".equals(status)) {
            customers = customerDAO.getAllCustomers();
            customers.removeIf(Customer::isActive);
        } else {
            customers = customerDAO.getAllActiveCustomers();
        }
        
        request.setAttribute("customers", customers);
        request.setAttribute("filter", filter);
        request.setAttribute("selectedType", type);
        request.setAttribute("selectedStatus", status);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/customer/manage.jsp");
        dispatcher.forward(request, response);
    }
    
    private void showManagePage(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String view = request.getParameter("view");
        
        if ("list".equals(view) || view == null) {
            showAllCustomers(request, response);
        } else if ("form".equals(view)) {
            String action = request.getParameter("formAction");
            if ("edit".equals(action)) {
                showEditForm(request, response);
            } else {
                showCreateForm(request, response);
            }
        }
    }
    
    private void showCustomerDetails(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/customers?error=Invalid customer ID");
            return;
        }
        
        try {
            int customerID = Integer.parseInt(idParam);
            Map<String, Object> result = customerDAO.getCustomerDetails(customerID);
            
            if ((Boolean) result.get("success")) {
                request.setAttribute("customerData", result);
                RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/customer/view.jsp");
                dispatcher.forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/customers?error=" + result.get("message"));
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/customers?error=Invalid customer ID format");
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/customers?error=Error loading customer details");
        }
    }
    
    private void showCreateForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setAttribute("formAction", "create");
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/customer/form.jsp");
        dispatcher.forward(request, response);
    }
    
    private void showEditForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/customers?error=Invalid customer ID");
            return;
        }
        
        try {
            int customerID = Integer.parseInt(idParam);
            Map<String, Object> result = customerDAO.getCustomerDetails(customerID);
            
            if ((Boolean) result.get("success")) {
                Customer customer = (Customer) result.get("customer");
                request.setAttribute("customer", customer);
                request.setAttribute("formAction", "edit");
                RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/customer/form.jsp");
                dispatcher.forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/customers?error=" + result.get("message"));
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/customers?error=Invalid customer ID format");
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/customers?error=Error loading customer for edit");
        }
    }
    
    private void handleSearch(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String searchTerm = request.getParameter("q");
        if (searchTerm == null || searchTerm.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/customers");
            return;
        }
        
        List<Customer> customers = customerDAO.searchCustomersByName(searchTerm.trim());
        request.setAttribute("customers", customers);
        request.setAttribute("searchTerm", searchTerm);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/customer/manage.jsp");
        dispatcher.forward(request, response);
    }
    
    private void showAnalytics(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        Map<String, Object> stats = customerDAO.getCustomerStatistics();
        
        String startDateParam = request.getParameter("startDate");
        String endDateParam = request.getParameter("endDate");
        
        if (startDateParam != null && endDateParam != null) {
            try {
                Date startDate = dateFormat.parse(startDateParam);
                Date endDate = dateFormat.parse(endDateParam);
                
                stats.put("filteredStartDate", startDateParam);
                stats.put("filteredEndDate", endDateParam);
            } catch (ParseException e) {
                // Use default dates if parsing fails
            }
        }
        
        List<Map<String, Object>> outstandingCustomers = customerDAO.getCustomersWithOutstandingBalance();
        List<Map<String, Object>> overLimitCustomers = customerDAO.getCustomersExceedingCreditLimit();
        
        request.setAttribute("stats", stats);
        request.setAttribute("outstandingCustomers", outstandingCustomers);
        request.setAttribute("overLimitCustomers", overLimitCustomers);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/customer/analytics.jsp");
        dispatcher.forward(request, response);
    }
    
    private void showOutstandingCustomers(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        List<Map<String, Object>> customers = customerDAO.getCustomersWithOutstandingBalance();
        request.setAttribute("customers", customers);
        request.setAttribute("viewType", "outstanding");
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/customer/list-special.jsp");
        dispatcher.forward(request, response);
    }
    
    private void showOverLimitCustomers(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        List<Map<String, Object>> customers = customerDAO.getCustomersExceedingCreditLimit();
        request.setAttribute("customers", customers);
        request.setAttribute("viewType", "overLimit");
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/customer/list-special.jsp");
        dispatcher.forward(request, response);
    }
    
    // ==================== POST HANDLERS ====================
    
    private void handleCreateCustomer(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String customerName = request.getParameter("customerName");
        String contactPerson = request.getParameter("contactPerson");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String customerType = request.getParameter("customerType");
        String creditLimitStr = request.getParameter("creditLimit");
        String paymentTerms = request.getParameter("paymentTerms");
        
        double creditLimit = 0.0;
        try {
            creditLimit = Double.parseDouble(creditLimitStr);
        } catch (NumberFormatException e) {
            // Use default
        }
        
        Map<String, Object> result = customerDAO.createCustomer(
            customerName, contactPerson, email, phone, address,
            customerType, creditLimit, paymentTerms
        );
        
        if ((Boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + 
                "/customers/manage?view=list&success=created&id=" + result.get("customerID"));
        } else {
            request.setAttribute("error", result.get("message"));
            request.setAttribute("formData", request.getParameterMap());
            request.setAttribute("formAction", "create");
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/customer/form.jsp");
            dispatcher.forward(request, response);
        }
    }
    
    private void handleUpdateCustomer(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("customerID");
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/customers?error=Invalid customer ID");
            return;
        }
        
        int customerID = Integer.parseInt(idParam);
        String customerName = request.getParameter("customerName");
        String contactPerson = request.getParameter("contactPerson");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String customerType = request.getParameter("customerType");
        String creditLimitStr = request.getParameter("creditLimit");
        String paymentTerms = request.getParameter("paymentTerms");
        
        double creditLimit = 0.0;
        try {
            creditLimit = Double.parseDouble(creditLimitStr);
        } catch (NumberFormatException e) {
            // Use default
        }
        
        Map<String, Object> result = customerDAO.updateCustomer(
            customerID, customerName, contactPerson, email, phone, address,
            customerType, creditLimit, paymentTerms
        );
        
        if ((Boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + 
                "/customers/manage?view=list&success=updated&id=" + customerID);
        } else {
            request.setAttribute("error", result.get("message"));
            request.setAttribute("formData", request.getParameterMap());
            request.setAttribute("formAction", "edit");
            try {
                Customer customer = (Customer) customerDAO.getCustomerDetails(customerID).get("customer");
                request.setAttribute("customer", customer);
            } catch (Exception e) {
                // Continue with form data
            }
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/customer/form.jsp");
            dispatcher.forward(request, response);
        }
    }
    
    private void handleDeactivateCustomer(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("id");
        String reason = request.getParameter("reason");
        
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/customers?error=Invalid customer ID");
            return;
        }
        
        int customerID = Integer.parseInt(idParam);
        Map<String, Object> result = customerDAO.deactivateCustomer(customerID, reason);
        
        if ((Boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + 
                "/customers?success=deactivated&id=" + customerID);
        } else {
            String errorMsg = (String) result.get("message");
            if (result.containsKey("pendingOrders")) {
                errorMsg += " Pending orders: " + result.get("pendingOrders");
            }
            if (result.containsKey("outstandingBalance")) {
                errorMsg += " Outstanding: $" + result.get("outstandingBalance");
            }
            response.sendRedirect(request.getContextPath() + 
                "/customers/view?id=" + customerID + "&error=" + errorMsg);
        }
    }
    
    private void handleReactivateCustomer(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/customers?error=Invalid customer ID");
            return;
        }
        
        int customerID = Integer.parseInt(idParam);
        Map<String, Object> result = customerDAO.reactivateCustomer(customerID);
        
        if ((Boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + 
                "/customers?success=reactivated&id=" + customerID);
        } else {
            response.sendRedirect(request.getContextPath() + 
                "/customers?error=" + result.get("message"));
        }
    }
    
    private void handleUpdateCreditLimit(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("customerID");
        String creditLimitStr = request.getParameter("creditLimit");
        String reason = request.getParameter("reason");
        
        if (idParam == null || idParam.isEmpty() || creditLimitStr == null || creditLimitStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/customers?error=Invalid parameters");
            return;
        }
        
        int customerID = Integer.parseInt(idParam);
        double newCreditLimit = Double.parseDouble(creditLimitStr);
        
        String updatedBy = (String) request.getSession().getAttribute("name");
        if (updatedBy == null) updatedBy = "System";
        
        Map<String, Object> result = customerDAO.updateCreditLimit(
            customerID, newCreditLimit, updatedBy, reason
        );
        
        if ((Boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + 
                "/customers/view?id=" + customerID + "&success=credit_limit_updated");
        } else {
            response.sendRedirect(request.getContextPath() + 
                "/customers/view?id=" + customerID + "&error=" + result.get("message"));
        }
    }
    
    // ==================== UTILITY METHODS ====================
    
    private void handleError(HttpServletRequest request, HttpServletResponse response, 
                            Exception e, String message) throws ServletException, IOException {
        e.printStackTrace();
        request.setAttribute("error", message + ": " + e.getMessage());
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/error.jsp");
        dispatcher.forward(request, response);
    }
}