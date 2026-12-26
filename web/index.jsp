<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.User" %>
<%
    User logged = (User) session.getAttribute("loggedUser");
    if (logged != null && logged.isApproved()) {
        response.sendRedirect(request.getContextPath() + logged.getDashboardPath());
    } else {
        response.sendRedirect(request.getContextPath() + "/login");
    }
%>
