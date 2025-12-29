package Servlet;
import Dao.AdminDAO;

import java.io.IOException;
import java.util.Map;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;


@WebServlet("/admin/profile")
public class AdminProfileServlet extends HttpServlet {
    private AdminDAO adminDAO;

    @Override
    public void init() throws ServletException {
        adminDAO = new AdminDAO();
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

        int adminID = (int) session.getAttribute("adminID");
        Map<String, Object> result = adminDAO.getAdminDetails(adminID);
        
        request.setAttribute("adminDetails", result);
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/profile.jsp");
        dispatcher.forward(request, response);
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

        if ("changePassword".equals(action)) {
            changePassword(request, response, session);
        }
    }

    private void changePassword(HttpServletRequest request, HttpServletResponse response, 
                               HttpSession session) throws ServletException, IOException {
        int adminID = (int) session.getAttribute("adminID");
        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        Map<String, Object> result = adminDAO.changePassword(adminID, currentPassword, 
                                                             newPassword, confirmPassword);

        if ((boolean) result.get("success")) {
            request.setAttribute("success", result.get("message"));
        } else {
            request.setAttribute("error", result.get("message"));
        }

        Map<String, Object> adminDetails = adminDAO.getAdminDetails(adminID);
        request.setAttribute("adminDetails", adminDetails);
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/profile.jsp");
        dispatcher.forward(request, response);
    }
}