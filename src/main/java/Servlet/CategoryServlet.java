package Servlet;

import Dao.ItemDAO;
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

@WebServlet("/categories/*")
public class CategoryServlet extends HttpServlet {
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
                listCategories(request, response);
            } else if (pathInfo.equals("/add")) {
                showAddForm(request, response);
            } else if (pathInfo.equals("/edit")) {
                showEditForm(request, response);
            } else if (pathInfo.equals("/view")) {
                viewCategory(request, response);
            } else {
                listCategories(request, response);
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

        if ("create".equals(action)) {
            createCategory(request, response);
        } else if ("update".equals(action)) {
            updateCategory(request, response);
        } else if ("delete".equals(action)) {
            deleteCategory(request, response);
        } else {
            try {
                listCategories(request, response);
            } catch (SQLException e) {
                throw new ServletException("Database error", e);
            }
        }
    }

    private void listCategories(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        List<Category> categories = itemDAO.getAllCategories();
        request.setAttribute("categories", categories);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/categories/list.jsp");
        dispatcher.forward(request, response);
    }

    private void showAddForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/categories/add.jsp");
        dispatcher.forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int categoryID = Integer.parseInt(request.getParameter("id"));
        Map<String, Object> categoryDetails = itemDAO.getCategoryDetails(categoryID);
        
        request.setAttribute("categoryDetails", categoryDetails);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/categories/edit.jsp");
        dispatcher.forward(request, response);
    }

    private void viewCategory(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        int categoryID = Integer.parseInt(request.getParameter("id"));
        Map<String, Object> categoryDetails = itemDAO.getCategoryDetails(categoryID);
        Map<String, Object> statistics = itemDAO.getCategoryStatistics(categoryID);
        List<model.Item> items = itemDAO.getItemsByCategory(categoryID);
        
        request.setAttribute("categoryDetails", categoryDetails);
        request.setAttribute("statistics", statistics);
        request.setAttribute("items", items);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/categories/view.jsp");
        dispatcher.forward(request, response);
    }

    private void createCategory(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String categoryName = request.getParameter("categoryName");
        String description = request.getParameter("description");

        Map<String, Object> result = itemDAO.createCategory(categoryName, description);

        if ((boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + "/categories?success=created");
        } else {
            request.setAttribute("error", result.get("message"));
            request.setAttribute("categoryName", categoryName);
            request.setAttribute("description", description);
            
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/categories/add.jsp");
            dispatcher.forward(request, response);
        }
    }

    private void updateCategory(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int categoryID = Integer.parseInt(request.getParameter("categoryID"));
        String categoryName = request.getParameter("categoryName");
        String description = request.getParameter("description");

        Map<String, Object> result = itemDAO.updateCategory(categoryID, categoryName, description);

        if ((boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + "/categories?success=updated");
        } else {
            request.setAttribute("error", result.get("message"));
            Map<String, Object> categoryDetails = itemDAO.getCategoryDetails(categoryID);
            request.setAttribute("categoryDetails", categoryDetails);
            
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/categories/edit.jsp");
            dispatcher.forward(request, response);
        }
    }

    private void deleteCategory(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int categoryID = Integer.parseInt(request.getParameter("id"));
        Map<String, Object> result = itemDAO.deactivateCategory(categoryID);
        
        if ((boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + "/categories?success=deleted");
        } else {
            response.sendRedirect(request.getContextPath() + "/categories?error=" + result.get("message"));
        }
    }
}