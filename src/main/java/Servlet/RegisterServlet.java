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

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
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
        RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/register.jsp");
        dispatcher.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String userID = request.getParameter("userID");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        request.setAttribute("userID", userID);
        request.setAttribute("name", name);
        request.setAttribute("email", email);

        if (password == null || !password.equals(confirmPassword)) {
            request.setAttribute("error", "Les mots de passe ne correspondent pas.");
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/register.jsp");
            dispatcher.forward(request, response);
            return;
        }

        Map<String, Object> result = adminDAO.registerAccount(
            userID != null ? userID.trim() : "",
            password,
            name != null ? name.trim() : "",
            email != null ? email.trim() : ""
        );

        if (Boolean.TRUE.equals(result.get("success"))) {
            HttpSession session = request.getSession(true);
            session.setAttribute("adminID", result.get("adminID"));
            session.setAttribute("userID", userID.trim());
            session.setAttribute("name", name.trim());
            session.setAttribute("role", result.get("role"));
            session.setAttribute("email", email.trim());
            session.setMaxInactiveInterval(1800);

            response.sendRedirect(request.getContextPath() + "/dashboard");
        } else {
            request.setAttribute("error", result.get("message"));
            RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/views/admin/register.jsp");
            dispatcher.forward(request, response);
        }
    }
}
