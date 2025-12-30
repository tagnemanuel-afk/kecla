package Servlet;

import Dao.LocationDAO;
import model.Location;
import java.io.IOException;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Consolidated servlet for all location management operations
 * Uses path-based routing: /locations/*
 */
@WebServlet("/locations/*")
public class LocationServlet extends HttpServlet {
    private LocationDAO locationDAO;
    
    @Override
    public void init() throws ServletException {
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
        
        if (pathInfo == null || pathInfo.equals("/")) {
            listLocations(request, response);
        } else if (pathInfo.equals("/add")) {
            showAddForm(request, response);
        } else if (pathInfo.equals("/edit")) {
            showEditForm(request, response);
        } else if (pathInfo.equals("/view")) {
            viewLocation(request, response);
        } else if (pathInfo.equals("/stock-summary")) {
            viewStockSummary(request, response);
        } else if (pathInfo.equals("/compare")) {
            compareLocations(request, response);
        } else if (pathInfo.equals("/search")) {
            searchLocations(request, response);
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // Authentication check
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminID") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        String action = request.getParameter("action");
        
        if (action == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Action parameter is required");
            return;
        }
        
        switch (action) {
            case "create":
                createLocation(request, response);
                break;
            case "update":
                updateLocation(request, response);
                break;
            case "delete":
                deleteLocation(request, response);
                break;
            case "reactivate":
                reactivateLocation(request, response);
                break;
            default:
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid action");
        }
    }
    
    // ==================== GET REQUEST HANDLERS ====================
    
    /**
     * List all locations with stock summary
     */
    private void listLocations(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            List<Location> locations = locationDAO.getAllLocations();
            List<Map<String, Object>> comparison = locationDAO.compareLocationStockLevels();
            
            request.setAttribute("locations", locations);
            request.setAttribute("comparison", comparison);
            request.getRequestDispatcher("/WEB-INF/views/locations/list.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Failed to load locations: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/views/locations/list.jsp").forward(request, response);
        }
    }
    
    /**
     * Show add location form
     */
    private void showAddForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/views/locations/add.jsp").forward(request, response);
    }
    
    /**
     * Show edit location form
     */
    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int locationID = Integer.parseInt(request.getParameter("id"));
            Map<String, Object> details = locationDAO.getLocationDetails(locationID);
            
            if (details.get("success").equals(false)) {
                response.sendRedirect(request.getContextPath() + "/locations?error=" + details.get("message"));
                return;
            }
            
            request.setAttribute("location", details.get("location"));
            request.getRequestDispatcher("/WEB-INF/views/locations/edit.jsp").forward(request, response);
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/locations?error=Invalid location ID");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/locations?error=Failed to load location");
        }
    }
    
    /**
     * View location details with stock information
     */
    private void viewLocation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int locationID = Integer.parseInt(request.getParameter("id"));
            Map<String, Object> details = locationDAO.getLocationDetails(locationID);
            
            if (details.get("success").equals(false)) {
                response.sendRedirect(request.getContextPath() + "/locations?error=" + details.get("message"));
                return;
            }
            
            // Get stock summary
            Map<String, Object> stockSummary = locationDAO.getLocationStockSummary(locationID);
            
            // Get low stock items at this location
            List<Map<String, Object>> lowStockItems = locationDAO.getLowStockItemsAtLocation(locationID);
            
            // Get expiring items (next 30 days)
            List<Map<String, Object>> expiringItems = locationDAO.getExpiringItemsAtLocation(locationID, 30);
            
            request.setAttribute("location", details.get("location"));
            request.setAttribute("totalStockItems", details.get("totalStockItems"));
            request.setAttribute("totalUnits", details.get("totalUnits"));
            request.setAttribute("totalValue", details.get("totalValue"));
            request.setAttribute("stockList", details.get("stockList"));
            request.setAttribute("stockSummary", stockSummary);
            request.setAttribute("lowStockItems", lowStockItems);
            request.setAttribute("expiringItems", expiringItems);
            
            request.getRequestDispatcher("/WEB-INF/views/locations/view.jsp").forward(request, response);
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/locations?error=Invalid location ID");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/locations?error=Failed to load location details");
        }
    }
    
    /**
     * View stock summary for location
     */
    private void viewStockSummary(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int locationID = Integer.parseInt(request.getParameter("id"));
            Map<String, Object> details = locationDAO.getLocationDetails(locationID);
            Map<String, Object> stockSummary = locationDAO.getLocationStockSummary(locationID);
            
            request.setAttribute("location", details.get("location"));
            request.setAttribute("stockSummary", stockSummary);
            request.setAttribute("stockList", details.get("stockList"));
            
            request.getRequestDispatcher("/WEB-INF/views/locations/stock-summary.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/locations?error=Failed to load stock summary");
        }
    }
    
    /**
     * Compare locations by stock levels
     */
    private void compareLocations(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            List<Map<String, Object>> comparison = locationDAO.compareLocationStockLevels();
            request.setAttribute("comparison", comparison);
            request.getRequestDispatcher("/WEB-INF/views/locations/compare.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Failed to compare locations");
            request.getRequestDispatcher("/WEB-INF/views/locations/compare.jsp").forward(request, response);
        }
    }
    
    /**
     * Search locations
     */
    private void searchLocations(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String searchTerm = request.getParameter("q");
            
            if (searchTerm == null || searchTerm.trim().isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/locations");
                return;
            }
            
            List<Location> locations = locationDAO.searchLocations(searchTerm);
            request.setAttribute("locations", locations);
            request.setAttribute("searchTerm", searchTerm);
            request.getRequestDispatcher("/WEB-INF/views/locations/list.jsp").forward(request, response);
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/locations?error=Search failed");
        }
    }
    
    // ==================== POST REQUEST HANDLERS ====================
    
    /**
     * Create new location
     */
    private void createLocation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            String locationName = request.getParameter("locationName");
            String locationType = request.getParameter("locationType");
            String address = request.getParameter("address");
            String contactPerson = request.getParameter("contactPerson");
            String phone = request.getParameter("phone");
            
            Map<String, Object> result = locationDAO.createLocation(
                locationName, locationType, address, contactPerson, phone
            );
            
            if ((Boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + "/locations?success=Location created successfully");
            } else {
                request.setAttribute("error", result.get("message"));
                request.setAttribute("locationName", locationName);
                request.setAttribute("locationType", locationType);
                request.setAttribute("address", address);
                request.setAttribute("contactPerson", contactPerson);
                request.setAttribute("phone", phone);
                request.getRequestDispatcher("/WEB-INF/views/locations/add.jsp").forward(request, response);
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "Failed to create location: " + e.getMessage());
            request.getRequestDispatcher("/WEB-INF/views/locations/add.jsp").forward(request, response);
        }
    }
    
    /**
     * Update location
     */
    private void updateLocation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int locationID = Integer.parseInt(request.getParameter("locationID"));
            String locationName = request.getParameter("locationName");
            String locationType = request.getParameter("locationType");
            String address = request.getParameter("address");
            String contactPerson = request.getParameter("contactPerson");
            String phone = request.getParameter("phone");
            
            Map<String, Object> result = locationDAO.updateLocation(
                locationID, locationName, locationType, address, contactPerson, phone
            );
            
            if ((Boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + "/locations?success=Location updated successfully");
            } else {
                Map<String, Object> details = locationDAO.getLocationDetails(locationID);
                request.setAttribute("location", details.get("location"));
                request.setAttribute("error", result.get("message"));
                request.getRequestDispatcher("/WEB-INF/views/locations/edit.jsp").forward(request, response);
            }
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/locations?error=Invalid location ID");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/locations?error=Failed to update location");
        }
    }
    
    /**
     * Deactivate location
     */
    private void deleteLocation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int locationID = Integer.parseInt(request.getParameter("locationID"));
            Map<String, Object> result = locationDAO.deactivateLocation(locationID);
            
            if ((Boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + "/locations?success=Location deactivated successfully");
            } else {
                response.sendRedirect(request.getContextPath() + "/locations?error=" + result.get("message"));
            }
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/locations?error=Invalid location ID");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/locations?error=Failed to deactivate location");
        }
    }
    
    /**
     * Reactivate location
     */
    private void reactivateLocation(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int locationID = Integer.parseInt(request.getParameter("locationID"));
            Map<String, Object> result = locationDAO.reactivateLocation(locationID);
            
            if ((Boolean) result.get("success")) {
                response.sendRedirect(request.getContextPath() + "/locations?success=Location reactivated successfully");
            } else {
                response.sendRedirect(request.getContextPath() + "/locations?error=" + result.get("message"));
            }
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/locations?error=Invalid location ID");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/locations?error=Failed to reactivate location");
        }
    }
}