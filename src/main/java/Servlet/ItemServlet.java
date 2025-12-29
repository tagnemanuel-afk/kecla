package Servlet;

import Dao.ItemDAO;
import model.Item;
import model.Category;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

@WebServlet("/items/*")
public class ItemServlet extends HttpServlet {
    private ItemDAO itemDAO;

    @Override
    public void init() throws ServletException {
        itemDAO = new ItemDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Check authentication
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminID") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String pathInfo = request.getPathInfo();
        
        try {
            if (pathInfo == null || pathInfo.equals("/")) {
                listItems(request, response);
            } else if (pathInfo.equals("/add")) {
                showAddForm(request, response);
            } else if (pathInfo.equals("/edit")) {
                showEditForm(request, response);
            } else if (pathInfo.equals("/view")) {
                viewItem(request, response);
            } else if (pathInfo.equals("/lowstock")) {
                showLowStock(request, response);
            } else if (pathInfo.equals("/search")) {
                searchItems(request, response);
            } else {
                listItems(request, response);
            }
        } catch (SQLException e) {
            throw new ServletException("Database error", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Check authentication
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminID") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");

        try {
            if ("create".equals(action)) {
                createItem(request, response);
            } else if ("update".equals(action)) {
                updateItem(request, response);
            } else if ("delete".equals(action)) {
                deleteItem(request, response);
            } else if ("bulkPrice".equals(action)) {
                bulkUpdatePrices(request, response);
            } else {
                listItems(request, response);
            }
        } catch (SQLException e) {
            throw new ServletException("Database error", e);
        }
    }

    private void listItems(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        List<Map<String, Object>> items = itemDAO.getItemsWithStockStatus();
        List<Category> categories = itemDAO.getAllActiveCategories();
        
        request.setAttribute("items", items);
        request.setAttribute("categories", categories);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/items/list.jsp");
        dispatcher.forward(request, response);
    }

    private void showAddForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        List<Category> categories = itemDAO.getAllActiveCategories();
        request.setAttribute("categories", categories);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/items/add.jsp");
        dispatcher.forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        int itemID = Integer.parseInt(request.getParameter("id"));
        Map<String, Object> itemDetails = itemDAO.getItemDetails(itemID);
        List<Category> categories = itemDAO.getAllActiveCategories();
        
        request.setAttribute("itemDetails", itemDetails);
        request.setAttribute("categories", categories);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/items/edit.jsp");
        dispatcher.forward(request, response);
    }

    private void viewItem(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int itemID = Integer.parseInt(request.getParameter("id"));
        Map<String, Object> itemDetails = itemDAO.getItemDetails(itemID);
        
        request.setAttribute("itemDetails", itemDetails);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/items/view.jsp");
        dispatcher.forward(request, response);
    }

    private void showLowStock(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        List<Item> lowStockItems = itemDAO.getItemsBelowReorderLevel();
        request.setAttribute("lowStockItems", lowStockItems);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/items/lowstock.jsp");
        dispatcher.forward(request, response);
    }

    private void searchItems(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        String searchTerm = request.getParameter("q");
        List<Item> searchResults = itemDAO.searchItems(searchTerm);
        
        request.setAttribute("searchResults", searchResults);
        request.setAttribute("searchTerm", searchTerm);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/items/search.jsp");
        dispatcher.forward(request, response);
    }

    private void createItem(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        int categoryID = Integer.parseInt(request.getParameter("categoryID"));
        String itemName = request.getParameter("itemName");
        String description = request.getParameter("description");
        String barcode = request.getParameter("barcode");
        double unitPrice = Double.parseDouble(request.getParameter("unitPrice"));
        String unit = request.getParameter("unit");
        int reorderLevel = Integer.parseInt(request.getParameter("reorderLevel"));

        Map<String, Object> result = itemDAO.createItem(categoryID, itemName, description, 
                                                         barcode, unitPrice, unit, reorderLevel);

        if ((boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + "/items?success=created");
        } else {
            request.setAttribute("error", result.get("message"));
            request.setAttribute("formData", request.getParameterMap());
            List<Category> categories = itemDAO.getAllActiveCategories();
            request.setAttribute("categories", categories);
            
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/items/add.jsp");
            dispatcher.forward(request, response);
        }
    }

    private void updateItem(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        int itemID = Integer.parseInt(request.getParameter("itemID"));
        int categoryID = Integer.parseInt(request.getParameter("categoryID"));
        String itemName = request.getParameter("itemName");
        String description = request.getParameter("description");
        String barcode = request.getParameter("barcode");
        double unitPrice = Double.parseDouble(request.getParameter("unitPrice"));
        String unit = request.getParameter("unit");
        int reorderLevel = Integer.parseInt(request.getParameter("reorderLevel"));

        Map<String, Object> result = itemDAO.updateItem(itemID, categoryID, itemName, description,
                                                         barcode, unitPrice, unit, reorderLevel);

        if ((boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + "/items?success=updated");
        } else {
            request.setAttribute("error", result.get("message"));
            Map<String, Object> itemDetails = itemDAO.getItemDetails(itemID);
            List<Category> categories = itemDAO.getAllActiveCategories();
            request.setAttribute("itemDetails", itemDetails);
            request.setAttribute("categories", categories);
            
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/items/edit.jsp");
            dispatcher.forward(request, response);
        }
    }

    private void deleteItem(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int itemID = Integer.parseInt(request.getParameter("id"));
        Map<String, Object> result = itemDAO.deactivateItem(itemID);
        
        if ((boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + "/items?success=deleted");
        } else {
            response.sendRedirect(request.getContextPath() + "/items?error=" + result.get("message"));
        }
    }

    private void bulkUpdatePrices(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int categoryID = Integer.parseInt(request.getParameter("categoryID"));
        double percentageChange = Double.parseDouble(request.getParameter("percentage"));

        Map<String, Object> result = itemDAO.bulkUpdatePrices(categoryID, percentageChange);
        
        if ((boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + "/items?success=pricesUpdated&count=" + result.get("updatedCount"));
        } else {
            response.sendRedirect(request.getContextPath() + "/items?error=" + result.get("message"));
        }
    }
}