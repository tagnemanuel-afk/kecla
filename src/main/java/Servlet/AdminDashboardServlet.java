package Servlet;

import Dao.AdminDAO;
import Dao.ItemDAO;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.util.Map;

@WebServlet("/dashboard")
public class AdminDashboardServlet extends HttpServlet {
    private AdminDAO adminDAO;
    private ItemDAO itemDAO;

    @Override
    public void init() throws ServletException {
        adminDAO = new AdminDAO();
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

        // Get admin statistics
        Map<String, Object> stats = adminDAO.getAdminStatistics();
        request.setAttribute("statistics", stats);

        // Get store inventory summary & products for the dashboard
        Map<String, Object> inventorySummary = itemDAO.getInventorySummary();
        List<Map<String, Object>> storeProducts = itemDAO.getItemsWithStockStatus();
        request.setAttribute("inventorySummary", inventorySummary);
        request.setAttribute("storeProducts", storeProducts);

        // Forward to dashboard
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp");
        dispatcher.forward(request, response);
    }
}