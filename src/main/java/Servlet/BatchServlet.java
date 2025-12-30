package Servlet;

import Dao.BatchDAO;
import Dao.ItemDAO;
import model.*;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

/**
 * BatchServlet - Consolidated servlet handling ALL batch operations
 * Handles: Batch CRUD, expiration tracking, search, analytics
 */
@WebServlet("/batches/*")
public class BatchServlet extends HttpServlet {
    private BatchDAO batchDAO;
    private ItemDAO itemDAO;

    @Override
    public void init() throws ServletException {
        batchDAO = new BatchDAO();
        itemDAO = new ItemDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Authentication check
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminID") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String pathInfo = request.getPathInfo();
        
        try {
            if (pathInfo == null || pathInfo.equals("/")) {
                listBatches(request, response);
            } else if (pathInfo.equals("/add")) {
                showAddForm(request, response);
            } else if (pathInfo.equals("/edit")) {
                showEditForm(request, response);
            } else if (pathInfo.equals("/view")) {
                viewBatch(request, response);
            } else if (pathInfo.equals("/expiring")) {
                showExpiringBatches(request, response);
            } else if (pathInfo.equals("/expired")) {
                showExpiredBatches(request, response);
            } else if (pathInfo.equals("/by-item")) {
                showBatchesByItem(request, response);
            } else if (pathInfo.equals("/search")) {
                searchBatches(request, response);
            } else if (pathInfo.equals("/analytics")) {
                showAnalytics(request, response);
            } else {
                listBatches(request, response);
            }
        } catch (SQLException e) {
            throw new ServletException("Database error", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminID") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");

        try {
            if ("create".equals(action)) {
                createBatch(request, response);
            } else if ("update".equals(action)) {
                updateBatch(request, response);
            } else if ("delete".equals(action)) {
                deleteBatch(request, response);
            } else {
                listBatches(request, response);
            }
        } catch (SQLException e) {
            throw new ServletException("Database error", e);
        }
    }

    // ==================== BATCH LIST & PAGINATION ====================
    
    private void listBatches(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        int page = request.getParameter("page") != null ? 
                   Integer.parseInt(request.getParameter("page")) : 1;
        int pageSize = 25;
        
        Map<String, Object> result = batchDAO.getAllBatches(page, pageSize);
        request.setAttribute("batchesData", result);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/batch/list.jsp");
        dispatcher.forward(request, response);
    }

    // ==================== BATCH CRUD OPERATIONS ====================
    
    private void showAddForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        List<Item> items = itemDAO.getAllActiveItems();
        request.setAttribute("items", items);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/batch/add.jsp");
        dispatcher.forward(request, response);
    }

    private void createBatch(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        try {
            int itemID = Integer.parseInt(request.getParameter("itemID"));
            String batchNumber = request.getParameter("batchNumber");
            Date manufacturingDate = Date.valueOf(request.getParameter("manufacturingDate"));
            Date expirationDate = Date.valueOf(request.getParameter("expirationDate"));
            int initialQuantity = Integer.parseInt(request.getParameter("initialQuantity"));
            double purchasePrice = Double.parseDouble(request.getParameter("purchasePrice"));
            String storageConditions = request.getParameter("storageConditions");

            Map<String, Object> result = batchDAO.createBatch(itemID, batchNumber, manufacturingDate, 
                                                               expirationDate, initialQuantity, 
                                                               purchasePrice, storageConditions);

            if ((boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + "/batches?success=created&batchNumber=" + 
                                    result.get("batchNumber"));
            } else {
                request.setAttribute("error", result.get("message"));
                request.setAttribute("itemID", itemID);
                request.setAttribute("batchNumber", batchNumber);
                request.setAttribute("manufacturingDate", manufacturingDate);
                request.setAttribute("expirationDate", expirationDate);
                request.setAttribute("initialQuantity", initialQuantity);
                request.setAttribute("purchasePrice", purchasePrice);
                request.setAttribute("storageConditions", storageConditions);
                showAddForm(request, response);
            }
        } catch (Exception e) {
            request.setAttribute("error", "Invalid input. Please check all fields.");
            showAddForm(request, response);
        }
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        int batchID = Integer.parseInt(request.getParameter("id"));
        
        Map<String, Object> batchDetails = batchDAO.getBatchDetails(batchID);
        List<Item> items = itemDAO.getAllActiveItems();
        
        if ((boolean) batchDetails.get("success")) {
            request.setAttribute("batchDetails", batchDetails);
            request.setAttribute("items", items);
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/batch/edit.jsp");
            dispatcher.forward(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/batches?error=" + batchDetails.get("message"));
        }
    }

    private void updateBatch(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        try {
            int batchID = Integer.parseInt(request.getParameter("batchID"));
            String batchNumber = request.getParameter("batchNumber");
            Date manufacturingDate = Date.valueOf(request.getParameter("manufacturingDate"));
            Date expirationDate = Date.valueOf(request.getParameter("expirationDate"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            double purchasePrice = Double.parseDouble(request.getParameter("purchasePrice"));
            String storageConditions = request.getParameter("storageConditions");

            Map<String, Object> result = batchDAO.updateBatch(batchID, batchNumber, manufacturingDate, 
                                                               expirationDate, quantity, purchasePrice, 
                                                               storageConditions);

            if ((boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + "/batches?success=updated");
            } else {
                request.setAttribute("error", result.get("message"));
                showEditForm(request, response);
            }
        } catch (Exception e) {
            request.setAttribute("error", "Invalid input. Please check all fields.");
            showEditForm(request, response);
        }
    }

    private void viewBatch(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        int batchID = Integer.parseInt(request.getParameter("id"));
        
        Map<String, Object> batchDetails = batchDAO.getBatchDetails(batchID);
        
        if ((boolean) batchDetails.get("success")) {
            request.setAttribute("batchDetails", batchDetails);
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/batch/view.jsp");
            dispatcher.forward(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/batches?error=" + batchDetails.get("message"));
        }
    }

    private void deleteBatch(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        int batchID = Integer.parseInt(request.getParameter("id"));
        
        Map<String, Object> result = batchDAO.deleteBatch(batchID);
        
        if ((boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + "/batches?success=deleted");
        } else {
            response.sendRedirect(request.getContextPath() + "/batches?error=" + result.get("message"));
        }
    }

    // ==================== EXPIRATION TRACKING ====================
    
    private void showExpiringBatches(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        int daysAhead = request.getParameter("days") != null ? 
                        Integer.parseInt(request.getParameter("days")) : 30;
        
        Map<String, Object> result = batchDAO.getBatchesExpiringSoon(daysAhead);
        request.setAttribute("expiringData", result);
        request.setAttribute("daysAhead", daysAhead);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/batch/expiring.jsp");
        dispatcher.forward(request, response);
    }

    private void showExpiredBatches(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        Map<String, Object> result = batchDAO.getExpiredBatches();
        request.setAttribute("expiredData", result);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/batch/expired.jsp");
        dispatcher.forward(request, response);
    }

    // ==================== BATCH QUERIES ====================
    
    private void showBatchesByItem(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        String format = request.getParameter("format");
        int itemID = Integer.parseInt(request.getParameter("id"));
        
        Map<String, Object> result = batchDAO.getBatchesByItem(itemID);
        
        // JSON response for AJAX calls
        if ("json".equals(format)) {
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            
            StringBuilder json = new StringBuilder();
            json.append("{\"success\":").append(result.get("success")).append(",");
            json.append("\"batches\":[");
            
            List<Map<String, Object>> batches = (List<Map<String, Object>>) result.get("batches");
            if (batches != null) {
                for (int i = 0; i < batches.size(); i++) {
                    if (i > 0) json.append(",");
                    Map<String, Object> batchInfo = batches.get(i);
                    Batch batch = (Batch) batchInfo.get("batch");
                    
                    json.append("{");
                    json.append("\"batchID\":").append(batch.getBatchID()).append(",");
                    json.append("\"batchNumber\":\"").append(batch.getBatchNumber()).append("\",");
                    json.append("\"expirationDate\":\"").append(batch.getExpirationDate()).append("\",");
                    json.append("\"isExpired\":").append(batchInfo.get("isExpired")).append(",");
                    json.append("\"daysUntilExpiration\":").append(batchInfo.get("daysUntilExpiration"));
                    json.append("}");
                }
            }
            json.append("]}");
            
            response.getWriter().write(json.toString());
            return;
        }
        
        // HTML response
        request.setAttribute("batchesData", result);
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/batch/by-item.jsp");
        dispatcher.forward(request, response);
    }

    private void searchBatches(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        String searchTerm = request.getParameter("q");
        
        if (searchTerm == null || searchTerm.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/batches");
            return;
        }
        
        Map<String, Object> result = batchDAO.searchBatches(searchTerm);
        request.setAttribute("searchResults", result);
        request.setAttribute("searchTerm", searchTerm);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/batch/search.jsp");
        dispatcher.forward(request, response);
    }

    // ==================== BATCH ANALYTICS ====================
    
    private void showAnalytics(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        Map<String, Object> expirationSummary = batchDAO.getExpirationSummary();
        request.setAttribute("expirationSummary", expirationSummary);
        
        // Get batches by status for charts
        Map<String, Object> expiring7Days = batchDAO.getBatchesExpiringSoon(7);
        Map<String, Object> expiring30Days = batchDAO.getBatchesExpiringSoon(30);
        Map<String, Object> expiring90Days = batchDAO.getBatchesExpiringSoon(90);
        Map<String, Object> expired = batchDAO.getExpiredBatches();
        
        request.setAttribute("expiring7Days", expiring7Days);
        request.setAttribute("expiring30Days", expiring30Days);
        request.setAttribute("expiring90Days", expiring90Days);
        request.setAttribute("expired", expired);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/batch/analytics.jsp");
        dispatcher.forward(request, response);
    }
}