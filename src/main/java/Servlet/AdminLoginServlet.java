package Servlet;

import Dao.AdminDAO;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Map;

@WebServlet("/login")
public class AdminLoginServlet extends HttpServlet {
    private AdminDAO adminDAO;

    @Override
    public void init() throws ServletException {
        adminDAO = new AdminDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("adminID") != null) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }
        
        // Forward to login page
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/login.jsp");
        dispatcher.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String userID = request.getParameter("userID");
        String password = request.getParameter("password");
        String remember = request.getParameter("remember");

        // Validate input
        if (userID == null || userID.trim().isEmpty() || 
            password == null || password.isEmpty()) {
            request.setAttribute("error", "Veuillez saisir votre identifiant et votre mot de passe.");
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/login.jsp");
            dispatcher.forward(request, response);
            return;
        }

        // Authenticate
        Map<String, Object> result = adminDAO.authenticateAdmin(userID.trim(), password);

        if ((boolean) result.get("success")) {
            // Create session
            HttpSession session = request.getSession(true);
            session.setAttribute("adminID", result.get("adminID"));
            session.setAttribute("userID", userID);
            session.setAttribute("name", result.get("name"));
            session.setAttribute("role", result.get("role"));
            session.setAttribute("email", result.get("email"));
            
            // Set session timeout (30 minutes)
            session.setMaxInactiveInterval(1800);

            // Redirect to dashboard
            response.sendRedirect(request.getContextPath() + "/dashboard");
        } else {
            request.setAttribute("error", result.get("message"));
            request.setAttribute("userID", userID);
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/login.jsp");
            dispatcher.forward(request, response);
        }
    }
}