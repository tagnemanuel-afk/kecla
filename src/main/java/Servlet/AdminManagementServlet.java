package Servlet;

import Dao.AdminDAO;
import model.Admin;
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

@WebServlet("/admin/manage")
public class AdminManagementServlet extends HttpServlet {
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

        String action = request.getParameter("action");
        
        try {
            if ("view".equals(action)) {
                viewAdmin(request, response);
            } else if ("edit".equals(action)) {
                editAdminForm(request, response);
            } else if ("add".equals(action)) {
                addAdminForm(request, response);
            } else {
                listAdmins(request, response);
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
                createAdmin(request, response, session);
            } else if ("update".equals(action)) {
                updateAdmin(request, response, session);
            } else if ("deactivate".equals(action)) {
                deactivateAdmin(request, response, session);
            } else if ("reactivate".equals(action)) {
                reactivateAdmin(request, response, session);
            } else {
                listAdmins(request, response);
            }
        } catch (SQLException e) {
            throw new ServletException("Database error", e);
        }
    }

    private void listAdmins(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        List<Admin> admins = adminDAO.getAllAdmins();
        request.setAttribute("admins", admins);
        request.setAttribute("validRoles", adminDAO.getValidRoles());
        
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/list.jsp");
        dispatcher.forward(request, response);
    }

    private void viewAdmin(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int adminID = Integer.parseInt(request.getParameter("id"));
        Map<String, Object> result = adminDAO.getAdminDetails(adminID);
        
        request.setAttribute("adminDetails", result);
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/view.jsp");
        dispatcher.forward(request, response);
    }

    private void editAdminForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int adminID = Integer.parseInt(request.getParameter("id"));
        Map<String, Object> result = adminDAO.getAdminDetails(adminID);
        
        request.setAttribute("adminDetails", result);
        request.setAttribute("validRoles", adminDAO.getValidRoles());
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/edit.jsp");
        dispatcher.forward(request, response);
    }

    private void addAdminForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setAttribute("validRoles", adminDAO.getValidRoles());
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/add.jsp");
        dispatcher.forward(request, response);
    }

    private void createAdmin(HttpServletRequest request, HttpServletResponse response, 
                            HttpSession session) throws ServletException, IOException {
        String userID = request.getParameter("userID");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String role = request.getParameter("role");
        int createdBy = (int) session.getAttribute("adminID");

        // Validate password match
        if (!password.equals(confirmPassword)) {
            request.setAttribute("error", "Passwords do not match.");
            request.setAttribute("validRoles", adminDAO.getValidRoles());
            request.setAttribute("formData", request.getParameterMap());
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/add.jsp");
            dispatcher.forward(request, response);
            return;
        }

        Map<String, Object> result = adminDAO.createAdmin(userID, password, name, email, role, createdBy);

        if ((boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + "/admin/manage?success=created");
        } else {
            request.setAttribute("error", result.get("message"));
            request.setAttribute("validRoles", adminDAO.getValidRoles());
            request.setAttribute("formData", request.getParameterMap());
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/add.jsp");
            dispatcher.forward(request, response);
        }
    }

    private void updateAdmin(HttpServletRequest request, HttpServletResponse response, 
                            HttpSession session) throws ServletException, IOException {
        int adminID = Integer.parseInt(request.getParameter("adminID"));
        String userID = request.getParameter("userID");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String role = request.getParameter("role");
        int updatedBy = (int) session.getAttribute("adminID");

        Map<String, Object> result = adminDAO.updateAdmin(adminID, userID, name, email, role, updatedBy);

        if ((boolean) result.get("success")) {
            response.sendRedirect(request.getContextPath() + "/admin/manage?success=updated");
        } else {
            request.setAttribute("error", result.get("message"));
            request.setAttribute("validRoles", adminDAO.getValidRoles());
            Map<String, Object> adminDetails = adminDAO.getAdminDetails(adminID);
            request.setAttribute("adminDetails", adminDetails);
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/edit.jsp");
            dispatcher.forward(request, response);
        }
    }

    private void deactivateAdmin(HttpServletRequest request, HttpServletResponse response, 
                                HttpSession session) throws ServletException, IOException {
        int adminID = Integer.parseInt(request.getParameter("id"));
        int deactivatedBy = (int) session.getAttribute("adminID");

        Map<String, Object> result = adminDAO.deactivateAdmin(adminID, deactivatedBy);
        response.sendRedirect(request.getContextPath() + "/admin/manage?message=" + result.get("message"));
    }

    private void reactivateAdmin(HttpServletRequest request, HttpServletResponse response, 
                                HttpSession session) throws ServletException, IOException, SQLException {
        int adminID = Integer.parseInt(request.getParameter("id"));
        int reactivatedBy = (int) session.getAttribute("adminID");

        Map<String, Object> result = adminDAO.reactivateAdmin(adminID, reactivatedBy);
        response.sendRedirect(request.getContextPath() + "/admin/manage?message=" + result.get("message"));
    }
}