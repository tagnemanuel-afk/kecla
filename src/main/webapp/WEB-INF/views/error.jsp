<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Error - StockFlow</title>
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Crimson+Pro:wght@600&display=swap" rel="stylesheet">
    <style>
        <%@ include file="../common/styles.css" %>
        
        .error-container {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            min-height: 80vh;
            text-align: center;
            padding: 40px 20px;
        }
        
        .error-code {
            font-size: 120px;
            font-weight: 700;
            color: var(--primary);
            line-height: 1;
            margin-bottom: 20px;
            font-family: 'Crimson Pro', serif;
        }
        
        .error-title {
            font-size: 32px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 16px;
        }
        
        .error-message {
            font-size: 18px;
            color: var(--text-muted);
            max-width: 600px;
            line-height: 1.6;
            margin-bottom: 32px;
        }
        
        .error-details {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 24px;
            max-width: 800px;
            width: 100%;
            text-align: left;
            margin-bottom: 32px;
        }
        
        .error-details-title {
            font-size: 16px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 12px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        
        .error-details-content {
            font-family: 'DM Sans', monospace;
            font-size: 13px;
            color: var(--text-muted);
            white-space: pre-wrap;
            word-break: break-all;
            background: rgba(44, 95, 93, 0.02);
            padding: 16px;
            border-radius: 8px;
            max-height: 200px;
            overflow-y: auto;
        }
        
        .action-buttons {
            display: flex;
            gap: 16px;
            margin-top: 32px;
        }
        
        .error-icon {
            width: 80px;
            height: 80px;
            background: rgba(220, 38, 38, 0.1);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 24px;
            font-size: 40px;
            color: var(--error);
        }
        
        .support-info {
            background: rgba(245, 158, 11, 0.1);
            border: 1px solid rgba(245, 158, 11, 0.2);
            border-radius: 12px;
            padding: 20px;
            max-width: 600px;
            margin-top: 32px;
        }
        
        .support-title {
            font-size: 16px;
            font-weight: 600;
            color: var(--warning);
            margin-bottom: 8px;
        }
        
        .support-text {
            font-size: 14px;
            color: var(--warning);
            line-height: 1.5;
        }
        
        .timestamp {
            font-size: 12px;
            color: var(--text-muted);
            margin-top: 8px;
            font-style: italic;
        }
    </style>
</head>
<body>
    <div class="layout">
        <%@ include file="../common/sidebar.jsp" %>
        
        <main class="main-content">
            <%@ include file="../common/topbar.jsp" %>
            
            <div class="error-container">
                <div class="error-icon">!</div>
                
                <div class="error-code">
                    <%
                        Integer statusCode = (Integer) request.getAttribute("javax.servlet.error.status_code");
                        if (statusCode != null) {
                            out.print(statusCode);
                        } else {
                            out.print("500");
                        }
                    %>
                </div>
                
                <h1 class="error-title">
                    <%
                        String errorTitle = (String) request.getAttribute("errorTitle");
                        if (errorTitle != null) {
                            out.print(errorTitle);
                        } else {
                            if (statusCode != null) {
                                switch (statusCode) {
                                    case 404:
                                        out.print("Page Not Found");
                                        break;
                                    case 403:
                                        out.print("Access Denied");
                                        break;
                                    case 500:
                                        out.print("Internal Server Error");
                                        break;
                                    default:
                                        out.print("An Error Occurred");
                                }
                            } else {
                                out.print("An Error Occurred");
                            }
                        }
                    %>
                </h1>
                
                <p class="error-message">
                    <%
                        String errorMessage = (String) request.getAttribute("error");
                        if (errorMessage != null) {
                            out.print(errorMessage);
                        } else if (exception != null) {
                            out.print(exception.getMessage());
                        } else {
                            out.print("We're sorry, but something went wrong. Please try again later.");
                        }
                    %>
                </p>
                
                <% if (exception != null && "true".equals(request.getParameter("debug"))) { %>
                    <div class="error-details">
                        <div class="error-details-title">
                            Error Details (Debug Mode)
                        </div>
                        <div class="error-details-content">
                            <strong>Exception Type:</strong> <%= exception.getClass().getName() %><br><br>
                            <strong>Message:</strong> <%= exception.getMessage() %><br><br>
                            <strong>Stack Trace:</strong><br>
                            <%
                                java.io.PrintWriter pw = new java.io.PrintWriter(out);
                                exception.printStackTrace(pw);
                            %>
                        </div>
                        <div class="timestamp">
                            <%= new java.util.Date() %>
                        </div>
                    </div>
                <% } %>
                
                <div class="action-buttons">
                    <a href="javascript:history.back()" class="btn btn-secondary">
                        Go Back
                    </a>
                    <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-primary">
                        Go to Dashboard
                    </a>
                    <a href="${pageContext.request.contextPath}/customers" class="btn btn-secondary">
                        Back to Customers
                    </a>
                </div>
                
                <div class="support-info">
                    <div class="support-title">Need Help?</div>
                    <div class="support-text">
                        If this error persists, please contact system administration with the error details above.
                        You can reach support at support@stockflow.com or call +1 (555) 123-4567.
                    </div>
                </div>
            </div>
        </main>
    </div>
</body>
</html>