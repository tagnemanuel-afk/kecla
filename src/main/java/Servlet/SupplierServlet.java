package Servlet;

import Dao.SupplierDAO;
import model.Supplier;
import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import java.util.Map;

@WebServlet(name = "SupplierServlet", urlPatterns = {
    "/suppliers",
    "/suppliers/manage",
    "/suppliers/view",
    "/suppliers/create",
    "/suppliers/update",
    "/suppliers/delete",
    "/suppliers/reactivate",
    "/suppliers/search",
    "/suppliers/analytics",
    "/suppliers/top-suppliers",
    "/suppliers/performance",
    "/suppliers/update-rating"
})
public class SupplierServlet extends HttpServlet {
    
    private SupplierDAO supplierDAO;
    private SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
    
    @Override
    public void init() throws ServletException {
        super.init();
        supplierDAO = new SupplierDAO();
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
                    showSupplierDetails(request, response);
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
                case "top-suppliers":
                    showTopSuppliers(request, response);
                    break;
                case "performance":
                    showPerformanceReport(request, response);
                    break;
                default:
                    showAllSuppliers(request, response);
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
                    handleCreateSupplier(request, response);
                    break;
                case "update":
                    handleUpdateSupplier(request, response);
                    break;
                case "delete":
                    handleDeactivateSupplier(request, response);
                    break;
                case "reactivate":
                    handleReactivateSupplier(request, response);
                    break;
                case "update-rating":
                    handleUpdateRating(request, response);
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
            if (servletPath.contains("/top-suppliers")) return "top-suppliers";
            if (servletPath.contains("/performance")) return "performance";
        }
        
        return "list";
    }
    
    // ==================== GET HANDLERS ====================
    
    private void showAllSuppliers(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String filter = request.getParameter("filter");
        String ratingFilter = request.getParameter("rating");
        String status = request.getParameter("status");
        
        boolean activeOnly = !"inactive".equals(status);
        
        Map<String, Object> result;
        
        if (filter != null && !filter.isEmpty()) {
            result = supplierDAO.searchSuppliers(filter);
        } else if (ratingFilter != null && !ratingFilter.isEmpty()) {
            try {
                double minRating = Double.parseDouble(ratingFilter);
                result = supplierDAO.getSuppliersByRating(minRating);
            } catch (NumberFormatException e) {
                result = supplierDAO.getAllSuppliers(activeOnly);
            }
        } else {
            result = supplierDAO.getAllSuppliers(activeOnly);
        }
        
        if ((Boolean) result.get("success")) {
            List<Supplier> suppliers = (List<Supplier>) result.get("suppliers");
            request.setAttribute("suppliers", suppliers);
        } else {
            request.setAttribute("error", result.get("message"));
        }
        
        request.setAttribute("filter", filter);
        request.setAttribute("selectedRating", ratingFilter);
        request.setAttribute("selectedStatus", status);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/supplier/manage.jsp");
        dispatcher.forward(request, response);
    }
    
    private void showManagePage(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String view = request.getParameter("view");
        
        if ("list".equals(view) || view == null) {
            showAllSuppliers(request, response);
        } else if ("form".equals(view)) {
            String action = request.getParameter("formAction");
            if ("edit".equals(action)) {
                showEditForm(request, response);
            } else {
                showCreateForm(request, response);
            }
        }
    }
    
    private void showSupplierDetails(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/suppliers?error=Invalid supplier ID");
            return;
        }
        
        try {
            int supplierID = Integer.parseInt(idParam);
            Map<String, Object> result = supplierDAO.getSupplierDetails(supplierID);
            
            if ((Boolean) result.get("success")) {
                request.setAttribute("supplierData", result);
                RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/supplier/view.jsp");
                dispatcher.forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/suppliers?error=" + result.get("message"));
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/suppliers?error=Invalid supplier ID format");
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/suppliers?error=Error loading supplier details");
        }
    }
    
    private void showCreateForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.setAttribute("formAction", "create");
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/supplier/form.jsp");
        dispatcher.forward(request, response);
    }
    
    private void showEditForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/suppliers?error=Invalid supplier ID");
            return;
        }
        
        try {
            int supplierID = Integer.parseInt(idParam);
            Map<String, Object> result = supplierDAO.getSupplierById(supplierID);
            
            if ((Boolean) result.get("success")) {
                Supplier supplier = (Supplier) result.get("supplier");
                request.setAttribute("supplier", supplier);
                request.setAttribute("formAction", "edit");
                RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/supplier/form.jsp");
                dispatcher.forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/suppliers?error=" + result.get("message"));
            }
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/suppliers?error=Invalid supplier ID format");
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/suppliers?error=Error loading supplier for edit");
        }
    }
    
    private void handleSearch(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String searchTerm = request.getParameter("q");
        if (searchTerm == null || searchTerm.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/suppliers");
            return;
        }
        
        Map<String, Object> result = supplierDAO.searchSuppliers(searchTerm.trim());
        
        if ((Boolean) result.get("success")) {
            List<Supplier> suppliers = (List<Supplier>) result.get("suppliers");
            request.setAttribute("suppliers", suppliers);
        } else {
            request.setAttribute("error", result.get("message"));
        }
        
        request.setAttribute("searchTerm", searchTerm);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/supplier/manage.jsp");
        dispatcher.forward(request, response);
    }
    
    private void showAnalytics(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String startDateParam = request.getParameter("startDate");
        String endDateParam = request.getParameter("endDate");
        
        Date startDate;
        Date endDate;
        
        try {
            if (startDateParam != null && !startDateParam.isEmpty()) {
                startDate = dateFormat.parse(startDateParam);
            } else {
                // Default to 30 days ago
                startDate = new Date(System.currentTimeMillis() - 30L * 24 * 60 * 60 * 1000);
                startDateParam = dateFormat.format(startDate);
            }
            
            if (endDateParam != null && !endDateParam.isEmpty()) {
                endDate = dateFormat.parse(endDateParam);
            } else {
                endDate = new Date();
                endDateParam = dateFormat.format(endDate);
            }
        } catch (ParseException e) {
            startDate = new Date(System.currentTimeMillis() - 30L * 24 * 60 * 60 * 1000);
            endDate = new Date();
            startDateParam = dateFormat.format(startDate);
            endDateParam = dateFormat.format(endDate);
        }
        
        Map<String, Object> performanceResult = supplierDAO.getSupplierPerformanceSummary(
            new java.sql.Date(startDate.getTime()), 
            new java.sql.Date(endDate.getTime())
        );
        
        Map<String, Object> topSuppliersResult = supplierDAO.getTopSuppliers(
            10, 
            new java.sql.Date(startDate.getTime()), 
            new java.sql.Date(endDate.getTime())
        );
        
        request.setAttribute("performanceData", performanceResult);
        request.setAttribute("topSuppliersData", topSuppliersResult);
        request.setAttribute("startDate", startDateParam);
        request.setAttribute("endDate", endDateParam);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/supplier/analytics.jsp");
        dispatcher.forward(request, response);
    }
    
    private void showTopSuppliers(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String limitParam = request.getParameter("limit");
        int limit = 10;
        
        if (limitParam != null && !limitParam.isEmpty()) {
            try {
                limit = Integer.parseInt(limitParam);
            } catch (NumberFormatException e) {
                // Use default
            }
        }
        
        String startDateParam = request.getParameter("startDate");
        String endDateParam = request.getParameter("endDate");
        
        Date startDate;
        Date endDate;
        
        try {
            if (startDateParam != null && !startDateParam.isEmpty()) {
                startDate = dateFormat.parse(startDateParam);
            } else {
                startDate = new Date(System.currentTimeMillis() - 365L * 24 * 60 * 60 * 1000);
                startDateParam = dateFormat.format(startDate);
            }
            
            if (endDateParam != null && !endDateParam.isEmpty()) {
                endDate = dateFormat.parse(endDateParam);
            } else {
                endDate = new Date();
                endDateParam = dateFormat.format(endDate);
            }
        } catch (ParseException e) {
            startDate = new Date(System.currentTimeMillis() - 365L * 24 * 60 * 60 * 1000);
            endDate = new Date();
            startDateParam = dateFormat.format(startDate);
            endDateParam = dateFormat.format(endDate);
        }
        
        Map<String, Object> result = supplierDAO.getTopSuppliers(
            limit, 
            new java.sql.Date(startDate.getTime()), 
            new java.sql.Date(endDate.getTime())
        );
        
        request.setAttribute("topSuppliersData", result);
        request.setAttribute("limit", limit);
        request.setAttribute("startDate", startDateParam);
        request.setAttribute("endDate", endDateParam);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/supplier/top-suppliers.jsp");
        dispatcher.forward(request, response);
    }
    
    private void showPerformanceReport(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String startDateParam = request.getParameter("startDate");
        String endDateParam = request.getParameter("endDate");
        
        Date startDate;
        Date endDate;
        
        try {
            if (startDateParam != null && !startDateParam.isEmpty()) {
                startDate = dateFormat.parse(startDateParam);
            } else {
                startDate = new Date(System.currentTimeMillis() - 90L * 24 * 60 * 60 * 1000);
                startDateParam = dateFormat.format(startDate);
            }
            
            if (endDateParam != null && !endDateParam.isEmpty()) {
                endDate = dateFormat.parse(endDateParam);
            } else {
                endDate = new Date();
                endDateParam = dateFormat.format(endDate);
            }
        } catch (ParseException e) {
            startDate = new Date(System.currentTimeMillis() - 90L * 24 * 60 * 60 * 1000);
            endDate = new Date();
            startDateParam = dateFormat.format(startDate);
            endDateParam = dateFormat.format(endDate);
        }
        
        Map<String, Object> result = supplierDAO.getSupplierPerformanceSummary(
            new java.sql.Date(startDate.getTime()), 
            new java.sql.Date(endDate.getTime())
        );
        
        request.setAttribute("performanceData", result);
        request.setAttribute("startDate", startDateParam);
        request.setAttribute("endDate", endDateParam);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/supplier/performance.jsp");
        dispatcher.forward(request, response);
    }
    
    // ==================== POST HANDLERS ====================
    
    private void handleCreateSupplier(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String supplierName = request.getParameter("supplierName");
        String contactPerson = request.getParameter("contactPerson");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String leadTimeDaysStr = request.getParameter("leadTimeDays");
        String paymentTerms = request.getParameter("paymentTerms");
        
        int leadTimeDays = 0;
        try {
            leadTimeDays = Integer.parseInt(leadTimeDaysStr);
        } catch (NumberFormatException e) {
            // Use default
        }
        
        Map<String, Object> result = supplierDAO.createSupplier(
            supplierName, contactPerson, email, phone, address,
            leadTimeDays, paymentTerms
        );
        
        if ((Boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + 
                "/suppliers/manage?view=list&success=created&id=" + result.get("supplierID"));
        } else {
            request.setAttribute("error", result.get("message"));
            request.setAttribute("formData", request.getParameterMap());
            request.setAttribute("formAction", "create");
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/supplier/form.jsp");
            dispatcher.forward(request, response);
        }
    }
    
    private void handleUpdateSupplier(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("supplierID");
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/suppliers?error=Invalid supplier ID");
            return;
        }
        
        int supplierID = Integer.parseInt(idParam);
        String supplierName = request.getParameter("supplierName");
        String contactPerson = request.getParameter("contactPerson");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String leadTimeDaysStr = request.getParameter("leadTimeDays");
        String ratingStr = request.getParameter("rating");
        String paymentTerms = request.getParameter("paymentTerms");
        
        int leadTimeDays = 0;
        double rating = 0.0;
        
        try {
            leadTimeDays = Integer.parseInt(leadTimeDaysStr);
        } catch (NumberFormatException e) {
            // Use default
        }
        
        try {
            rating = Double.parseDouble(ratingStr);
        } catch (NumberFormatException e) {
            // Use default
        }
        
        Map<String, Object> result = supplierDAO.updateSupplier(
            supplierID, supplierName, contactPerson, email, phone, address,
            leadTimeDays, rating, paymentTerms
        );
        
        if ((Boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + 
                "/suppliers/manage?view=list&success=updated&id=" + supplierID);
        } else {
            request.setAttribute("error", result.get("message"));
            request.setAttribute("formData", request.getParameterMap());
            request.setAttribute("formAction", "edit");
            try {
                Supplier supplier = (Supplier) supplierDAO.getSupplierById(supplierID).get("supplier");
                request.setAttribute("supplier", supplier);
            } catch (Exception e) {
                // Continue with form data
            }
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/supplier/form.jsp");
            dispatcher.forward(request, response);
        }
    }
    
    private void handleDeactivateSupplier(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("id");
        
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/suppliers?error=Invalid supplier ID");
            return;
        }
        
        int supplierID = Integer.parseInt(idParam);
        Map<String, Object> result = supplierDAO.deactivateSupplier(supplierID);
        
        if ((Boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + 
                "/suppliers?success=deactivated&id=" + supplierID);
        } else {
            String errorMsg = (String) result.get("message");
            if (result.containsKey("pendingOrders")) {
                errorMsg += " Pending orders: " + result.get("pendingOrders");
            }
            response.sendRedirect(request.getContextPath() + 
                "/suppliers/view?id=" + supplierID + "&error=" + errorMsg);
        }
    }
    
    private void handleReactivateSupplier(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/suppliers?error=Invalid supplier ID");
            return;
        }
        
        int supplierID = Integer.parseInt(idParam);
        Map<String, Object> result = supplierDAO.reactivateSupplier(supplierID);
        
        if ((Boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + 
                "/suppliers?success=reactivated&id=" + supplierID);
        } else {
            response.sendRedirect(request.getContextPath() + 
                "/suppliers?error=" + result.get("message"));
        }
    }
    
    private void handleUpdateRating(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String idParam = request.getParameter("supplierID");
        String ratingStr = request.getParameter("rating");
        String reason = request.getParameter("reason");
        
        if (idParam == null || idParam.isEmpty() || ratingStr == null || ratingStr.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/suppliers?error=Invalid parameters");
            return;
        }
        
        int supplierID = Integer.parseInt(idParam);
        double newRating = Double.parseDouble(ratingStr);
        
        Map<String, Object> result = supplierDAO.updateSupplierRating(supplierID, newRating);
        
        if ((Boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + 
                "/suppliers/view?id=" + supplierID + "&success=rating_updated");
        } else {
            response.sendRedirect(request.getContextPath() + 
                "/suppliers/view?id=" + supplierID + "&error=" + result.get("message"));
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