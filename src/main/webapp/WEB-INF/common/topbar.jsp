<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<div class="top-bar">
    <div class="top-bar-actions">
        <div class="user-menu">
            <div class="user-avatar">
                <%= session.getAttribute("name").toString().substring(0, 1).toUpperCase() %>
            </div>
            <div class="user-info">
                <div class="user-name"><%= session.getAttribute("name") %></div>
                <div class="user-role"><%= session.getAttribute("role") %></div>
            </div>
        </div>
    </div>
</div>

<style>
    .top-bar {
        display: flex;
        justify-content: flex-end;
        align-items: center;
        margin-bottom: 40px;
    }

    .top-bar-actions {
        display: flex;
        align-items: center;
        gap: 20px;
    }

    .user-menu {
        display: flex;
        align-items: center;
        gap: 14px;
        padding: 10px 18px;
        background: var(--surface);
        border: 1px solid var(--border);
        border-radius: 12px;
        cursor: pointer;
        transition: all 0.3s ease;
    }

    .user-menu:hover {
        border-color: var(--primary);
        box-shadow: 0 4px 12px rgba(44, 95, 93, 0.1);
    }

    .user-avatar {
        width: 40px;
        height: 40px;
        background: linear-gradient(135deg, var(--secondary) 0%, var(--accent) 100%);
        border-radius: 10px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: 600;
        color: white;
    }

    .user-info {
        text-align: left;
    }

    .user-name {
        font-size: 14px;
        font-weight: 600;
        color: var(--text);
    }

    .user-role {
        font-size: 12px;
        color: var(--text-muted);
    }
</style>