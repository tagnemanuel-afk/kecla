<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<div class="top-bar">
    <div class="top-bar-actions">
        <div class="user-menu">
            <div class="user-avatar">
                <% 
                    String name = (String) session.getAttribute("name");
                    if (name != null && !name.isEmpty()) {
                        out.print(name.substring(0, 1).toUpperCase());
                    } else {
                        out.print("U");
                    }
                %>
            </div>
            <div class="user-info">
                <div class="user-name">
                    <%
                        if (name != null) {
                            out.print(name);
                        } else {
                            out.print("User");
                        }
                    %>
                </div>
                <div class="user-role">
                    <%
                        String role = (String) session.getAttribute("role");
                        if (role != null) {
                            out.print(role);
                        } else {
                            out.print("Administrator");
                        }
                    %>
                </div>
            </div>
        </div>
    </div>
</div>