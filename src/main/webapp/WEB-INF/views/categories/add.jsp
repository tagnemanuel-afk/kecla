<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add Category - Inventory Management</title>
    <link href="https://fonts.googleapis.com/css2?family=Literata:wght@400;600;700&family=Manrope:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        :root {
            --primary: #2C5F5D; --primary-light: #3A7B78;
            --secondary: #D4A574; --accent: #E8956F;
            --bg: #F8F6F3; --surface: #FFFFFF;
            --text: #1A1A1A; --text-muted: #6B7280; --border: #E5E7EB;
            --success: #059669; --error: #DC2626;
        }
        body { font-family: 'Manrope', sans-serif; background: var(--bg); color: var(--text); line-height: 1.6; }
        .layout { display: flex; min-height: 100vh; }
        .main-content { flex: 1; margin-left: 280px; padding: 32px 40px; }
        .breadcrumb { display: flex; gap: 8px; align-items: center; font-size: 14px; color: var(--text-muted); margin-bottom: 16px; }
        .breadcrumb a { color: var(--primary); text-decoration: none; }
        .page-header { margin-bottom: 32px; }
        .page-title h1 { font-family: 'Literata', serif; font-size: 36px; font-weight: 600; margin-bottom: 6px; }
        .page-title p { color: var(--text-muted); font-size: 15px; }
        .alert { padding: 16px 20px; border-radius: 12px; margin-bottom: 24px; font-size: 14px; font-weight: 500; display: flex; align-items: center; gap: 10px; }
        .alert-error { background: rgba(220, 38, 38, 0.1); color: var(--error); border: 1px solid rgba(220, 38, 38, 0.2); }
        .card { background: var(--surface); border: 1px solid var(--border); border-radius: 16px; padding: 32px; box-shadow: 0 2px 8px rgba(0, 0, 0, 0.04); max-width: 800px; }
        .form-group { margin-bottom: 24px; }
        .form-label { display: block; font-weight: 600; font-size: 14px; color: var(--text); margin-bottom: 8px; }
        .required { color: var(--error); margin-left: 4px; }
        .form-input, .form-textarea { width: 100%; padding: 12px 16px; border: 2px solid var(--border); border-radius: 10px; font-size: 15px; font-family: 'Manrope', sans-serif; transition: all 0.3s; }
        .form-input:focus, .form-textarea:focus { outline: none; border-color: var(--primary); box-shadow: 0 0 0 4px rgba(44, 95, 93, 0.08); }
        .form-textarea { resize: vertical; min-height: 120px; }
        .form-help { font-size: 13px; color: var(--text-muted); margin-top: 6px; }
        .form-actions { display: flex; gap: 12px; margin-top: 32px; }
        .btn { display: inline-flex; align-items: center; gap: 8px; padding: 12px 24px; font-size: 15px; font-weight: 600; border: none; border-radius: 10px; cursor: pointer; text-decoration: none; transition: all 0.3s; font-family: 'Manrope', sans-serif; }
        .btn-primary { background: var(--primary); color: white; box-shadow: 0 4px 12px rgba(44, 95, 93, 0.2); }
        .btn-primary:hover { background: var(--primary-light); transform: translateY(-2px); }
        .btn-secondary { background: rgba(107, 114, 128, 0.1); color: var(--text-muted); }
        .btn-secondary:hover { background: rgba(107, 114, 128, 0.2); }
        @media (max-width: 768px) {
            .main-content { margin-left: 0; padding: 20px; }
            .form-actions { flex-direction: column; }
            .btn { width: 100%; justify-content: center; }
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../../common/sidebar.jsp" %>
        <main class="main-content">
            <%@ include file="../../common/topbar.jsp" %>
            
            <div class="breadcrumb">
                <a href="${pageContext.request.contextPath}/dashboard">Home</a>
                <span>›</span>
                <a href="${pageContext.request.contextPath}/categories">Categories</a>
                <span>›</span>
                <span>Add New</span>
            </div>

            <div class="page-header">
                <div class="page-title">
                    <h1>Add New Category</h1>
                    <p>Create a new category to organize your products</p>
                </div>
            </div>

            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-error">
                    <span>⚠</span>
                    <%= request.getAttribute("error") %>
                </div>
            <% } %>

            <div class="card">
                <form method="post" action="${pageContext.request.contextPath}/categories/add">
                    <input type="hidden" name="action" value="create">
                    
                    <div class="form-group">
                        <label for="categoryName" class="form-label">
                            Category Name<span class="required">*</span>
                        </label>
                        <input 
                            type="text" 
                            id="categoryName" 
                            name="categoryName" 
                            class="form-input"
                            placeholder="e.g., Antibiotics, Pain Relief, Supplements"
                            value="<%= request.getAttribute("categoryName") != null ? request.getAttribute("categoryName") : "" %>"
                            required
                            maxlength="100"
                            autofocus
                        >
                        <div class="form-help">Maximum 100 characters. Must be unique.</div>
                    </div>

                    <div class="form-group">
                        <label for="description" class="form-label">
                            Description
                        </label>
                        <textarea 
                            id="description" 
                            name="description" 
                            class="form-textarea"
                            placeholder="Enter a brief description of this category..."
                            maxlength="500"
                        ><%= request.getAttribute("description") != null ? request.getAttribute("description") : "" %></textarea>
                        <div class="form-help">Optional. Maximum 500 characters.</div>
                    </div>

                    <div class="form-actions">
                        <button type="submit" class="btn btn-primary">
                            <span>✓</span>
                            <span>Create Category</span>
                        </button>
                        <a href="${pageContext.request.contextPath}/categories" class="btn btn-secondary">
                            <span>✕</span>
                            <span>Cancel</span>
                        </a>
                    </div>
                </form>
            </div>
        </main>
    </div>
</body>
</html>
