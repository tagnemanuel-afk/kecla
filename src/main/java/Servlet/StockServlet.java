package Servlet;

import Dao.StockDAO;
import Dao.ItemDAO;
import Dao.BatchDAO;
import Dao.LocationDAO;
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
 * StockServlet - Consolidated servlet handling ALL stock operations
 * Handles: Stock Entry, Dispatch, Movement, Adjustment operations
 */
@WebServlet("/stock/*")
public class StockServlet extends HttpServlet {
    private StockDAO stockDAO;
    private ItemDAO itemDAO;
    private BatchDAO batchDAO;
    private LocationDAO locationDAO;

    @Override
    public void init() throws ServletException {
        stockDAO = new StockDAO();
        itemDAO = new ItemDAO();
        batchDAO = new BatchDAO();
        locationDAO = new LocationDAO();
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
                showDashboard(request, response);
            } else if (pathInfo.equals("/entries")) {
                listStockEntries(request, response);
            } else if (pathInfo.equals("/entries/add")) {
                showEntryForm(request, response);
            } else if (pathInfo.equals("/dispatches")) {
                listStockDispatches(request, response);
            } else if (pathInfo.equals("/dispatches/add")) {
                showDispatchForm(request, response);
            } else if (pathInfo.equals("/movements")) {
                listStockMovements(request, response);
            } else if (pathInfo.equals("/movements/add")) {
                showMovementForm(request, response);
            } else if (pathInfo.equals("/adjustments")) {
                listStockAdjustments(request, response);
            } else if (pathInfo.equals("/adjustments/add")) {
                showAdjustmentForm(request, response);
            } else {
                showDashboard(request, response);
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
            if ("createEntry".equals(action)) {
                processStockEntry(request, response);
            } else if ("createDispatch".equals(action)) {
                processStockDispatch(request, response);
            } else if ("cancelDispatch".equals(action)) {
                cancelStockDispatch(request, response);
            } else if ("createMovement".equals(action)) {
                processStockMovement(request, response);
            } else if ("cancelMovement".equals(action)) {
                cancelStockMovement(request, response);
            } else if ("createAdjustment".equals(action)) {
                createStockAdjustment(request, response);
            } else if ("approveAdjustment".equals(action)) {
                approveStockAdjustment(request, response);
            } else {
                showDashboard(request, response);
            }
        } catch (SQLException e) {
            throw new ServletException("Database error", e);
        }
    }

    // ==================== DASHBOARD ====================
    
    private void showDashboard(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        Map<String, Object> valuation = stockDAO.calculateStockValuation();
        List<Item> lowStockItems = stockDAO.getItemsBelowReorderLevel();
        List<StockAdjustment> pendingAdjustments = stockDAO.getPendingAdjustments();
        List<Batch> expiringSoon = stockDAO.getBatchesExpiringSoon(30);
        
        request.setAttribute("valuation", valuation);
        request.setAttribute("lowStockItems", lowStockItems);
        request.setAttribute("pendingAdjustments", pendingAdjustments);
        request.setAttribute("expiringSoon", expiringSoon);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/stock/dashboard.jsp");
        dispatcher.forward(request, response);
    }

    // ==================== STOCK ENTRY OPERATIONS ====================
    
    private void listStockEntries(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        String startDateStr = request.getParameter("startDate");
        String endDateStr = request.getParameter("endDate");
        
        List<StockEntry> entries;
        if (startDateStr != null && endDateStr != null) {
            Date startDate = Date.valueOf(startDateStr);
            Date endDate = Date.valueOf(endDateStr);
            entries = stockDAO.getStockEntriesByDateRange(startDate, endDate);
        } else {
            // Default: last 30 days
            long thirtyDaysAgo = System.currentTimeMillis() - (30L * 24 * 60 * 60 * 1000);
            Date startDate = new Date(thirtyDaysAgo);
            Date endDate = new Date(System.currentTimeMillis());
            entries = stockDAO.getStockEntriesByDateRange(startDate, endDate);
        }
        
        request.setAttribute("entries", entries);
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/stock/entries/list.jsp");
        dispatcher.forward(request, response);
    }

    private void showEntryForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        List<Item> items = itemDAO.getAllActiveItems();
        List<Location> locations = locationDAO.getAllActiveLocations();
        
        request.setAttribute("items", items);
        request.setAttribute("locations", locations);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/stock/entries/add.jsp");
        dispatcher.forward(request, response);
    }

    private void processStockEntry(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        try {
            int supplierID = Integer.parseInt(request.getParameter("supplierID"));
            int itemID = Integer.parseInt(request.getParameter("itemID"));
            int batchID = Integer.parseInt(request.getParameter("batchID"));
            int locationID = Integer.parseInt(request.getParameter("locationID"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            double unitPrice = Double.parseDouble(request.getParameter("unitPrice"));
            String receivedBy = (String) request.getSession().getAttribute("username");
            String notes = request.getParameter("notes");

            Map<String, Object> result = stockDAO.processStockEntry(supplierID, itemID, batchID, 
                                                                     locationID, quantity, unitPrice, 
                                                                     receivedBy, notes);

            if ((boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + "/stock/entries?success=created&amount=" + result.get("totalAmount"));
            } else {
                request.setAttribute("error", result.get("message"));
                showEntryForm(request, response);
            }
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid input. Please check all fields.");
            showEntryForm(request, response);
        }
    }

    // ==================== STOCK DISPATCH OPERATIONS ====================
    
    private void listStockDispatches(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        String startDateStr = request.getParameter("startDate");
        String endDateStr = request.getParameter("endDate");
        
        List<StockDispatch> dispatches;
        if (startDateStr != null && endDateStr != null) {
            Date startDate = Date.valueOf(startDateStr);
            Date endDate = Date.valueOf(endDateStr);
            dispatches = StockDispatch.findByDateRange(Utils.DatabaseConnection.getConnection(), startDate, endDate);
        } else {
            dispatches = StockDispatch.findAll(Utils.DatabaseConnection.getConnection());
        }
        
        request.setAttribute("dispatches", dispatches);
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/stock/dispatches/list.jsp");
        dispatcher.forward(request, response);
    }

    private void showDispatchForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        List<Item> items = itemDAO.getAllActiveItems();
        List<Location> locations = locationDAO.getAllActiveLocations();
        
        request.setAttribute("items", items);
        request.setAttribute("locations", locations);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/stock/dispatches/add.jsp");
        dispatcher.forward(request, response);
    }

    private void processStockDispatch(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        try {
            int itemID = Integer.parseInt(request.getParameter("itemID"));
            int batchID = Integer.parseInt(request.getParameter("batchID"));
            int locationID = Integer.parseInt(request.getParameter("locationID"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            String dispatchedBy = (String) request.getSession().getAttribute("username");
            String destination = request.getParameter("destination");
            String notes = request.getParameter("notes");

            Map<String, Object> result = stockDAO.processStockDispatch(itemID, batchID, locationID, 
                                                                        quantity, dispatchedBy, 
                                                                        destination, notes);

            if ((boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + "/stock/dispatches?success=dispatched");
            } else {
                request.setAttribute("error", result.get("message"));
                showDispatchForm(request, response);
            }
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid input. Please check all fields.");
            showDispatchForm(request, response);
        }
    }

    private void cancelStockDispatch(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        int dispatchID = Integer.parseInt(request.getParameter("dispatchID"));
        String reason = request.getParameter("reason");

        Map<String, Object> result = stockDAO.cancelStockDispatch(dispatchID, reason);

        if ((boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + "/stock/dispatches?success=cancelled");
        } else {
            response.sendRedirect(request.getContextPath() + "/stock/dispatches?error=" + result.get("message"));
        }
    }

    // ==================== STOCK MOVEMENT OPERATIONS ====================
    
    private void listStockMovements(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        List<StockMovement> movements = StockMovement.findAll(Utils.DatabaseConnection.getConnection());
        request.setAttribute("movements", movements);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/stock/movements/list.jsp");
        dispatcher.forward(request, response);
    }

    private void showMovementForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        List<Item> items = itemDAO.getAllActiveItems();
        List<Location> locations = locationDAO.getAllActiveLocations();
        
        request.setAttribute("items", items);
        request.setAttribute("locations", locations);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/stock/movements/add.jsp");
        dispatcher.forward(request, response);
    }

    private void processStockMovement(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        try {
            int itemID = Integer.parseInt(request.getParameter("itemID"));
            int batchID = Integer.parseInt(request.getParameter("batchID"));
            int fromLocationID = Integer.parseInt(request.getParameter("fromLocationID"));
            int toLocationID = Integer.parseInt(request.getParameter("toLocationID"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            String movedBy = (String) request.getSession().getAttribute("username");
            String reason = request.getParameter("reason");

            Map<String, Object> result = stockDAO.processStockMovement(itemID, batchID, fromLocationID, 
                                                                        toLocationID, quantity, movedBy, reason);

            if ((boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + "/stock/movements?success=moved");
            } else {
                request.setAttribute("error", result.get("message"));
                showMovementForm(request, response);
            }
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid input. Please check all fields.");
            showMovementForm(request, response);
        }
    }

    private void cancelStockMovement(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        int movementID = Integer.parseInt(request.getParameter("movementID"));
        String reason = request.getParameter("reason");

        Map<String, Object> result = stockDAO.cancelStockMovement(movementID, reason);

        if ((boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + "/stock/movements?success=cancelled");
        } else {
            response.sendRedirect(request.getContextPath() + "/stock/movements?error=" + result.get("message"));
        }
    }

    // ==================== STOCK ADJUSTMENT OPERATIONS ====================
    
    private void listStockAdjustments(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        List<StockAdjustment> pendingAdjustments = stockDAO.getPendingAdjustments();
        List<StockAdjustment> allAdjustments = StockAdjustment.findAll(Utils.DatabaseConnection.getConnection());
        
        request.setAttribute("pendingAdjustments", pendingAdjustments);
        request.setAttribute("allAdjustments", allAdjustments);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/stock/adjustments/list.jsp");
        dispatcher.forward(request, response);
    }

    private void showAdjustmentForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        List<Item> items = itemDAO.getAllActiveItems();
        List<Location> locations = locationDAO.getAllActiveLocations();
        
        request.setAttribute("items", items);
        request.setAttribute("locations", locations);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/stock/adjustments/add.jsp");
        dispatcher.forward(request, response);
    }

    private void createStockAdjustment(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        try {
            int itemID = Integer.parseInt(request.getParameter("itemID"));
            int batchID = Integer.parseInt(request.getParameter("batchID"));
            int locationID = Integer.parseInt(request.getParameter("locationID"));
            int quantityChange = Integer.parseInt(request.getParameter("quantityChange"));
            String adjustmentType = request.getParameter("adjustmentType");
            String reason = request.getParameter("reason");
            String adjustedBy = (String) request.getSession().getAttribute("username");

            Map<String, Object> result = stockDAO.createStockAdjustment(itemID, batchID, locationID, 
                                                                         quantityChange, adjustmentType, 
                                                                         reason, adjustedBy);

            if ((boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + "/stock/adjustments?success=created");
            } else {
                request.setAttribute("error", result.get("message"));
                showAdjustmentForm(request, response);
            }
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid input. Please check all fields.");
            showAdjustmentForm(request, response);
        }
    }

    private void approveStockAdjustment(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        // Check authorization - only ADMIN or SUPER_ADMIN can approve
        String role = (String) request.getSession().getAttribute("role");
        if (!"SUPER_ADMIN".equals(role) && !"ADMIN".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/stock/adjustments?error=unauthorized");
            return;
        }

        int adjustmentID = Integer.parseInt(request.getParameter("adjustmentID"));

        Map<String, Object> result = stockDAO.approveStockAdjustment(adjustmentID);

        if ((boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + "/stock/adjustments?success=approved");
        } else {
            response.sendRedirect(request.getContextPath() + "/stock/adjustments?error=" + result.get("message"));
        }
    }
}